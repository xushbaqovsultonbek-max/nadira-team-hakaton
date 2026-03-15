import 'package:flutter/material.dart';
import '../data/constants.dart';
import '../data/complaint_store.dart';
import '../models/complaint.dart';
import '../widgets/status_badge.dart';
import '../widgets/star_rating.dart';
import '../widgets/timeline_widget.dart';
import '../widgets/complaint_card.dart';
import '../widgets/admin_charts.dart';

double calcRating(String mahallId, List<Complaint> complaints) {
  final mc = complaints.where((c) => c.mahallId == mahallId).toList();
  final resolved = mc.where((c) => c.status == 'resolved').toList();
  final rejected = mc.where((c) => c.status == 'rejected').toList();
  final withFeedback = resolved.where((c) => c.feedback != null && c.feedback!.stars > 0).toList();
  if (withFeedback.isEmpty && resolved.isEmpty) return 0;
  final starsAvg = withFeedback.isNotEmpty ? withFeedback.map((c) => c.feedback!.stars).reduce((a, b) => a + b) / withFeedback.length : 3.0;
  final total = resolved.length + rejected.length;
  final resolvedPct = total > 0 ? resolved.length / total * 100 : 0.0;
  final penalties = mc.where((c) => c.appeal?.status == 'approved').length * 0.3;
  final r = (starsAvg * 0.6) + (resolvedPct / 100 * 5 * 0.4) - penalties;
  return (r.clamp(0, 5) * 10).round() / 10;
}

class MahallPage extends StatefulWidget {
  final ComplaintStore store;
  const MahallPage({super.key, required this.store});
  @override
  State<MahallPage> createState() => _MahallPageState();
}

class _MahallPageState extends State<MahallPage> {
  bool _loggedIn = false;
  String _loginError = '';
  String _login = '';
  String _password = '';
  Mahalla? _mahalla;
  String _filter = 'all';
  String? _selectedId;
  String _delegateWorker = '';
  String _delegateComment = '';
  String _screen = 'dashboard'; // dashboard, analytics

  @override
  void initState() {
    super.initState();
    _mahalla = mahallas[0];
  }

  void _handleLogin() {
    if (_login == 'raisi' && _password == '1234') {
      setState(() { _loggedIn = true; _loginError = ''; });
    } else {
      setState(() => _loginError = "Login yoki parol noto'g'ri");
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_loggedIn) return _buildLogin();
    return ListenableBuilder(
      listenable: widget.store,
      builder: (ctx, _) {
        if (_selectedId != null) return _buildDetail();
        if (_screen == 'analytics') return _buildAnalytics();
        return _buildDashboard();
      },
    );
  }

