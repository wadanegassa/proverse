import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/node_provider.dart';
import '../data/models/note_node.dart';
import 'package:intl/intl.dart';
import 'node_editor_dialog.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../utils/style_system.dart';

class AnalyticsSheet extends StatelessWidget {
  const AnalyticsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final nodeProvider = Provider.of<NodeProvider>(context);
    final nodes = nodeProvider.nodes;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    final typeCounts = <NodeType, int>{};
    for (var type in NodeType.values) {
      typeCounts[type] = nodes.where((n) => n.type == type).length;
    }

    return _BaseSheet(
      title: "ProVerse Analytics",
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: _buildStatCard(context, "Total Nodes", nodes.length.toString(), Icons.hub_rounded, const Color(0xFF6366F1))),
              const SizedBox(width: 16),
              Expanded(child: _buildStatCard(context, "Favorites", nodes.where((n) => n.isFavorite).length.toString(), Icons.star_rounded, Colors.amber)),
            ],
          ),
          const SizedBox(height: 32),
          Align(
            alignment: Alignment.centerLeft,
            child: Text("DISTRIBUTION", style: GoogleFonts.outfit(
              fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.5, color: isDark ? Colors.white30 : Colors.black26
            )),
          ),
          const SizedBox(height: 16),
          ...NodeType.values.map((t) => _buildTypeProgress(context, t, typeCounts[t] ?? 0, nodes.length)),
        ],
      ),
    );
  }

  Widget _buildStatCard(BuildContext context, String label, String value, IconData icon, Color color) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.04) : Colors.black.withOpacity(0.02),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: isDark ? Colors.white10 : Colors.black.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 12),
          Text(value, style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold)),
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildTypeProgress(BuildContext context, NodeType type, int count, int total) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final percent = total > 0 ? count / total : 0.0;
    final color = _getColor(type);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(type.name.toUpperCase(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              Text("$count nodes", style: const TextStyle(fontSize: 12, color: Colors.grey)),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: percent,
              minHeight: 8,
              backgroundColor: isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.03),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }

  Color _getColor(NodeType type) {
    switch (type) {
      case NodeType.text: return const Color(0xFF6366F1);
      case NodeType.task: return const Color(0xFF2DD4BF);
      case NodeType.journal: return const Color(0xFFF59E0B);
      case NodeType.goal: return const Color(0xFFA855F7);
    }
  }
}

class NodeDetailSheet extends StatelessWidget {
  final NoteNode node;
  const NodeDetailSheet({super.key, required this.node});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = Color(node.color != 0 ? node.color : 0xFF6366F1);

    return _BaseSheet(
      title: node.title,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Background Aesthetic Glow
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    color.withOpacity(isDark ? 0.08 : 0.05),
                    color.withOpacity(0),
                  ],
                ),
              ),
            ).animate(onPlay: (controller) => controller.repeat(reverse: true))
             .scale(begin: const Offset(0.8, 0.8), end: const Offset(1.2, 1.2), duration: 4.seconds, curve: Curves.easeInOut),
          ),

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
          // Header Info
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: color.withOpacity(0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(_getIcon(node.type), size: 14, color: color),
                    const SizedBox(width: 6),
                    Text(
                      node.type.name.toUpperCase(),
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: color),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Text(
                DateFormat('MMM d, yyyy').format(node.createdAt),
                style: TextStyle(fontSize: 12, color: isDark ? Colors.white38 : Colors.black38),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Content
          Text(
            node.content,
            style: GoogleFonts.outfit(
              fontSize: 16,
              height: 1.6,
              color: isDark ? Colors.white70 : Colors.black87,
            ),
          ),
          const SizedBox(height: 32),

          // Type-Specific Details
          if (node.type == NodeType.goal) ...[
            _buildSectionHeader("SUCCESS METRICS", isDark),
            const SizedBox(height: 12),
            _buildDetailMetric("Progress", "${(node.progress * 100).toInt()}%", Icons.speed_rounded, color, isDark),
            if (node.deadline != null)
              _buildDetailMetric("Deadline", DateFormat('MMM d, yyyy').format(node.deadline!), Icons.event_rounded, color, isDark),
          ],

          if (node.type == NodeType.task) ...[
            _buildSectionHeader("OPERATIONS HUB", isDark),
            const SizedBox(height: 12),
            _buildDetailMetric("Priority", _getPriorityLabel(node.priority ?? 1), Icons.flag_rounded, color, isDark),
            const SizedBox(height: 24),
            if (node.checklist.isNotEmpty) ...[
              _buildSectionHeader("CHECKLIST", isDark),
              const SizedBox(height: 12),
              ...List.generate(node.checklist.length, (i) => _buildChecklistItem(node.checklist[i], node.checklistCompleted[i], isDark)),
            ],
          ],

          if (node.type == NodeType.journal && node.mood != null) ...[
            _buildSectionHeader("ATMOSPHERE", isDark),
            const SizedBox(height: 12),
            _buildDetailMetric("Mood", node.mood!, Icons.sentiment_satisfied_alt_rounded, color, isDark),
          ],
          
          const SizedBox(height: 24),
          // Footer
          Divider(color: isDark ? Colors.white10 : Colors.black.withOpacity(0.05)),
          const SizedBox(height: 8),
          Text(
            "ID: ${node.uuid.toUpperCase()}",
            style: TextStyle(fontSize: 9, color: isDark ? Colors.white10 : Colors.black12, letterSpacing: 1),
          ),
          ],
        ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.05, end: 0),
      ],
    ),
  );
}

  Widget _buildSectionHeader(String title, bool isDark) {
    return Text(title, style: GoogleFonts.outfit(
      fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.5, color: isDark ? Colors.white30 : Colors.black26
    ));
  }

  Widget _buildDetailMetric(String label, String value, IconData icon, Color color, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.03) : Colors.black.withOpacity(0.02),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label, 
              style: const TextStyle(fontSize: 13, color: Colors.grey),
              overflow: TextOverflow.ellipsis,
            )
          ),
          const SizedBox(width: 8),
          Text(
            value, 
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildChecklistItem(String text, bool completed, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          Icon(
            completed ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
            size: 20,
            color: completed ? const Color(0xFF10B981) : (isDark ? Colors.white24 : Colors.black26),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14,
                color: completed ? (isDark ? Colors.white38 : Colors.black38) : (isDark ? Colors.white70 : Colors.black87),
                decoration: completed ? TextDecoration.lineThrough : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getPriorityLabel(int priority) {
    switch (priority) {
      case 0: return "Low";
      case 1: return "Elevated";
      case 2: return "Critical";
      default: return "Normal";
    }
  }
}

class TimelineSheet extends StatelessWidget {
  const TimelineSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final nodeProvider = Provider.of<NodeProvider>(context);
    final timelineNodes = nodeProvider.nodes.where((n) => n.type == NodeType.journal || n.type == NodeType.goal).toList();
    timelineNodes.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return _BaseSheet(
      title: "Journey Timeline",
      child: timelineNodes.isEmpty
        ? const Center(child: Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Text("No entries yet.", style: TextStyle(color: Colors.grey)),
          ))
        : ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: timelineNodes.length,
            itemBuilder: (context, index) {
              final node = timelineNodes[index];
              return _TimelineItem(node: node);
            },
          ),
    );
  }
}

