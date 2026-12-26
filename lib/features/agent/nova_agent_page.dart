import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const Color agentGreen = Color(0xFF00D68F);
const Color agentCyan = Color(0xFF00D9E8);
const Color agentPanel = Color(0xFF101B20);

enum _TaskPriority { low, normal, high }
enum _TaskFilter { all, active, completed }

extension on _TaskPriority {
  String get label => switch (this) {
        _TaskPriority.low => 'Rendah',
        _TaskPriority.normal => 'Normal',
        _TaskPriority.high => 'Tinggi',
      };

  Color get color => switch (this) {
        _TaskPriority.low => Colors.blueGrey,
        _TaskPriority.normal => agentCyan,
        _TaskPriority.high => Colors.orangeAccent,
      };
}

class AurevaAgentPage extends StatefulWidget {
  const AurevaAgentPage({super.key});

  @override
  State<AurevaAgentPage> createState() => _AurevaAgentPageState();
}

class _AurevaAgentPageState extends State<AurevaAgentPage> {
  static const _storageKey = 'nova_agent_tasks_v1';

  final TextEditingController _taskController = TextEditingController();
  final List<_AgentTask> _tasks = [];
  _TaskPriority _newTaskPriority = _TaskPriority.normal;
  _TaskFilter _filter = _TaskFilter.all;
  bool _loading = true;
  String? _storageError;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  @override
  void dispose() {
    _taskController.dispose();
    super.dispose();
  }

