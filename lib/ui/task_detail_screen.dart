import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/task.dart';
import '../services/task_service.dart';
import '../widgets/premium_card.dart';
import 'task_form_screen.dart';

class TaskDetailScreen extends StatelessWidget {
  final Task task;
  const TaskDetailScreen({super.key, required this.task});

  Future<void> _openWA(BuildContext context) async {
    final msg = Uri.encodeComponent(
      'Halo! Ini detail task:\n'
      '• ${task.title}\n'
      '• Priority: ${task.priorityLabel}\n'
      '• Status: ${task.isDone ? "Selesai" : "Belum"}\n\n'
      '${task.description}',
    );

    final uri = Uri.parse('https://wa.me/?text=$msg');
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);

    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal membuka WhatsApp')),
      );
    }
  }

  Future<void> _callPhone(BuildContext context) async {
    final uri = Uri(scheme: 'tel', path: '+6281234567890');
    final ok = await launchUrl(uri);

    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal melakukan panggilan')),
      );
    }
  }

  Future<void> _sendEmail(BuildContext context) async {
    final subject = Uri.encodeComponent('Task: ${task.title}');
    final body = Uri.encodeComponent(task.description);

    final uri =
        Uri.parse('mailto:ramaaa@example.com?subject=$subject&body=$body');
    final ok = await launchUrl(uri);

    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal membuka email')),
      );
    }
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
          appBar: AppBar(
            title: const Text('Detail Task'),
            actions: [
              IconButton(
                tooltip: 'Edit',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TaskFormScreen(editTask: task),
                  ),
                ),
                icon: const Icon(Icons.edit),
              ),
              IconButton(
                tooltip: 'Hapus',
                onPressed: () async {
                  await TaskService.delete(task);
                  if (context.mounted) Navigator.pop(context);
                },
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(14),
            child: PremiumCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _InfoChip(
                        icon: Icons.flag,
                        text: 'Priority: ${task.priorityLabel}',
                      ),
                      _InfoChip(
                        icon:
                            task.isDone ? Icons.check_circle : Icons.timelapse,
                        text: task.isDone ? 'Selesai' : 'Belum selesai',
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    task.description.isEmpty
                        ? '(Tanpa deskripsi)'
                        : task.description,
                    style: TextStyle(color: Colors.white.withOpacity(0.80)),
                  ),
                  const SizedBox(height: 16),
                  Divider(color: Colors.white.withOpacity(0.12)),
                  const SizedBox(height: 12),
                  const Text(
                    'Quick Actions',
                    style: TextStyle(fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _ActionBtn(
                        icon: Icons.chat, 
                        text: 'WhatsApp',
                        onTap: () => _openWA(context),
                      ),
                      _ActionBtn(
                        icon: Icons.phone,
                        text: 'Telepon',
                        onTap: () => _callPhone(context),
                      ),
                      _ActionBtn(
                        icon: Icons.email,
                        text: 'Email',
                        onTap: () => _sendEmail(context),
                      ),
                    ],
                  ),
                  const Spacer(),
                  ElevatedButton.icon(
                    onPressed: () async {
                      await TaskService.updateTask(task, isDone: !task.isDone);
                      if (context.mounted) Navigator.pop(context);
                    },
                    icon: Icon(task.isDone ? Icons.undo : Icons.check),
                    label: Text(
                      task.isDone ? 'Tandai Belum Selesai' : 'Tandai Selesai',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoChip({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: Colors.white.withOpacity(0.08),
        border: Border.all(color: Colors.white.withOpacity(0.14)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: Colors.white),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(color: Colors.white.withOpacity(0.90)),
          ),
        ],
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback onTap;

  const _ActionBtn({
    required this.icon,
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [
              Colors.white.withOpacity(0.10),
              Colors.white.withOpacity(0.06),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(color: Colors.white.withOpacity(0.14)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: Colors.white),
            const SizedBox(width: 8),
            Text(
              text,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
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
          colors: [
            Color(0xFF050816),
            Color(0xFF1E1B4B),
            Color(0xFF6D28D9),
          ],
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

