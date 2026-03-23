import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class PremiumBackdrop extends StatelessWidget {
  const PremiumBackdrop({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final baseBackground = colorScheme.background;
    final triangleColor = Theme.of(context).brightness == Brightness.dark
        ? AppColors.accentGlow.withOpacity(0.3)
        : AppColors.accentPeach.withOpacity(0.7);
    final glowColor = Theme.of(context).brightness == Brightness.dark
        ? AppColors.accentGlow.withOpacity(0.25)
        : AppColors.accentSun.withOpacity(0.25);

    return Positioned.fill(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              baseBackground,
              colorScheme.surfaceVariant.withOpacity(0.9),
            ],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: 20,
              right: 10,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      glowColor,
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              left: 20,
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      triangleColor.withOpacity(0.4),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            _SoftTriangle(
              size: 200,
              alignment: const Alignment(-0.9, -0.1),
              rotation: -0.1,
              color: triangleColor,
            ),
            _SoftTriangle(
              size: 170,
              alignment: const Alignment(0.8, -0.35),
              rotation: 0.2,
              color: triangleColor,
            ),
            _SoftTriangle(
              size: 240,
              alignment: const Alignment(0.2, 0.55),
              rotation: 0.05,
              color: triangleColor,
            ),
          ],
        ),
      ),
    );
  }
}

class _SoftTriangle extends StatelessWidget {
  const _SoftTriangle({
    required this.size,
    required this.alignment,
    required this.rotation,
    required this.color,
  });

  final double size;
  final Alignment alignment;
  final double rotation;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: Transform.rotate(
        angle: rotation,
        child: ClipPath(
          clipper: _TriangleClipper(),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
      ),
    );
  }
}

class _TriangleClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path()
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