  Future<void> _loadTasks() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final encoded = preferences.getString(_storageKey);
      if (encoded != null) {
        final decoded = jsonDecode(encoded) as List<dynamic>;
        _tasks
          ..clear()
          ..addAll(decoded.map(
            (item) => _AgentTask.fromJson(item as Map<String, dynamic>),
          ));
      }
    } catch (_) {
      _storageError = 'Penyimpanan lokal tidak dapat dibaca.';
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _saveTasks() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(
        _storageKey,
        jsonEncode(_tasks.map((task) => task.toJson()).toList()),
      );
      if (mounted && _storageError != null) {
        setState(() => _storageError = null);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _storageError = 'Perubahan belum berhasil disimpan.');
      }
    }
  }

  void _addTask() {
    final title = _taskController.text.trim();
    if (title.isEmpty) return;
    setState(() {
      _tasks.insert(
        0,
        _AgentTask(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          title: title,
          priority: _newTaskPriority,
        ),
      );
      _taskController.clear();
    });
    _saveTasks();
  }

  void _toggleTask(_AgentTask task, bool? value) {
    setState(() => task.done = value ?? false);
    _saveTasks();
  }

  void _changePriority(_AgentTask task, _TaskPriority priority) {
    setState(() => task.priority = priority);
    _saveTasks();
  }

  void _deleteTask(_AgentTask task) {
    setState(() => _tasks.removeWhere((item) => item.id == task.id));
    _saveTasks();
  }

  List<_AgentTask> get _visibleTasks => _tasks.where((task) {
        return switch (_filter) {
          _TaskFilter.all => true,
          _TaskFilter.active => !task.done,
          _TaskFilter.completed => task.done,
        };
      }).toList();

  @override
  Widget build(BuildContext context) {
    final completed = _tasks.where((task) => task.done).length;
    final visibleTasks = _visibleTasks;

    return Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(children: [
            Icon(Icons.auto_awesome, color: agentCyan),
            SizedBox(width: 10),
            Text('AUREVA Agent',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          ]),
          const SizedBox(height: 5),
          const Text('Ruang perencanaan tugas pribadi',
              style: TextStyle(color: Colors.white54)),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: agentPanel,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: agentGreen.withOpacity(.2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Task Board',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 5),
                Text(
                  '${_tasks.length} tugas • $completed selesai',
                  style: const TextStyle(color: Colors.white54, fontSize: 12),
                ),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(
                    child: TextField(
                      controller: _taskController,
                      onSubmitted: (_) => _addTask(),
                      decoration: InputDecoration(
                        hintText: 'Tulis tugas yang ingin kamu rencanakan...',
                        filled: true,
                        fillColor: Colors.black26,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 13, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(13),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  DropdownButton<_TaskPriority>(
                    value: _newTaskPriority,
                    underline: const SizedBox.shrink(),
                    items: _TaskPriority.values
                        .map((priority) => DropdownMenuItem(
                              value: priority,
                              child: Text(priority.label),
                            ))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _newTaskPriority = value);
                      }
                    },
                  ),
                  IconButton.filled(
                    onPressed: _addTask,
                    style: IconButton.styleFrom(
                        backgroundColor: agentGreen,
                        foregroundColor: Colors.black),
                    icon: const Icon(Icons.add),
                    tooltip: 'Tambah tugas',
                  ),
                ]),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(children: [
            const Expanded(
              child: Text('Daftar tugas',
                  style: TextStyle(fontWeight: FontWeight.w700)),
            ),
            SegmentedButton<_TaskFilter>(
              segments: const [
                ButtonSegment(value: _TaskFilter.all, label: Text('Semua')),
                ButtonSegment(
                    value: _TaskFilter.active, label: Text('Aktif')),
                ButtonSegment(
                    value: _TaskFilter.completed, label: Text('Selesai')),
              ],
              selected: {_filter},
              showSelectedIcon: false,
              onSelectionChanged: (value) =>
                  setState(() => _filter = value.first),
            ),
          ]),
          const SizedBox(height: 8),
          Expanded(
            child: _loading
                ? const Center(
                    child: CircularProgressIndicator(color: agentGreen))
                : visibleTasks.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.checklist_rounded,
                                size: 48,
                                color: agentGreen.withOpacity(.55)),
                            const SizedBox(height: 10),
                            Text(
                              _tasks.isEmpty
                                  ? 'Belum ada tugas'
                                  : 'Tidak ada tugas di kategori ini',
                              style: const TextStyle(color: Colors.white70),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Tugas tersimpan secara lokal di perangkat ini.',
                              style: TextStyle(
                                  color: Colors.white38, fontSize: 12),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: visibleTasks.length,
                        itemBuilder: (context, index) {
                          final task = visibleTasks[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Material(
                              color: agentPanel,
                              borderRadius: BorderRadius.circular(14),
                              clipBehavior: Clip.antiAlias,
                              child: CheckboxListTile(
                              value: task.done,
                              onChanged: (value) => _toggleTask(task, value),
                              activeColor: agentGreen,
                              title: Text(
                                task.title,
                                style: TextStyle(
                                  color: task.done
                                      ? Colors.white38
                                      : Colors.white,
                                  decoration: task.done
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                              subtitle: Text(
                                task.priority.label,
                                style: TextStyle(
                                  color: task.priority.color,
                                  fontSize: 11,
                                ),
                              ),
                              secondary: PopupMenuButton<_TaskPriority>(
                                tooltip: 'Ubah prioritas',
                                icon: const Icon(Icons.flag_outlined,
                                    color: Colors.white54),
                                onSelected: (priority) =>
                                    _changePriority(task, priority),
                                itemBuilder: (context) =>
                                    _TaskPriority.values
                                        .map((priority) => PopupMenuItem(
                                              value: priority,
                                              child: Text(priority.label),
                                            ))
                                        .toList(),
                              ),
                              controlAffinity: ListTileControlAffinity.leading,
                              isThreeLine: false,
                              ),
                            ),
                          );
                        },
                      ),
          ),
          if (_storageError != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                _storageError!,
                style: const TextStyle(color: Colors.orangeAccent, fontSize: 11),
              ),
            )
          else
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                'Tugas disimpan lokal di perangkat ini. AUREVA belum menjalankan tindakan otomatis.',
                style: TextStyle(color: Colors.white38, fontSize: 11),
              ),
            ),
        ],
      ),
    );
  }
}

class _AgentTask {
  _AgentTask({
    required this.id,
    required this.title,
    this.done = false,
    this.priority = _TaskPriority.normal,
  });

  final String id;
  final String title;
  bool done;
  _TaskPriority priority;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'done': done,
        'priority': priority.name,
      };

  factory _AgentTask.fromJson(Map<String, dynamic> json) {
    final storedPriority = json['priority'] as String?;
    return _AgentTask(
      id: json['id'] as String? ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      title: json['title'] as String? ?? '',
      done: json['done'] as bool? ?? false,
      priority: _TaskPriority.values.firstWhere(
        (priority) => priority.name == storedPriority,
        orElse: () => _TaskPriority.normal,
      ),
    );
  }
}
