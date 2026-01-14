import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/task_service.dart';
import '../widgets/premium_card.dart';

class TaskFormScreen extends StatefulWidget {
  final Task? editTask;
  const TaskFormScreen({super.key, this.editTask});

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _titleC = TextEditingController();
  final _descC = TextEditingController();

  int _priority = 2;
  bool _saving = false;

  final List<String> _categories = const [
    'Kuliah',
    'Organisasi',
    'Produktivitas',
    'Personal',
  ];
  String _category = 'Kuliah';

  bool get isEdit => widget.editTask != null;

  @override
  void initState() {
    super.initState();

    if (isEdit) {
      final t = widget.editTask!;
      _category = _categoryOf(t.title);
      if (!_categories.contains(_category)) _category = 'Kuliah';

      _titleC.text = _stripCategory(t.title);
      _descC.text = t.description;
      _priority = t.priority;
    }
  }

  @override
  void dispose() {
    _titleC.dispose();
    _descC.dispose();
    super.dispose();
  }

  // ====== kategori parser ======
  String _categoryOf(String title) {
    final t = title.trimLeft();
    if (t.startsWith('[')) {
      final end = t.indexOf(']');
      if (end > 0) return t.substring(1, end).trim();
    }
    return 'Kuliah';
  }

  String _stripCategory(String title) {
    final t = title.trimLeft();
    if (t.startsWith('[')) {
      final end = t.indexOf(']');
      if (end > 0 && end + 1 < t.length) return t.substring(end + 1).trim();
    }
    return title.trim();
  }

  String _buildTitleWithCategory(String rawTitle) {
    final cleaned = rawTitle.trim();
    return '[$_category] $cleaned';
  }

  Future<void> _save() async {
    final rawTitle = _titleC.text.trim();
    final desc = _descC.text.trim();

    if (rawTitle.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Judul wajib diisi')),
      );
      return;
    }

    setState(() => _saving = true);

    final newTitle = _buildTitleWithCategory(rawTitle);

    if (isEdit) {
      await TaskService.updateTask(
        widget.editTask!,
        title: newTitle,
        desc: desc,
        priority: _priority,
      );
    } else {
      await TaskService.add(
        Task(
          title: newTitle,
          description: desc,
          priority: _priority,
        ),
      );
    }

    setState(() => _saving = false);

    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(isEdit ? 'Task diperbarui' : 'Task ditambahkan')),
    );
  }

  Widget _prioChip(int value, String label, IconData icon) {
    final selected = _priority == value;
    return ChoiceChip(
      selected: selected,
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16),
          const SizedBox(width: 6),
          Text(label),
        ],
      ),
      onSelected: (_) => setState(() => _priority = value),
    );
  }

  IconData _categoryIcon(String cat) {
    final c = cat.toLowerCase();
    if (c.contains('kuliah')) return Icons.school;
    if (c.contains('organisasi')) return Icons.groups;
    if (c.contains('produkt')) return Icons.auto_awesome;
    if (c.contains('personal')) return Icons.self_improvement;
    return Icons.label;
  }

  InputDecoration _categoryDecoration() {
    return InputDecoration(
      labelText: 'Kategori',
      prefixIcon: Icon(Icons.category, color: Colors.white.withOpacity(0.85)),
      filled: true,
      fillColor: Colors.white.withOpacity(0.07),
      labelStyle: TextStyle(color: Colors.white.withOpacity(0.75)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.white.withOpacity(0.14)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.white.withOpacity(0.28), width: 1.4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const _PremiumBackground(),
        const _GlowBubble(
          top: -120,
          right: -120,
          size: 260,
          color: Color(0xFF22D3EE),
          opacity: 0.16,
        ),
        const _GlowBubble(
          bottom: -140,
          left: -140,
          size: 300,
          color: Color(0xFF7C3AED),
          opacity: 0.14,
        ),
        Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(title: Text(isEdit ? 'Edit Task' : 'Tambah Task')),
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: EdgeInsets.only(
                    left: 14,
                    right: 14,
                    top: 14,
                    bottom: 14 + MediaQuery.of(context).viewInsets.bottom,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: IntrinsicHeight(
                      child: PremiumCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'Detail Task',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(height: 12),

                            DropdownButtonFormField<String>(
                              initialValue: _category,
                              dropdownColor: const Color(0xFF0B1220),
                              iconEnabledColor: Colors.white.withOpacity(0.85),
                              items: _categories
                                  .map(
                                    (c) => DropdownMenuItem(
                                      value: c,
                                      child: Row(
                                        children: [
                                          Icon(
                                            _categoryIcon(c),
                                            size: 18,
                                            color: Colors.white.withOpacity(0.85),
                                          ),
                                          const SizedBox(width: 10),
                                          Text(
                                            c,
                                            style: TextStyle(
                                              color: Colors.white.withOpacity(0.92),
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) => setState(() => _category = v ?? _category),
                              decoration: _categoryDecoration(),
                            ),

                            const SizedBox(height: 12),

                            TextField(
                              controller: _titleC,
                              decoration: const InputDecoration(
                                labelText: 'Judul',
                                prefixIcon: Icon(Icons.title),
                              ),
                            ),
                            const SizedBox(height: 12),

                            TextField(
                              controller: _descC,
                              maxLines: 4,
                              decoration: const InputDecoration(
                                labelText: 'Deskripsi',
                                prefixIcon: Icon(Icons.notes),
                              ),
                            ),
                            const SizedBox(height: 14),

                            Text(
                              'Priority',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: Colors.white.withOpacity(0.85),
                              ),
                            ),
                            const SizedBox(height: 10),

                            Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: [
                                _prioChip(1, 'Low', Icons.arrow_downward),
                                _prioChip(2, 'Medium', Icons.remove),
                                _prioChip(3, 'High', Icons.arrow_upward),
                              ],
                            ),

                            const SizedBox(height: 16),

                            ElevatedButton.icon(
                              onPressed: _saving ? null : _save,
                              icon: _saving
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(strokeWidth: 2),
                                    )
                                  : const Icon(Icons.save),
                              label: Text(_saving ? 'Menyimpan...' : 'Simpan'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _PremiumBackground extends StatelessWidget {
  const _PremiumBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF050816), Color(0xFF1E1B4B), Color(0xFF6D28D9)],
        ),
      ),
    );
  }
}

class _GlowBubble extends StatelessWidget {
  final double? top;
  final double? bottom;
  final double? left;
  final double? right;
  final double size;
  final Color color;
  final double opacity;

  const _GlowBubble({
    this.top,
    this.bottom,
    this.left,
    this.right,
    required this.size,
    required this.color,
    required this.opacity,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: IgnorePointer(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withOpacity(opacity),
          ),
        ),
      ),
    );
  }
}
