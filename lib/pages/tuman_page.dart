import 'package:flutter/material.dart';
import '../data/constants.dart';
import '../data/complaint_store.dart';
import '../models/complaint.dart';
import '../widgets/status_badge.dart';
import '../widgets/star_rating.dart';
import '../widgets/timeline_widget.dart';
import '../widgets/complaint_card.dart';
import '../widgets/admin_charts.dart';
import 'mahalla_page.dart' show calcRating;

class TumanPage extends StatefulWidget {
  final ComplaintStore store;
  const TumanPage({super.key, required this.store});
  @override
  State<TumanPage> createState() => _TumanPageState();
}

class _TumanPageState extends State<TumanPage> with SingleTickerProviderStateMixin {
  bool _loggedIn = false;
  String _login = '';
  String _password = '';
  String _loginError = '';
  Tuman? _tuman;
  late TabController _tabCtrl;
  String? _selectedId;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  void _handleLogin() {
    if (_login == 'tuman' && _password == '5678') {
      setState(() { _tuman = tumans[0]; _loggedIn = true; _loginError = ''; });
    } else {
      setState(() => _loginError = "Login yoki parol noto'g'ri");
    }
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

  @override
  Widget build(BuildContext context) {
    if (!_loggedIn) return _buildLogin();
    return ListenableBuilder(
      listenable: widget.store,
      builder: (ctx, _) => _selectedId != null ? _buildDetail() : _buildDashboard(),
    );
  }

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
              child: const Icon(Icons.domain_rounded, color: Colors.white, size: 36),
            ),
            const SizedBox(height: 16),
            const Text('Tuman Xokimiyati', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: kText)),
            const Text('Xokim uchun kirish', style: TextStyle(color: kTextSub)),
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
                TextField(decoration: _dec('Login', 'tuman'), onChanged: (v) => _login = v, onSubmitted: (_) => _handleLogin()),
                const SizedBox(height: 12),
                TextField(decoration: _dec('Parol', '5678'), obscureText: true, onChanged: (v) => _password = v, onSubmitted: (_) => _handleLogin()),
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

  Widget _buildDashboard() {
    final tc = widget.store.complaints.where((c) => c.tumanId == _tuman?.id).toList();
    final appeals = tc.where((c) => c.appeal?.status == 'pending').toList();
    final stats = {
      'total': tc.length,
      'resolved': tc.where((c) => c.status == 'resolved').length,
      'problem': tc.where((c) => c.status == 'rejected').length,
      'appeals': appeals.length,
    };

    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent, elevation: 0, scrolledUnderElevation: 0,
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(_tuman?.name ?? '', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: kText)),
          const Text('Xokimiyat kabineti', style: TextStyle(fontSize: 12, color: kTextSub)),
        ]),
        actions: [
          TextButton.icon(
            onPressed: () => setState(() => _loggedIn = false),
            icon: const Icon(Icons.logout_rounded, size: 18, color: kDanger),
            label: const Text('Chiqish', style: TextStyle(color: kDanger)),
          ),
        ],
        bottom: TabBar(
          controller: _tabCtrl,
          labelColor: kPrimary,
          unselectedLabelColor: kTextSub,
          indicatorColor: kPrimary,
          indicatorSize: TabBarIndicatorSize.label,
          labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          tabs: [
            const Tab(text: 'Reyting'),
            Tab(text: 'Apel. (${appeals.length})'),
            const Tab(text: 'Murojaatlar'),
            const Tab(text: 'Analitika'),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(kPad),
            child: Row(children: [
              _sc('Jami', stats['total']!, kTextSub),
              _sc('Yechildi', stats['resolved']!, kSuccess),
              _sc('Muammo', stats['problem']!, kDanger),
              _sc('Apel.', stats['appeals']!, kWarning),
            ]),
          ),
          Expanded(
            child: TabBarView(controller: _tabCtrl, children: [
              _buildRatingTab(tc),
              _buildAppealsTab(appeals),
              _buildAllTab(tc),
              _buildAnalyticsTab(tc),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _sc(String l, int v, Color c) => Expanded(
    child: Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(children: [
        Text('$v', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: c)),
        const SizedBox(height: 2),
        Text(l, style: TextStyle(fontSize: 10, color: c)),
      ]),
    ),
  );

  Widget _buildRatingTab(List<Complaint> tc) {
    final tm = mahallas.where((m) => m.tumanId == _tuman?.id).toList();
    final ratings = tm.map((m) {
      final r = calcRating(m.id, widget.store.complaints);
      final mc = tc.where((c) => c.mahallId == m.id).toList();
      final resolved = mc.where((c) => c.status == 'resolved').length;
      final total = mc.length;
      final pct = total > 0 ? (resolved / total * 100).round() : 0;
      return (m, r, resolved, total, pct);
    }).toList();
    ratings.sort((a, b) => b.$2.compareTo(a.$2));

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: kPad),
      itemCount: ratings.length,
      itemBuilder: (ctx, i) {
        final (m, r, resolved, total, pct) = ratings[i];
        return Container(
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
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  color: i == 0 ? kWarning.withValues(alpha: 0.15) : kBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(child: Text('#${i + 1}', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: i == 0 ? kWarning : kTextSub))),
              ),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(m.name, style: const TextStyle(fontWeight: FontWeight.w600, color: kText)),
                Text('Raisi: ${m.raisiName}', style: const TextStyle(fontSize: 11, color: kTextSub)),
              ])),
              if (i == 0) Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: kWarning.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.emoji_events_rounded, size: 20, color: kWarning),
              ),
              if (r < 3) Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: kDanger.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.warning_amber_rounded, size: 20, color: kDanger),
              ),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              StarRating(value: r.round(), size: 18),
              const Spacer(),
              Text('$r', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: kPrimary)),
              const Text('/5', style: TextStyle(fontSize: 14, color: kTextSub)),
            ]),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(value: pct / 100, backgroundColor: kBorder, color: kSuccess, minHeight: 8),
            ),
            const SizedBox(height: 6),
            Text('$pct% hal etildi ($resolved/$total)', style: const TextStyle(fontSize: 11, color: kTextSub)),
          ]),
        );
      },
    );
  }

  Widget _buildAppealsTab(List<Complaint> appeals) {
    if (appeals.isEmpty) return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
      Container(
        width: 72, height: 72,
        decoration: BoxDecoration(color: kSuccess.withValues(alpha: 0.1), shape: BoxShape.circle),
        child: const Icon(Icons.check_circle_rounded, size: 40, color: kSuccess),
      ),
      const SizedBox(height: 12),
      Text("Apellyatsiya yo'q", style: const TextStyle(color: kTextSub)),
    ]));
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: kPad),
      itemCount: appeals.length,
      itemBuilder: (ctx, i) {
        final c = appeals[i];
        final m = getMahallaById(c.mahallId);
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: kCard,
            borderRadius: BorderRadius.circular(kRadius),
            border: Border.all(color: kDanger.withValues(alpha: 0.2)),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4))],
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: kDanger.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.warning_amber_rounded, size: 16, color: kDanger),
              ),
              const SizedBox(width: 8),
              Text(c.ticketId, style: const TextStyle(fontSize: 13, fontFamily: 'monospace', color: kTextSub)),
              const Spacer(),
              Text(m?.name ?? '', style: const TextStyle(fontSize: 11, color: kTextSub)),
            ]),
            const SizedBox(height: 10),
            Text(c.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: kText)),
            const SizedBox(height: 4),
            Text('"${c.appeal!.reason}"', style: const TextStyle(fontSize: 13, fontStyle: FontStyle.italic, color: kTextSub)),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(child: SizedBox(height: 44, child: OutlinedButton.icon(
                onPressed: () async {
                  await widget.store.updateComplaint(c.id, status: 'inprogress', appeal: Appeal(reason: c.appeal!.reason, status: 'approved', date: c.appeal!.date, resolvedDate: DateTime.now().toIso8601String()));
                  await widget.store.addTimelineEntry(c.id, status: 'inprogress', comment: 'Tuman qayta ochdi (apellyatsiya)', by: 'tuman');
                },
                icon: const Icon(Icons.check_circle_rounded, size: 16),
                label: const Text('Qabul', style: TextStyle(fontWeight: FontWeight.w600)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: kSuccess,
                  side: BorderSide(color: kSuccess.withValues(alpha: 0.4)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ))),
              const SizedBox(width: 8),
              Expanded(child: SizedBox(height: 44, child: OutlinedButton.icon(
                onPressed: () async {
                  await widget.store.updateComplaint(c.id, appeal: Appeal(reason: c.appeal!.reason, status: 'rejected', date: c.appeal!.date, resolvedDate: DateTime.now().toIso8601String()));
                  await widget.store.addTimelineEntry(c.id, comment: 'Tuman tasdiqladi — apellyatsiya rad etildi', by: 'tuman');
                },
                icon: const Icon(Icons.cancel_rounded, size: 16),
                label: const Text('Rad', style: TextStyle(fontWeight: FontWeight.w600)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: kDanger,
                  side: BorderSide(color: kDanger.withValues(alpha: 0.4)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ))),
            ]),
          ]),
        );
      },
    );
  }

  Widget _buildAllTab(List<Complaint> tc) {
    final sorted = [...tc]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: kPad),
      itemCount: sorted.length,
      itemBuilder: (ctx, i) => ComplaintCard(
        complaint: sorted[i], showAssignee: true,
        onTap: () => setState(() => _selectedId = sorted[i].id),
      ),
    );
  }

  Widget _buildAnalyticsTab(List<Complaint> tc) {
    final now = DateTime.now();

    // Monthly data
    final monthLabels = ['Yan', 'Fev', 'Mar', 'Apr', 'May', 'Iyn', 'Iyl', 'Avg', 'Sen', 'Okt', 'Noy', 'Dek'];
    final monthlyData = <String, int>{};
    for (int i = 5; i >= 0; i--) {
      final d = DateTime(now.year, now.month - i, 1);
      final label = monthLabels[d.month - 1];
      final count = tc.where((c) {
        final dt = DateTime.tryParse(c.createdAt);
        return dt != null && dt.year == d.year && dt.month == d.month;
      }).length;
      monthlyData[label] = count;
    }

    // Category data
    final catData = <String, int>{};
    for (final c in tc) {
      catData[c.category] = (catData[c.category] ?? 0) + 1;
    }

    // Status counts
    final statusData = <String, int>{};
    for (final s in statuses) {
      final cnt = tc.where((c) => c.status == s.id).length;
      if (cnt > 0) statusData[s.id] = cnt;
    }

    // Worker load across all mahallas
    final workerData = <String, int>{};
    for (final c in tc) {
      if (c.assignedTo != null && c.assignedTo!.isNotEmpty) {
        workerData[c.assignedTo!] = (workerData[c.assignedTo!] ?? 0) + 1;
      }
    }

    // Avg resolution time
    final resolved = tc.where((c) => c.status == 'resolved').toList();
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

    final resolvedPct = tc.isNotEmpty ? (resolved.length / tc.length * 100).round() : 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(kPad),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: TrendStatCard(
                label: 'Jami murojaatlar',
                value: tc.length,
                color: kPrimary,
                icon: Icons.inbox_rounded,
              )),
              const SizedBox(width: 12),
              Expanded(child: TrendStatCard(
                label: 'Hal etildi ($resolvedPct%)',
                value: resolved.length,
                color: kSuccess,
                icon: Icons.check_circle_rounded,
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
                label: 'Rad etilgan',
                value: tc.where((c) => c.status == 'rejected').length,
                color: kDanger,
                icon: Icons.cancel_rounded,
              )),
            ],
          ),
          const SizedBox(height: 16),
          MonthlyBarChart(data: monthlyData),
          const SizedBox(height: 16),
          CategoryPieChart(data: catData),
          const SizedBox(height: 16),
          StatusDistribution(statusCounts: statusData),
          const SizedBox(height: 16),
          if (workerData.isNotEmpty) ...[
            WorkerLoadChart(workerCounts: workerData),
            const SizedBox(height: 20),
          ],
        ],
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

          if (c.appeal?.status == 'pending') ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(kPad),
              decoration: BoxDecoration(
                color: kDanger.withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(kRadius),
                border: Border.all(color: kDanger.withValues(alpha: 0.2)),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  const Icon(Icons.warning_amber_rounded, size: 18, color: kDanger),
                  const SizedBox(width: 6),
                  const Text('Apellyatsiya', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: kDanger)),
                ]),
                const SizedBox(height: 6),
                Text('"${c.appeal!.reason}"', style: const TextStyle(fontSize: 13, color: kTextSub, fontStyle: FontStyle.italic)),
                const SizedBox(height: 14),
                Row(children: [
                  Expanded(child: SizedBox(height: 48, child: ElevatedButton.icon(
                    onPressed: () async {
                      await widget.store.updateComplaint(c.id, status: 'inprogress', appeal: Appeal(reason: c.appeal!.reason, status: 'approved', date: c.appeal!.date, resolvedDate: DateTime.now().toIso8601String()));
                      await widget.store.addTimelineEntry(c.id, status: 'inprogress', comment: 'Tuman qayta ochdi (apellyatsiya)', by: 'tuman');
                      setState(() => _selectedId = null);
                    },
                    icon: const Icon(Icons.check_circle_rounded, size: 18),
                    label: const Text('Qabul — qayta ochish', style: TextStyle(fontWeight: FontWeight.w600)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kSuccess, foregroundColor: Colors.white, elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadiusSm)),
                    ),
                  ))),
                  const SizedBox(width: 8),
                  Expanded(child: SizedBox(height: 48, child: ElevatedButton.icon(
                    onPressed: () async {
                      await widget.store.updateComplaint(c.id, appeal: Appeal(reason: c.appeal!.reason, status: 'rejected', date: c.appeal!.date, resolvedDate: DateTime.now().toIso8601String()));
                      await widget.store.addTimelineEntry(c.id, comment: 'Tuman tasdiqladi — apellyatsiya rad etildi', by: 'tuman');
                      setState(() => _selectedId = null);
                    },
                    icon: const Icon(Icons.cancel_rounded, size: 18),
                    label: const Text('Rad etish', style: TextStyle(fontWeight: FontWeight.w600)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kDanger, foregroundColor: Colors.white, elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadiusSm)),
                    ),
                  ))),
                ]),
              ]),
            ),
          ],

          const SizedBox(height: 20),
        ]),
      ),
    );
  }
}
