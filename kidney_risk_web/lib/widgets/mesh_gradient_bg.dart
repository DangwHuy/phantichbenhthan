import 'package:flutter/material.dart';

class MeshGradientBg extends StatelessWidget {
  const MeshGradientBg({super.key});

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFECFEFF), Color(0xFFF8FAFC), Color(0xFFEFFDF7)],
        ),
      ),
      child: SizedBox.expand(
        child: Stack(
          children: [
            Positioned(
              top: 72,
              right: 96,
              child: _SoftPanel(
                width: 180,
                height: 180,
                color: Color(0x3322D3EE),
              ),
            ),
            Positioned(
              bottom: 88,
              left: 80,
              child: _SoftPanel(
                width: 220,
                height: 220,
                color: Color(0x22059669),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SoftPanel extends StatelessWidget {
  final double width;
  final double height;
  final Color color;

  const _SoftPanel({
    required this.width,
    required this.height,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(36),
      ),
      child: SizedBox(width: width, height: height),
    );
  }
}
