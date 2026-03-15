import 'package:flutter/material.dart';
import '../data/constants.dart';
import '../data/complaint_store.dart';
import '../data/locale_store.dart';

class AdminTasksPage extends StatefulWidget {
  final ComplaintStore store;
  final LocaleStore localeStore;
  const AdminTasksPage({super.key, required this.store, required this.localeStore});
  @override
  State<AdminTasksPage> createState() => _AdminTasksPageState();
}

class _AdminTasksPageState extends State<AdminTasksPage> {
  String _filter = 'all'; // all, active, completed
  String _search = '';
  final List<_Task> _tasks = [
    _Task(id: '1', title: "Chilonzor-9 yo'l ta'mirlash nazorati", project: "Yo'l", priority: 'high', tags: ['nazorat', 'yo\'l'], dueDate: '2026-03-20', done: false),
    _Task(id: '2', title: 'Suv quvuri chiqish joyini tekshirish', project: 'Suv', priority: 'high', tags: ['tekshiruv', 'suv'], dueDate: '2026-03-18', done: false),
    _Task(id: '3', title: 'Haftalik hisobot tayyorlash', project: 'Hisobot', priority: 'medium', tags: ['hisobot'], dueDate: '2026-03-17', done: false),
    _Task(id: '4', title: "Yoshlar markazi uchun hujjat to'plash", project: "Ta'lim", priority: 'low', tags: ['hujjat', 'yoshlar'], dueDate: '2026-03-25', done: false),
    _Task(id: '5', title: 'Elektr tarmog\'i ta\'mirlash bo\'yicha akt', project: 'Elektr', priority: 'medium', tags: ['akt', 'elektr'], dueDate: '2026-03-15', done: true),
    _Task(id: '6', title: 'Mahalla yig\'ilishi bayonnomasi', project: 'Umumiy', priority: 'low', tags: ['yig\'ilish'], dueDate: '2026-03-14', done: true),
  ];

  String _tr(String key) => widget.localeStore.tr(key);

