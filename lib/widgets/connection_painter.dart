import 'package:flutter/material.dart';
import '../data/models/note_node.dart';
import '../data/models/connection.dart';

class ConnectionPainter extends CustomPainter {
  final List<NoteNode> nodes;
  final List<Connection> connections;
  final Color color;
  final Offset? dragConnectionEnd;
  final String? connectingFromNodeId;
  final double animationProgress; // 0.0 to 1.0

  ConnectionPainter({
    required this.nodes,
    required this.connections,
    required this.color,
    this.dragConnectionEnd,
    this.connectingFromNodeId,
    required this.animationProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Dynamically adjust color for better visibility in dark mode
    final isDark = color.computeLuminance() < 0.5; // This is a heuristic, but usually primary color is dark in dark themes
    // Actually, it's better to check if the background is dark. 
    // Since we pass Theme.of(context).primaryColor, let's just make it pop more.
    
    final linePaint = Paint()
      ..color = (isDark ? Color.alphaBlend(Colors.white.withOpacity(0.3), color) : color).withOpacity(0.9)
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final shadowPaint = Paint()
      ..color = color.withOpacity(0.3)
      ..strokeWidth = 12.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final dotPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    for (var conn in connections) {
      final fromNode = nodes.firstWhere((n) => n.uuid == conn.fromNodeId, orElse: () => NoteNode()..uuid = '');
      final toNode = nodes.firstWhere((n) => n.uuid == conn.toNodeId, orElse: () => NoteNode()..uuid = '');

      if (fromNode.uuid.isEmpty || toNode.uuid.isEmpty) continue;

      final fromPoint = Offset(fromNode.x + 110, fromNode.y + 60);
      final toPoint = Offset(toNode.x + 110, toNode.y + 60);

      final path = Path();
      path.moveTo(fromPoint.dx, fromPoint.dy);
      
      final controlPoint1 = Offset(fromPoint.dx + (toPoint.dx - fromPoint.dx) / 2, fromPoint.dy);
      final controlPoint2 = Offset(fromPoint.dx + (toPoint.dx - fromPoint.dx) / 2, toPoint.dy);
      
      path.cubicTo(
        controlPoint1.dx, controlPoint1.dy,
        controlPoint2.dx, controlPoint2.dy,
        toPoint.dx, toPoint.dy,
      );

      canvas.drawPath(path, shadowPaint);
      canvas.drawPath(path, linePaint);

      // Draw flowing dots
      final pathMetrics = path.computeMetrics();
      for (var metric in pathMetrics) {
        final length = metric.length;
        // Draw 3 dots along each path
        for (int i = 0; i < 3; i++) {
          final distance = (length * (animationProgress + i / 3)) % length;
          final tangent = metric.getTangentForOffset(distance);
          if (tangent != null) {
            canvas.drawCircle(tangent.position, 3.0, dotPaint);
            // Optional: Draw a small glow around the dot
            canvas.drawCircle(tangent.position, 6.0, Paint()
              ..color = Colors.white.withOpacity(0.2)
              ..style = PaintingStyle.fill);
          }
        }
      }
    }

    // Draw ghost line if connecting
    if (connectingFromNodeId != null && dragConnectionEnd != null) {
       final fromNode = nodes.firstWhere((n) => n.uuid == connectingFromNodeId, orElse: () => NoteNode()..uuid = '');
       if (fromNode.uuid.isNotEmpty) {
         final fromPoint = Offset(fromNode.x + 110, fromNode.y + 60);
         final ghostPaint = Paint()
           ..color = (isDark ? Color.alphaBlend(Colors.white.withOpacity(0.3), color) : color).withOpacity(0.3 + (animationProgress * 0.2)) // Pulsing opacity
           ..strokeWidth = 3.0
           ..style = PaintingStyle.stroke
           ..strokeCap = StrokeCap.round;
           
         final path = Path();
         path.moveTo(fromPoint.dx, fromPoint.dy);
         path.lineTo(dragConnectionEnd!.dx, dragConnectionEnd!.dy);
         
         canvas.drawPath(path, ghostPaint);
         
         // Draw a small target circle at the end of the drag
         canvas.drawCircle(dragConnectionEnd!, 10 * animationProgress, ghostPaint..style = PaintingStyle.fill);
       }
    }
  }

  @override
  bool shouldRepaint(covariant ConnectionPainter oldDelegate) {
    return oldDelegate.nodes != nodes || oldDelegate.connections != connections;
  }
}
