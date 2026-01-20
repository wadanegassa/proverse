import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import 'package:proverse/data/models/note_node.dart';
import 'package:proverse/providers/node_provider.dart';
import 'package:proverse/providers/canvas_provider.dart';
import 'package:proverse/widgets/node_editor_dialog.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:ui';

class NodeWidget extends StatefulWidget {
  final NoteNode node;

  const NodeWidget({super.key, required this.node});

  @override
  State<NodeWidget> createState() => _NodeWidgetState();
}

class _NodeWidgetState extends State<NodeWidget> {
  bool _isDragging = false;

  @override
  Widget build(BuildContext context) {
    final canvasProvider = Provider.of<CanvasProvider>(context);
    final nodeProvider = Provider.of<NodeProvider>(context);
    final isSelected = canvasProvider.selectedNodeId == widget.node.uuid;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Positioned(
      left: widget.node.x,
      top: widget.node.y,
      child: GestureDetector(
        onPanStart: (_) {
          HapticFeedback.lightImpact();
          setState(() => _isDragging = true);
        },
        onPanEnd: (_) => setState(() => _isDragging = false),
        onPanUpdate: (details) {
          context.read<NodeProvider>().updateNodePosition(
            widget.node.uuid,
            widget.node.x + details.delta.dx,
            widget.node.y + details.delta.dy,
          );
        },
        onTap: () {
          HapticFeedback.selectionClick();
          canvasProvider.selectNode(widget.node.uuid);
        },
        onDoubleTap: () {
          HapticFeedback.mediumImpact();
          nodeProvider.toggleExpand(widget.node.uuid);
        },
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            AnimatedScale(
              scale: _isDragging ? 1.05 : 1.0,
              duration: const Duration(milliseconds: 200),
              child: Container(
                width: 220,
                constraints: BoxConstraints(
                  minHeight: widget.node.isExpanded ? 120 : 60,
                ),
                decoration: BoxDecoration(
                  color: Color(widget.node.color != 0 ? widget.node.color : 0xFFFFFFFF), // Solid color
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected ? Colors.black : Colors.black.withOpacity(0.2),
                    width: isSelected ? 3 : 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: _getIcon(widget.node.type, isDark),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              widget.node.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Colors.black, // Dark text for light/pastel node backgrounds
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (widget.node.isFavorite)
                            const Icon(Icons.star, size: 18, color: Colors.amber),
                        ],
                      ),
                      if (widget.node.isExpanded) ...[
                        const SizedBox(height: 12),
                        const Divider(color: Colors.black12, height: 1),
                        const SizedBox(height: 12),
                        Text(
                          widget.node.content,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black87,
                            height: 1.4,
                          ),
                          maxLines: 5,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ).animate().scale(duration: 300.ms, curve: Curves.easeOutBack),
            
            // Contextual Menu (Mini Buttons)
            if (isSelected)
              Positioned(
                top: -45,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildMiniAction(Icons.edit, () => _editNode(context, nodeProvider)),
                    const SizedBox(width: 8),
                    _buildMiniAction(Icons.link, () => canvasProvider.startConnecting(widget.node.uuid)),
                    const SizedBox(width: 8),
                    _buildMiniAction(Icons.unfold_more, () => nodeProvider.toggleExpand(widget.node.uuid)),
                  ].animate(interval: 50.ms).scale(duration: 200.ms, curve: Curves.easeOutBack).fadeIn(),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _editNode(BuildContext context, NodeProvider nodeProvider) async {
    final updatedNode = await showDialog<NoteNode>(
      context: context,
      builder: (context) => NodeEditorDialog(node: widget.node),
    );
    if (updatedNode != null) {
      await nodeProvider.updateNode(updatedNode);
    }
  }

  Widget _buildMiniAction(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2)),
          ],
        ),
        child: Icon(icon, size: 18, color: Colors.black87),
      ),
    );
  }

  Widget _getIcon(NodeType type, bool isDark) {
    IconData iconData;
    switch (type) {
      case NodeType.text:
        iconData = Icons.notes;
        break;
      case NodeType.task:
        iconData = Icons.task_alt;
        break;
      case NodeType.journal:
        iconData = Icons.menu_book_rounded;
        break;
      case NodeType.goal:
        iconData = Icons.auto_awesome;
        break;
    }
    return Icon(iconData, size: 18, color: isDark ? Colors.white : Colors.black87);
  }
}
