import 'package:flutter/material.dart';
import '../data/models/note_node.dart';
import '../data/models/connection.dart';

class ConnectionPainter extends CustomPainter {
  final List<NoteNode> nodes;
  final List<Connection> connections;
  final Color color;
  final Offset? dragConnectionEnd;
  final String? connectingFromNodeId;
  final double animationProgress;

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
    final accentColor = const Color(0xFF4F46E5);

    final paint = Paint()
      ..color = const Color(0xFF4F46E5)
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final glowPaint = Paint()
      ..color = accentColor.withOpacity(0.15)
      ..strokeWidth = 8.0
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4)
      ..style = PaintingStyle.stroke;

    final dotPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    for (var conn in connections) {
      final fromNode = nodes.firstWhere((n) => n.uuid == conn.fromNodeId, orElse: () => NoteNode()..uuid = '');
      final toNode = nodes.firstWhere((n) => n.uuid == conn.toNodeId, orElse: () => NoteNode()..uuid = '');

      if (fromNode.uuid.isEmpty || toNode.uuid.isEmpty) continue;

      // Calculate connection points (center of the nodes)
      final fromPoint = Offset(fromNode.x + 120, fromNode.y + 65);
      final toPoint = Offset(toNode.x + 120, toNode.y + 65);

      final path = Path();
      path.moveTo(fromPoint.dx, fromPoint.dy);
      
      final dx = (toPoint.dx - fromPoint.dx).abs();
      final controlPoint1 = Offset(fromPoint.dx + (toPoint.dx > fromPoint.dx ? dx * 0.5 : -dx * 0.5), fromPoint.dy);
      final controlPoint2 = Offset(toPoint.dx - (toPoint.dx > fromPoint.dx ? dx * 0.5 : -dx * 0.5), toPoint.dy);
      
      path.cubicTo(
        controlPoint1.dx, controlPoint1.dy,
        controlPoint2.dx, controlPoint2.dy,
        toPoint.dx, toPoint.dy,
      );

      canvas.drawPath(path, glowPaint);
      canvas.drawPath(path, paint);

      // Flowing path animation
      final pathMetrics = path.computeMetrics();
      for (var metric in pathMetrics) {
        final length = metric.length;
        if (length < 10) continue;
        
        final dotPaintLocal = Paint()
          ..color = Colors.white
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
        
        final dotCount = (length / 60).floor() + 1;
        for (int i = 0; i < dotCount; i++) {
          final double distance = 
              ((animationProgress * length) + (i * 60)) % length;
          
          final tangent = metric.getTangentForOffset(distance);
          if (tangent != null) {
            // Subtle outer glow
            final glowPaint = Paint()
              ..color = accentColor.withOpacity(0.5)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
            canvas.drawCircle(tangent.position, 4, glowPaint);
            
            // Center dot
            canvas.drawCircle(tangent.position, 2.5, Paint()..color = Colors.white);
          }
        }
      }
    }

    if (connectingFromNodeId != null && dragConnectionEnd != null) {
      final fromNode = nodes.firstWhere((n) => n.uuid == connectingFromNodeId, orElse: () => NoteNode()..uuid = '');
      if (fromNode.uuid.isNotEmpty) {
        final fromPoint = Offset(fromNode.x + 120, fromNode.y + 65);
        final ghostPaint = Paint()
          ..color = accentColor.withOpacity(0.3 + (animationProgress * 0.2))
          ..strokeWidth = 2.0
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round;
          
        canvas.drawLine(fromPoint, dragConnectionEnd!, ghostPaint);
        
        canvas.drawCircle(
          dragConnectionEnd!, 
          8.0, 
          Paint()..color = accentColor.withOpacity(0.2 * animationProgress)
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant ConnectionPainter oldDelegate) => true;
}
