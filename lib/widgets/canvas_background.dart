import 'package:flutter/material.dart';

class CanvasBackground extends StatelessWidget {
  const CanvasBackground({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Stack(
      children: [
        // Base color
        Container(color: Theme.of(context).scaffoldBackgroundColor),
        
        // Nebula blobs
        Positioned(
          top: 1000,
          left: 1000,
          child: _NebulaBlob(color: Colors.blue.withOpacity(0.1), size: 1500),
        ),
        Positioned(
          top: 2500,
          left: 3000,
          child: _NebulaBlob(color: Colors.purple.withOpacity(0.1), size: 2000),
        ),
        Positioned(
          top: 500,
          left: 3500,
          child: _NebulaBlob(color: Colors.teal.withOpacity(0.1), size: 1200),
        ),

        // Grid dots
        CustomPaint(
          painter: GridPainter(
            color: isDark ? Colors.white.withOpacity(0.12) : Colors.black.withOpacity(0.08),
          ),
          size: Size.infinite,
        ),
      ],
    );
  }
}

class _NebulaBlob extends StatelessWidget {
  final Color color;
  final double size;

  const _NebulaBlob({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color, color.withOpacity(0)],
        ),
      ),
    );
  }
}

class GridPainter extends CustomPainter {
  final Color color;
  final double spacing = 40.0;
  final double dotSize = 1.0;

  GridPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    
    // Draw dots grid instead of lines for a cleaner look
    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), dotSize, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant GridPainter oldDelegate) => oldDelegate.color != color;
}
