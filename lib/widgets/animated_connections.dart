import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/node_provider.dart';
import '../providers/canvas_provider.dart';
import 'connection_painter.dart';

class AnimatedConnections extends StatefulWidget {
  const AnimatedConnections({super.key});

  @override
  State<AnimatedConnections> createState() => _AnimatedConnectionsState();
}

class _AnimatedConnectionsState extends State<AnimatedConnections> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final nodeProvider = Provider.of<NodeProvider>(context);
    final canvasProvider = Provider.of<CanvasProvider>(context);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          size: const Size(5000, 5000),
          painter: ConnectionPainter(
            nodes: nodeProvider.nodes,
            connections: nodeProvider.connections,
            color: Theme.of(context).primaryColor,
            dragConnectionEnd: canvasProvider.dragConnectionEnd,
            connectingFromNodeId: canvasProvider.connectingFromNodeId,
            animationProgress: _controller.value,
          ),
        );
      },
    );
  }
}
