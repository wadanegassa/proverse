import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/node_provider.dart';
import '../data/models/note_node.dart';
import 'package:intl/intl.dart';
import 'node_editor_dialog.dart';

class AnalyticsSheet extends StatelessWidget {
  const AnalyticsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final nodeProvider = Provider.of<NodeProvider>(context);
    final nodes = nodeProvider.nodes;
    
    final typeCounts = <NodeType, int>{};
    for (var type in NodeType.values) {
      typeCounts[type] = nodes.where((n) => n.type == type).length;
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Mind Map Analytics", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          _buildStatRow(context, "Total Nodes", nodes.length.toString(), Icons.hub_outlined),
          _buildStatRow(context, "Favorites", nodes.where((n) => n.isFavorite).length.toString(), Icons.star_outline),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 16),
          const Text("Distribution", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: NodeType.values.map((t) => _buildTypeChip(context, t, typeCounts[t] ?? 0)).toList(),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildStatRow(BuildContext context, String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Theme.of(context).primaryColor),
          const SizedBox(width: 12),
          Text(label, style: const TextStyle(fontSize: 16)),
          const Spacer(),
          Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildTypeChip(BuildContext context, NodeType type, int count) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(type.name.toUpperCase(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          const SizedBox(width: 8),
          Text(count.toString(), style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class TimelineSheet extends StatelessWidget {
  const TimelineSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final nodeProvider = Provider.of<NodeProvider>(context);
    final timelineNodes = nodeProvider.nodes.where((n) => n.type == NodeType.journal || n.type == NodeType.goal).toList();
    timelineNodes.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Journey Timeline", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          if (timelineNodes.isEmpty)
            const Center(child: Text("No journal entries or goals yet.", style: TextStyle(color: Colors.grey)))
          else
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.5),
              child: ListView.builder(
                itemCount: timelineNodes.length,
                itemBuilder: (context, index) {
                  final node = timelineNodes[index];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: Color(node.color).withOpacity(0.2),
                      child: Icon(node.type == NodeType.goal ? Icons.flag : Icons.book, size: 16, color: Color(node.color)),
                    ),
                    title: Text(node.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(node.content, maxLines: 1, overflow: TextOverflow.ellipsis),
                    trailing: Text(DateFormat('MMM d').format(node.createdAt), style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  );
                },
              ),
            ),
          const SizedBox(height: 32),
        ],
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

    // Group nodes by category
    final groupedNodes = <NodeType, List<NoteNode>>{};
    for (var type in NodeType.values) {
      groupedNodes[type] = nodes.where((n) => n.type == type).toList();
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Categorized Notes",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (nodes.isEmpty)
            const Center(
                child: Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Text("No notes found.", style: TextStyle(color: Colors.grey)),
            ))
          else
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.7),
              child: ListView(
                shrinkWrap: true,
                children: NodeType.values.map((type) {
                  final categoryNodes = groupedNodes[type] ?? [];
                  if (categoryNodes.isEmpty) return const SizedBox.shrink();

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12.0),
                        child: Text(
                          type.name.toUpperCase(),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).brightness == Brightness.dark 
                              ? Colors.white70 
                              : Theme.of(context).primaryColor,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                      ...categoryNodes.map((node) {
                            final cardColor = Color(node.color != 0 ? node.color : 0xFFFFFFFF);
                            final isLight = cardColor.computeLuminance() > 0.5;
                            final textColor = isLight ? Colors.black87 : Colors.white;
                            final subTextColor = isLight ? Colors.black54 : Colors.white70;

                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  side: BorderSide(
                                    color: isLight ? Colors.black12 : Colors.white10,
                                    width: 1,
                                  )),
                              color: cardColor,
                              child: ListTile(
                                onTap: () async {
                                  final updatedNode = await showDialog<NoteNode>(
                                    context: context,
                                    builder: (context) => NodeEditorDialog(node: node),
                                  );
                                  if (updatedNode != null) {
                                    nodeProvider.updateNode(updatedNode);
                                  }
                                },
                                title: Text(node.title,
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: textColor)),
                                subtitle: Text(node.content,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(color: subTextColor)),
                                trailing: node.isFavorite
                                    ? Icon(Icons.star, color: isLight ? Colors.orange : Colors.amber, size: 18)
                                    : null,
                              ),
                            );
                          }),
                    ],
                  );
                }).toList(),
              ),
            ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
