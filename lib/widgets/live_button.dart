import 'package:flutter/material.dart';
import 'package:live_button/config/live_button_style.dart';


class LiveButton extends StatefulWidget {
  const LiveButton({
    super.key,
    required this.child,
    this.onPressed,
    this.tooltip,
    this.style = const LiveButtonStyle(),
  });

  final Widget child;
  final String? tooltip;
  final Future<void> Function()? onPressed;
  final LiveButtonStyle style;

  @override
  State<LiveButton> createState() => _LiveButtonState();
}

class _LiveButtonState extends State<LiveButton> {
  bool _isPressed = false;
  bool _isHovered = false;
  bool _isLoading = false;

  bool get _isEnabled => widget.onPressed != null && !_isLoading;

  Color? get _backgroundColor {
    if (!_isEnabled) {
      return widget.style.disabledBackgroundColor ??
          widget.style.backgroundColor;
    }

    if (_isHovered) {
      return widget.style.hoveredBackgroundColor ??
          widget.style.backgroundColor;
    }

    return widget.style.backgroundColor;
  }

  Future<void> _handlePressed() async {
    if (!_isEnabled) return;

    setState(() => _isLoading = true);

    try {
      await widget.onPressed?.call();
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isPressed = false;
        });
      }
    }
  }

  Widget get _loadingWidget {
    return widget.style.loadingWidget ??
        SizedBox.square(
          dimension: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: widget.style.textStyle?.color,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final style = widget.style;

    return MouseRegion(
      cursor: _isEnabled ? SystemMouseCursors.click : SystemMouseCursors.wait,
      onEnter: (_) {
        setState(() => _isHovered = true);
      },
      onExit: (_) {
        setState(() => _isHovered = false);
      },
      child: Tooltip(
        showDuration: style.animationDuration,
        message: widget.tooltip,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: _isEnabled ? (_) => setState(() => _isPressed = true) : null,
          onLongPress: _isEnabled ? () => setState(() => _isPressed = true) : null,
          onLongPressCancel: _isEnabled ? () => setState(() => _isPressed = false) : null,
          onLongPressEnd: _isEnabled ? (details) {
            final RenderBox renderBox = context.findRenderObject() as RenderBox;
            final localPos = renderBox.globalToLocal(details.globalPosition);
            final isInside = localPos.dx >= 0 && localPos.dx <= renderBox.size.width &&
                localPos.dy >= 0 && localPos.dy <= renderBox.size.height;
            setState(() => _isPressed = false);
            if (isInside) {
              _handlePressed();
            }
          } : null,
          onTapUp: (_) => setState(() => _isPressed = false),
          onTapCancel: () => setState(() => _isPressed = false),
          onTap: _isEnabled ? _handlePressed : null,
          child: AnimatedScale(
            duration: style.animationDuration,
            scale: _isPressed ? style.pressedScale : 1,
            child: AnimatedContainer(
              duration: style.animationDuration,
              width: style.width,
              height: style.height,
              padding: style.padding,
              decoration: BoxDecoration(
                color: _backgroundColor,
                borderRadius: style.borderRadius,
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  AnimatedOpacity(
                    duration: style.animationDuration,
                    opacity: _isLoading ? 0 : 1,
                    child: DefaultTextStyle.merge(
                      style: style.textStyle,
                      child: widget.child,
                    ),
                  ),
                  if (_isLoading)
                    Positioned.fill(child: Center(child: _loadingWidget)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
