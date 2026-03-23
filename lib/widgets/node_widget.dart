import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import 'package:proverse/data/models/note_node.dart';
import 'package:proverse/providers/node_provider.dart';
import 'package:proverse/providers/canvas_provider.dart';
import 'node_editor_dialog.dart';
import 'advanced_sheets.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:ui';
import 'package:intl/intl.dart';
import '../utils/style_system.dart';

class NodeWidget extends StatefulWidget {
  final NoteNode node;

  const NodeWidget({super.key, required this.node});

  @override
  State<NodeWidget> createState() => _NodeWidgetState();
}

class _NodeWidgetState extends State<NodeWidget> {
  bool _isDragging = false;
  Offset _dragOffset = Offset.zero;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final canvasProvider = Provider.of<CanvasProvider>(context);
    final nodeProvider = Provider.of<NodeProvider>(context);
    final isSelected = canvasProvider.selectedNodeId == widget.node.uuid;
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    return Positioned(
      left: widget.node.x + _dragOffset.dx,
      top: widget.node.y + _dragOffset.dy,
      child: GestureDetector(
        onPanStart: (_) {
          HapticFeedback.lightImpact();
          setState(() {
            _isDragging = true;
            _dragOffset = Offset.zero;
          });
        },
        onPanEnd: (_) {
          final finalX = widget.node.x + _dragOffset.dx;
          final finalY = widget.node.y + _dragOffset.dy;
          context.read<NodeProvider>().updateNodePosition(widget.node.uuid, finalX, finalY);
          setState(() {
            _isDragging = false;
            _dragOffset = Offset.zero;
          });
        },
        onPanUpdate: (details) {
          setState(() {
            _dragOffset += details.delta;
          });
          // Optional: Update connection painter via canvasProvider if needed for real-time lines
          canvasProvider.updateConnectionDrag(details.localPosition + Offset(widget.node.x + _dragOffset.dx + 120, widget.node.y + _dragOffset.dy + 70));
        },
        onTap: () {
          HapticFeedback.selectionClick();
          if (canvasProvider.connectingFromNodeId != null) {
            if (canvasProvider.connectingFromNodeId != widget.node.uuid) {
              nodeProvider.connectNodes(canvasProvider.connectingFromNodeId!, widget.node.uuid);
              canvasProvider.stopConnecting();
            }
          } else {
            canvasProvider.selectNode(widget.node.uuid);
            if (isSelected) {
              _showDetailSheet(context);
            }
          }
        },
        onLongPress: () {
          HapticFeedback.vibrate();
          canvasProvider.startConnecting(widget.node.uuid);
          canvasProvider.updateConnectionDrag(Offset(widget.node.x + 120, widget.node.y + 70));
        },
        onDoubleTap: () {
          HapticFeedback.mediumImpact();
          nodeProvider.toggleExpand(widget.node.uuid);
        },
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Type-Specific Selection Glow
            if (isSelected)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: _getBorderRadius(widget.node.type),
                    boxShadow: [
                      BoxShadow(
                        color: _getSelectionColor(widget.node.type).withOpacity(0.4),
                        blurRadius: 25,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                ),
              ).animate().fadeIn(),

            AnimatedScale(
              scale: _isDragging ? 1.08 : 1.0,
              duration: const Duration(milliseconds: 150),
              curve: Curves.easeOutCubic,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: _getBorderRadius(widget.node.type),
                  boxShadow: [
                    if (_isDragging)
                      BoxShadow(
                        color: _getSelectionColor(widget.node.type).withOpacity(0.3),
                        blurRadius: 40,
                        spreadRadius: 8,
                        offset: const Offset(0, 10),
                      ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: _getBorderRadius(widget.node.type),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      width: AppMetrics.nodeWidth,
                      constraints: BoxConstraints(
                        minHeight: widget.node.isExpanded ? AppMetrics.nodeExpandedHeight : AppMetrics.nodeMinHeight,
                      ),
                      decoration: BoxDecoration(
                        gradient: AppGradients.getNodeGradient(
                          Color(widget.node.color != 0 ? widget.node.color : 0xFF4F46E5),
                          brightness,
                        ),
                        borderRadius: _getBorderRadius(widget.node.type),
                        boxShadow: [
                          if (widget.node.type == NodeType.goal)
                            BoxShadow(
                              color: Color(widget.node.color != 0 ? widget.node.color : 0xFF4F46E5).withOpacity(0.2),
                              blurRadius: 15,
                              spreadRadius: 2,
                            ),
                        ],
                        border: Border.all(
                          color: isSelected || _isDragging
                              ? _getSelectionColor(widget.node.type)
                              : (widget.node.type == NodeType.goal 
                                  ? Color(widget.node.color).withOpacity(0.6) 
                                  : (isDark ? Colors.white10 : Colors.black.withOpacity(0.1))),
                          width: isSelected || _isDragging || widget.node.type == NodeType.goal ? 3.0 : 1.5,
                        ),
                      ),
                      child: Stack(
                        children: [
                          // Specialized Surface Texture
                          Positioned.fill(child: _buildSurfaceTexture(widget.node.type, isDark)),
                          
                          // Glass Reflection Overlay
                          Positioned.fill(
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Colors.white.withOpacity(isDark ? 0.05 : 0.2),
                                    Colors.transparent,
                                    Colors.transparent,
                                  ],
                                  stops: const [0.0, 0.4, 1.0],
                                ),
                              ),
                            ),
                          ),

                          // Type-specific Watermark/Pattern
                          if (widget.node.type == NodeType.task)
                            Positioned(
                              right: -10,
                              bottom: -10,
                              child: Icon(
                                Icons.check_circle_outline_rounded,
                                size: 100,
                                color: Color(widget.node.color).withOpacity(0.05),
                              ),
                            ),
                          if (widget.node.type == NodeType.goal)
                            Positioned(
                              right: -10,
                              top: -10,
                              child: Icon(
                                Icons.auto_awesome_rounded,
                                size: 80,
                                color: Color(widget.node.color).withOpacity(0.05),
                              ),
                            ),
                          
                          Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: Color(widget.node.color != 0 ? widget.node.color : 0xFF4F46E5).withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(12),
                                        boxShadow: [
                                          if (widget.node.type == NodeType.goal)
                                            BoxShadow(
                                              color: Color(widget.node.color).withOpacity(0.3),
                                              blurRadius: 8,
                                              spreadRadius: 1,
                                            ),
                                        ],
                                      ),
                                      child: _getIcon(widget.node.type, Color(widget.node.color != 0 ? widget.node.color : 0xFF4F46E5)),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            widget.node.title,
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                              letterSpacing: -0.2,
                                              color: isDark ? Colors.white : Colors.black87,
                                              decoration: widget.node.isCompleted ? TextDecoration.lineThrough : null,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          if (widget.node.type == NodeType.task)
                                            _buildPriorityBadge(widget.node.priority ?? 1),
                                          if (widget.node.type == NodeType.journal && widget.node.mood != null)
                                            Text(
                                              "${widget.node.mood!} • ${DateFormat('MMM d').format(widget.node.createdAt)}",
                                              style: TextStyle(fontSize: 10, color: isDark ? Colors.white38 : Colors.black38),
                                            ),
                                          if (widget.node.type == NodeType.task && widget.node.checklist.isNotEmpty)
                                            Padding(
                                              padding: const EdgeInsets.only(top: 4.0),
                                              child: Text(
                                                "${widget.node.checklistCompleted.where((c) => c).length}/${widget.node.checklist.length} steps",
                                                style: TextStyle(fontSize: 10, color: isDark ? Colors.white38 : Colors.black38, fontWeight: FontWeight.w500),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    if (widget.node.isFavorite)
                                      const Icon(Icons.star_rounded, size: 20, color: Colors.amber),
                                  ],
                                ),
                                if (widget.node.type == NodeType.goal) ...[
                                  const SizedBox(height: 12),
                                  _buildProgressBar(widget.node.progress, Color(widget.node.color)),
                                  const SizedBox(height: 4),
                                  if (widget.node.deadline != null)
                                    Text(
                                      "Due: ${DateFormat('d MMM').format(widget.node.deadline!)}",
                                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(widget.node.color).withOpacity(0.8)),
                                    ),
                                ],
                                if (widget.node.isExpanded) ...[
                                  const SizedBox(height: 14),
                                  Divider(
                                    color: isDark ? Colors.white10 : Colors.black.withOpacity(0.06),
                                    height: 1,
                                  ),
                                  const SizedBox(height: 14),
                                  Text(
                                    widget.node.content,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: isDark ? Colors.white70 : Colors.black54,
                                      height: 1.5,
                                      fontStyle: widget.node.type == NodeType.journal ? FontStyle.italic : FontStyle.normal,
                                    ),
                                    maxLines: 8,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  if (widget.node.tags.isNotEmpty) ...[
                                    const SizedBox(height: 12),
                                    _buildTagRow(widget.node.tags, isDark),
                                  ],
                                ],
                                
                                // Micro-Detail Footer
                                const SizedBox(height: 12),
                                Padding(
                                  padding: const EdgeInsets.only(top: 12),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        "ID: ${widget.node.uuid.substring(0, 4).toUpperCase()}",
                                        style: TextStyle(fontSize: 7, fontWeight: FontWeight.bold, color: isDark ? Colors.white10 : Colors.black12, letterSpacing: 1),
                                      ),
                                      Text(
                                        DateFormat('MMM d, HH:mm').format(widget.node.updatedAt),
                                        style: TextStyle(fontSize: 8, color: isDark ? Colors.white24 : Colors.black26),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ).animate().scale(duration: 400.ms, curve: Curves.easeOutBack),
            
            // 4-Way Link Ports (Interactive connection dots)
            if (isSelected) ...[
              // Right Port
              _buildSidePort(Alignment.centerRight, isDark, canvasProvider),
              // Left Port
              _buildSidePort(Alignment.centerLeft, isDark, canvasProvider),
              // Top Port
              _buildSidePort(Alignment.topCenter, isDark, canvasProvider),
              // Bottom Port
              _buildSidePort(Alignment.bottomCenter, isDark, canvasProvider),
            ],

            // Contextual Menu (Mini Buttons)
            if (isSelected)
              Positioned(
                top: -50,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E293B) : Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: AppShadows.soft(Colors.black),
                      border: Border.all(
                        color: isDark ? Colors.white10 : Colors.black.withOpacity(0.05),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildMiniAction(Icons.edit_rounded, () => _editNode(context, nodeProvider), isDark),
                        const SizedBox(width: 4),
                        _buildMiniAction(Icons.add_link_rounded, () => canvasProvider.startConnecting(widget.node.uuid), isDark),
                        const SizedBox(width: 4),
                        _buildMiniAction(
                          widget.node.isExpanded ? Icons.unfold_less_rounded : Icons.unfold_more_rounded,
                          () => nodeProvider.toggleExpand(widget.node.uuid),
                          isDark,
                        ),
                      ],
                    ),
                  ),
                ).animate().slideY(begin: 0.2, duration: 200.ms).fadeIn(),
              ),
          ],
        ),
      ),
    );
  }

  void _showDetailSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => NodeDetailSheet(node: widget.node),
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

  Widget _buildMiniAction(IconData icon, VoidCallback onTap, bool isDark) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Icon(icon, size: 18, color: isDark ? Colors.white70 : Colors.black87),
        ),
      ),
    );
  }

  Widget _buildSidePort(Alignment alignment, bool isDark, dynamic canvasProvider) {
    double posX = widget.node.x;
    double posY = widget.node.y;
    double cardWidth = AppMetrics.nodeWidth;
    double cardHeight = widget.node.isExpanded ? AppMetrics.nodeExpandedHeight : AppMetrics.nodeMinHeight;

    Offset portCenterOffset;
    if (alignment == Alignment.centerRight) {
      portCenterOffset = Offset(cardWidth, cardHeight / 2);
    } else if (alignment == Alignment.centerLeft) {
      portCenterOffset = Offset(0, cardHeight / 2);
    } else if (alignment == Alignment.topCenter) {
      portCenterOffset = Offset(cardWidth / 2, 0);
    } else {
      portCenterOffset = Offset(cardWidth / 2, cardHeight);
    }

    return Positioned(
      left: alignment.x == -1 ? -12 : (alignment.x == 0 ? 0 : null),
      right: alignment.x == 1 ? -12 : (alignment.x == 0 ? 0 : null),
      top: alignment.y == -1 ? -12 : (alignment.y == 0 ? 0 : null),
      bottom: alignment.y == 1 ? -12 : (alignment.y == 0 ? 0 : null),
      child: Center(
        child: GestureDetector(
          onPanStart: (_) {
            HapticFeedback.heavyImpact();
            canvasProvider.startConnecting(widget.node.uuid);
            canvasProvider.updateConnectionDrag(Offset(posX + portCenterOffset.dx, posY + portCenterOffset.dy));
          },
          onPanUpdate: (details) {
            canvasProvider.updateConnectionDrag(details.localPosition + Offset(posX + portCenterOffset.dx - 12, posY + portCenterOffset.dy - 12));
          },
          onTap: () {
            HapticFeedback.lightImpact();
            canvasProvider.startConnecting(widget.node.uuid);
            canvasProvider.updateConnectionDrag(Offset(posX + portCenterOffset.dx, posY + portCenterOffset.dy));
          },
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: Color(widget.node.color != 0 ? widget.node.color : 0xFF4F46E5),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: [
                BoxShadow(
                  color: Color(widget.node.color != 0 ? widget.node.color : 0xFF4F46E5).withOpacity(0.3),
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: const Icon(Icons.add_rounded, size: 16, color: Colors.white),
          ),
        ).animate().scale(),
      ),
    );
  }

  BorderRadius _getBorderRadius(NodeType type) {
    switch (type) {
      case NodeType.goal: return BorderRadius.circular(32);
      case NodeType.task: return BorderRadius.circular(24);
      case NodeType.journal: return BorderRadius.circular(12);
      case NodeType.text: return BorderRadius.circular(24);
    }
  }

  Color _getSelectionColor(NodeType type) {
    switch (type) {
      case NodeType.goal: return const Color(0xFFF59E0B); // Amber
      case NodeType.task: return const Color(0xFF10B981); // Emerald
      case NodeType.journal: return const Color(0xFF64748B); // Slate
      case NodeType.text: return const Color(0xFF4F46E5); // Indigo
    }
  }

  Widget _buildSurfaceTexture(NodeType type, bool isDark) {
    if (type == NodeType.text) return const SizedBox.shrink();
    
    return CustomPaint(
      painter: _NodeTexturePainter(
        type: type,
        color: (isDark ? Colors.white : Colors.black).withOpacity(0.04),
      ),
    );
  }

  Widget _getIcon(NodeType type, Color color) {
    IconData iconData;
    switch (type) {
      case NodeType.text: iconData = Icons.notes_rounded; break;
      case NodeType.task: iconData = Icons.check_circle_outline_rounded; break;
      case NodeType.journal: iconData = Icons.menu_book_rounded; break;
      case NodeType.goal: iconData = Icons.auto_awesome_rounded; break;
    }
    return Icon(iconData, color: color, size: 20);
  }

  Widget _buildPriorityBadge(int priority) {
    final labels = ["LOW", "MED", "HIGH"];
    final colors = [const Color(0xFF64748B), const Color(0xFFF59E0B), const Color(0xFFEF4444)];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: colors[priority].withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: colors[priority].withOpacity(0.3)),
      ),
      child: Text(
        labels[priority],
        style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: colors[priority]),
      ),
    );
  }

  Widget _buildProgressBar(double progress, Color color) {
    return Column(
      children: [
        Container(
          height: 6,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(3),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: progress.isFinite ? progress.clamp(0.0, 1.0) : 0.0,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [color, color.withOpacity(0.7)],
                ),
                borderRadius: BorderRadius.circular(3),
                boxShadow: [
                  BoxShadow(color: color.withOpacity(0.3), blurRadius: 4),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTagRow(List<String> tags, bool isDark) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: tags.map((t) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.03),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          "#$t",
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white38 : Colors.black38,
          ),
        ),
      )).toList(),
    );
  }
}

class _NodeTexturePainter extends CustomPainter {
  final NodeType type;
  final Color color;

  _NodeTexturePainter({required this.type, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.0;

    if (type == NodeType.journal) {
      // Ruled Paper Texture
      for (double y = 40; y < size.height; y += 20) {
        canvas.drawLine(Offset(10, y), Offset(size.width - 10, y), paint);
      }
    } else if (type == NodeType.task) {
      // Grid Texture
      for (double x = 0; x < size.width; x += 30) {
        canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
      }
      for (double y = 0; y < size.height; y += 30) {
        canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
      }
    } else if (type == NodeType.goal) {
       // Diamond Pattern
       for (double x = 0; x < size.width; x += 50) {
         for (double y = 0; y < size.height; y += 50) {
            canvas.drawRect(
              Rect.fromCenter(center: Offset(x, y), width: 2, height: 2),
              paint..style = PaintingStyle.fill
            );
         }
       }
    }
  }

  @override
  bool shouldRepaint(covariant _NodeTexturePainter oldDelegate) => false;
}
