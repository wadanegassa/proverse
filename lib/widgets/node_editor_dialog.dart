import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/models/note_node.dart';
import '../utils/style_system.dart';

class NodeEditorDialog extends StatefulWidget {
  final NoteNode node;

  const NodeEditorDialog({super.key, required this.node});

  @override
  State<NodeEditorDialog> createState() => _NodeEditorDialogState();
}

class _NodeEditorDialogState extends State<NodeEditorDialog> {
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  late NodeType _type;
  late int _color;
  
  // Specialized Fields State
  DateTime? _deadline;
  double _progress = 0.0;
  int _priority = 1; // 0: Low, 1: Medium, 2: High
  String _mood = "😊";
  bool _isCompleted = false;
  List<String> _tags = [];
  List<String> _checklist = [];
  List<bool> _checklistCompleted = [];
  final TextEditingController _checkController = TextEditingController();

  final List<Color> _availableColors = [
    const Color(0xFF1E293B), // Slate Navy
    const Color(0xFF064E3B), // Deep Forest
    const Color(0xFF78350F), // Burnt Bronze
    const Color(0xFF4C1D95), // Deep Plum
    const Color(0xFF831843), // Deep Rose
    const Color(0xFF0C4A6E), // Deep Cerulean
    const Color(0xFF334155), // Graphite
    const Color(0xFF020617), // Midnight Slate
  ];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.node.title);
    _contentController = TextEditingController(text: widget.node.content);
    _type = widget.node.type;
    _color = widget.node.color;
    if (_color == 0) _color = _availableColors[0].value;
    
    // Sanitize progress
    _progress = widget.node.progress.isFinite ? widget.node.progress : 0.0;
    _priority = widget.node.priority ?? 1;
    _mood = widget.node.mood ?? "😊";
    _isCompleted = widget.node.isCompleted;
    _tags = List.from(widget.node.tags);
    _checklist = List.from(widget.node.checklist);
    _checklistCompleted = List.from(widget.node.checklistCompleted);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 550),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF0F172A) : Colors.white,
          borderRadius: BorderRadius.circular(32),
          border: Border.all(
            color: isDark ? Colors.white10 : Colors.black.withOpacity(0.05),
            width: 1.5,
          ),
          boxShadow: AppShadows.sharp(Colors.black),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Adaptive Header
                AnimatedContainer(
                  duration: 500.ms,
                  padding: const EdgeInsets.fromLTRB(32, 40, 32, 32),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(_color).withOpacity(0.15),
                        Color(_color).withOpacity(0.02),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Color(_color).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(color: Color(_color).withOpacity(0.2), blurRadius: 15, spreadRadius: 2)
                          ],
                        ),
                        child: Icon(_getIcon(_type), color: Color(_color), size: 32),
                      ).animate(key: ValueKey(_type)).scale(duration: 400.ms, curve: Curves.easeOutBack),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _getHeaderTitle(_type),
                              style: GoogleFonts.outfit(
                                fontSize: 24, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87,
                              ),
                            ),
                            Text(
                              _getHeaderDesc(_type),
                              style: GoogleFonts.outfit(
                                fontSize: 13, color: isDark ? Colors.white38 : Colors.black38,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(32, 0, 32, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel("TITLE"),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _titleController,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        decoration: _inputDecoration(_getTitleHint(_type), isDark),
                      ),
                      const SizedBox(height: 24),
                      _buildLabel("DESCRIPTION"),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _contentController,
                        maxLines: 4,
                        style: const TextStyle(fontSize: 16, height: 1.5),
                        decoration: _inputDecoration(_getContentHint(_type), isDark),
                      ),
                      const SizedBox(height: 32),
                      
                      // Type-Specific Detailed Dashboards
                      if (_type == NodeType.goal) _buildGoalDashboard(isDark),
                      if (_type == NodeType.task) _buildTaskDashboard(isDark),
                      if (_type == NodeType.journal) _buildJournalDashboard(isDark),
                      if (_type == NodeType.text) _buildTextDetails(isDark),

                      const SizedBox(height: 32),
                      _buildLabel("CATEGORY"),
                      const SizedBox(height: 12),
                      _buildCategorySelector(isDark),

                      const SizedBox(height: 24),
                      _buildLabel("ACCENT COLOR"),
                      const SizedBox(height: 12),
                      _buildColorPicker(isDark),

                      const SizedBox(height: 48),
                      _buildActionButtons(context, isDark),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ).animate().scale(begin: const Offset(0.95, 0.95), duration: 250.ms, curve: Curves.easeOutBack).fadeIn();
  }

  // Dashboard Helpers
  Widget _buildGoalDashboard(bool isDark) {
    return Column(
      children: [
        Row(
          children: [
            _buildMetricCard("Progress", "${(_progress.isFinite ? (_progress * 100).toInt() : 0)}%", Icons.speed_rounded, isDark),
            const SizedBox(width: 12),
            _buildMetricCard("Days Left", _deadline != null ? "${_deadline!.difference(DateTime.now()).inDays}d" : "∞", Icons.timer_rounded, isDark),
          ],
        ),
        const SizedBox(height: 24),
        _buildLabel("ADJUST FOCUS"),
        Slider(
          value: _progress,
          onChanged: (val) => setState(() => _progress = val),
          activeColor: Color(_color),
        ),
        const SizedBox(height: 12),
        _buildDatePicker(context, isDark),
      ],
    );
  }

  Widget _buildTaskDashboard(bool isDark) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? Colors.white.withOpacity(0.03) : Colors.black.withOpacity(0.02),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        "DONE", 
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: isDark ? Colors.white38 : Colors.black38),
                        overflow: TextOverflow.ellipsis,
                      )
                    ),
                    const SizedBox(width: 8),
                    Switch(
                      value: _isCompleted,
                      onChanged: (val) => setState(() => _isCompleted = val),
                      activeColor: Color(_color),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            _buildMetricCard("Priority", _getPriorityLabel(_priority), Icons.flag_rounded, isDark),
          ],
        ),
        _buildPrioritySelector(isDark),
        const SizedBox(height: 24),
        _buildChecklistSection(isDark),
      ],
    );
  }

  Widget _buildChecklistSection(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel("OPERATIONAL CHECKLIST"),
        const SizedBox(height: 12),
        ...List.generate(_checklist.length, (index) => _buildChecklistItem(index, isDark)),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _checkController,
                style: const TextStyle(fontSize: 14),
                decoration: _inputDecoration("Add sub-task...", isDark).copyWith(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                onSubmitted: (val) {
                  if (val.trim().isNotEmpty) {
                    setState(() {
                      _checklist.add(val.trim());
                      _checklistCompleted.add(false);
                      _checkController.clear();
                    });
                  }
                },
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: () {
                if (_checkController.text.trim().isNotEmpty) {
                  setState(() {
                    _checklist.add(_checkController.text.trim());
                    _checklistCompleted.add(false);
                    _checkController.clear();
                  });
                }
              },
              icon: const Icon(Icons.add_circle_outline_rounded),
              color: Color(_color),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildChecklistItem(int index, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.02) : Colors.black.withOpacity(0.01),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Checkbox(
            value: _checklistCompleted[index],
            onChanged: (val) => setState(() => _checklistCompleted[index] = val!),
            activeColor: Color(_color),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          ),
          Expanded(
            child: Text(
              _checklist[index],
              style: TextStyle(
                fontSize: 14,
                decoration: _checklistCompleted[index] ? TextDecoration.lineThrough : null,
                color: _checklistCompleted[index] ? Colors.grey : (isDark ? Colors.white70 : Colors.black87),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.remove_circle_outline_rounded, size: 18, color: Colors.redAccent),
            onPressed: () => setState(() {
              _checklist.removeAt(index);
              _checklistCompleted.removeAt(index);
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildJournalDashboard(bool isDark) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(_color).withOpacity(0.2), Color(_color).withOpacity(0.05)],
              begin: Alignment.topLeft, end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_mood, style: const TextStyle(fontSize: 48)),
              const SizedBox(width: 16),
              Text("Current Vibe", style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _buildMoodSelector(isDark),
      ],
    );
  }

  Widget _buildTextDetails(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel("TAGS"),
        const SizedBox(height: 12),
        _buildTagInput(isDark),
      ],
    );
  }

  Widget _buildMetricCard(String label, String value, IconData icon, bool isDark) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? Colors.white.withOpacity(0.03) : Colors.black.withOpacity(0.02),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 12, color: isDark ? Colors.white24 : Colors.black26),
                const SizedBox(width: 4),
                Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: isDark ? Colors.white24 : Colors.black26)),
              ],
            ),
            const SizedBox(height: 8),
            Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
          ],
        ),
      ),
    );
  }

  Widget _buildCategorySelector(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.04) : Colors.black.withOpacity(0.02),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: NodeType.values.map((t) {
          final isSelected = _type == t;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _type = t),
              child: AnimatedContainer(
                duration: 300.ms,
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected ? Color(_color) : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _getIcon(t), size: 20,
                  color: isSelected ? Colors.white : (isDark ? Colors.white30 : Colors.black26),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildColorPicker(bool isDark) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 4,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.2,
      children: _availableColors.map((c) => GestureDetector(
        onTap: () => setState(() => _color = c.value),
        child: AnimatedContainer(
          duration: 300.ms,
          decoration: BoxDecoration(
            color: c.withOpacity(_color == c.value ? 1 : 0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _color == c.value ? c : Colors.transparent, width: 2),
          ),
          child: Center(
            child: Container(
              width: 12, height: 12,
              decoration: BoxDecoration(color: _color == c.value ? Colors.white : c, shape: BoxShape.circle),
            ),
          ),
        ),
      )).toList(),
    );
  }

  Widget _buildActionButtons(BuildContext context, bool isDark) {
    return Row(
      children: [
        Expanded(
          child: TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 18),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: Text("Discard", style: TextStyle(
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white38 : Colors.black38
            )),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          flex: 2,
          child: ElevatedButton(
            onPressed: () {
              widget.node.title = _titleController.text;
              widget.node.content = _contentController.text;
              widget.node.type = _type;
              widget.node.color = _color;
              widget.node.deadline = _deadline;
              widget.node.progress = _progress;
              widget.node.priority = _priority;
              widget.node.mood = _mood;
              widget.node.isCompleted = _isCompleted;
              widget.node.tags = _tags;
              widget.node.checklist = _checklist;
              widget.node.checklistCompleted = _checklistCompleted;
              widget.node.updatedAt = DateTime.now();
              Navigator.pop(context, widget.node);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(_color),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 18),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 0,
            ),
            child: const Text("Apply Updates", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ),
        ),
      ],
    );
  }

  // Common UI Helpers
  Widget _buildLabel(String text) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Text(
      text,
      style: GoogleFonts.outfit(
        fontSize: 11,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.5,
        color: isDark ? Colors.white30 : Colors.black26,
      ),
    );
  }

  InputDecoration _inputDecoration(String hint, bool isDark) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: isDark ? Colors.white24 : Colors.black26),
      filled: true,
      fillColor: isDark ? Colors.white.withOpacity(0.03) : Colors.black.withOpacity(0.02),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Color(_color).withOpacity(0.3), width: 1.5),
      ),
      contentPadding: const EdgeInsets.all(20),
    );
  }

  String _getHeaderTitle(NodeType type) {
    switch (type) {
      case NodeType.goal: return "Set a Goal";
      case NodeType.task: return "Action Item";
      case NodeType.journal: return "Reflection";
      case NodeType.text: return "Quick Note";
    }
  }

  String _getHeaderDesc(NodeType type) {
    switch (type) {
      case NodeType.goal: return "DREAM BIG, ACHIEVE MORE";
      case NodeType.task: return "GET THINGS DONE";
      case NodeType.journal: return "CAPTURE THE MOMENT";
      case NodeType.text: return "CAPTURE THE SPARK";
    }
  }

  String _getTitleHint(NodeType type) {
    switch (type) {
      case NodeType.goal: return "What's the mission?";
      case NodeType.task: return "Task name...";
      case NodeType.journal: return "Day title...";
      case NodeType.text: return "Subject...";
    }
  }

  String _getContentHint(NodeType type) {
    switch (type) {
      case NodeType.goal: return "Define your path to success...";
      case NodeType.task: return "Add steps or details...";
      case NodeType.journal: return "Write from the heart...";
      case NodeType.text: return "Write it down...";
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

  String _getPriorityLabel(int priority) {
    switch (priority) {
      case 0: return "Low";
      case 1: return "Medium";
      case 2: return "High";
      default: return "-";
    }
  }

  Widget _buildDatePicker(BuildContext context, bool isDark) {
    return InkWell(
      onTap: () async {
        final date = await showDatePicker(
          context: context,
          initialDate: _deadline ?? DateTime.now(),
          firstDate: DateTime.now(),
          lastDate: DateTime.now().add(const Duration(days: 365 * 10)),
        );
        if (date != null) setState(() => _deadline = date);
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? Colors.white.withOpacity(0.03) : Colors.black.withOpacity(0.02),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(Icons.calendar_today_rounded, size: 18, color: Color(_color)),
            const SizedBox(width: 12),
            Text(
              _deadline == null ? "Select Deadline" : "${_deadline!.day}/${_deadline!.month}/${_deadline!.year}",
              style: TextStyle(color: isDark ? Colors.white70 : Colors.black87),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPrioritySelector(bool isDark) {
    final priorities = ["LOW", "MEDIUM", "HIGH"];
    return Row(
      children: List.generate(3, (index) {
        final isSelected = _priority == index;
        return Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _priority = index),
            child: AnimatedContainer(
              duration: 200.ms,
              margin: EdgeInsets.only(right: index == 2 ? 0 : 8),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: isSelected ? Color(_color) : (isDark ? Colors.white.withOpacity(0.03) : Colors.black.withOpacity(0.02)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  priorities[index],
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: isSelected ? Colors.white : (isDark ? Colors.white30 : Colors.black38),
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildMoodSelector(bool isDark) {
    final moods = ["😊", "🔥", "🎯", "🧘", "🚀", "💡"];
    return Wrap(
      spacing: 12,
      children: moods.map((m) => GestureDetector(
        onTap: () => setState(() => _mood = m),
        child: AnimatedScale(
          scale: _mood == m ? 1.2 : 1.0,
          duration: 200.ms,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _mood == m ? Color(_color).withOpacity(0.2) : (isDark ? Colors.white.withOpacity(0.03) : Colors.black.withOpacity(0.02)),
              shape: BoxShape.circle,
              border: _mood == m ? Border.all(color: Color(_color), width: 2) : null,
            ),
            child: Text(m, style: const TextStyle(fontSize: 20)),
          ),
        ),
      )).toList(),
    );
  }

  Widget _buildTagInput(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _tags.map((tag) => Chip(
            label: Text(tag, style: const TextStyle(fontSize: 12)),
            onDeleted: () => setState(() => _tags.remove(tag)),
            backgroundColor: Color(_color).withOpacity(0.1),
            deleteIconColor: Color(_color),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          )).toList(),
        ),
        const SizedBox(height: 12),
        TextField(
          onSubmitted: (val) {
            if (val.isNotEmpty && !_tags.contains(val)) {
              setState(() => _tags.add(val));
            }
          },
          decoration: _inputDecoration("Add tag + enter", isDark).copyWith(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
      ],
    );
  }
}
