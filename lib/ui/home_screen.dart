import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/task.dart';
import '../services/auth_service.dart';
import '../services/task_service.dart';
import '../widgets/premium_card.dart';
import 'task_detail_screen.dart';
import 'task_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool gridMode = false;

  // Filter kategori
  String selectedCategory = 'All';

  // Search
  final TextEditingController _searchC = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchC.dispose();
    super.dispose();
  }

  // ===================== AUTH =====================
  Future<void> _logout() async {
    await AuthService.logout();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

  // ===================== DELETE (TIDAK KONTRAS) =====================
  Future<void> _confirmDelete(Task task) async {
    final ok = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withOpacity(0.55),
      builder: (_) => Dialog(
        backgroundColor: const Color(0xFF0B1220),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.12)),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFF0B1220).withOpacity(0.96),
                const Color(0xFF1E1B4B).withOpacity(0.92),
                const Color(0xFF6D28D9).withOpacity(0.28),
              ],
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      color: const Color(0xFFEC4899).withOpacity(0.12),
                      border: Border.all(
                        color: const Color(0xFF7C3AED).withOpacity(0.22),
                      ),
                    ),
                    child: Icon(
                      Icons.delete_outline,
                      color: Colors.white.withOpacity(0.92),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Hapus Task?',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: Colors.white.withOpacity(0.92),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'Yakin ingin menghapus "${_stripCategory(task.title)}"?',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.78),
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white.withOpacity(0.85),
                        side: BorderSide(color: Colors.white.withOpacity(0.14)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Batal'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            const Color(0xFFEC4899).withOpacity(0.90),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        elevation: 0,
                      ),
                      onPressed: () => Navigator.pop(context, true),
                      icon: const Icon(Icons.delete, size: 18),
                      label: const Text(
                        'Hapus',
                        style: TextStyle(fontWeight: FontWeight.w900),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (ok == true) await TaskService.delete(task);
  }

  // ===================== RESET & ISI Task =====================
  Future<void> _resetAndFillDummy() async {
    final ok = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withOpacity(0.55),
      builder: (_) => Dialog(
        backgroundColor: const Color(0xFF0B1220),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: const Color.fromARGB(255, 255, 255, 255).withOpacity(0.12),
            ),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFF0B1220).withOpacity(0.96),
                const Color(0xFF1E1B4B).withOpacity(0.92),
                const Color(0xFF6D28D9).withOpacity(0.35),
              ],
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      color: const Color(0xFF22D3EE).withOpacity(0.12),
                      border: Border.all(
                        color: const Color(0xFF7C3AED).withOpacity(0.25),
                      ),
                    ),
                    child: Icon(
                      Icons.restart_alt,
                      color: Colors.white.withOpacity(0.92),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Reset Semua Task',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: Colors.white.withOpacity(0.92),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'Semua task akan dihapus. Lanjutkan?',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.78),
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white.withOpacity(0.85),
                        side: BorderSide(color: Colors.white.withOpacity(0.14)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Batal'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            const Color(0xFF7C3AED).withOpacity(0.92),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        elevation: 0,
                      ),
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text(
                        'Reset',
                        style: TextStyle(fontWeight: FontWeight.w900),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (ok != true) return;

    final box = Hive.box<Task>(TaskService.boxName);
    await box.clear();

    await box.addAll(<Task>[]);

    if (!mounted) return;
    setState(() {
      selectedCategory = 'All';
      _query = '';
      _searchC.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF0B1220).withOpacity(0.96),
        content: Text(
          'Berhasil reset Task',
          style: TextStyle(color: Colors.white.withOpacity(0.90)),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ===================== CATEGORY PARSER =====================
  String _categoryOf(Task t) {
    if (t.isDone) return 'Selesai';

    final title = t.title.trimLeft();
    if (title.startsWith('[')) {
      final end = title.indexOf(']');
      if (end > 0) {
        final cat = title.substring(1, end).trim();
        if (cat.isEmpty) return 'Kuliah';
        return cat;
      }
    }
    return 'Kuliah';
  }

  String _rawCategoryFromTitle(String title) {
    final t = title.trimLeft();
    if (t.startsWith('[')) {
      final end = t.indexOf(']');
      if (end > 0) {
        final cat = t.substring(1, end).trim();
        return cat.isEmpty ? 'Kuliah' : cat;
      }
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

  IconData _categoryIcon(String cat) {
    final c = cat.toLowerCase();
    if (c.contains('kuliah')) return Icons.school;
    if (c.contains('organisasi')) return Icons.groups;
    if (c.contains('produkt')) return Icons.auto_awesome;
    if (c.contains('personal')) return Icons.self_improvement;
    if (c.contains('selesai')) return Icons.verified;
    return Icons.label;
  }

  Color _categoryColor(String cat) {
    final c = cat.toLowerCase();
    if (c.contains('kuliah')) return const Color(0xFF2563EB);
    if (c.contains('organisasi')) return const Color(0xFFF59E0B);
    if (c.contains('produkt')) return const Color(0xFF6D28D9);
    if (c.contains('personal')) return const Color(0xFF22C55E);
    if (c.contains('selesai')) return const Color(0xFF0EA5E9);
    return const Color(0xFF94A3B8);
  }

  Widget _categoryChip(String cat) {
    final color = _categoryColor(cat);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withOpacity(0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_categoryIcon(cat), size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            cat,
            style: TextStyle(fontWeight: FontWeight.w800, color: color),
          ),
        ],
      ),
    );
  }

  // ===================== PRIORITY =====================
  String _prioText(int p) => p == 3 ? 'High' : (p == 1 ? 'Low' : 'Medium');
  IconData _prioIcon(int p) =>
      p == 3 ? Icons.priority_high : (p == 1 ? Icons.low_priority : Icons.tune);

  Color _prioColor(int p) {
    if (p == 3) return const Color(0xFFEF4444);
    if (p == 1) return const Color(0xFF22C55E);
    return const Color(0xFFF59E0B);
  }

  Widget _priorityChip(int p) {
    final color = _prioColor(p);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withOpacity(0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_prioIcon(p), size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            _prioText(p),
            style: TextStyle(fontWeight: FontWeight.w800, color: color),
          ),
        ],
      ),
    );
  }

  // ===================== FILTER BAR =====================
  final List<String> _filters = const [
    'All',
    'Kuliah',
    'Organisasi',
    'Produktivitas',
    'Personal',
    'Selesai',
  ];

  Widget _filterBar() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _filters.map((f) {
          final selected = selectedCategory == f;
          final color =
              f == 'All' ? const Color(0xFF111827) : _categoryColor(f);

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              selected: selected,
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    f == 'All' ? Icons.filter_alt : _categoryIcon(f),
                    size: 16,
                    color: selected ? Colors.white : color,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    f,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: selected ? Colors.white : color,
                    ),
                  ),
                ],
              ),
              selectedColor: color,
              backgroundColor: Colors.white.withOpacity(0.08),
              shape: StadiumBorder(
                side: BorderSide(color: color.withOpacity(0.25)),
              ),
              onSelected: (_) => setState(() => selectedCategory = f),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ===================== SEARCH BAR =====================
  Widget _searchBar() {
    return TextField(
      controller: _searchC,
      onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
      decoration: InputDecoration(
        hintText: 'Cari task (judul/deskripsi)...',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _query.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () => setState(() {
                  _searchC.clear();
                  _query = '';
                }),
              ),
      ),
    );
  }

  // ===================== HEADER CARD =====================
  Widget _topHeader(Box<Task> box) {
    final total = box.length;
    final done = box.values.where((t) => t.isDone).length;

    return PremiumCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: Colors.white.withOpacity(0.08),
              border: Border.all(color: Colors.white.withOpacity(0.14)),
            ),
            child: const Icon(Icons.workspace_premium_rounded, size: 26),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Dashboard',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 4),
                Text(
                  '$done selesai • $total total',
                  style: TextStyle(color: Colors.white.withOpacity(0.75)),
                ),
              ],
            ),
          ),
          TextButton.icon(
            onPressed: _resetAndFillDummy,
            icon: const Icon(Icons.restart_alt),
            label: const Text('Reset Task'),
          ),
        ],
      ),
    );
  }

  // ===================== TILE =====================
  Widget _taskTile(Task t) {
    final cat = _categoryOf(t);
    final rawCat = _rawCategoryFromTitle(t.title);

    return PremiumCard(
      padding: const EdgeInsets.all(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => TaskDetailScreen(task: t)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              t.isDone ? Icons.check_circle : Icons.radio_button_unchecked,
              color: t.isDone ? const Color(0xFF22C55E) : Colors.white70,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _stripCategory(t.title),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    t.description.isEmpty ? '(Tanpa deskripsi)' : t.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Colors.white.withOpacity(0.75)),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _categoryChip(cat),
                      if (t.isDone && rawCat.toLowerCase() != 'selesai')
                        _categoryChip(rawCat),
                      _priorityChip(t.priority),
                    ],
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: PopupMenuButton<String>(
                      onSelected: (v) async {
                        if (v == 'edit') {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => TaskFormScreen(editTask: t),
                            ),
                          );
                          if (mounted) setState(() {});
                        } else if (v == 'delete') {
                          await _confirmDelete(t);
                        }
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'edit', child: Text('Edit')),
                        PopupMenuItem(value: 'delete', child: Text('Hapus')),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===================== APPLY FILTER + SEARCH =====================
  List<Task> _applyFilterSearch(List<Task> all) {
    List<Task> items;

    if (selectedCategory == 'All') {
      items = all;
    } else if (selectedCategory == 'Selesai') {
      items = all.where((t) => t.isDone).toList();
    } else {
      items = all.where((t) {
        if (t.isDone) return false;
        return _categoryOf(t).toLowerCase() == selectedCategory.toLowerCase();
      }).toList();
    }

    if (_query.isNotEmpty) {
      items = items.where((t) {
        final title = _stripCategory(t.title).toLowerCase();
        final desc = t.description.toLowerCase();
        return title.contains(_query) || desc.contains(_query);
      }).toList();
    }

    return items;
  }

  // ===================== BUILD =====================
  @override
  Widget build(BuildContext context) {
    final box = Hive.box<Task>(TaskService.boxName);

    return Stack(
      children: [
        const _PremiumBackground(),
        const _GlowBubble(
          top: -120,
          right: -120,
          size: 280,
          color: Color(0xFF22D3EE),
          opacity: 0.18,
        ),
        const _GlowBubble(
          bottom: -140,
          left: -140,
          size: 320,
          color: Color(0xFF7C3AED),
          opacity: 0.14,
        ),
        Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: const Text('TaskRam Pro'),
            actions: [
              IconButton(
                tooltip: gridMode ? 'List View' : 'Grid View',
                onPressed: () => setState(() => gridMode = !gridMode),
                icon: Icon(gridMode ? Icons.view_list : Icons.grid_view),
              ),
              IconButton(
                onPressed: _logout,
                tooltip: 'Logout',
                icon: const Icon(Icons.logout),
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                ValueListenableBuilder<Box<Task>>(
                  valueListenable: box.listenable(),
                  builder: (_, b, __) => _topHeader(b),
                ),
                const SizedBox(height: 12),
                _searchBar(),
                const SizedBox(height: 12),
                _filterBar(),
                const SizedBox(height: 12),
                Expanded(
                  child: ValueListenableBuilder<Box<Task>>(
                    valueListenable: box.listenable(),
                    builder: (context, b, _) {
                      final all = b.values.toList();

                      if (all.isEmpty) {
                        return const Center(
                          child: PremiumCard(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.inbox_outlined, size: 54),
                                SizedBox(height: 12),
                                Text(
                                  'Data masih kosong',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      final items = _applyFilterSearch(all);

                      if (items.isEmpty) {
                        return const Center(
                          child: PremiumCard(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.search_off, size: 54),
                                SizedBox(height: 12),
                                Text(
                                  'Tidak ada hasil',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      if (!gridMode) {
                        return ListView.separated(
                          itemCount: items.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (_, i) => _taskTile(items[i]),
                        );
                      }

                      return GridView.builder(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          childAspectRatio: 0.90,
                        ),
                        itemCount: items.length,
                        itemBuilder: (_, i) => _taskTile(items[i]),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const TaskFormScreen()),
            ),
            icon: const Icon(Icons.add),
            label: const Text('Tambah'),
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
          colors: [
            Color(0xFF050816),
            Color(0xFF1E1B4B),
            Color(0xFF6D28D9),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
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
