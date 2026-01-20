import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../data/models/note_node.dart';

class NodeEditorDialog extends StatefulWidget {
  final NoteNode node;

  const NodeEditorDialog({super.key, required this.node});

  @override
  _NodeEditorDialogState createState() => _NodeEditorDialogState();
}

class _NodeEditorDialogState extends State<NodeEditorDialog> {
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  late NodeType _type;
  late int _color;

  final List<Color> _availableColors = [
    const Color(0xFFBBDEFB), // Blue
    const Color(0xFFC8E6C9), // Green
    const Color(0xFFFFF9C4), // Yellow
    const Color(0xFFFFCCBC), // Deep Orange
    const Color(0xFFE1BEE7), // Purple
    const Color(0xFFF8BBD0), // Pink
    const Color(0xFFB2DFDB), // Teal
    const Color(0xFFFFFFFF), // White
  ];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.node.title);
    _contentController = TextEditingController(text: widget.node.content);
    _type = widget.node.type;
    _color = widget.node.color;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          borderRadius: BorderRadius.circular(40),
          border: Border.all(
            color: isDark ? Colors.white10 : Colors.black.withOpacity(0.05),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 40,
              offset: const Offset(0, 20),
            ),
          ],
        ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(40),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Edit Node",
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Color(_color != 0 ? _color : 0xFFFFFFFF).withOpacity(0.5),
                          shape: BoxShape.circle,
                        ),
                      ).animate(target: 1).shimmer(duration: 2.seconds),
                    ],
                  ),
                  const SizedBox(height: 32),
                  _buildLabel("Title"),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _titleController,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                    decoration: _inputDecoration("Enter title..."),
                  ),
                  const SizedBox(height: 24),
                  _buildLabel("Content"),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _contentController,
                    maxLines: 5,
                    style: const TextStyle(fontSize: 16),
                    decoration: _inputDecoration("Write something amazing..."),
                  ),
                  const SizedBox(height: 24),
                  _buildLabel("Category"),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 45,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: NodeType.values.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final t = NodeType.values[index];
                        final isSelected = _type == t;
                        return GestureDetector(
                          onTap: () => setState(() => _type = t),
                          child: AnimatedContainer(
                            duration: 200.ms,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            decoration: BoxDecoration(
                              color: isSelected 
                                ? Theme.of(context).primaryColor 
                                : isDark ? Colors.white10 : Colors.black.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(15),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              t.name.toUpperCase(),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: isSelected ? Colors.white : isDark ? Colors.white70 : Colors.black54,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildLabel("Theme"),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: _availableColors.map((c) => GestureDetector(
                      onTap: () => setState(() => _color = c.value),
                      child: AnimatedContainer(
                        duration: 300.ms,
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: c,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _color == c.value ? (isDark ? Colors.white : Colors.black) : Colors.transparent,
                            width: 3,
                          ),
                          boxShadow: _color == c.value ? [
                            BoxShadow(color: c.withOpacity(0.5), blurRadius: 10, spreadRadius: 2)
                          ] : null,
                        ),
                        child: _color == c.value 
                          ? Icon(Icons.check, size: 20, color: c.computeLuminance() > 0.5 ? Colors.black : Colors.white)
                          : null,
                      ),
                    )).toList(),
                  ),
                  const SizedBox(height: 40),
                  Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: () => Navigator.pop(context),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: Text("Discard", style: TextStyle(color: isDark ? Colors.white60 : Colors.black54)),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton(
                          onPressed: () {
                            try {
                              widget.node.title = _titleController.text;
                              widget.node.content = _contentController.text;
                              widget.node.type = _type;
                              widget.node.color = _color;
                              widget.node.updatedAt = DateTime.now();
                              Navigator.pop(context, widget.node);
                            } catch (e) {
                               debugPrint("Error saving node: $e");
                               Navigator.pop(context);
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Theme.of(context).primaryColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                            elevation: 8,
                            shadowColor: Theme.of(context).primaryColor.withOpacity(0.4),
                          ),
                          child: const Text("Save Changes", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ).animate().scale(begin: const Offset(0.9, 0.9), duration: 200.ms, curve: Curves.easeOut);
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.1,
        color: Colors.grey,
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.03),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
    );
  }
}
