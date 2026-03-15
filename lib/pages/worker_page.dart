import 'package:flutter/material.dart';
import '../data/constants.dart';
import '../data/complaint_store.dart';
import '../widgets/status_badge.dart';
import '../widgets/timeline_widget.dart';

class WorkerPage extends StatefulWidget {
  final ComplaintStore store;
  const WorkerPage({super.key, required this.store});
  @override
  State<WorkerPage> createState() => _WorkerPageState();
}

class _WorkerPageState extends State<WorkerPage> {
  bool _loggedIn = false;
  String _selectedWorker = '';
  String _password = '';
  String _loginError = '';
  Worker? _worker;
  String? _selectedId;

  void _handleLogin() {
    if (_selectedWorker.isEmpty || _password != '1234') {
      setState(() => _loginError = "Parol noto'g'ri");
      return;
    }
    setState(() {
      _worker = getWorkerById(_selectedWorker);
      _loggedIn = true;
      _loginError = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_loggedIn) return _buildLogin();
    return ListenableBuilder(
      listenable: widget.store,
      builder: (ctx, _) => _selectedId != null ? _buildDetail() : _buildList(),
    );
  }

  InputDecoration _dec(String label, String hint) => InputDecoration(
    labelText: label, hintText: hint,
    hintStyle: TextStyle(color: kTextSub.withValues(alpha: 0.4)),
    filled: true, fillColor: kCard,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(kRadiusSm), borderSide: const BorderSide(color: kBorder)),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(kRadiusSm), borderSide: const BorderSide(color: kBorder)),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(kRadiusSm), borderSide: const BorderSide(color: kPrimary, width: 2)),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
  );

  PreferredSizeWidget _appBar(String title, VoidCallback onBack) => AppBar(
    backgroundColor: Colors.transparent, elevation: 0, scrolledUnderElevation: 0,
    leading: GestureDetector(
      onTap: onBack,
      child: Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: kCard, borderRadius: BorderRadius.circular(12), border: Border.all(color: kBorder)),
        child: const Icon(Icons.arrow_back_rounded, color: kText, size: 20),
      ),
    ),
    title: Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: kText)),
  );

  Widget _buildLogin() {
    return Scaffold(
      backgroundColor: kBg,
      body: Center(
        child: Container(
          width: 380, padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 72, height: 72,
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF6C5CE7), Color(0xFFA29BFE)]),
                borderRadius: BorderRadius.circular(kRadius),
              ),
              child: const Icon(Icons.engineering_rounded, color: Colors.white, size: 36),
            ),
            const SizedBox(height: 16),
            const Text('Xodim kabineti', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: kText)),
            const Text('Mahalla xodimlari uchun', style: TextStyle(color: kTextSub)),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: kCard,
                borderRadius: BorderRadius.circular(kRadius),
                border: Border.all(color: kBorder),
                boxShadow: [BoxShadow(color: kPrimary.withValues(alpha: 0.06), blurRadius: 20, offset: const Offset(0, 8))],
              ),
              child: Column(children: [
                DropdownButtonFormField<String>(
                  value: _selectedWorker.isEmpty ? null : _selectedWorker,
                  decoration: _dec('Kim siz?', ''),
                  items: workers.where((w) => w.id != 'raisi').map((w) => DropdownMenuItem(value: w.id, child: Text('${w.emoji} ${w.uz} (${w.ru})'))).toList(),
                  onChanged: (v) => setState(() => _selectedWorker = v ?? ''),
                ),
                const SizedBox(height: 12),
                TextField(decoration: _dec('Parol', '1234'), obscureText: true, onChanged: (v) => _password = v, onSubmitted: (_) => _handleLogin()),
                if (_loginError.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 8), child: Text(_loginError, style: const TextStyle(color: kDanger, fontSize: 13))),
                const SizedBox(height: 16),
                SizedBox(width: double.infinity, height: 52, child: ElevatedButton(
                  onPressed: _handleLogin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPrimary, foregroundColor: Colors.white, elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadiusSm)),
                  ),
                  child: const Text('KIRISH', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                )),
              ]),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _buildList() {
    final my = widget.store.complaints.where((c) => c.assignedTo == _worker?.id).toList();
    final order = {'delegated': 0, 'inprogress': 1, 'new': 2, 'reviewed': 3, 'resolved': 4, 'rejected': 5};
    my.sort((a, b) => (order[a.status] ?? 9).compareTo(order[b.status] ?? 9));

    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent, elevation: 0, scrolledUnderElevation: 0,
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${_worker?.emoji} ${_worker?.uz}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: kText)),
          Text(_worker?.ru ?? '', style: const TextStyle(fontSize: 12, color: kTextSub)),
        ]),
        actions: [
          TextButton.icon(
            onPressed: () => setState(() => _loggedIn = false),
            icon: const Icon(Icons.logout_rounded, size: 18, color: kDanger),
            label: const Text('Chiqish', style: TextStyle(color: kDanger)),
          ),
        ],
      ),
      body: my.isEmpty
        ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 72, height: 72,
              decoration: BoxDecoration(color: kSuccess.withValues(alpha: 0.1), shape: BoxShape.circle),
              child: const Icon(Icons.check_circle_rounded, size: 40, color: kSuccess),
            ),
            const SizedBox(height: 12),
            const Text("Hozircha vazifa yo'q", style: TextStyle(color: kTextSub)),
          ]))
        : ListView.builder(
            padding: const EdgeInsets.all(kPad),
            itemCount: my.length,
            itemBuilder: (ctx, i) {
              final c = my[i];
              final cat = getCategoryById(c.category);
              return GestureDetector(
                onTap: () => setState(() => _selectedId = c.id),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: kCard,
                    borderRadius: BorderRadius.circular(kRadius),
                    border: Border.all(color: kBorder),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4))],
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      StatusBadge(status: c.status),
                      const Spacer(),
                      Container(
                        width: 40, height: 40,
                        decoration: BoxDecoration(color: (cat?.color ?? kPrimary).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                        child: Center(child: Text(cat?.icon ?? '', style: const TextStyle(fontSize: 20))),
                      ),
                    ]),
                    const SizedBox(height: 10),
                    Text(c.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: kText)),
                    const SizedBox(height: 6),
                    Row(children: [
                      const Icon(Icons.location_on_rounded, size: 14, color: kTextSub),
                      const SizedBox(width: 4),
                      Text(c.address, style: const TextStyle(fontSize: 12, color: kTextSub)),
                    ]),
                    if (c.status == 'delegated') Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(color: kPrimary.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(8)),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(Icons.build_rounded, size: 14, color: kPrimary),
                          const SizedBox(width: 4),
                          Text('Ishni boshlang', style: TextStyle(fontSize: 12, color: kPrimary, fontWeight: FontWeight.w600)),
                        ]),
                      ),
                    ),
                  ]),
                ),
              );
            },
          ),
    );
  }

  Widget _buildDetail() {
    final c = widget.store.complaints.firstWhere((x) => x.id == _selectedId);
    final cat = getCategoryById(c.category);

    return Scaffold(
      backgroundColor: kBg,
      appBar: _appBar(c.ticketId, () => setState(() => _selectedId = null)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(kPad),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Header card
          Container(
            padding: const EdgeInsets.all(kPad),
            decoration: BoxDecoration(
              color: kCard,
              borderRadius: BorderRadius.circular(kRadius),
              border: Border.all(color: kBorder),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4))],
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              StatusBadge(status: c.status),
              const SizedBox(height: 14),
              Row(children: [
                Container(
                  width: 48, height: 48,
                  decoration: BoxDecoration(color: (cat?.color ?? kPrimary).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(14)),
                  child: Center(child: Text(cat?.icon ?? '', style: const TextStyle(fontSize: 24))),
                ),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(c.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: kText)),
                  const SizedBox(height: 4),
                  Text(cat?.uz ?? '', style: TextStyle(fontSize: 13, color: cat?.color)),
                ])),
              ]),
              const SizedBox(height: 12),
              Text(c.description, style: const TextStyle(fontSize: 14, color: kTextSub, height: 1.5)),
              const SizedBox(height: 10),
              Row(children: [
                const Icon(Icons.location_on_rounded, size: 14, color: kTextSub),
                const SizedBox(width: 4),
                Text(c.address, style: const TextStyle(fontSize: 13, color: kTextSub)),
              ]),
            ]),
          ),
          const SizedBox(height: 16),

          // Timeline card
          Container(
            padding: const EdgeInsets.all(kPad),
            decoration: BoxDecoration(
              color: kCard,
              borderRadius: BorderRadius.circular(kRadius),
              border: Border.all(color: kBorder),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Jarayon', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: kText)),
              const SizedBox(height: 12),
              TimelineWidget(timeline: c.timeline, currentStatus: c.status),
            ]),
          ),

          if (c.status != 'resolved' && c.status != 'rejected') ...[
            const SizedBox(height: 16),
            if (c.status == 'delegated')
              SizedBox(width: double.infinity, height: 52, child: ElevatedButton.icon(
                onPressed: () => widget.store.addTimelineEntry(c.id, status: 'inprogress', comment: 'Ishni boshladim', by: _worker?.id ?? ''),
                icon: const Icon(Icons.build_rounded, size: 18),
                label: const Text('Ishni boshlash', style: TextStyle(fontWeight: FontWeight.w600)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimary, foregroundColor: Colors.white, elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadiusSm)),
                ),
              )),
            const SizedBox(height: 8),
            SizedBox(width: double.infinity, height: 52, child: ElevatedButton.icon(
              onPressed: () => _showResolveDialog(c.id),
              icon: const Icon(Icons.check_circle_rounded, size: 18),
              label: const Text('Hal etildi', style: TextStyle(fontWeight: FontWeight.w600)),
              style: ElevatedButton.styleFrom(
                backgroundColor: kSuccess, foregroundColor: Colors.white, elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadiusSm)),
              ),
            )),
          ],

          const SizedBox(height: 20),
        ]),
      ),
    );
  }

  void _showResolveDialog(String complaintId) {
    String comment = '';
    showDialog(context: context, builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadius)),
      title: const Text('Muammo qanday hal etildi?', style: TextStyle(fontWeight: FontWeight.w700, color: kText)),
      content: TextField(
        maxLines: 3, decoration: _dec('Batafsil yozing...', ''),
        onChanged: (v) => comment = v,
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Bekor', style: TextStyle(color: kTextSub))),
        TextButton(
          onPressed: () {
            if (comment.isNotEmpty) {
              widget.store.addTimelineEntry(complaintId, status: 'resolved', comment: comment, by: _worker?.id ?? '');
              Navigator.pop(ctx);
            }
          },
          child: const Text('Saqlash', style: TextStyle(color: kSuccess, fontWeight: FontWeight.w600)),
        ),
      ],
    ));
  }
}