  List<_Task> get _filtered {
    var list = _tasks.toList();
    if (_filter == 'active') list = list.where((t) => !t.done).toList();
    if (_filter == 'completed') list = list.where((t) => t.done).toList();
    if (_search.isNotEmpty) {
      final q = _search.toLowerCase();
      list = list.where((t) => t.title.toLowerCase().contains(q) || t.project.toLowerCase().contains(q)).toList();
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final tasks = _filtered;
    final allCount = _tasks.length;
    final activeCount = _tasks.where((t) => !t.done).length;
    final doneCount = _tasks.where((t) => t.done).length;

    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent, elevation: 0, scrolledUnderElevation: 0,
        title: Text(_tr('tasks'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: kText)),
        actions: [
          IconButton(
            onPressed: _addTask,
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: kPrimary, borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.add_rounded, color: Colors.white, size: 18),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: kPad),
            child: TextField(
              onChanged: (v) => setState(() => _search = v),
              decoration: InputDecoration(
                hintText: _tr('search_tasks'),
                hintStyle: TextStyle(color: kTextSub.withValues(alpha: 0.5)),
                prefixIcon: const Icon(Icons.search_rounded, color: kTextSub),
                filled: true, fillColor: kCard,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(kRadiusSm), borderSide: const BorderSide(color: kBorder)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(kRadiusSm), borderSide: const BorderSide(color: kBorder)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(kRadiusSm), borderSide: const BorderSide(color: kPrimary, width: 2)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: kPad),
            child: Row(
              children: [
                _filterChip('${_tr('filter_all')} ($allCount)', _filter == 'all', () => setState(() => _filter = 'all')),
                const SizedBox(width: 8),
                _filterChip('${_tr('filter_active')} ($activeCount)', _filter == 'active', () => setState(() => _filter = 'active')),
                const SizedBox(width: 8),
                _filterChip('${_tr('filter_done')} ($doneCount)', _filter == 'completed', () => setState(() => _filter = 'completed')),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: tasks.isEmpty
                ? Center(child: Text(_tr('no_tasks'), style: TextStyle(color: kTextSub.withValues(alpha: 0.5))))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: kPad),
                    itemCount: tasks.length,
                    itemBuilder: (ctx, i) => _taskCard(tasks[i]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String label, bool sel, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: sel ? kPrimary : kCard,
          borderRadius: BorderRadius.circular(10),
          border: sel ? null : Border.all(color: kBorder),
        ),
        child: Text(label, style: TextStyle(fontSize: 13, fontWeight: sel ? FontWeight.w600 : FontWeight.w400, color: sel ? Colors.white : kTextSub)),
      ),
    );
  }

  Widget _taskCard(_Task task) {
    final priorityColor = task.priority == 'high' ? kDanger : task.priority == 'medium' ? const Color(0xFF0984E3) : kTextSub;
    final priorityLabel = task.priority == 'high' ? _tr('priority_high') : task.priority == 'medium' ? _tr('priority_medium') : _tr('priority_low');

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(kRadius),
        border: Border.all(color: kBorder),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () => setState(() => task.done = !task.done),
                child: Container(
                  width: 24, height: 24,
                  decoration: BoxDecoration(
                    color: task.done ? kSuccess : Colors.transparent,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: task.done ? kSuccess : kBorder, width: 2),
                  ),
                  child: task.done ? const Icon(Icons.check_rounded, size: 16, color: Colors.white) : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  task.title,
                  style: TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w600, color: kText,
                    decoration: task.done ? TextDecoration.lineThrough : null,
                    decorationColor: kTextSub,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6, runSpacing: 6,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: priorityColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
                child: Text(priorityLabel, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: priorityColor)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: kPrimary.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(6)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.folder_rounded, size: 12, color: kPrimary),
                    const SizedBox(width: 4),
                    Text(task.project, style: const TextStyle(fontSize: 11, color: kPrimary)),
                  ],
                ),
              ),
              ...task.tags.map((t) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: kBg, borderRadius: BorderRadius.circular(6)),
                child: Text(t, style: const TextStyle(fontSize: 11, color: kTextSub)),
              )),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.calendar_today_rounded, size: 13, color: kTextSub),
              const SizedBox(width: 4),
              Text(task.dueDate, style: const TextStyle(fontSize: 12, color: kTextSub)),
            ],
          ),
        ],
      ),
    );
  }

  void _addTask() {
    String title = '';
    String priority = 'medium';
    showDialog(context: context, builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadius)),
      title: Text(_tr('new_task'), style: const TextStyle(fontWeight: FontWeight.w700, color: kText)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            onChanged: (v) => title = v,
            decoration: InputDecoration(
              hintText: _tr('task_name'),
              filled: true, fillColor: kBg,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: priority,
            decoration: InputDecoration(
              labelText: _tr('importance'),
              filled: true, fillColor: kBg,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            ),
            items: [
              DropdownMenuItem(value: 'high', child: Text(_tr('priority_high'))),
              DropdownMenuItem(value: 'medium', child: Text(_tr('priority_medium'))),
              DropdownMenuItem(value: 'low', child: Text(_tr('priority_low'))),
            ],
            onChanged: (v) => priority = v ?? 'medium',
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(_tr('cancel'), style: const TextStyle(color: kTextSub))),
        TextButton(
          onPressed: () {
            if (title.isNotEmpty) {
              setState(() {
                _tasks.insert(0, _Task(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  title: title, project: 'Umumiy', priority: priority,
                  tags: [], dueDate: DateTime.now().toIso8601String().substring(0, 10), done: false,
                ));
              });
              Navigator.pop(ctx);
            }
          },
          child: Text(_tr('add'), style: const TextStyle(color: kPrimary, fontWeight: FontWeight.w600)),
        ),
      ],
    ));
  }
}

class _Task {
  final String id, title, project, priority;
  final List<String> tags;
  final String dueDate;
  bool done;
  _Task({required this.id, required this.title, required this.project, required this.priority, required this.tags, required this.dueDate, required this.done});
}
