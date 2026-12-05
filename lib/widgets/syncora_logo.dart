
import 'package:flutter/material.dart';

class SyncoraLogo extends StatefulWidget {
  final double iconSize;
  final double textSize;
  final bool showText;
  final Color color;
  final bool animate;

  const SyncoraLogo({
    super.key,
    this.iconSize = 34,
    this.textSize = 21,
    this.showText = true,
    this.color = const Color(0xFF00D68F),
    this.animate = true,
  });

  @override
  State<SyncoraLogo> createState() => _SyncoraLogoState();
}

class _SyncoraLogoState extends State<SyncoraLogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    );

    if (widget.animate) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant SyncoraLogo oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.animate != widget.animate) {
      if (widget.animate) {
        _controller.repeat();
      } else {
        _controller.stop();
        _controller.value = 0;
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildIcon() {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final progress =
            widget.animate ? _controller.value : 0.5;

        // The highlight travels across the complete icon.
        final position = -2.0 + (progress * 4.0);

        return SizedBox(
          width: widget.iconSize + 12,
          height: widget.iconSize + 12,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Permanent emerald brand symbol.
              Icon(
                Icons.all_inclusive_rounded,
                size: widget.iconSize,
                color: widget.color,
                shadows: [
                  Shadow(
                    color: widget.color.withValues(alpha: 0.22),
                    blurRadius: 8,
                  ),
                ],
              ),

              // White highlight only — the base logo stays green.
              ShaderMask(
                blendMode: BlendMode.srcIn,
                shaderCallback: (bounds) {
                  return LinearGradient(
                    begin: Alignment(position, 0),
                    end: Alignment(position + 0.55, 0),
                    colors: [
                      Colors.transparent,
                      Colors.white.withValues(alpha: 0.12),
                      Colors.white.withValues(alpha: 0.95),
                      Colors.white,
                      Colors.white.withValues(alpha: 0.95),
                      Colors.white.withValues(alpha: 0.12),
                      Colors.transparent,
                    ],
                    stops: const [
                      0.0,
                      0.32,
                      0.44,
                      0.50,
                      0.56,
                      0.68,
                      1.0,
                    ],
                  ).createShader(bounds);
                },
                child: Icon(
                  Icons.all_inclusive_rounded,
                  size: widget.iconSize,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _buildIcon(),

        if (widget.showText) ...[
          const SizedBox(width: 9),
          Text(
            'SYNCORA',
            style: TextStyle(
              color: Colors.white,
              fontSize: widget.textSize,
              fontWeight: FontWeight.w800,
              letterSpacing: 2.0,
            ),
          ),
        ],
      ],
    );
  }
}