class CategoryListSheet extends StatelessWidget {
  const CategoryListSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final nodeProvider = Provider.of<NodeProvider>(context);
    final nodes = nodeProvider.nodes;

    return _BaseSheet(
      title: "Categorized Note",
      child: nodes.isEmpty
        ? const Center(child: Text("No notes found.", style: TextStyle(color: Colors.grey)))
        : Column(
            children: NodeType.values.map((type) {
              final categoryNodes = nodes.where((n) => n.type == type).toList();
              if (categoryNodes.isEmpty) return const SizedBox.shrink();

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    child: Text(
                      type.name.toUpperCase(),
                      style: GoogleFonts.outfit(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                        color: const Color(0xFF4F46E5),
                      ),
                    ),
                  ),
                  ...categoryNodes.map((node) => _ContentCard(node: node, nodeProvider: nodeProvider)),
                  const SizedBox(height: 8),
                ],
              );
            }).toList(),
          ),
    );
  }
}

class _BaseSheet extends StatelessWidget {
  final String title;
  final Widget child;

  const _BaseSheet({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(36)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF0F172A).withOpacity(0.9) : Colors.white.withOpacity(0.9),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(36)),
            border: Border.all(color: isDark ? Colors.white10 : Colors.black.withOpacity(0.05)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(
                  color: isDark ? Colors.white10 : Colors.black12,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(title, style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold)),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Flexible(child: SingleChildScrollView(child: child)),
            ],
          ),
        ),
      ),
    );
  }
}

class _ContentCard extends StatelessWidget {
  final NoteNode node;
  final NodeProvider nodeProvider;

  const _ContentCard({required this.node, required this.nodeProvider});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = Color(node.color != 0 ? node.color : 0xFF6366F1);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.04) : Colors.black.withOpacity(0.02),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? Colors.white10 : Colors.black.withOpacity(0.05)),
      ),
      child: ListTile(
        onTap: () async {
          final updatedNode = await showDialog<NoteNode>(
            context: context,
            builder: (context) => NodeEditorDialog(node: node),
          );
          if (updatedNode != null) nodeProvider.updateNode(updatedNode);
        },
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(_getIcon(node.type), color: color, size: 20),
        ),
        title: Text(node.title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: Text(node.content, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, color: Colors.grey)),
        ),
        trailing: node.isFavorite ? const Icon(Icons.star_rounded, color: Colors.amber, size: 20) : null,
      ),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  final NoteNode node;

  const _TimelineItem({required this.node});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = Color(node.color != 0 ? node.color : 0xFF6366F1);

    return IntrinsicHeight(
      child: Row(
        children: [
          Column(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              Expanded(child: Container(width: 2, color: color.withOpacity(0.2))),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(DateFormat('MMMM d, yyyy').format(node.createdAt), style: GoogleFonts.outfit(
                    fontSize: 12, fontWeight: FontWeight.bold, color: color
                  )),
                  const SizedBox(height: 4),
                  Text(node.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 4),
                  Text(node.content, style: const TextStyle(color: Colors.grey, fontSize: 14)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

IconData _getIcon(NodeType type) {
  switch (type) {
    case NodeType.text: return Icons.notes_rounded;
    case NodeType.task: return Icons.check_circle_outline_rounded;
    case NodeType.journal: return Icons.menu_book_rounded;
    case NodeType.goal: return Icons.auto_awesome_rounded;
  }
}
