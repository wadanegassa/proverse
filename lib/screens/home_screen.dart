import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter/services.dart';
import '../providers/node_provider.dart';
import '../providers/canvas_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/node_widget.dart';
import '../widgets/animated_connections.dart';
import '../widgets/node_editor_dialog.dart';
import '../widgets/canvas_background.dart';
import '../widgets/advanced_sheets.dart';
import '../data/models/note_node.dart';
import 'package:flutter_animate/flutter_animate.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isMenuOpen = false;

  @override
  Widget build(BuildContext context) {
    final nodeProvider = Provider.of<NodeProvider>(context);
    final canvasProvider = Provider.of<CanvasProvider>(context);

    return Scaffold(
      body: Stack(
        children: [
          // Infinite Canvas
          if (nodeProvider.nodes.isEmpty && !nodeProvider.isLoading)
             Center(
               child: Column(
                 mainAxisSize: MainAxisSize.min,
                 children: [
                   Icon(Icons.note_add_outlined, size: 80, color: Colors.grey.withOpacity(0.5)),
                   const SizedBox(height: 16),
                   const Text("No notes yet. Tap '+' to start!", style: TextStyle(color: Colors.grey)),
                 ],
               ).animate().fadeIn(duration: 500.ms),
             )
          else
            InteractiveViewer(
              transformationController: canvasProvider.transformationController,
              constrained: false,
              boundaryMargin: const EdgeInsets.all(double.infinity),
              minScale: 0.1,
              maxScale: 2.0,
              child: Container(
                width: 5000,
                height: 5000,
                color: Theme.of(context).scaffoldBackgroundColor,
                child: Stack(
                  children: [
                    // Grid Background
                    const CanvasBackground(),
                    
                    // Connections Layer (Animated)
                    const AnimatedConnections(),

                    // Invisible Layer for interactions on empty canvas
                    Positioned.fill(
                      child: GestureDetector(
                        onLongPressStart: (details) => _addNewNoteAt(context, details.localPosition),
                        onTap: () => canvasProvider.selectNode(null),
                      ),
                    ),

                    // Nodes Layer
                    ...nodeProvider.nodes.map((node) => NodeWidget(key: ValueKey(node.uuid), node: node)),
                    
                    // Invisible Layer for connection drag tracking
// (existing connection drag logic...)
                    if (canvasProvider.connectingFromNodeId != null)
                      Positioned.fill(
                        child: GestureDetector(
                          onPanUpdate: (details) {
                            canvasProvider.updateConnectionDrag(details.localPosition);
                          },
                          onPanEnd: (details) {
                            final endPos = canvasProvider.dragConnectionEnd;
                            if (endPos != null) {
                               try {
                                 final targetNode = nodeProvider.nodes.firstWhere((n) => 
                                   endPos.dx >= n.x && endPos.dx <= n.x + 180 &&
                                   endPos.dy >= n.y && endPos.dy <= n.y + 100
                                 );
                                 nodeProvider.connectNodes(canvasProvider.connectingFromNodeId!, targetNode.uuid);
                               } catch (e) {
                                  // Node not found under cursor, ignore.
                               }
                            }
                            canvasProvider.stopConnecting();
                          },
                          child: Container(color: Colors.transparent),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          
          // Compact Header (Search + Actions)
          Positioned(
            top: 50,
            left: 20,
            right: 20,
            child: Align(
              alignment: AlignmentDirectional.topEnd,
              child: Container(
                constraints: const BoxConstraints(maxWidth: 500),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark 
                      ? Colors.black.withOpacity(0.7) 
                      : Colors.white.withOpacity(0.8),
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.2),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 25,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Expanded(
                      child: TextField(
                        onChanged: (val) => nodeProvider.search(val),
                        style: const TextStyle(fontSize: 14),
                        decoration: const InputDecoration(
                          hintText: "Search the ProVerse...",
                          prefixIcon: Icon(Icons.search, size: 20),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 10),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: Container(
                        width: 1,
                        height: 24,
                        color: Theme.of(context).dividerColor.withOpacity(0.2),
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildHeaderIcon(
                          icon: Icons.analytics_outlined,
                          onPressed: () => showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (context) => const AnalyticsSheet(),
                          ),
                        ),
                        _buildHeaderIcon(
                          icon: Icons.history_toggle_off_rounded,
                          onPressed: () => showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (context) => const TimelineSheet(),
                          ),
                        ),
                        _buildHeaderIcon(
                          icon: Icons.list_alt_rounded,
                          onPressed: () => showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (context) => const CategoryListSheet(),
                          ),
                        ),
                        _buildHeaderIcon(
                          icon: Icons.refresh,
                          onPressed: () => canvasProvider.resetCanvas(),
                        ),
                        _buildHeaderIcon(
                          icon: Theme.of(context).brightness == Brightness.dark 
                              ? Icons.light_mode_rounded 
                              : Icons.dark_mode_rounded,
                          onPressed: () {
                            context.read<ThemeProvider>().toggleTheme(
                              !context.read<ThemeProvider>().isDarkMode);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ).animate().fadeIn(duration: 500.ms).slideY(begin: -0.3, curve: Curves.easeOutBack),
          
          // Selected Node Actions
          if (canvasProvider.selectedNodeId != null)
            Positioned(
              bottom: 100,
              left: 0,
              right: 0,
              child: Center(
                child: Card(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: "Favorite",
                        icon: Icon(
                          nodeProvider.nodes.any((n) => n.uuid == canvasProvider.selectedNodeId && n.isFavorite) 
                            ? Icons.star : Icons.star_border,
                          color: Colors.amber,
                        ),
                        onPressed: () {
                          nodeProvider.toggleFavorite(canvasProvider.selectedNodeId!);
                        },
                      ),
                      IconButton(
                        tooltip: "Edit",
                        icon: const Icon(Icons.edit),
                        onPressed: () async {
                          final node = nodeProvider.nodes.firstWhere((n) => n.uuid == canvasProvider.selectedNodeId);
                          final updatedNode = await showDialog<NoteNode>(
                            context: context,
                            builder: (context) => NodeEditorDialog(node: node),
                          );
                          if (updatedNode != null) {
                            nodeProvider.updateNode(updatedNode);
                          }
                        },
                      ),
                      IconButton(
                        tooltip: "Connect",
                        icon: Icon(
                          Icons.link, 
                          color: canvasProvider.connectingFromNodeId != null ? Colors.blue : null
                        ),
                        onPressed: () {
                          if (canvasProvider.connectingFromNodeId == null) {
                            final node = nodeProvider.nodes.firstWhere((n) => n.uuid == canvasProvider.selectedNodeId);
                            canvasProvider.startConnecting(node.uuid);
                            canvasProvider.updateConnectionDrag(Offset(node.x + 90, node.y + 50));
                          } else {
                            canvasProvider.stopConnecting();
                          }
                        },
                      ),
                      IconButton(
                        tooltip: "Delete",
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                           final node = nodeProvider.nodes.firstWhere((n) => n.uuid == canvasProvider.selectedNodeId);
                           nodeProvider.deleteNode(node);
                           canvasProvider.selectNode(null);
                        },
                      ),
                    ],
                  ),
                ).animate().slideY(begin: 0.5, duration: 200.ms),
              ),
            ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_isMenuOpen) ...[
            _buildTypeAction(context, NodeType.goal, Icons.auto_awesome, "Goal"),
            const SizedBox(height: 12),
            _buildTypeAction(context, NodeType.journal, Icons.menu_book_rounded, "Journal"),
            const SizedBox(height: 12),
            _buildTypeAction(context, NodeType.task, Icons.task_alt, "Task"),
            const SizedBox(height: 12),
            _buildTypeAction(context, NodeType.text, Icons.notes, "Note"),
            const SizedBox(height: 12),
          ],
          FloatingActionButton(
            onPressed: () {
              HapticFeedback.mediumImpact();
              setState(() => _isMenuOpen = !_isMenuOpen);
            },
            child: Icon(_isMenuOpen ? Icons.close : Icons.add_rounded, size: 30),
          ).animate(target: _isMenuOpen ? 1 : 0).rotate(begin: 0, end: 0.125),
        ],
      ),
    );
  }

  Widget _buildTypeAction(BuildContext context, NodeType type, IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
          ),
        ).animate().fadeIn().slideX(begin: 0.2),
        const SizedBox(width: 8),
        FloatingActionButton.small(
          onPressed: () {
            HapticFeedback.lightImpact();
            _addNewNote(context, type: type);
            setState(() => _isMenuOpen = false);
          },
          child: Icon(icon, size: 20),
        ).animate().scale(curve: Curves.easeOutBack),
      ],
    );
  }

  void _addNewNote(BuildContext context, {NodeType type = NodeType.text}) {
    final uuid = const Uuid().v4();
    final newNode = NoteNode()
      ..uuid = uuid
      ..title = "New ${type.name.toUpperCase()}"
      ..content = "Tap to edit content..."
      ..type = type
      ..x = 2500.0 
      ..y = 2500.0
      ..color = _getColorForType(type).value
      ..tags = []
      ..createdAt = DateTime.now()
      ..updatedAt = DateTime.now();

    context.read<NodeProvider>().addNode(newNode);
    context.read<CanvasProvider>().selectNode(uuid);
  }

  Color _getColorForType(NodeType type) {
    switch (type) {
      case NodeType.text: return Colors.blue.shade100;
      case NodeType.task: return Colors.green.shade100;
      case NodeType.journal: return Colors.amber.shade100;
      case NodeType.goal: return Colors.purple.shade100;
    }
  }

  void _addNewNoteAt(BuildContext context, Offset position) {
    HapticFeedback.heavyImpact();
    final uuid = const Uuid().v4();
    final newNode = NoteNode()
      ..uuid = uuid
      ..title = "New Thought"
      ..content = "Hold to drag, double tap to expand..."
      ..type = NodeType.text
      ..x = position.dx - 110 // Center the 220-wide node
      ..y = position.dy - 60  // Center the ~120-high node
      ..color = Colors.indigo.shade200.value
      ..tags = []
      ..createdAt = DateTime.now()
      ..updatedAt = DateTime.now();

    context.read<NodeProvider>().addNode(newNode);
    context.read<CanvasProvider>().selectNode(uuid);
  }

  Widget _buildHeaderIcon({required IconData icon, required VoidCallback onPressed}) {
    return IconButton(
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.all(8),
      constraints: const BoxConstraints(),
      icon: Icon(icon, size: 20),
      onPressed: onPressed,
    );
  }
}
