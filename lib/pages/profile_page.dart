import 'package:flutter/material.dart';
import '../data/constants.dart';
import '../data/complaint_store.dart';
import '../data/locale_store.dart';
import '../models/complaint.dart';
import '../widgets/complaint_card.dart';
import '../widgets/status_badge.dart';
import '../widgets/timeline_widget.dart';
import 'admin_panel_page.dart';

class ProfilePage extends StatefulWidget {
  final ComplaintStore store;
  final LocaleStore localeStore;
  const ProfilePage({super.key, required this.store, required this.localeStore});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String _screen = 'main'; // main, murojaatlar, detail, settings, language
  Complaint? _selected;
  String _selectedFilter = 'all';

  String _tr(String key) => widget.localeStore.tr(key);
  String get _locale => widget.localeStore.locale;

  List<Complaint> get _filteredComplaints {
    final all = widget.store.complaints.toList();
    if (_selectedFilter == 'all') return all;
    return all.where((c) => c.status == _selectedFilter).toList();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (ctx, _) {
        return ListenableBuilder(
          listenable: widget.localeStore,
          builder: (ctx2, _) {
            switch (_screen) {
              case 'murojaatlar': return _buildMurojaatlar();
              case 'detail': return _buildDetail();
              case 'settings': return _buildSettings();
              case 'language': return _buildLanguage();
              default: return _buildMain();
            }
          },
        );
      },
    );
  }

  // ======================== MAIN PROFILE ========================
  Widget _buildMain() {
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(kPad),
          child: Column(
            children: [
              const SizedBox(height: 20),
              Container(
                width: 80, height: 80,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF6C5CE7), Color(0xFFA29BFE)]),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Icon(Icons.person_rounded, color: Colors.white, size: 44),
              ),
              const SizedBox(height: 16),
              const Text('Karimov Jasur', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: kText)),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.phone_rounded, size: 16, color: kTextSub.withValues(alpha: 0.6)),
                  const SizedBox(width: 6),
                  Text('+998 90 123 45 67', style: TextStyle(fontSize: 14, color: kTextSub.withValues(alpha: 0.8))),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.location_on_rounded, size: 16, color: kTextSub.withValues(alpha: 0.6)),
                  const SizedBox(width: 6),
                  Text('Chilonzor-9 MFY', style: TextStyle(fontSize: 14, color: kTextSub.withValues(alpha: 0.8))),
                ],
              ),
              const SizedBox(height: 28),
              _menuItem(
                icon: Icons.description_rounded,
                title: _tr('my_murojaatlar'),
                subtitle: '${widget.store.complaints.length} ${_tr('n_murojaatlar')}',
                color: kPrimary,
                onTap: () => setState(() { _screen = 'murojaatlar'; _selectedFilter = 'all'; }),
              ),
              const SizedBox(height: 12),
              _menuItem(
                icon: Icons.settings_rounded,
                title: _tr('settings'),
                subtitle: _tr('settings_sub'),
                color: const Color(0xFF636E72),
                onTap: () => setState(() => _screen = 'settings'),
              ),
              const SizedBox(height: 12),
              _menuItem(
                icon: Icons.admin_panel_settings_rounded,
                title: _tr('admin_panel'),
                subtitle: _tr('admin_sub'),
                color: kPrimary,
                onTap: () {
                  Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => AdminPanelPage(store: widget.store, localeStore: widget.localeStore),
                  ));
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _menuItem({required IconData icon, required String title, required String subtitle, required Color color, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: kCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: kBorder)),
        child: Row(children: [
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: kText)),
            const SizedBox(height: 2),
            Text(subtitle, style: const TextStyle(fontSize: 13, color: kTextSub)),
          ])),
          Icon(Icons.chevron_right_rounded, color: kTextSub.withValues(alpha: 0.4)),
        ]),
      ),
    );
  }

  // ======================== MUROJAATLAR ========================
  Widget _buildMurojaatlar() {
    final my = _filteredComplaints;
    return Scaffold(
      backgroundColor: kBg,
      appBar: _appBar(_tr('my_murojaatlar'), () => setState(() => _screen = 'main')),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(kPad, 8, kPad, 12),
          child: SizedBox(
            height: 38,
            child: ListView(scrollDirection: Axis.horizontal, children: [
              _filterChip('all', _tr('all_filter')),
              _filterChip('new', _tr('status_new')),
              _filterChip('reviewed', _tr('status_reviewed')),
              _filterChip('delegated', _tr('status_delegated')),
              _filterChip('inprogress', _tr('status_inprogress')),
              _filterChip('resolved', _tr('status_resolved')),
            ]),
          ),
        ),
        Expanded(
          child: my.isEmpty
              ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.inbox_rounded, size: 56, color: kTextSub.withValues(alpha: 0.2)),
                  const SizedBox(height: 12),
                  Text(_tr('no_murojaat'), style: TextStyle(color: kTextSub.withValues(alpha: 0.5))),
                ]))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: kPad),
                  itemCount: my.length,
                  itemBuilder: (_, i) => ComplaintCard(
                    complaint: my[i], showAssignee: true, locale: _locale,
                    onTap: () => setState(() { _selected = my[i]; _screen = 'detail'; }),
                  ),
                ),
        ),
      ]),
    );
  }

  Widget _filterChip(String id, String label) {
    final sel = _selectedFilter == id;
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = id),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: sel ? kPrimary : kCard,
          borderRadius: BorderRadius.circular(12),
          border: sel ? null : Border.all(color: kBorder),
        ),
        child: Text(label, style: TextStyle(fontSize: 13, fontWeight: sel ? FontWeight.w600 : FontWeight.w400, color: sel ? Colors.white : kTextSub)),
      ),
    );
  }

  // ======================== DETAIL ========================
  Widget _buildDetail() {
    final c = widget.store.complaints.where((x) => x.id == _selected?.id).firstOrNull ?? _selected;
    if (c == null) return const SizedBox();
    final cat = getCategoryById(c.category);

    return Scaffold(
      backgroundColor: kBg,
      appBar: _appBar(c.ticketId, () => setState(() => _screen = 'murojaatlar')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(kPad),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: kCard, borderRadius: BorderRadius.circular(kRadius), border: Border.all(color: kBorder)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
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
                  Text(cat != null ? categoryLabel(cat, _locale) : '', style: TextStyle(fontSize: 13, color: cat?.color)),
                ])),
              ]),
              const SizedBox(height: 14),
              StatusBadge(status: c.status, large: true, locale: _locale),
              const SizedBox(height: 14),
              Text(c.description, style: const TextStyle(fontSize: 14, color: kTextSub, height: 1.5)),
              const SizedBox(height: 10),
              Row(children: [
                Icon(Icons.location_on_rounded, size: 14, color: kTextSub.withValues(alpha: 0.5)),
                const SizedBox(width: 4),
                Expanded(child: Text(c.address, style: const TextStyle(fontSize: 13, color: kTextSub))),
              ]),
              const SizedBox(height: 8),
              Row(children: [
                Icon(Icons.person_rounded, size: 14, color: kTextSub.withValues(alpha: 0.5)),
                const SizedBox(width: 4),
                Text(c.citizenName, style: const TextStyle(fontSize: 13, color: kTextSub)),
              ]),
            ]),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: kCard, borderRadius: BorderRadius.circular(kRadius), border: Border.all(color: kBorder)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(_tr('process'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: kText)),
              const SizedBox(height: 16),
              TimelineWidget(timeline: c.timeline, currentStatus: c.status),
            ]),
          ),
          const SizedBox(height: 20),
        ]),
      ),
    );
  }

  // ======================== SETTINGS ========================
  Widget _buildSettings() {
    return Scaffold(
      backgroundColor: kBg,
      appBar: _appBar(_tr('settings'), () => setState(() => _screen = 'main')),
      body: Padding(
        padding: const EdgeInsets.all(kPad),
        child: Column(children: [
          _settingsItem(Icons.language_rounded, _tr('lang_label'), widget.localeStore.localeName,
            onTap: () => setState(() => _screen = 'language')),
          const SizedBox(height: 12),
          _settingsItem(Icons.notifications_rounded, _tr('notifications'), _tr('notif_enabled')),
          const SizedBox(height: 12),
          _settingsItem(Icons.info_outline_rounded, _tr('about'), 'MyMahalla v1.0'),
        ]),
      ),
    );
  }

  Widget _settingsItem(IconData icon, String title, String value, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: kCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: kBorder)),
        child: Row(children: [
          Icon(icon, color: kTextSub, size: 22),
          const SizedBox(width: 14),
          Expanded(child: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: kText))),
          Text(value, style: const TextStyle(fontSize: 13, color: kTextSub)),
          const SizedBox(width: 4),
          Icon(Icons.chevron_right_rounded, color: kTextSub.withValues(alpha: 0.4), size: 20),
        ]),
      ),
    );
  }

  // ======================== LANGUAGE PICKER ========================
  Widget _buildLanguage() {
    return Scaffold(
      backgroundColor: kBg,
      appBar: _appBar(_tr('lang_select'), () => setState(() => _screen = 'settings')),
      body: Padding(
        padding: const EdgeInsets.all(kPad),
        child: Column(children: [
          _langOption("O'zbek (Lotin)", 'uz', '🇺🇿'),
          const SizedBox(height: 12),
          _langOption('Русский', 'ru', '🇷🇺'),
          const SizedBox(height: 12),
          _langOption('Ўзбек (Кирилл)', 'uz_cyrl', '🇺🇿'),
        ]),
      ),
    );
  }

  Widget _langOption(String label, String localeId, String flag) {
    final selected = _locale == localeId;
    return GestureDetector(
      onTap: () {
        widget.localeStore.setLocale(localeId);
        setState(() {});
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? kPrimary.withValues(alpha: 0.08) : kCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: selected ? kPrimary : kBorder, width: selected ? 2 : 1),
        ),
        child: Row(children: [
          Text(flag, style: const TextStyle(fontSize: 28)),
          const SizedBox(width: 14),
          Expanded(child: Text(label, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: selected ? kPrimary : kText))),
          if (selected)
            Container(
              width: 28, height: 28,
              decoration: const BoxDecoration(color: kPrimary, shape: BoxShape.circle),
              child: const Icon(Icons.check_rounded, color: Colors.white, size: 18),
            ),
        ]),
      ),
    );
  }


  // ======================== COMMON ========================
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
}