  Widget _buildLogin() {
    return Scaffold(
      backgroundColor: kBg,
      body: Center(
        child: Container(
          width: 380, padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72, height: 72,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF6C5CE7), Color(0xFFA29BFE)]),
                  borderRadius: BorderRadius.circular(kRadius),
                ),
                child: const Icon(Icons.account_balance_rounded, color: Colors.white, size: 36),
              ),
              const SizedBox(height: 16),
              const Text('Mahalla kabineti', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: kText)),
              const SizedBox(height: 4),
              const Text('Raisi uchun kirish', style: TextStyle(color: kTextSub)),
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
                  TextField(decoration: _dec('Login', 'raisi'), onChanged: (v) => _login = v, onSubmitted: (_) => _handleLogin()),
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
            ],
          ),
        ),
      ),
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

  PreferredSizeWidget _appBar(String title, VoidCallback onBack, {List<Widget>? actions}) => AppBar(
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
    actions: actions,
  );

  Widget _buildDashboard() {
    final mc = widget.store.complaints.where((c) => c.mahallId == _mahalla?.id).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final filtered = _filter == 'all' ? mc : mc.where((c) => c.status == _filter).toList();
    final stats = {
      'total': mc.length,
      'new': mc.where((c) => c.status == 'new').length,
      'inprogress': mc.where((c) => ['inprogress', 'delegated', 'reviewed'].contains(c.status)).length,
      'resolved': mc.where((c) => c.status == 'resolved').length,
    };
    final rating = calcRating(_mahalla?.id ?? '', widget.store.complaints);

    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent, elevation: 0, scrolledUnderElevation: 0,
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(_mahalla?.name ?? '', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: kText)),
          const Text('Mahalla Raisi kabineti', style: TextStyle(fontSize: 12, color: kTextSub)),
        ]),
        actions: [
          IconButton(
            onPressed: () => setState(() => _screen = 'analytics'),
            icon: const Icon(Icons.bar_chart_rounded, size: 22, color: kPrimary),
            tooltip: 'Analitika',
          ),
          TextButton.icon(
            onPressed: () => setState(() => _loggedIn = false),
            icon: const Icon(Icons.logout_rounded, size: 18, color: kDanger),
            label: const Text('Chiqish', style: TextStyle(color: kDanger)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(kPad),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              _statCard('Jami', stats['total']!, kTextSub),
              _statCard('Yangi', stats['new']!, kPrimary),
              _statCard('Jarayonda', stats['inprogress']!, kWarning),
              _statCard('Yechildi', stats['resolved']!, kSuccess),
            ]),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(kPad),
              decoration: BoxDecoration(
                color: kCard,
                borderRadius: BorderRadius.circular(kRadius),
                border: Border.all(color: kBorder),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4))],
              ),
              child: Row(
                children: [
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Mahalla reytingi', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: kText)),
                    const SizedBox(height: 4),
                    StarRating(value: rating.round(), size: 22),
                  ]),
                  const Spacer(),
                  Text('$rating/5', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: kPrimary)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 40,
              child: ListView(scrollDirection: Axis.horizontal, children: [
                _fChip('Hammasi (${mc.length})', _filter == 'all', () => setState(() => _filter = 'all')),
                ...statuses.map((s) {
                  final cnt = mc.where((c) => c.status == s.id).length;
                  if (cnt == 0) return const SizedBox.shrink();
                  return _sChip(s, cnt, _filter == s.id, () => setState(() => _filter = s.id));
                }),
              ]),
            ),
            const SizedBox(height: 12),
            ...filtered.map((c) => ComplaintCard(complaint: c, showAssignee: true, onTap: () => setState(() { _selectedId = c.id; _delegateWorker = ''; _delegateComment = ''; }))),
            if (filtered.isEmpty) Padding(padding: const EdgeInsets.only(top: 40), child: Center(child: Text('Murojaat topilmadi', style: TextStyle(color: kTextSub.withValues(alpha: 0.4))))),
          ],
        ),
      ),
    );
  }

  Widget _statCard(String label, int value, Color color) => Expanded(
    child: Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(children: [
        Text('$value', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: color)),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(fontSize: 11, color: color)),
      ]),
    ),
  );

  Widget _fChip(String t, bool sel, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: sel ? kPrimary : kCard,
        borderRadius: BorderRadius.circular(12),
        border: sel ? null : Border.all(color: kBorder),
      ),
      child: Text(t, style: TextStyle(fontSize: 13, fontWeight: sel ? FontWeight.w600 : FontWeight.w400, color: sel ? Colors.white : kTextSub)),
    ),
  );

  Widget _sChip(AppStatus s, int cnt, bool sel, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: sel ? s.color : s.bg,
        borderRadius: BorderRadius.circular(12),
        border: sel ? null : Border.all(color: kBorder),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(s.icon, size: 14, color: sel ? Colors.white : s.color),
        const SizedBox(width: 4),
        Text('${s.label} ($cnt)', style: TextStyle(fontSize: 13, color: sel ? Colors.white : s.color)),
      ]),
    ),
  );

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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: c.type == 'public' ? const Color(0xFFE8F4FD) : kPrimaryLight, borderRadius: BorderRadius.circular(10)),
                    child: Text(c.type == 'public' ? 'Jamoat' : 'Shaxsiy', style: TextStyle(fontSize: 12, color: c.type == 'public' ? const Color(0xFF0984E3) : kPrimary, fontWeight: FontWeight.w500)),
                  ),
                  const SizedBox(width: 8),
                  StatusBadge(status: c.status),
                ]),
                const SizedBox(height: 16),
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
                Row(children: [
                  const Icon(Icons.location_on_rounded, size: 14, color: kTextSub),
                  const SizedBox(width: 4),
                  Text(c.address, style: const TextStyle(fontSize: 13, color: kTextSub)),
                ]),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: kBg, borderRadius: BorderRadius.circular(kRadiusSm)),
                  child: Row(children: [
                    const Icon(Icons.person_rounded, size: 16, color: kTextSub),
                    const SizedBox(width: 6),
                    Text(c.citizenName, style: const TextStyle(fontSize: 13, color: kText)),
                    const SizedBox(width: 16),
                    const Icon(Icons.phone_rounded, size: 14, color: kPrimary),
                    const SizedBox(width: 4),
                    Text(c.citizenPhone, style: const TextStyle(fontSize: 13, color: kPrimary)),
                  ]),
                ),
                const SizedBox(height: 12),
                Text(c.description, style: const TextStyle(fontSize: 14, color: kTextSub, height: 1.5)),
              ],
            ),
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
            // Delegate card
            Container(
              padding: const EdgeInsets.all(kPad),
              decoration: BoxDecoration(
                color: kPrimaryLight,
                borderRadius: BorderRadius.circular(kRadius),
                border: Border.all(color: kPrimary.withValues(alpha: 0.15)),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text("Mas'ul tayinlash", style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: kText)),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _delegateWorker.isEmpty ? null : _delegateWorker,
                  decoration: _dec('Tanlang', ''),
                  items: workers.where((w) => w.id != 'raisi').map((w) => DropdownMenuItem(value: w.id, child: Text('${w.emoji} ${w.uz}'))).toList(),
                  onChanged: (v) => setState(() => _delegateWorker = v ?? ''),
                ),
                const SizedBox(height: 8),
                TextField(decoration: _dec('Izoh', ''), onChanged: (v) => _delegateComment = v),
                const SizedBox(height: 12),
                SizedBox(width: double.infinity, height: 48, child: ElevatedButton.icon(
                  onPressed: _delegateWorker.isNotEmpty ? () async {
                    final w = getWorkerById(_delegateWorker)!;
                    await widget.store.delegateComplaint(c.id, _delegateWorker, _delegateComment.isEmpty ? '${w.uz}ga topshirildi' : _delegateComment);
                    setState(() { _delegateWorker = ''; _delegateComment = ''; });
                  } : null,
                  icon: const Icon(Icons.person_add_rounded, size: 18),
                  label: const Text('Topshirish', style: TextStyle(fontWeight: FontWeight.w600)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPrimary, foregroundColor: Colors.white, elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadiusSm)),
                  ),
                )),
              ]),
            ),
            const SizedBox(height: 12),
            Row(children: [
              if (c.status == 'new') Expanded(child: SizedBox(height: 48, child: ElevatedButton(
                onPressed: () => widget.store.addTimelineEntry(c.id, status: 'reviewed', comment: "Ko'rib chiqildi", by: 'raisi'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: kWarning, foregroundColor: Colors.white, elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadiusSm)),
                ),
                child: const Text("Ko'rildi", style: TextStyle(fontWeight: FontWeight.w600)),
              ))),
              if (c.status == 'new') const SizedBox(width: 8),
              Expanded(child: SizedBox(height: 48, child: ElevatedButton(
                onPressed: () async {
                  final reason = await showDialog<String>(context: context, builder: (ctx) {
                    String r = '';
                    return AlertDialog(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadius)),
                      title: const Text('Rad etish sababi', style: TextStyle(fontWeight: FontWeight.w700, color: kText)),
                      content: TextField(onChanged: (v) => r = v, decoration: _dec('Sabab', '')),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Bekor', style: TextStyle(color: kTextSub))),
                        TextButton(onPressed: () => Navigator.pop(ctx, r), child: const Text('Rad', style: TextStyle(color: kDanger))),
                      ],
                    );
                  });
                  if (reason != null && reason.isNotEmpty) {
                    await widget.store.addTimelineEntry(c.id, status: 'rejected', comment: reason, by: 'raisi');
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: kDanger, foregroundColor: Colors.white, elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadiusSm)),
                ),
                child: const Text('Rad etish', style: TextStyle(fontWeight: FontWeight.w600)),
              ))),
            ]),
          ],

          if (c.feedback != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(kPad),
              decoration: BoxDecoration(
                color: kCard,
                borderRadius: BorderRadius.circular(kRadius),
                border: Border.all(color: kBorder),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Fuqaro bahosi', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: kText)),
                const SizedBox(height: 8),
                StarRating(value: c.feedback!.stars, size: 22),
                if (c.feedback!.comment.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: Text('"${c.feedback!.comment}"', style: const TextStyle(fontSize: 13, color: kTextSub, fontStyle: FontStyle.italic))),
              ]),
            ),
          ],

          if (c.appeal != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: kDanger.withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(kRadius),
                border: Border.all(color: kDanger.withValues(alpha: 0.2)),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  const Icon(Icons.warning_amber_rounded, size: 18, color: kDanger),
                  const SizedBox(width: 6),
                  Text('Apellyatsiya', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: kDanger)),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(color: kDanger.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                    child: Text(c.appeal!.status == 'pending' ? "Ko'rilmoqda" : c.appeal!.status == 'approved' ? 'Qabul qilindi' : 'Rad etildi',
                      style: const TextStyle(fontSize: 11, color: kDanger)),
                  ),
                ]),
                const SizedBox(height: 6),
                Text('"${c.appeal!.reason}"', style: const TextStyle(fontSize: 13, color: kTextSub, fontStyle: FontStyle.italic)),
              ]),
            ),
          ],

          const SizedBox(height: 20),
        ]),
      ),
    );
  }

  Widget _buildAnalytics() {
    final mc = widget.store.complaints.where((c) => c.mahallId == _mahalla?.id).toList();
    final now = DateTime.now();

    // Monthly data (last 6 months)
    final monthLabels = ['Yan', 'Fev', 'Mar', 'Apr', 'May', 'Iyn', 'Iyl', 'Avg', 'Sen', 'Okt', 'Noy', 'Dek'];
    final monthlyData = <String, int>{};
    for (int i = 5; i >= 0; i--) {
      final d = DateTime(now.year, now.month - i, 1);
      final label = monthLabels[d.month - 1];
      final count = mc.where((c) {
        final dt = DateTime.tryParse(c.createdAt);
        return dt != null && dt.year == d.year && dt.month == d.month;
      }).length;
      monthlyData[label] = count;
    }

    // Category data
    final catData = <String, int>{};
    for (final c in mc) {
      catData[c.category] = (catData[c.category] ?? 0) + 1;
    }

    // Status counts
    final statusData = <String, int>{};
    for (final s in statuses) {
      final cnt = mc.where((c) => c.status == s.id).length;
      if (cnt > 0) statusData[s.id] = cnt;
    }

    // Worker load
    final workerData = <String, int>{};
    for (final c in mc) {
      if (c.assignedTo != null && c.assignedTo!.isNotEmpty) {
        workerData[c.assignedTo!] = (workerData[c.assignedTo!] ?? 0) + 1;
      }
    }

    // Avg resolution time
    final resolved = mc.where((c) => c.status == 'resolved').toList();
    double avgDays = 0;
    if (resolved.isNotEmpty) {
      double totalDays = 0;
      for (final c in resolved) {
        final created = DateTime.tryParse(c.createdAt);
        final updated = DateTime.tryParse(c.updatedAt);
        if (created != null && updated != null) {
          totalDays += updated.difference(created).inHours / 24;
        }
      }
      avgDays = totalDays / resolved.length;
    }

    // Trend stats
    final thisMonth = mc.where((c) {
      final dt = DateTime.tryParse(c.createdAt);
      return dt != null && dt.year == now.year && dt.month == now.month;
    }).length;
    final lastMonth = mc.where((c) {
      final dt = DateTime.tryParse(c.createdAt);
      final lm = DateTime(now.year, now.month - 1);
      return dt != null && dt.year == lm.year && dt.month == lm.month;
    }).length;
    final trendPct = lastMonth > 0 ? ((thisMonth - lastMonth) / lastMonth * 100) : null;

    final resolvedPct = mc.isNotEmpty ? (resolved.length / mc.length * 100).round() : 0;

    return Scaffold(
      backgroundColor: kBg,
      appBar: _appBar('Analitika', () => setState(() => _screen = 'dashboard')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(kPad),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Trend stat cards
            Row(
              children: [
                Expanded(child: TrendStatCard(
                  label: 'Jami murojaatlar',
                  value: mc.length,
                  color: kPrimary,
                  icon: Icons.inbox_rounded,
                  trendPercent: trendPct,
                )),
                const SizedBox(width: 12),
                Expanded(child: TrendStatCard(
                  label: 'Hal etildi',
                  value: resolved.length,
                  color: kSuccess,
                  icon: Icons.check_circle_rounded,
                  trendPercent: resolvedPct > 0 ? resolvedPct.toDouble() : null,
                )),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: TrendStatCard(
                  label: "O'rt. hal etish (kun)",
                  value: avgDays.round(),
                  color: const Color(0xFF0984E3),
                  icon: Icons.timer_rounded,
                )),
                const SizedBox(width: 12),
                Expanded(child: TrendStatCard(
                  label: 'Yangi (bu oy)',
                  value: thisMonth,
                  color: kWarning,
                  icon: Icons.fiber_new_rounded,
                )),
              ],
            ),
            const SizedBox(height: 16),

            // Monthly bar chart
            MonthlyBarChart(data: monthlyData),
            const SizedBox(height: 16),

            // Category pie chart
            CategoryPieChart(data: catData),
            const SizedBox(height: 16),

            // Status distribution
            StatusDistribution(statusCounts: statusData),
            const SizedBox(height: 16),

            // Worker load
            if (workerData.isNotEmpty) ...[
              WorkerLoadChart(workerCounts: workerData),
              const SizedBox(height: 20),
            ],
          ],
        ),
      ),
    );
  }
}
