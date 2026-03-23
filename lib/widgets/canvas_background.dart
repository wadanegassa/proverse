import 'package:flutter/material.dart';
import '../utils/style_system.dart';

class CanvasBackground extends StatelessWidget {
  const CanvasBackground({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Stack(
      children: [
        // Base color
        Container(color: Theme.of(context).scaffoldBackgroundColor),
        
        // Nebula blobs - Refined for professional look
        Positioned(
          top: 800,
          left: 500,
          child: _NebulaBlob(
            color: const Color(0xFF4F46E5).withOpacity(0.04), // Ethereal Indigo
            size: 2500,
          ),
        ),
        Positioned(
          top: 1200,
          left: 1200,
          child: _NebulaBlob(
            color: const Color(0xFF7C3AED).withOpacity(0.03), // Ethereal Violet
            size: 2000,
          ),
        ),
        Positioned(
          top: 2500,
          left: 3000,
          child: _NebulaBlob(
            color: const Color(0xFF1E1B4B).withOpacity(isDark ? 0.05 : 0.03), 
            size: 3000
          ),
        ),
        Positioned(
          bottom: 1500,
          right: 500,
          child: _NebulaBlob(
            color: const Color(0xFF334155).withOpacity(isDark ? 0.04 : 0.02), 
            size: 2000
          ),
        ),

        // Grid dots
        CustomPaint(
          painter: GridPainter(
            color: isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.04),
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
          stops: const [0.2, 1.0],
        ),
      ),
    );
  }
}

class GridPainter extends CustomPainter {
  final Color color;
  final double spacing = AppMetrics.gridSpacing;
  final double dotSize = 1.2;

  GridPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    
    // Draw architectural dotted grid
    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        // Draw primary dots
        canvas.drawCircle(Offset(x, y), dotSize, paint..color = color.withOpacity(0.05));
        
        // Sub-crosshairs for a more professional "architectural" feel
        if (x % (spacing * 4) == 0 && y % (spacing * 4) == 0) {
           final subPaint = Paint()
            ..color = color.withOpacity(0.1)
            ..strokeWidth = 0.5;
           
           canvas.drawLine(Offset(x - 5, y), Offset(x + 5, y), subPaint);
           canvas.drawLine(Offset(x, y - 5), Offset(x, y + 5), subPaint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant GridPainter oldDelegate) => oldDelegate.color != color;
}
