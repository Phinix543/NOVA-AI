import 'package:flutter/material.dart';

const Color agentGreen = Color(0xFF00D68F);
const Color agentCyan = Color(0xFF00D9E8);
const Color agentPanel = Color(0xFF101B20);

class NovaAgentPage extends StatefulWidget {
  const NovaAgentPage({super.key});

  @override
  State<NovaAgentPage> createState() => _NovaAgentPageState();
}

class _NovaAgentPageState extends State<NovaAgentPage> {
  final TextEditingController _taskController = TextEditingController();
  final List<_AgentTask> _tasks = [];

  @override
  void dispose() {
    _taskController.dispose();
    super.dispose();
  }

  void _addTask() {
    final value = _taskController.text.trim();
    if (value.isEmpty) return;
    setState(() {
      _tasks.add(_AgentTask(title: value));
      _taskController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final completed = _tasks.where((task) => task.done).length;
    return Padding(
      padding: const EdgeInsets.all(18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Row(children: [
          Icon(Icons.auto_awesome, color: agentCyan),
          SizedBox(width: 10),
          Text('NOVA Agent', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
        ]),
        const SizedBox(height: 5),
        const Text('Ruang perencanaan tugas pribadi', style: TextStyle(color: Colors.white54)),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: agentPanel,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: agentGreen.withOpacity(.2)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Task Board', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 5),
            Text('${_tasks.length} tugas • $completed selesai',
              style: const TextStyle(color: Colors.white54, fontSize: 12)),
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
                    contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: BorderSide.none),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: _addTask,
                style: IconButton.styleFrom(backgroundColor: agentGreen, foregroundColor: Colors.black),
                icon: const Icon(Icons.add),
                tooltip: 'Tambah tugas',
              ),
            ]),
          ]),
        ),
        const SizedBox(height: 14),
        const Text('Daftar tugas', style: TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Expanded(
          child: _tasks.isEmpty
            ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.checklist_rounded, size: 48, color: agentGreen.withOpacity(.55)),
                const SizedBox(height: 10),
                const Text('Belum ada tugas', style: TextStyle(color: Colors.white70)),
                const SizedBox(height: 4),
                const Text('Tambahkan tugas pertama di atas.', style: TextStyle(color: Colors.white38, fontSize: 12)),
              ]))
            : ListView.builder(
                itemCount: _tasks.length,
                itemBuilder: (context, index) {
                  final task = _tasks[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(color: agentPanel, borderRadius: BorderRadius.circular(14)),
                    child: CheckboxListTile(
                      value: task.done,
                      onChanged: (value) => setState(() => task.done = value ?? false),
                      activeColor: agentGreen,
                      title: Text(task.title,
                        style: TextStyle(color: task.done ? Colors.white38 : Colors.white,
                          decoration: task.done ? TextDecoration.lineThrough : null)),
                      secondary: IconButton(
                        onPressed: () => setState(() => _tasks.removeAt(index)),
                        icon: const Icon(Icons.delete_outline, color: Colors.white38),
                        tooltip: 'Hapus tugas',
                      ),
                    ),
                  );
                },
              ),
        ),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.orange.withOpacity(.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.orange.withOpacity(.22)),
          ),
          child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(Icons.info_outline, color: Colors.orange, size: 18),
            SizedBox(width: 9),
            Expanded(child: Text(
              'Saat ini daftar tugas disimpan sementara selama halaman aktif. NOVA belum menjalankan tindakan otomatis atau terhubung ke layanan AI.',
              style: TextStyle(color: Colors.white60, fontSize: 11, height: 1.4),
            )),
          ]),
        ),
      ]),
    );
  }
}

class _AgentTask {
  final String title;
  bool done;
  _AgentTask({required this.title, this.done = false});
}
