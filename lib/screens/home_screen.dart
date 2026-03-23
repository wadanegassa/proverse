import 'dart:ui';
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
import '../utils/style_system.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../widgets/onboarding_overlay.dart';
import '../providers/onboarding_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isMenuOpen = false;
  bool _isFocusMode = false;

  @override
  Widget build(BuildContext context) {
    final nodeProvider = Provider.of<NodeProvider>(context);
    final canvasProvider = Provider.of<CanvasProvider>(context);
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    return Scaffold(
      body: Stack(
        children: [
          // Infinite Canvas
          if (nodeProvider.nodes.isEmpty && !nodeProvider.isLoading)
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                   Container(
                     padding: const EdgeInsets.all(32),
                     decoration: BoxDecoration(
                       color: isDark ? Colors.white10 : Colors.black.withOpacity(0.03),
                       shape: BoxShape.circle,
                     ),
                     child: Icon(
                       Icons.auto_awesome_mosaic_rounded, 
                       size: 80, 
                       color: (isDark ? Colors.white : Colors.black).withOpacity(0.2)
                     ),
                   ).animate().scale(duration: 600.ms, curve: Curves.easeOutBack),
                  const SizedBox(height: 24),
                  Text(
                    "Your ProVerse is empty.",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white70 : Colors.black87,
                    ),
                  ).animate().fadeIn(delay: 200.ms),
                  const SizedBox(height: 8),
                  Text(
                    "Double tap anywhere to create a thought.",
                    style: TextStyle(
                      fontSize: 14,
                      color: isDark ? Colors.white38 : Colors.black38,
                    ),
                  ).animate().fadeIn(delay: 400.ms),
                ],
              ),
            )
          else
            InteractiveViewer(
              transformationController: canvasProvider.transformationController,
              constrained: false,
              boundaryMargin: const EdgeInsets.all(double.infinity),
              minScale: 0.05,
              maxScale: 2.5,
              child: Container(
                width: 5000,
                height: 5000,
                color: Theme.of(context).scaffoldBackgroundColor,
                child: Stack(
                  children: [
                    const CanvasBackground(),
                    const AnimatedConnections(),
                    Positioned.fill(
                      child: GestureDetector(
                        onDoubleTapDown: (details) => _addNewNoteAt(context, details.localPosition),
                        onTap: () => canvasProvider.selectNode(null),
                      ),
                    ),
                    ...nodeProvider.nodes.map((node) => NodeWidget(key: ValueKey(node.uuid), node: node)),
                    if (canvasProvider.connectingFromNodeId != null)
                      Positioned.fill(
                        child: GestureDetector(
                          onPanUpdate: (details) => canvasProvider.updateConnectionDrag(details.localPosition),
                          onPanEnd: (details) {
                            final endPos = canvasProvider.dragConnectionEnd;
                            if (endPos != null) {
                               try {
                                 final targetNode = nodeProvider.nodes.firstWhere((n) => 
                                   endPos.dx >= n.x && endPos.dx <= n.x + AppMetrics.nodeWidth &&
                                   endPos.dy >= n.y && endPos.dy <= n.y + (n.isExpanded ? AppMetrics.nodeExpandedHeight : AppMetrics.nodeMinHeight)
                                 );
                                 nodeProvider.connectNodes(canvasProvider.connectingFromNodeId!, targetNode.uuid);
                               } catch (e) {}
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
          
          // Professional Glassmorphic Header
          if (!_isFocusMode)
            Positioned(
              top: 40,
              left: 20,
              right: 20,
              child: SafeArea(
                child: Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(30),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 600),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.black26 : Colors.white.withOpacity(0.7),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: isDark ? Colors.white10 : Colors.black.withOpacity(0.05),
                            width: 1.5,
                          ),
                          boxShadow: AppShadows.glass(brightness),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.hub_rounded, color: Color(0xFF4F46E5)),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextField(
                                onChanged: (val) => nodeProvider.search(val),
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                                decoration: const InputDecoration(
                                  hintText: "Search your ProVerse...",
                                  border: InputBorder.none,
                                  isDense: true,
                                  fillColor: Colors.transparent,
                                  prefixIcon: null,
                                  contentPadding: EdgeInsets.zero,
                                ),
                              ),
                            ),
                            Container(
                              width: 1,
                              height: 24,
                              margin: const EdgeInsets.symmetric(horizontal: 8),
                              color: isDark ? Colors.white10 : Colors.black12,
                            ),
                            _buildHeaderIcon(
                              icon: Icons.auto_fix_high_rounded,
                              tooltip: "Optimize Layout",
                              onPressed: () => nodeProvider.cleanUpWorkspace(),
                            ),
                            _buildHeaderIcon(
                              icon: Icons.analytics_outlined,
                              tooltip: "Analytics",
                              onPressed: () => _showSheet(context, const AnalyticsSheet()),
                            ),
                            _buildHeaderIcon(
                              icon: isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                              tooltip: "Theme",
                              onPressed: () => context.read<ThemeProvider>().toggleTheme(!isDark),
                            ),
                            _buildHeaderIcon(
                              icon: Icons.center_focus_strong_rounded,
                              tooltip: "Focus Mode",
                              onPressed: () => setState(() => _isFocusMode = true),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ).animate().fadeIn(duration: 600.ms).slideY(begin: -0.2),

          // Focus Mode Exit Button
          if (_isFocusMode)
            Positioned(
              top: 50,
              right: 20,
              child: FloatingActionButton.small(
                onPressed: () => setState(() => _isFocusMode = false),
                child: const Icon(Icons.close_fullscreen_rounded),
              ).animate().fadeIn().scale(),
            ),
          
          // Professional Node Action Dock
          if (canvasProvider.selectedNodeId != null && !_isFocusMode)
            Positioned(
              bottom: 40,
              left: 20,
              right: 20,
              child: Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E293B).withOpacity(0.9) : Colors.white.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isDark ? Colors.white10 : Colors.black.withOpacity(0.05),
                        ),
                        boxShadow: AppShadows.soft(Colors.black),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildDockIcon(
                            icon: nodeProvider.nodes.any((n) => n.uuid == canvasProvider.selectedNodeId && n.isFavorite) 
                              ? Icons.star_rounded : Icons.star_outline_rounded,
                            color: Colors.amber,
                            onPressed: () => nodeProvider.toggleFavorite(canvasProvider.selectedNodeId!),
                          ),
                          _buildDockIcon(
                            icon: Icons.edit_note_rounded,
                            onPressed: () async {
                              final node = nodeProvider.nodes.firstWhere((n) => n.uuid == canvasProvider.selectedNodeId);
                              final updatedNode = await showDialog<NoteNode>(
                                context: context,
                                builder: (context) => NodeEditorDialog(node: node),
                              );
                              if (updatedNode != null) nodeProvider.updateNode(updatedNode);
                            },
                          ),
                          _buildDockIcon(
                            icon: Icons.add_link_rounded,
                            color: const Color(0xFF4F46E5),
                            onPressed: () {
                               final node = nodeProvider.nodes.firstWhere((n) => n.uuid == canvasProvider.selectedNodeId);
                               canvasProvider.startConnecting(node.uuid);
                               canvasProvider.updateConnectionDrag(Offset(node.x + AppMetrics.nodeWidth / 2, node.y + (node.isExpanded ? AppMetrics.nodeExpandedHeight / 2 : AppMetrics.nodeMinHeight / 2)));
                            },
                          ),
                          _buildDockIcon(
                            icon: Icons.delete_sweep_rounded,
                            color: Colors.redAccent,
                            onPressed: () {
                               final node = nodeProvider.nodes.firstWhere((n) => n.uuid == canvasProvider.selectedNodeId);
                               nodeProvider.deleteNode(node);
                               canvasProvider.selectNode(null);
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ).animate().slideY(begin: 0.5, duration: 400.ms, curve: Curves.easeOutBack),
          
          
          // Immersive Onboarding Overlay
          Consumer<OnboardingProvider>(
            builder: (context, onboarding, _) {
              if (onboarding.isLoading || onboarding.hasSeenOnboarding) return const SizedBox.shrink();
              return OnboardingOverlay(
                onDismiss: () => onboarding.completeOnboarding(),
              );
            },
          ),
        ],
      ),
      floatingActionButton: _isFocusMode ? null : Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_isMenuOpen) ...[
            _buildTypeAction(context, NodeType.goal, Icons.auto_awesome_rounded, "Goal"),
            const SizedBox(height: 12),
            _buildTypeAction(context, NodeType.journal, Icons.menu_book_rounded, "Journal"),
            const SizedBox(height: 12),
            _buildTypeAction(context, NodeType.task, Icons.task_alt_rounded, "Task"),
            const SizedBox(height: 12),
            _buildTypeAction(context, NodeType.text, Icons.notes_rounded, "Note"),
            const SizedBox(height: 12),
          ],
          FloatingActionButton(
            onPressed: () {
              HapticFeedback.mediumImpact();
              setState(() => _isMenuOpen = !_isMenuOpen);
            },
            child: Icon(_isMenuOpen ? Icons.close_rounded : Icons.add_rounded, size: 30),
          ).animate(target: _isMenuOpen ? 1 : 0).rotate(begin: 0, end: 0.125),
        ],
      ),
    );
  }

  void _showSheet(BuildContext context, Widget sheet) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => sheet,
    );
  }

  Widget _buildTypeAction(BuildContext context, NodeType type, IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          ),
        ).animate().fadeIn().slideX(begin: 0.2),
        const SizedBox(width: 10),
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
      ..content = "Tap to share your thoughts..."
      ..type = type
      ..x = 2380.0 
      ..y = 2430.0
      ..color = _getColorForType(type).value
      ..tags = []
      ..createdAt = DateTime.now()
      ..updatedAt = DateTime.now();

    context.read<NodeProvider>().addNode(newNode);
    context.read<CanvasProvider>().selectNode(uuid);
  }

  Color _getColorForType(NodeType type) {
    switch (type) {
      case NodeType.text: return const Color(0xFF4F46E5); // Muted Indigo
      case NodeType.task: return const Color(0xFF0D9488); // Muted Teal
      case NodeType.journal: return const Color(0xFFB45309); // Muted Amber
      case NodeType.goal: return const Color(0xFF7E22CE); // Muted Purple
    }
  }

  void _addNewNoteAt(BuildContext context, Offset position) {
    HapticFeedback.heavyImpact();
    final uuid = const Uuid().v4();
    final newNode = NoteNode()
      ..uuid = uuid
      ..title = "Quick Note"
      ..content = "Start typing..."
      ..type = NodeType.text
      ..x = position.dx - 120
      ..y = position.dy - 70
      ..color = const Color(0xFF4F46E5).value
      ..tags = []
      ..createdAt = DateTime.now()
      ..updatedAt = DateTime.now();

    context.read<NodeProvider>().addNode(newNode);
    context.read<CanvasProvider>().selectNode(uuid);
  }

  Widget _buildHeaderIcon({required IconData icon, required VoidCallback onPressed, String? tooltip}) {
    return Tooltip(
      message: tooltip ?? "",
      child: IconButton(
        visualDensity: VisualDensity.compact,
        padding: const EdgeInsets.all(10),
        constraints: const BoxConstraints(),
        icon: Icon(icon, size: 22),
        onPressed: onPressed,
      ),
    );
  }

  Widget _buildDockIcon({required IconData icon, required VoidCallback onPressed, Color? color}) {
    return IconButton(
      icon: Icon(icon, color: color),
      onPressed: onPressed,
      iconSize: 26,
    );
  }
}
