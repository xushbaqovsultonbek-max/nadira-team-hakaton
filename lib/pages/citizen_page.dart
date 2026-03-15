import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../data/constants.dart';
import 'xarita_page.dart';
import 'complaint_map_page.dart';
import '../data/complaint_store.dart';
import '../data/feed_store.dart';
import '../data/locale_store.dart';
import '../data/navbat_store.dart';
import '../data/hashar_store.dart';
import '../data/gamification_store.dart';
import '../data/yordam_store.dart';
import 'yordam_page.dart';
import '../models/complaint.dart';
import '../models/post.dart';
import '../widgets/status_badge.dart';
import '../widgets/star_rating.dart';
import '../widgets/timeline_widget.dart';
import '../widgets/complaint_card.dart';

class CitizenPage extends StatefulWidget {
  final ComplaintStore store;
  final FeedStore feedStore;
  final LocaleStore localeStore;
  final NavbatStore navbatStore;
  final HasharStore hasharStore;
  final GamificationStore gamStore;
  final YordamStore yordamStore;
  const CitizenPage({super.key, required this.store, required this.feedStore, required this.localeStore, required this.navbatStore, required this.hasharStore, required this.gamStore, required this.yordamStore});
  @override
  State<CitizenPage> createState() => CitizenPageState();
}

class CitizenPageState extends State<CitizenPage> {
  String _screen = 'home';
  // Form fields
  String _type = 'personal', _category = '', _title = '', _description = '', _address = '', _mahallId = '', _citizenName = '', _citizenPhone = '';
  // Search / detail
  Complaint? _selectedComplaint, _submittedComplaint;
  // Feedback
  int _feedbackStars = 0;
  bool? _feedbackSolved;
  String _feedbackComment = '', _appealReason = '';
  bool _feedbackSubmitted = false, _showAppealForm = false;
  // Feed publish
  bool _publishToFeed = true;

  String _tr(String key) => widget.localeStore.tr(key);
  String get _locale => widget.localeStore.locale;
  // Banner carousel
  final _bannerCtrl = PageController();
  int _bannerIndex = 0;
  // Hashar
  HasharEvent? _selectedHashar;
  // Navbat
  String _navbatReason = '';
  String _navbatTimeSlot = 'morning';
  // Feed screens
  String? _feedFilterType;
  Post? _selectedPost;
  final _commentCtrl = TextEditingController();
  // Media attachments
  final ImagePicker _picker = ImagePicker();
  List<_MediaItem> _mediaItems = [];
  static const _kMaxMedia = 7;
  static const _kMaxPhotos = 5;
  static const _kMaxVideos = 2;

  @override
  void initState() {
    super.initState();
    _startBannerTimer();
  }

  void _startBannerTimer() {
    Future.delayed(const Duration(seconds: 4), () {
      if (!mounted) return;
      final banners = _getBanners();
      if (banners.isEmpty) { _startBannerTimer(); return; }
      final next = (_bannerIndex + 1) % banners.length;
      if (_bannerCtrl.hasClients) {
        _bannerCtrl.animateToPage(next, duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
      }
      _startBannerTimer();
    });
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    _bannerCtrl.dispose();
    super.dispose();
  }

  void openForm() {
    setState(() { _resetForm(); _screen = 'form'; });
  }

  void openFeedNewPost() {
    setState(() => _screen = 'feedNewPost');
  }

  void _resetForm() {
    _type = 'personal'; _category = _title = _description = _address = _mahallId = _citizenName = _citizenPhone = '';
    _mediaItems = [];
    _publishToFeed = true;
  }


  Future<void> _submit() async {
    final m = mahallas.where((m) => m.id == _mahallId).firstOrNull;
    // Convert media items to MediaAttachment
    final media = <MediaAttachment>[];
    for (final item in _mediaItems) {
      media.add(MediaAttachment(path: item.dataUri, type: item.type, addedAt: DateTime.now().toIso8601String()));
    }
    final c = await widget.store.addComplaint(
      type: _type, category: _category, title: _title, description: _description,
      address: _address, mahallId: _mahallId, tumanId: m?.tumanId ?? 't1',
      citizenName: _citizenName, citizenPhone: _citizenPhone,
      media: media,
    );
    // Award points
    await widget.gamStore.addPoints('submit_complaint');
    // Publish to feed if toggled (only public complaints)
    if (_publishToFeed && _type == 'public') {
      await widget.feedStore.addPost(
        type: 'complaint',
        category: _category,
        title: _title,
        description: _description,
        authorName: _citizenName,
        authorPhone: _citizenPhone,
        mahallId: _mahallId,
      );
    }
    setState(() { _submittedComplaint = c; _screen = 'success'; _resetForm(); });
  }


  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(listenable: widget.store, builder: (ctx, _) {
      return ListenableBuilder(listenable: widget.feedStore, builder: (ctx2, _) {
        return ListenableBuilder(listenable: widget.localeStore, builder: (ctx3, _) {
          return ListenableBuilder(listenable: widget.navbatStore, builder: (ctx4, _) {
            return ListenableBuilder(listenable: widget.hasharStore, builder: (ctx5, _) {
              return ListenableBuilder(listenable: widget.gamStore, builder: (ctx6, _) {
        Widget page;
        switch (_screen) {
          case 'form': page = _buildForm(); break;
          case 'success': page = _buildSuccess(); break;
          case 'detail': page = _buildDetail(); break;
          case 'feed': page = _buildFeed(); break;
          case 'feedDetail': page = _buildFeedDetail(); break;
          case 'feedNewPost': page = _buildFeedNewPost(); break;
          case 'navbat': page = _buildNavbat(); break;
          case 'navbatForm': page = _buildNavbatForm(); break;
          case 'hashar': page = _buildHashar(); break;
          case 'hasharDetail': page = _buildHasharDetail(); break;
          case 'contacts': page = _buildContacts(); break;
          case 'yordam': page = YordamPage(store: widget.yordamStore, localeStore: widget.localeStore, onBack: () => setState(() => _screen = 'home')); break;
          case 'xarita': page = XaritaPage(onBack: () => setState(() => _screen = 'home')); break;
          case 'complaintMap': page = ComplaintMapPage(store: widget.store); break;
          case 'gam': page = _buildGam(); break;
          case 'gamTasks': page = _buildGamTasks(); break;
          case 'gamBoard': page = _buildGamBoard(); break;
          case 'gamShop': page = _buildGamShop(); break;
          default: page = _buildHome();
        }
        return page;
              });
            });
          });
        });
      });
    });
  }

  // ======================== HOME ========================
  Widget _buildHome() {
    final total = widget.store.complaints.length;
    final resolved = widget.store.complaints.where((c) => c.status == 'resolved').length;
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(kPad),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              // Header
              Row(children: [
                Container(
                  width: 48, height: 48,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFF6C5CE7), Color(0xFFA29BFE)]),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Center(child: Text('O', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800))),
                ),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('MyMahalla', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: kText)),
                  Text(_tr('citizen_voice'), style: const TextStyle(fontSize: 13, color: kTextSub)),
                ])),
                GestureDetector(
                  onTap: () => setState(() => _screen = 'gam'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFFFDCB6E), Color(0xFFF9CA24)]),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [BoxShadow(color: const Color(0xFFFDCB6E).withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 2))],
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.emoji_events_rounded, color: Colors.white, size: 16),
                      const SizedBox(width: 5),
                      Text('${widget.gamStore.balance}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Colors.white)),
                    ]),
                  ),
                ),
              ]),
              const SizedBox(height: 28),

              // E'lonlar carousel
              Builder(builder: (_) {
                final banners = _getBanners();
                if (banners.isEmpty) return const SizedBox.shrink();
                return Column(children: [
                  SizedBox(
                    height: 150,
                    child: PageView.builder(
                      controller: _bannerCtrl,
                      itemCount: banners.length,
                      onPageChanged: (i) => setState(() => _bannerIndex = i),
                      itemBuilder: (_, i) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: banners[i],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Dots
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(banners.length, (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: _bannerIndex == i ? 20 : 6, height: 6,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: _bannerIndex == i ? kPrimary : kBorder,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ))),
                ]);
              }),
              const SizedBox(height: 20),

              // Quick stats
              Row(children: [
                _statMini('$total', _tr('stat_total'), kPrimary),
                const SizedBox(width: 12),
                _statMini('$resolved', _tr('stat_resolved'), kSuccess),
                const SizedBox(width: 12),
                _statMini('${total - resolved}', _tr('stat_inprogress'), kWarning),
              ]),
              const SizedBox(height: 24),


              // === MINI APPS ===
              const Text('Mini Apps', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: kText)),
              const SizedBox(height: 12),
              LayoutBuilder(builder: (context, constraints) {
                final spacing = 10.0;
                final itemWidth = (constraints.maxWidth - spacing * 2) / 3;
                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: [
                    SizedBox(width: itemWidth, child: _miniAppTile(
                      icon: Icons.confirmation_number_rounded,
                      gradient: const [Color(0xFFE17055), Color(0xFFFF7675)],
                      title: _tr('navbat_mini'),
                      badge: '${widget.navbatStore.todayWaiting} ${_tr('navbat_person')}',
                      onTap: () => setState(() => _screen = 'navbat'),
                    )),
                    Builder(builder: (_) {
                      final next = widget.hasharStore.nextEvent;
                      final badge = next != null ? '${next.participants.length} ${_tr('hashar_people')}' : null;
                      return SizedBox(width: itemWidth, child: _miniAppTile(
                        icon: Icons.nature_people_rounded,
                        gradient: const [Color(0xFF00B894), Color(0xFF55EFC4)],
                        title: _tr('hashar'),
                        badge: badge,
                        onTap: () => setState(() => _screen = 'hashar'),
                      ));
                    }),
                    SizedBox(width: itemWidth, child: _miniAppTile(
                      icon: Icons.emoji_events_rounded,
                      gradient: const [Color(0xFFFDCB6E), Color(0xFFF9CA24)],
                      title: _tr('gam'),
                      badge: '${widget.gamStore.balance} ${_tr('ball')}',
                      onTap: () => setState(() => _screen = 'gam'),
                    )),
                    SizedBox(width: itemWidth, child: _miniAppTile(
                      icon: Icons.volunteer_activism_rounded,
                      gradient: const [Color(0xFFEF4444), Color(0xFFF97316)],
                      title: _tr('nav_yordam'),
                      onTap: () => setState(() => _screen = 'yordam'),
                    )),
                    SizedBox(width: itemWidth, child: _miniAppTile(
                      icon: Icons.map_rounded,
                      gradient: const [Color(0xFF0984E3), Color(0xFF74B9FF)],
                      title: 'Xarita',
                      onTap: () => setState(() => _screen = 'xarita'),
                    )),
                    SizedBox(width: itemWidth, child: _miniAppTile(
                      icon: Icons.pin_drop_rounded,
                      gradient: const [Color(0xFFE17055), Color(0xFFFF7675)],
                      title: 'Murojaat xaritasi',
                      onTap: () => setState(() => _screen = 'complaintMap'),
                    )),
                  ],
                );
              }),
              const SizedBox(height: 24),

              // === IJTIMOIY LENTA ===
              Row(
                children: [
                  Text(_tr('social_feed'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: kText)),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => setState(() { _feedFilterType = null; _screen = 'feed'; }),
                    child: Text(_tr('see_all'), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: kPrimary)),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Show latest 3 posts
              ...widget.feedStore.posts.take(3).map((post) => _buildFeedCard(post)),

              if (widget.feedStore.posts.isEmpty)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(color: kCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: kBorder)),
                  child: Center(child: Text(_tr('no_posts'), style: const TextStyle(color: kTextSub))),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statMini(String val, String label, Color c) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(color: kCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: kBorder)),
      child: Column(children: [
        Text(val, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: c)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 11, color: kTextSub)),
      ]),
    ),
  );


  // ======================== FORM (single page) ========================
  Widget _buildForm() {
    final ok = _category.isNotEmpty && _mahallId.isNotEmpty && _title.isNotEmpty && _description.length >= 20 && _citizenName.isNotEmpty && _citizenPhone.isNotEmpty;
    return Scaffold(
      backgroundColor: kBg,
      appBar: _appBar(_tr('form_title'), () => setState(() => _screen = 'home')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(kPad),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // === Type selector ===
          Text(_tr('form_type'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: kText)),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: _typeChip('personal', Icons.person_rounded, _tr('type_personal'))),
            const SizedBox(width: 10),
            Expanded(child: _typeChip('public', Icons.groups_rounded, _tr('type_public'))),
          ]),
          const SizedBox(height: 24),

          // === Category dropdown ===
          _field("${_tr('cat_label')} *", child: DropdownButtonFormField<String>(
            value: _category.isEmpty ? null : _category, decoration: _dec(_tr('select')),
            items: categories.map((cat) => DropdownMenuItem(value: cat.id, child: Row(children: [
              Text(cat.icon, style: const TextStyle(fontSize: 18)),
              const SizedBox(width: 10),
              Text(cat.uz),
            ]))).toList(),
            onChanged: (v) => setState(() => _category = v ?? ''),
          )),

          // === Details ===
          Text(_tr('details'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: kText)),
          const SizedBox(height: 12),
          _field("${_tr('field_mahalla')} *", child: DropdownButtonFormField<String>(
            value: _mahallId.isEmpty ? null : _mahallId, decoration: _dec(_tr('select')),
            items: mahallas.map((m) => DropdownMenuItem(value: m.id, child: Text(m.name))).toList(),
            onChanged: (v) => setState(() => _mahallId = v ?? ''),
          )),
          _field("${_tr('field_title')} *", child: TextField(decoration: _dec(_tr('field_title_hint')), onChanged: (v) => setState(() => _title = v))),
          _field("${_tr('field_desc')} *", child: TextField(decoration: _dec(_tr('field_desc_hint')), maxLines: 3, onChanged: (v) => setState(() => _description = v))),
          _field(_tr('field_address'), child: TextField(decoration: _dec(_tr('field_address_hint')), onChanged: (v) => _address = v)),

          // === Media attachments ===
          _field(_tr('field_evidence'), child: _buildMediaPicker()),

          _field("${_tr('field_name')} *", child: TextField(decoration: _dec(_tr('field_name_hint')), onChanged: (v) => setState(() => _citizenName = v))),
          _field("${_tr('field_phone')} *", child: TextField(decoration: _dec("+998..."), keyboardType: TextInputType.phone, onChanged: (v) => setState(() => _citizenPhone = v))),
          const SizedBox(height: 12),

          // === Publish to feed toggle (only for public complaints) ===
          if (_type == 'public')
            GestureDetector(
              onTap: () => setState(() => _publishToFeed = !_publishToFeed),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: _publishToFeed ? kPrimary.withValues(alpha: 0.08) : kCard,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _publishToFeed ? kPrimary.withValues(alpha: 0.3) : kBorder),
                ),
                child: Row(
                  children: [
                    Icon(Icons.forum_rounded, size: 20, color: _publishToFeed ? kPrimary : kTextSub),
                    const SizedBox(width: 10),
                    Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_tr('publish_feed'), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: _publishToFeed ? kPrimary : kText)),
                        Text(_tr('publish_feed_sub'), style: TextStyle(fontSize: 11, color: _publishToFeed ? kPrimary.withValues(alpha: 0.7) : kTextSub)),
                      ],
                    )),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 44, height: 26,
                      decoration: BoxDecoration(
                        color: _publishToFeed ? kPrimary : kBorder,
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: AnimatedAlign(
                        duration: const Duration(milliseconds: 200),
                        alignment: _publishToFeed ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          width: 22, height: 22,
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 20),

          // === Submit ===
          SizedBox(width: double.infinity, height: 56, child: ElevatedButton(
            onPressed: ok ? _submit : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: kPrimary, foregroundColor: Colors.white, elevation: 0,
              disabledBackgroundColor: kBorder,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.send_rounded, size: 20),
              const SizedBox(width: 8),
              Text(_tr('btn_submit'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            ]),
          )),
          const SizedBox(height: 32),
        ]),
      ),
    );
  }

  Widget _typeChip(String id, IconData icon, String label) {
    final sel = _type == id;
    return GestureDetector(
      onTap: () => setState(() => _type = id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: sel ? kPrimary.withValues(alpha: 0.1) : kCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: sel ? kPrimary : kBorder, width: sel ? 2 : 1),
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, size: 20, color: sel ? kPrimary : kTextSub),
          const SizedBox(width: 8),
          Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: sel ? kPrimary : kTextSub)),
        ]),
      ),
    );
  }

  Widget _field(String label, {required Widget child}) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: kText)),
      const SizedBox(height: 6),
      child,
    ]),
  );

  InputDecoration _dec(String hint) => InputDecoration(
    hintText: hint, hintStyle: TextStyle(color: kTextSub.withValues(alpha: 0.4)),
    filled: true, fillColor: kCard,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: kBorder)),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: kBorder)),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: kPrimary, width: 2)),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
  );

  // ======================== SUCCESS ========================
  Widget _buildSuccess() {
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Container(
                width: 80, height: 80,
                decoration: BoxDecoration(color: kSuccess.withValues(alpha: 0.1), shape: BoxShape.circle),
                child: const Icon(Icons.check_circle_rounded, size: 48, color: kSuccess),
              ),
              const SizedBox(height: 24),
              Text(_tr('accepted'), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: kText)),
              const SizedBox(height: 8),
              Text(_tr('your_number'), style: const TextStyle(color: kTextSub)),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                decoration: BoxDecoration(color: kPrimaryLight, borderRadius: BorderRadius.circular(16), border: Border.all(color: kPrimary.withValues(alpha: 0.2))),
                child: Text(_submittedComplaint?.ticketId ?? '', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: kPrimary, letterSpacing: 1)),
              ),
              const SizedBox(height: 28),
              Row(children: [
                Expanded(child: OutlinedButton.icon(
                  onPressed: () { Clipboard.setData(ClipboardData(text: _submittedComplaint?.ticketId ?? '')); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_tr('copied')), backgroundColor: kSuccess)); },
                  icon: const Icon(Icons.copy_rounded, size: 18), label: Text(_tr('copy')),
                  style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), side: const BorderSide(color: kBorder)),
                )),
                const SizedBox(width: 12),
                Expanded(child: ElevatedButton(
                  onPressed: () {
                    final r = widget.store.findByTicketOrPhone(_submittedComplaint?.ticketId ?? '');
                    setState(() {
                      if (r.isNotEmpty) {
                        _selectedComplaint = r[0]; _feedbackStars = 0; _feedbackSolved = null;
                        _feedbackSubmitted = false; _showAppealForm = false; _screen = 'detail';
                      } else { _screen = 'home'; }
                    });
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: kPrimary, foregroundColor: Colors.white, elevation: 0, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                  child: Text(_tr('track'), style: const TextStyle(fontWeight: FontWeight.w600)),
                )),
              ]),
              const SizedBox(height: 12),
              TextButton(onPressed: () => setState(() => _screen = 'home'), child: Text(_tr('home_page'), style: const TextStyle(color: kTextSub))),
            ]),
          ),
        ),
      ),
    );
  }


  // ======================== DETAIL ========================
  Widget _buildDetail() {
    final c = widget.store.complaints.where((x) => x.id == _selectedComplaint?.id).firstOrNull ?? _selectedComplaint;
    if (c == null) return const SizedBox();
    final cat = getCategoryById(c.category);
    return Scaffold(
      backgroundColor: kBg,
      appBar: _appBar(c.ticketId, () => setState(() => _screen = 'home')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(kPad),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Header card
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
                  Text(cat?.uz ?? '', style: TextStyle(fontSize: 13, color: cat?.color)),
                ])),
              ]),
              const SizedBox(height: 16),
              Row(children: [StatusBadge(status: c.status, large: true, locale: _locale), const SizedBox(width: 8),
                Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: c.type == 'public' ? const Color(0xFFE8F4FD) : kPrimaryLight, borderRadius: BorderRadius.circular(10)),
                  child: Text(c.type == 'public' ? 'Jamoat' : 'Shaxsiy', style: TextStyle(fontSize: 12, color: c.type == 'public' ? const Color(0xFF0984E3) : kPrimary))),
              ]),
              const SizedBox(height: 16),
              Text(c.description, style: const TextStyle(fontSize: 14, color: kTextSub, height: 1.5)),
              // Media gallery
              if (c.media.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text("Dalillar", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: kText)),
                const SizedBox(height: 8),
                SizedBox(
                  height: 100,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: c.media.length,
                    itemBuilder: (_, i) => _mediaDetailThumb(c.media[i], c.media, i),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              _detailRow(Icons.location_on_rounded, c.address),
              const SizedBox(height: 6),
              _detailRow(Icons.person_rounded, c.citizenName),
            ]),
          ),
          const SizedBox(height: 16),

          // Timeline
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: kCard, borderRadius: BorderRadius.circular(kRadius), border: Border.all(color: kBorder)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Jarayon', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: kText)),
              const SizedBox(height: 16),
              TimelineWidget(timeline: c.timeline, currentStatus: c.status),
            ]),
          ),

          // Feedback
          if (c.status == 'resolved' && c.feedback == null && !_feedbackSubmitted)
            _buildFeedbackCard(c),

          if ((c.feedback != null || _feedbackSubmitted) && !_showAppealForm)
            _buildFeedbackDisplay(c),

          if (_showAppealForm && c.appeal == null)
            _buildAppealCard(c),

          if (c.appeal != null)
            _buildAppealDisplay(c),

          const SizedBox(height: 20),
        ]),
      ),
    );
  }

  Widget _detailRow(IconData icon, String text) => Row(children: [
    Icon(icon, size: 16, color: kTextSub.withValues(alpha: 0.5)),
    const SizedBox(width: 6),
    Text(text, style: const TextStyle(fontSize: 13, color: kTextSub)),
  ]);

  Widget _buildFeedbackCard(Complaint c) => Container(
    margin: const EdgeInsets.only(top: 16),
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(color: kCard, borderRadius: BorderRadius.circular(kRadius), border: Border.all(color: kBorder)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Baholash', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: kText)),
      const SizedBox(height: 12),
      const Text("Muammo hal etildimi?", style: TextStyle(color: kTextSub)),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: _choiceBtn(true, 'Ha', kSuccess)),
        const SizedBox(width: 10),
        Expanded(child: _choiceBtn(false, "Yo'q", kDanger)),
      ]),
      if (_feedbackSolved != null) ...[
        const SizedBox(height: 16),
        StarRating(value: _feedbackStars, size: 36, onChanged: (v) => setState(() => _feedbackStars = v)),
        const SizedBox(height: 12),
        TextField(decoration: _dec("Izoh..."), maxLines: 2, onChanged: (v) => _feedbackComment = v),
        const SizedBox(height: 12),
        SizedBox(width: double.infinity, child: ElevatedButton(
          onPressed: _feedbackStars > 0 ? () async {
            await widget.store.submitFeedback(c.id, stars: _feedbackStars, solved: _feedbackSolved!, comment: _feedbackComment);
            setState(() { _feedbackSubmitted = true; if (_feedbackSolved == false) _showAppealForm = true; });
          } : null,
          style: ElevatedButton.styleFrom(backgroundColor: kPrimary, foregroundColor: Colors.white, elevation: 0, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
          child: const Text('Yuborish', style: TextStyle(fontWeight: FontWeight.w600)),
        )),
      ],
    ]),
  );

  Widget _choiceBtn(bool val, String text, Color c) {
    final sel = _feedbackSolved == val;
    return GestureDetector(
      onTap: () => setState(() => _feedbackSolved = val),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), color: sel ? c.withValues(alpha: 0.1) : kBg, border: Border.all(color: sel ? c : kBorder, width: sel ? 2 : 1)),
        child: Center(child: Text(text, style: TextStyle(fontWeight: FontWeight.w600, color: sel ? c : kTextSub))),
      ),
    );
  }

  Widget _buildFeedbackDisplay(Complaint c) => Container(
    margin: const EdgeInsets.only(top: 16),
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(color: kCard, borderRadius: BorderRadius.circular(kRadius), border: Border.all(color: kBorder)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Baho', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: kText)),
      const SizedBox(height: 8),
      StarRating(value: c.feedback?.stars ?? _feedbackStars, size: 24),
      if ((c.feedback?.comment ?? _feedbackComment).isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: Text('"${c.feedback?.comment ?? _feedbackComment}"', style: const TextStyle(fontSize: 13, color: kTextSub, fontStyle: FontStyle.italic))),
    ]),
  );

  Widget _buildAppealCard(Complaint c) => Container(
    margin: const EdgeInsets.only(top: 16),
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(color: kDanger.withValues(alpha: 0.04), borderRadius: BorderRadius.circular(kRadius), border: Border.all(color: kDanger.withValues(alpha: 0.2))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text("Apellyatsiya", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: kDanger)),
      const SizedBox(height: 12),
      TextField(decoration: _dec("Sababni yozing..."), maxLines: 3, onChanged: (v) => _appealReason = v),
      const SizedBox(height: 12),
      SizedBox(width: double.infinity, child: ElevatedButton(
        onPressed: _appealReason.length >= 10 ? () async { await widget.store.submitAppeal(c.id, _appealReason); setState(() => _showAppealForm = false); } : null,
        style: ElevatedButton.styleFrom(backgroundColor: kDanger, foregroundColor: Colors.white, elevation: 0, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
        child: const Text('Apellyatsiya yuborish', style: TextStyle(fontWeight: FontWeight.w600)),
      )),
    ]),
  );

  Widget _buildAppealDisplay(Complaint c) => Container(
    margin: const EdgeInsets.only(top: 16),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: kDanger.withValues(alpha: 0.04), borderRadius: BorderRadius.circular(kRadius), border: Border.all(color: kDanger.withValues(alpha: 0.2))),
    child: Row(children: [
      const Icon(Icons.warning_amber_rounded, color: kDanger, size: 20),
      const SizedBox(width: 8),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Apellyatsiya: ${c.appeal!.status == 'pending' ? "Ko'rilmoqda" : c.appeal!.status == 'approved' ? 'Qabul qilindi' : 'Rad etildi'}',
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: kDanger)),
        Text('"${c.appeal!.reason}"', style: const TextStyle(fontSize: 12, color: kTextSub)),
      ])),
    ]),
  );

  // ======================== PUBLIC ========================

  Widget _chip(String t, bool sel, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(color: sel ? kPrimary : kCard, borderRadius: BorderRadius.circular(12), border: sel ? null : Border.all(color: kBorder)),
      child: Text(t, style: TextStyle(fontSize: 13, fontWeight: sel ? FontWeight.w600 : FontWeight.w400, color: sel ? Colors.white : kTextSub)),
    ),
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

  // ======================== MEDIA PICKER ========================

  Widget _buildMediaPicker() {
    final photoCount = _mediaItems.where((m) => m.type == 'photo').length;
    final videoCount = _mediaItems.where((m) => m.type == 'video').length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_mediaItems.isNotEmpty)
          Wrap(
            spacing: 8, runSpacing: 8,
            children: [
              ..._mediaItems.asMap().entries.map((e) => _mediaThumbnail(e.key, e.value)),
              if (_mediaItems.length < _kMaxMedia) _addMediaBtn(),
            ],
          )
        else
          _addMediaBtn(),
        const SizedBox(height: 8),
        Text(
          '${_mediaItems.length}/$_kMaxMedia fayl  (rasm: $photoCount/$_kMaxPhotos, video: $videoCount/$_kMaxVideos)',
          style: TextStyle(fontSize: 12, color: kTextSub.withValues(alpha: 0.6)),
        ),
      ],
    );
  }

  Widget _addMediaBtn() {
    return GestureDetector(
      onTap: _showMediaSheet,
      child: Container(
        width: 80, height: 80,
        decoration: BoxDecoration(
          color: kPrimaryLight,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: kPrimary.withValues(alpha: 0.3), style: BorderStyle.solid),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_a_photo_rounded, color: kPrimary, size: 24),
            SizedBox(height: 4),
            Text("Qo'shish", style: TextStyle(fontSize: 10, color: kPrimary, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  Widget _mediaThumbnail(int index, _MediaItem item) {
    return Stack(
      children: [
        GestureDetector(
          onTap: () => _showMediaPreview(item),
          child: Container(
            width: 80, height: 80,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: kBorder),
            ),
            clipBehavior: Clip.antiAlias,
            child: item.bytes != null
                ? Image.memory(item.bytes!, fit: BoxFit.cover, width: 80, height: 80)
                : Container(
                    color: kBg,
                    child: Icon(item.type == 'video' ? Icons.videocam : Icons.image, color: kTextSub, size: 32),
                  ),
          ),
        ),
        // Video overlay
        if (item.type == 'video')
          Positioned(
            bottom: 4, left: 4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.6), borderRadius: BorderRadius.circular(6)),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.play_arrow, color: Colors.white, size: 12),
                  Text('Video', style: TextStyle(color: Colors.white, fontSize: 9)),
                ],
              ),
            ),
          ),
        // Delete button
        Positioned(
          top: 0, right: 0,
          child: GestureDetector(
            onTap: () => setState(() => _mediaItems.removeAt(index)),
            child: Container(
              width: 22, height: 22,
              decoration: const BoxDecoration(color: kDanger, shape: BoxShape.circle),
              child: const Icon(Icons.close, color: Colors.white, size: 14),
            ),
          ),
        ),
      ],
    );
  }

  void _showMediaSheet() {
    final photoCount = _mediaItems.where((m) => m.type == 'photo').length;
    final videoCount = _mediaItems.where((m) => m.type == 'video').length;
    final canPhoto = photoCount < _kMaxPhotos && _mediaItems.length < _kMaxMedia;
    final canVideo = videoCount < _kMaxVideos && _mediaItems.length < _kMaxMedia;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 40, height: 4, decoration: BoxDecoration(color: kBorder, borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 12),
              const Text("Dalil qo'shish", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: kText)),
              const SizedBox(height: 12),
              if (canPhoto) ...[
                _sheetOption(Icons.camera_alt_rounded, 'Rasm olish', 'Сделать фото', () { Navigator.pop(ctx); _takePhoto(); }),
                _sheetOption(Icons.photo_library_rounded, 'Galereyadan tanlash', 'Фото из галереи', () { Navigator.pop(ctx); _pickPhoto(); }),
              ],
              if (canVideo) ...[
                _sheetOption(Icons.videocam_rounded, 'Video yozish', 'Записать видео', () { Navigator.pop(ctx); _recordVideo(); }),
                _sheetOption(Icons.video_library_rounded, 'Videoni tanlash', 'Видео из галереи', () { Navigator.pop(ctx); _pickVideo(); }),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _sheetOption(IconData icon, String title, String sub, VoidCallback onTap) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 44, height: 44,
        decoration: BoxDecoration(color: kPrimaryLight, borderRadius: BorderRadius.circular(12)),
        child: Icon(icon, color: kPrimary, size: 22),
      ),
      title: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: kText)),
      subtitle: Text(sub, style: const TextStyle(fontSize: 12, color: kTextSub)),
      trailing: const Icon(Icons.chevron_right, color: kTextSub),
      contentPadding: EdgeInsets.zero,
    );
  }

  Future<void> _takePhoto() async {
    final file = await _picker.pickImage(source: ImageSource.camera, maxWidth: 1280, maxHeight: 1280, imageQuality: 85);
    if (file != null) await _addMediaFile(file, 'photo');
  }

  Future<void> _pickPhoto() async {
    final file = await _picker.pickImage(source: ImageSource.gallery, maxWidth: 1280, maxHeight: 1280, imageQuality: 85);
    if (file != null) await _addMediaFile(file, 'photo');
  }

  Future<void> _recordVideo() async {
    final file = await _picker.pickVideo(source: ImageSource.camera, maxDuration: const Duration(seconds: 30));
    if (file != null) await _addMediaFile(file, 'video');
  }

  Future<void> _pickVideo() async {
    final file = await _picker.pickVideo(source: ImageSource.gallery);
    if (file != null) await _addMediaFile(file, 'video');
  }

  Future<void> _addMediaFile(XFile file, String type) async {
    final bytes = await file.readAsBytes();
    final base64Str = base64Encode(bytes);
    final mime = type == 'video' ? 'video/mp4' : 'image/jpeg';
    final dataUri = 'data:$mime;base64,$base64Str';
    setState(() {
      _mediaItems.add(_MediaItem(type: type, dataUri: dataUri, bytes: type == 'photo' ? bytes : null, name: file.name));
    });
  }

  void _showMediaPreview(_MediaItem item) {
    if (item.type == 'photo' && item.bytes != null) {
      showDialog(
        context: context,
        builder: (ctx) => Dialog(
          backgroundColor: Colors.black,
          insetPadding: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Stack(
            children: [
              InteractiveViewer(
                child: Image.memory(item.bytes!, fit: BoxFit.contain),
              ),
              Positioned(
                top: 8, right: 8,
                child: IconButton(
                  onPressed: () => Navigator.pop(ctx),
                  icon: const Icon(Icons.close, color: Colors.white, size: 28),
                ),
              ),
            ],
          ),
        ),
      );
    }
  }

  Widget _mediaDetailThumb(MediaAttachment media, List<MediaAttachment> allMedia, int index) {
    Widget content;
    if (media.isPhoto && media.path.startsWith('data:')) {
      final b64 = media.path.split(',').last;
      final bytes = base64Decode(b64);
      content = GestureDetector(
        onTap: () => _showFullImage(bytes),
        child: Image.memory(Uint8List.fromList(bytes), fit: BoxFit.cover, width: 100, height: 100),
      );
    } else if (media.isVideo) {
      content = Container(
        width: 100, height: 100, color: const Color(0xFF2D3436),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.play_circle_fill, color: Colors.white, size: 36),
            SizedBox(height: 4),
            Text('Video', style: TextStyle(color: Colors.white, fontSize: 11)),
          ],
        ),
      );
    } else {
      content = Container(
        width: 100, height: 100, color: kBg,
        child: const Icon(Icons.image, color: kTextSub, size: 36),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: content,
      ),
    );
  }

  void _showFullImage(Uint8List bytes) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Stack(
          children: [
            InteractiveViewer(child: Image.memory(bytes, fit: BoxFit.contain)),
            Positioned(top: 8, right: 8, child: IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close, color: Colors.white, size: 28))),
          ],
        ),
      ),
    );
  }
  // ======================== BANNERS ========================
  List<Widget> _getBanners() {
    final banners = <Widget>[];

    // Upcoming hashar banner
    final nextHashar = widget.hasharStore.nextEvent;
    if (nextHashar != null) {
      final daysLeft = DateTime.parse(nextHashar.date).difference(DateTime.now()).inDays;
      final timeText = daysLeft <= 0 ? _tr('hashar_today_event') : daysLeft == 1 ? _tr('hashar_tomorrow') : '$daysLeft ${_tr('hashar_days_left')}';
      banners.add(_bannerCard(
        gradient: const [Color(0xFF00B894), Color(0xFF55EFC4)],
        icon: Icons.nature_people_rounded,
        title: nextHashar.title,
        subtitle: '$timeText  •  ${nextHashar.participants.length} ${_tr('hashar_people')}',
        onTap: () => setState(() => _screen = 'hashar'),
      ));
    }

    // Navbat banner
    final myTicket = widget.navbatStore.getMyTicket('+998901234567');
    if (myTicket != null) {
      final pos = widget.navbatStore.getPosition(myTicket);
      banners.add(_bannerCard(
        gradient: const [Color(0xFFE17055), Color(0xFFFF7675)],
        icon: Icons.confirmation_number_rounded,
        title: '${_tr('navbat_my')}: #${myTicket.number}',
        subtitle: '${_tr('navbat_position')}: ${pos - 1}  •  ~${(pos - 1) * 15} ${_tr('navbat_minutes')}',
        onTap: () => setState(() => _screen = 'navbat'),
      ));
    }

    // Static mahalla announcements
    banners.addAll([
      _bannerCard(
        gradient: const [Color(0xFF6C5CE7), Color(0xFFA29BFE)],
        icon: Icons.campaign_rounded,
        title: "Chilonzor-9 MFY",
        subtitle: _tr('citizen_voice'),
        onTap: null,
      ),
      _bannerCard(
        gradient: const [Color(0xFF0984E3), Color(0xFF74B9FF)],
        icon: Icons.water_drop_rounded,
        title: _locale == 'ru' ? "Отключение воды 20 марта" : _locale == 'uz_cyrl' ? "20 мартда сув ўчирилади" : "20 martda suv o'chiriladi",
        subtitle: _locale == 'ru' ? "9:00-17:00 — профилактика" : _locale == 'uz_cyrl' ? "9:00-17:00 — профилактика" : "9:00-17:00 — profilaktika",
        onTap: null,
      ),
      _bannerCard(
        gradient: const [Color(0xFFE84393), Color(0xFFFD79A8)],
        icon: Icons.celebration_rounded,
        title: _locale == 'ru' ? "Навруз байрами — 21 марта!" : _locale == 'uz_cyrl' ? "Наврўз байрами — 21 март!" : "Navro'z bayrami — 21 mart!",
        subtitle: _locale == 'ru' ? "Праздник в парке, все приглашены" : _locale == 'uz_cyrl' ? "Паркда байрам, ҳамма таклиф" : "Parkda bayram, hamma taklif",
        onTap: null,
      ),
    ]);

    return banners;
  }

  Widget _bannerCard({required List<Color> gradient, required IconData icon, required String title, required String subtitle, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: gradient, begin: Alignment.topLeft, end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(kRadius),
          boxShadow: [BoxShadow(color: gradient[0].withValues(alpha: 0.3), blurRadius: 16, offset: const Offset(0, 6))],
        ),
        child: Row(children: [
          Container(
            width: 50, height: 50,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: Colors.white, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white, height: 1.2), maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.85)), maxLines: 1, overflow: TextOverflow.ellipsis),
          ])),
          if (onTap != null)
            Icon(Icons.arrow_forward_rounded, color: Colors.white.withValues(alpha: 0.7), size: 22),
        ]),
      ),
    );
  }

  // ======================== MINI APP TILE ========================
  Widget _miniAppTile({required IconData icon, required List<Color> gradient, required String title, String? badge, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: kCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: kBorder),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: gradient),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [BoxShadow(color: gradient[0].withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 3))],
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
          const SizedBox(height: 6),
          Text(title, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: kText), textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
          if (badge != null) ...[
            const SizedBox(height: 3),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(color: gradient[0].withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
              child: Text(badge, style: TextStyle(fontSize: 9, fontWeight: FontWeight.w600, color: gradient[0])),
            ),
          ],
        ]),
      ),
    );
  }

  // ======================== XARITA (MAP) ========================
  // Xarita is now handled by XaritaPage widget

  // ======================== CONTACTS ========================
  Widget _buildContacts() {
    final members = [
      _ContactMember(
        name: 'Karimov Abdullo',
        role: _locale == 'ru' ? 'Председатель махалли' : _locale == 'uz_cyrl' ? 'Маҳалла Раиси' : 'Mahalla Raisi',
        phone: '+998 71 123 45 67',
        emoji: '👑',
        color: const Color(0xFF6C5CE7),
        schedule: _locale == 'ru' ? 'Пн-Пт, 9:00-17:00' : _locale == 'uz_cyrl' ? 'Ду-Жу, 9:00-17:00' : 'Du-Ju, 9:00-17:00',
        canQueue: true,
      ),
      _ContactMember(
        name: 'Toshmatov Baxtiyor',
        role: _locale == 'ru' ? 'Помощник хокима' : _locale == 'uz_cyrl' ? 'Ёрдамчи Ҳоким' : 'Yordamchi Xokim',
        phone: '+998 71 234 56 78',
        emoji: '🏛️',
        color: const Color(0xFF0984E3),
        schedule: _locale == 'ru' ? 'Вт, Чт, 10:00-16:00' : _locale == 'uz_cyrl' ? 'Се, Па, 10:00-16:00' : 'Se, Pa, 10:00-16:00',
        canQueue: true,
      ),
      _ContactMember(
        name: 'Aliyev Sardor',
        role: _locale == 'ru' ? 'Лидер молодёжи' : _locale == 'uz_cyrl' ? 'Ёшлар Етакчиси' : 'Yoshlar Yetakchisi',
        phone: '+998 90 345 67 89',
        emoji: '👦',
        color: const Color(0xFF00B894),
        schedule: _locale == 'ru' ? 'Пн-Сб, 9:00-18:00' : _locale == 'uz_cyrl' ? 'Ду-Ша, 9:00-18:00' : 'Du-Sha, 9:00-18:00',
        canQueue: false,
      ),
      _ContactMember(
        name: 'Rahimova Maftuna',
        role: _locale == 'ru' ? 'Женский актив' : _locale == 'uz_cyrl' ? 'Аёллар Фаоли' : 'Ayollar Faoli',
        phone: '+998 90 456 78 90',
        emoji: '👩',
        color: const Color(0xFFE84393),
        schedule: _locale == 'ru' ? 'Пн, Ср, Пт, 10:00-15:00' : _locale == 'uz_cyrl' ? 'Ду, Чо, Жу, 10:00-15:00' : 'Du, Cho, Ju, 10:00-15:00',
        canQueue: false,
      ),
      _ContactMember(
        name: 'Nazarov Rustam',
        role: _locale == 'ru' ? 'Инспектор профилактики' : _locale == 'uz_cyrl' ? 'Профилактика Инспект' : 'Profilaktika Inspektori',
        phone: '+998 71 567 89 01',
        emoji: '🚔',
        color: const Color(0xFFE17055),
        schedule: _locale == 'ru' ? 'Пн-Пт, 9:00-17:00' : _locale == 'uz_cyrl' ? 'Ду-Жу, 9:00-17:00' : 'Du-Ju, 9:00-17:00',
        canQueue: false,
      ),
      _ContactMember(
        name: 'Yusupov Bekzod',
        role: _locale == 'ru' ? 'Соц. работник' : _locale == 'uz_cyrl' ? 'Ижтимоий Ходим' : 'Ijtimoiy Xodim',
        phone: '+998 90 678 90 12',
        emoji: '❤️',
        color: const Color(0xFFFF7675),
        schedule: _locale == 'ru' ? 'Пн-Пт, 9:00-16:00' : _locale == 'uz_cyrl' ? 'Ду-Жу, 9:00-16:00' : 'Du-Ju, 9:00-16:00',
        canQueue: true,
      ),
      _ContactMember(
        name: 'Ismoilov Otabek',
        role: _locale == 'ru' ? 'Налоговый работник' : _locale == 'uz_cyrl' ? 'Солиқ Ходими' : 'Soliq Xodimi',
        phone: '+998 71 789 01 23',
        emoji: '💰',
        color: const Color(0xFFFDCB6E),
        schedule: _locale == 'ru' ? 'Ср, Пт, 10:00-15:00' : _locale == 'uz_cyrl' ? 'Чо, Жу, 10:00-15:00' : 'Cho, Ju, 10:00-15:00',
        canQueue: false,
      ),
    ];

    return Scaffold(
      backgroundColor: kBg,
      appBar: _appBar(_tr('contacts'), () => setState(() => _screen = 'home')),
      body: ListView(
        padding: const EdgeInsets.all(kPad),
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF0984E3), Color(0xFF74B9FF)]),
              borderRadius: BorderRadius.circular(kRadius),
            ),
            child: Row(children: [
              Container(
                width: 50, height: 50,
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(16)),
                child: const Icon(Icons.groups_rounded, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(_tr('contacts_sub'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
                Text('Chilonzor-9 MFY', style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.8))),
              ])),
            ]),
          ),
          const SizedBox(height: 16),

          ...members.map((m) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: kCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: kBorder)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(color: m.color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
                  child: Center(child: Text(m.emoji, style: const TextStyle(fontSize: 22))),
                ),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(m.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: kText)),
                  Text(m.role, style: TextStyle(fontSize: 12, color: m.color, fontWeight: FontWeight.w500)),
                ])),
              ]),
              const SizedBox(height: 10),
              // Schedule
              Row(children: [
                Icon(Icons.schedule_rounded, size: 14, color: kTextSub.withValues(alpha: 0.6)),
                const SizedBox(width: 6),
                Text('${_tr('contacts_schedule')}: ${m.schedule}', style: const TextStyle(fontSize: 11, color: kTextSub)),
              ]),
              const SizedBox(height: 10),
              // Action buttons
              Row(children: [
                // Call button
                Expanded(child: GestureDetector(
                  onTap: () {
                    // Show phone number
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text('📞 ${m.phone}'),
                      backgroundColor: m.color, behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ));
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(color: m.color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
                    child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(Icons.phone_rounded, size: 16, color: m.color),
                      const SizedBox(width: 6),
                      Text(_tr('contacts_call'), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: m.color)),
                    ]),
                  ),
                )),
                if (m.canQueue) ...[
                  const SizedBox(width: 8),
                  // Queue button
                  Expanded(child: GestureDetector(
                    onTap: () => setState(() { _navbatReason = 'consultation'; _navbatTimeSlot = 'morning'; _screen = 'navbatForm'; }),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(color: const Color(0xFFE17055).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
                      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        const Icon(Icons.confirmation_number_rounded, size: 16, color: Color(0xFFE17055)),
                        const SizedBox(width: 6),
                        Text(_tr('contacts_queue'), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFFE17055))),
                      ]),
                    ),
                  )),
                ],
              ]),
            ]),
          )),
        ],
      ),
    );
  }

  // ======================== GAMIFICATION HUB ========================
  Widget _buildGam() {
    final gam = widget.gamStore;
    return Scaffold(
      backgroundColor: kBg,
      appBar: _appBar(_tr('gam'), () => setState(() => _screen = 'home')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(kPad),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Balance card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFFFDCB6E), Color(0xFFF9CA24)], begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(kRadius),
              boxShadow: [BoxShadow(color: const Color(0xFFFDCB6E).withValues(alpha: 0.4), blurRadius: 16, offset: const Offset(0, 6))],
            ),
            child: Column(children: [
              const Icon(Icons.emoji_events_rounded, color: Colors.white, size: 40),
              const SizedBox(height: 8),
              Text(_tr('gam_balance'), style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.8))),
              Text('${gam.balance}', style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w800, color: Colors.white)),
              Text(_tr('ball'), style: TextStyle(fontSize: 16, color: Colors.white.withValues(alpha: 0.9))),
              const SizedBox(height: 16),
              // Level
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text('${_tr('gam_level')} ${gam.level}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white)),
                const SizedBox(width: 12),
                Expanded(child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: gam.levelProgress,
                    minHeight: 6,
                    backgroundColor: Colors.white.withValues(alpha: 0.3),
                    valueColor: const AlwaysStoppedAnimation(Colors.white),
                  ),
                )),
                const SizedBox(width: 8),
                Text('${_tr('gam_level')} ${gam.level + 1}', style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.7))),
              ]),
            ]),
          ),
          const SizedBox(height: 8),
          // Rank
          if (gam.getRank() != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(color: kCard, borderRadius: BorderRadius.circular(12), border: Border.all(color: kBorder)),
              child: Row(children: [
                const Text('🏅', style: TextStyle(fontSize: 20)),
                const SizedBox(width: 8),
                Text('${_tr('gam_your_rank')}: ', style: const TextStyle(fontSize: 13, color: kTextSub)),
                Text('#${gam.getRank()}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: kPrimary)),
              ]),
            ),
          const SizedBox(height: 20),

          // Grid menu
          Row(children: [
            Expanded(child: _gamMenuTile(Icons.checklist_rounded, _tr('gam_tasks'), kPrimary, () => setState(() => _screen = 'gamTasks'))),
            const SizedBox(width: 12),
            Expanded(child: _gamMenuTile(Icons.leaderboard_rounded, _tr('gam_leaderboard'), const Color(0xFFE17055), () => setState(() => _screen = 'gamBoard'))),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _gamMenuTile(Icons.storefront_rounded, _tr('gam_shop'), kSuccess, () => setState(() => _screen = 'gamShop'))),
            const SizedBox(width: 12),
            Expanded(child: _gamMenuTile(Icons.history_rounded, _tr('gam_history'), kTextSub, null)),
          ]),
          const SizedBox(height: 24),

          // Active tasks preview
          Text(_tr('gam_tasks'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: kText)),
          const SizedBox(height: 10),
          ...gamTasks.take(3).map((t) => _gamTaskTile(t)),
        ]),
      ),
    );
  }

  Widget _gamMenuTile(IconData icon, String label, Color color, VoidCallback? onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(color: kCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: kBorder)),
        child: Column(children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: kText)),
        ]),
      ),
    );
  }

  // ======================== GAM TASKS ========================
  Widget _buildGamTasks() {
    return Scaffold(
      backgroundColor: kBg,
      appBar: _appBar(_tr('gam_tasks'), () => setState(() => _screen = 'gam')),
      body: ListView(
        padding: const EdgeInsets.all(kPad),
        children: gamTasks.map((t) => _gamTaskTile(t)).toList(),
      ),
    );
  }

  Widget _gamTaskTile(GamTask task) {
    final gam = widget.gamStore;
    final progress = gam.getTaskProgress(task);
    final completed = progress >= task.target;
    final claimed = gam.isTaskCompleted(task.id);
    final pct = (progress / task.target).clamp(0.0, 1.0);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: claimed ? kSuccess.withValues(alpha: 0.05) : kCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: claimed ? kSuccess.withValues(alpha: 0.3) : kBorder),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text(task.icon, style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(_tr(task.titleKey), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: kText))),
              if (task.isDaily) Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: kPrimary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
                child: Text(_tr('gam_daily'), style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w600, color: kPrimary)),
              ),
            ]),
            Text(_tr(task.descKey), style: const TextStyle(fontSize: 11, color: kTextSub)),
          ])),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: const Color(0xFFFDCB6E).withValues(alpha: 0.15), borderRadius: BorderRadius.circular(8)),
            child: Text('+${task.reward}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFFE67E22))),
          ),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: pct,
              minHeight: 6,
              backgroundColor: kBorder,
              valueColor: AlwaysStoppedAnimation(claimed ? kSuccess : completed ? kPrimary : const Color(0xFFFDCB6E)),
            ),
          )),
          const SizedBox(width: 10),
          Text('$progress/${task.target}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: kTextSub)),
          if (completed && !claimed) ...[
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () {
                gam.claimTask(task.id, task.reward);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text('${_tr('gam_done')} +${task.reward} ${_tr('ball')}'),
                  backgroundColor: kSuccess, behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ));
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(color: kPrimary, borderRadius: BorderRadius.circular(8)),
                child: Text(_tr('gam_claim'), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white)),
              ),
            ),
          ],
          if (claimed)
            const Icon(Icons.check_circle_rounded, color: kSuccess, size: 20),
        ]),
      ]),
    );
  }

  // ======================== GAM LEADERBOARD ========================
  Widget _buildGamBoard() {
    final board = widget.gamStore.leaderboard;
    return Scaffold(
      backgroundColor: kBg,
      appBar: _appBar(_tr('gam_leaderboard'), () => setState(() => _screen = 'gam')),
      body: ListView(
        padding: const EdgeInsets.all(kPad),
        children: [
          Text(_tr('gam_top'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: kText)),
          const SizedBox(height: 12),
          ...board.asMap().entries.map((e) {
            final rank = e.key + 1;
            final entry = e.value;
            final isMe = entry.phone == '+998901234567';
            final medal = rank == 1 ? '🥇' : rank == 2 ? '🥈' : rank == 3 ? '🥉' : '#$rank';
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isMe ? kPrimary.withValues(alpha: 0.06) : kCard,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: isMe ? kPrimary.withValues(alpha: 0.3) : kBorder),
              ),
              child: Row(children: [
                SizedBox(width: 36, child: Text(medal, style: TextStyle(fontSize: rank <= 3 ? 22 : 14, fontWeight: FontWeight.w700, color: kTextSub), textAlign: TextAlign.center)),
                const SizedBox(width: 10),
                CircleAvatar(
                  radius: 18,
                  backgroundColor: isMe ? kPrimary.withValues(alpha: 0.15) : kBorder,
                  child: Text(entry.name.isNotEmpty ? entry.name[0] : '?', style: TextStyle(fontWeight: FontWeight.w700, color: isMe ? kPrimary : kTextSub)),
                ),
                const SizedBox(width: 10),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(entry.name, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: isMe ? kPrimary : kText)),
                  Text('${_tr('gam_level')} ${entry.level}', style: const TextStyle(fontSize: 11, color: kTextSub)),
                ])),
                Text('${entry.totalPoints}', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: isMe ? kPrimary : const Color(0xFFE67E22))),
                const SizedBox(width: 4),
                Text(_tr('ball'), style: const TextStyle(fontSize: 11, color: kTextSub)),
              ]),
            );
          }),
        ],
      ),
    );
  }

  // ======================== GAM SHOP ========================
  Widget _buildGamShop() {
    final gam = widget.gamStore;
    return Scaffold(
      backgroundColor: kBg,
      appBar: _appBar(_tr('gam_shop'), () => setState(() => _screen = 'gam')),
      body: Column(children: [
        // Balance bar
        Container(
          margin: const EdgeInsets.fromLTRB(kPad, 8, kPad, 12),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFFFDCB6E), Color(0xFFF9CA24)]),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(children: [
            const Icon(Icons.account_balance_wallet_rounded, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text('${gam.balance} ${_tr('ball')}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
          ]),
        ),
        Expanded(child: GridView.builder(
          padding: const EdgeInsets.fromLTRB(kPad, 0, kPad, kPad),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2, childAspectRatio: 0.85, crossAxisSpacing: 12, mainAxisSpacing: 12,
          ),
          itemCount: gamPrizes.length,
          itemBuilder: (_, i) {
            final prize = gamPrizes[i];
            final canBuy = gam.balance >= prize.cost;
            final bought = gam.purchases.any((p) => p.prizeId == prize.id);
            return Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: bought ? kSuccess.withValues(alpha: 0.05) : kCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: bought ? kSuccess.withValues(alpha: 0.3) : kBorder),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(prize.emoji, style: const TextStyle(fontSize: 32)),
                const SizedBox(height: 8),
                Text(_tr(prize.titleKey), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: kText)),
                const SizedBox(height: 2),
                Text(_tr(prize.descKey), style: const TextStyle(fontSize: 10, color: kTextSub), maxLines: 2, overflow: TextOverflow.ellipsis),
                const Spacer(),
                if (bought)
                  Row(children: [
                    const Icon(Icons.check_circle_rounded, size: 16, color: kSuccess),
                    const SizedBox(width: 4),
                    Text(_tr('gam_purchased'), style: const TextStyle(fontSize: 11, color: kSuccess, fontWeight: FontWeight.w600)),
                  ])
                else
                  GestureDetector(
                    onTap: canBuy ? () async {
                      final ok = await gam.purchasePrize(prize.id, prize.cost);
                      if (ok && mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text('${_tr('gam_purchased')} ${_tr(prize.titleKey)}'),
                          backgroundColor: kSuccess, behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ));
                      }
                    } : () {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text(_tr('gam_not_enough')),
                        backgroundColor: kDanger, behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ));
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: canBuy ? const Color(0xFFFDCB6E) : kBorder,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(child: Text(
                        '${prize.cost} ${_tr('ball')}',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: canBuy ? Colors.white : kTextSub),
                      )),
                    ),
                  ),
              ]),
            );
          },
        )),
      ]),
    );
  }

  // ======================== HASHAR ========================
  Widget _buildHashar() {
    final events = widget.hasharStore.upcomingEvents;
    return Scaffold(
      backgroundColor: kBg,
      appBar: _appBar(_tr('hashar'), () => setState(() => _screen = 'home')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(kPad),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Hero banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF00B894), Color(0xFF55EFC4)], begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(kRadius),
              boxShadow: [BoxShadow(color: const Color(0xFF00B894).withValues(alpha: 0.3), blurRadius: 16, offset: const Offset(0, 6))],
            ),
            child: Column(children: [
              const Icon(Icons.nature_people_rounded, color: Colors.white, size: 40),
              const SizedBox(height: 8),
              Text(_tr('hashar'), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Colors.white)),
              const SizedBox(height: 4),
              Text(_tr('hashar_sub'), style: TextStyle(fontSize: 14, color: Colors.white.withValues(alpha: 0.9))),
              const SizedBox(height: 12),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                _hasharStat('${events.length}', _tr('hashar_upcoming')),
                Container(width: 1, height: 30, color: Colors.white.withValues(alpha: 0.3), margin: const EdgeInsets.symmetric(horizontal: 24)),
                _hasharStat('${events.fold<int>(0, (sum, e) => sum + e.participants.length)}', _tr('hashar_people')),
              ]),
            ]),
          ),
          const SizedBox(height: 20),

          // Events list
          Text(_tr('hashar_upcoming'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: kText)),
          const SizedBox(height: 12),
          ...events.map((e) => _hasharEventCard(e)),
          if (events.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(color: kCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: kBorder)),
              child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.nature_rounded, size: 48, color: kBorder),
                const SizedBox(height: 10),
                Text(_tr('hashar_no_events'), style: const TextStyle(color: kTextSub)),
              ])),
            ),
          const SizedBox(height: 20),
        ]),
      ),
    );
  }

  Widget _hasharStat(String val, String label) {
    return Column(children: [
      Text(val, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white)),
      Text(label, style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.8))),
    ]);
  }

  Widget _hasharEventCard(HasharEvent event) {
    final isJoined = event.isJoined('+998901234567');
    final daysLeft = DateTime.parse(event.date).difference(DateTime.now()).inDays;
    String timeLabel;
    Color timeBadgeColor;
    if (daysLeft <= 0) {
      timeLabel = _tr('hashar_today_event');
      timeBadgeColor = kDanger;
    } else if (daysLeft == 1) {
      timeLabel = _tr('hashar_tomorrow');
      timeBadgeColor = kWarning;
    } else {
      timeLabel = '$daysLeft ${_tr('hashar_days_left')}';
      timeBadgeColor = kPrimary;
    }

    return GestureDetector(
      onTap: () => setState(() { _selectedHashar = event; _screen = 'hasharDetail'; }),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: kCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isJoined ? kSuccess.withValues(alpha: 0.3) : kBorder),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFF00B894).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.nature_people_rounded, color: Color(0xFF00B894), size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(event.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: kText), maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 2),
              Text(event.organizer, style: const TextStyle(fontSize: 11, color: kTextSub)),
            ])),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: timeBadgeColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
              child: Text(timeLabel, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: timeBadgeColor)),
            ),
          ]),
          const SizedBox(height: 10),
          Text(event.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: kTextSub, height: 1.3)),
          const SizedBox(height: 10),
          Row(children: [
            Icon(Icons.calendar_today_rounded, size: 13, color: kTextSub.withValues(alpha: 0.6)),
            const SizedBox(width: 4),
            Text('${event.date.substring(8)}.${event.date.substring(5, 7)} — ${event.time}', style: const TextStyle(fontSize: 11, color: kTextSub)),
            const SizedBox(width: 14),
            Icon(Icons.location_on_rounded, size: 13, color: kTextSub.withValues(alpha: 0.6)),
            const SizedBox(width: 4),
            Expanded(child: Text(event.location, style: const TextStyle(fontSize: 11, color: kTextSub), overflow: TextOverflow.ellipsis)),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            // Participants
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(color: kSuccess.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.people_rounded, size: 14, color: kSuccess),
                const SizedBox(width: 4),
                Text('${event.participants.length} ${_tr('hashar_people')}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: kSuccess)),
              ]),
            ),
            const Spacer(),
            // Join button
            GestureDetector(
              onTap: () {
                widget.hasharStore.toggleJoin(event.id, '+998901234567');
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(isJoined ? _tr('hashar_left') : _tr('hashar_joined')),
                  backgroundColor: isJoined ? kDanger : kSuccess,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ));
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: isJoined ? kSuccess : const Color(0xFF00B894),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(isJoined ? Icons.check_rounded : Icons.add_rounded, size: 16, color: Colors.white),
                  const SizedBox(width: 4),
                  Text(isJoined ? _tr('hashar_you_joined') : _tr('hashar_join'),
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
                ]),
              ),
            ),
          ]),
        ]),
      ),
    );
  }

  // ======================== HASHAR DETAIL ========================
  Widget _buildHasharDetail() {
    if (_selectedHashar == null) return const SizedBox();
    final event = widget.hasharStore.events.firstWhere((e) => e.id == _selectedHashar!.id, orElse: () => _selectedHashar!);
    final isJoined = event.isJoined('+998901234567');
    final daysLeft = DateTime.parse(event.date).difference(DateTime.now()).inDays;

    return Scaffold(
      backgroundColor: kBg,
      appBar: _appBar(_tr('hashar'), () => setState(() => _screen = 'hashar')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(kPad),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Title card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF00B894), Color(0xFF55EFC4)]),
              borderRadius: BorderRadius.circular(kRadius),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.nature_people_rounded, color: Colors.white, size: 32),
              const SizedBox(height: 10),
              Text(event.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white)),
              const SizedBox(height: 6),
              Text(
                daysLeft <= 0 ? _tr('hashar_today_event') : daysLeft == 1 ? _tr('hashar_tomorrow') : '$daysLeft ${_tr('hashar_days_left')}',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white.withValues(alpha: 0.9)),
              ),
            ]),
          ),
          const SizedBox(height: 16),

          // Details
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: kCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: kBorder)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(event.description, style: const TextStyle(fontSize: 14, color: kText, height: 1.5)),
              const Divider(height: 24, color: kBorder),
              _hasharInfoRow(Icons.calendar_today_rounded, _tr('hashar_when'), '${event.date}  ${event.time}'),
              const SizedBox(height: 10),
              _hasharInfoRow(Icons.location_on_rounded, _tr('hashar_where'), event.location),
              const SizedBox(height: 10),
              _hasharInfoRow(Icons.person_rounded, _tr('hashar_organizer'), event.organizer),
              if (event.whatToBring.isNotEmpty) ...[
                const SizedBox(height: 10),
                _hasharInfoRow(Icons.backpack_rounded, _tr('hashar_bring'), event.whatToBring),
              ],
            ]),
          ),
          const SizedBox(height: 16),

          // Participants
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: kCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: kBorder)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.people_rounded, size: 20, color: kSuccess),
                const SizedBox(width: 8),
                Text('${event.participants.length} ${_tr('hashar_people')}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: kText)),
              ]),
              const SizedBox(height: 12),
              // Progress bar
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: (event.participants.length / 30).clamp(0.0, 1.0),
                  minHeight: 8,
                  backgroundColor: kBorder,
                  valueColor: const AlwaysStoppedAnimation(Color(0xFF00B894)),
                ),
              ),
              const SizedBox(height: 6),
              Text('${event.participants.length}/30', style: const TextStyle(fontSize: 11, color: kTextSub)),
            ]),
          ),
          const SizedBox(height: 20),

          // Join button
          SizedBox(width: double.infinity, height: 56, child: ElevatedButton(
            onPressed: () {
              widget.hasharStore.toggleJoin(event.id, '+998901234567');
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(isJoined ? _tr('hashar_left') : _tr('hashar_joined')),
                backgroundColor: isJoined ? kDanger : kSuccess,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ));
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: isJoined ? kDanger : const Color(0xFF00B894),
              foregroundColor: Colors.white, elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(isJoined ? Icons.close_rounded : Icons.add_rounded, size: 22),
              const SizedBox(width: 8),
              Text(isJoined ? _tr('hashar_leave') : _tr('hashar_join'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            ]),
          )),
          const SizedBox(height: 20),
        ]),
      ),
    );
  }

  Widget _hasharInfoRow(IconData icon, String label, String value) {
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, size: 16, color: kTextSub),
      const SizedBox(width: 10),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontSize: 11, color: kTextSub)),
        Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: kText)),
      ])),
    ]);
  }

  // ======================== NAVBAT (QUEUE) ========================
  Widget _buildNavbat() {
    final store = widget.navbatStore;
    final myTicket = store.getMyTicket('+998901234567');
    final todayList = store.todayTickets;
    final serving = todayList.where((t) => t.status == 'serving').toList();
    final servingNum = serving.isNotEmpty ? serving.first.number : store.currentServing;

    return Scaffold(
      backgroundColor: kBg,
      appBar: _appBar(_tr('navbat'), () => setState(() => _screen = 'home')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(kPad),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Status card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFFE17055), Color(0xFFFF7675)], begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(kRadius),
              boxShadow: [BoxShadow(color: const Color(0xFFE17055).withValues(alpha: 0.3), blurRadius: 16, offset: const Offset(0, 6))],
            ),
            child: Column(children: [
              const Icon(Icons.confirmation_number_rounded, color: Colors.white, size: 40),
              const SizedBox(height: 10),
              Text(_tr('navbat_serving'), style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.8))),
              const SizedBox(height: 4),
              Text('#$servingNum', style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w800, color: Colors.white)),
              const SizedBox(height: 12),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                _navbatStat('${store.todayWaiting}', _tr('navbat_waiting')),
                Container(width: 1, height: 30, color: Colors.white.withValues(alpha: 0.3), margin: const EdgeInsets.symmetric(horizontal: 24)),
                _navbatStat('${todayList.length}', _tr('navbat_today')),
              ]),
            ]),
          ),
          const SizedBox(height: 12),
          // Work hours
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(color: kCard, borderRadius: BorderRadius.circular(12), border: Border.all(color: kBorder)),
            child: Row(children: [
              const Icon(Icons.schedule_rounded, size: 16, color: kTextSub),
              const SizedBox(width: 8),
              Text(_tr('navbat_work_hours'), style: const TextStyle(fontSize: 12, color: kTextSub)),
            ]),
          ),
          const SizedBox(height: 16),

          // My ticket
          if (myTicket != null) ...[
            Text(_tr('navbat_my'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: kText)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: kPrimary.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: kPrimary.withValues(alpha: 0.2)),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(color: kPrimary, borderRadius: BorderRadius.circular(12)),
                    child: Text('#${myTicket.number}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Colors.white)),
                  ),
                  const SizedBox(width: 14),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(_navbatReasonLabel(myTicket.reason), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: kText)),
                    const SizedBox(height: 2),
                    Text(myTicket.timeSlot == 'morning' ? _tr('navbat_morning') : _tr('navbat_afternoon'), style: const TextStyle(fontSize: 12, color: kTextSub)),
                  ])),
                ]),
                const SizedBox(height: 12),
                Row(children: [
                  _navbatInfoChip(Icons.people_rounded, '${_tr('navbat_position')}: ${store.getPosition(myTicket) - 1}'),
                  const SizedBox(width: 12),
                  _navbatInfoChip(Icons.timer_rounded, '~${(store.getPosition(myTicket) - 1) * 15} ${_tr('navbat_minutes')}'),
                ]),
                const SizedBox(height: 12),
                SizedBox(width: double.infinity, child: OutlinedButton(
                  onPressed: () async {
                    await store.cancelTicket(myTicket.id);
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text(_tr('navbat_cancelled')),
                        backgroundColor: kDanger, behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ));
                    }
                  },
                  style: OutlinedButton.styleFrom(foregroundColor: kDanger, side: const BorderSide(color: kDanger),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  child: Text(_tr('navbat_cancel'), style: const TextStyle(fontWeight: FontWeight.w600)),
                )),
              ]),
            ),
            const SizedBox(height: 20),
          ] else ...[
            // Take ticket button
            const SizedBox(height: 4),
            SizedBox(width: double.infinity, height: 56, child: ElevatedButton(
              onPressed: () => setState(() { _navbatReason = ''; _navbatTimeSlot = 'morning'; _screen = 'navbatForm'; }),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE17055), foregroundColor: Colors.white, elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Icon(Icons.add_rounded, size: 22),
                const SizedBox(width: 8),
                Text(_tr('navbat_take'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              ]),
            )),
            const SizedBox(height: 20),
          ],

          // Today queue
          Text('${_tr('navbat_today')} — ${todayList.length} ${_tr('navbat_person')}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: kText)),
          const SizedBox(height: 10),
          ...todayList.map((t) => _navbatTicketTile(t)),
          if (todayList.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: kCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: kBorder)),
              child: Center(child: Text(_tr('navbat_no_tickets'), style: const TextStyle(color: kTextSub))),
            ),
          const SizedBox(height: 20),
        ]),
      ),
    );
  }

  Widget _navbatStat(String val, String label) {
    return Column(children: [
      Text(val, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white)),
      Text(label, style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.8))),
    ]);
  }

  Widget _navbatInfoChip(IconData icon, String text) {
    return Expanded(child: Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(color: kCard, borderRadius: BorderRadius.circular(10), border: Border.all(color: kBorder)),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, size: 14, color: kPrimary),
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: kText)),
      ]),
    ));
  }

  Widget _navbatTicketTile(NavbatTicket t) {
    Color statusColor;
    String statusText;
    IconData statusIcon;
    switch (t.status) {
      case 'serving':
        statusColor = const Color(0xFF0984E3);
        statusText = _tr('navbat_status_serving');
        statusIcon = Icons.play_circle_rounded;
        break;
      case 'done':
        statusColor = kSuccess;
        statusText = _tr('navbat_status_done');
        statusIcon = Icons.check_circle_rounded;
        break;
      default:
        statusColor = kWarning;
        statusText = _tr('navbat_status_waiting');
        statusIcon = Icons.hourglass_top_rounded;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: t.status == 'serving' ? statusColor.withValues(alpha: 0.3) : kBorder),
      ),
      child: Row(children: [
        Container(
          width: 40, height: 40,
          decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
          child: Center(child: Text('#${t.number}', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: statusColor))),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(t.citizenName, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: kText)),
          Text(_navbatReasonLabel(t.reason), style: const TextStyle(fontSize: 11, color: kTextSub)),
        ])),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(statusIcon, size: 12, color: statusColor),
            const SizedBox(width: 3),
            Text(statusText, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: statusColor)),
          ]),
        ),
      ]),
    );
  }

  String _navbatReasonLabel(String reason) {
    switch (reason) {
      case 'consultation': return _tr('navbat_consultation');
      case 'document': return _tr('navbat_document');
      case 'application': return _tr('navbat_application');
      case 'complaint': return _tr('navbat_complaint');
      default: return _tr('navbat_other');
    }
  }

  // ======================== NAVBAT FORM ========================
  Widget _buildNavbatForm() {
    final reasons = [
      ('consultation', _tr('navbat_consultation'), Icons.chat_rounded, const Color(0xFF0984E3)),
      ('document', _tr('navbat_document'), Icons.description_rounded, kPrimary),
      ('application', _tr('navbat_application'), Icons.assignment_rounded, kSuccess),
      ('complaint', _tr('navbat_complaint'), Icons.warning_amber_rounded, kDanger),
      ('other', _tr('navbat_other'), Icons.more_horiz_rounded, kTextSub),
    ];

    final canSubmit = _navbatReason.isNotEmpty;

    return Scaffold(
      backgroundColor: kBg,
      appBar: _appBar(_tr('navbat_take'), () => setState(() => _screen = 'navbat')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(kPad),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Reason
          Text(_tr('navbat_reason'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: kText)),
          const SizedBox(height: 12),
          ...reasons.map((r) {
            final sel = _navbatReason == r.$1;
            return GestureDetector(
              onTap: () => setState(() => _navbatReason = r.$1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: sel ? r.$4.withValues(alpha: 0.08) : kCard,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: sel ? r.$4 : kBorder, width: sel ? 2 : 1),
                ),
                child: Row(children: [
                  Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(color: r.$4.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
                    child: Icon(r.$3, color: r.$4, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(r.$2, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: sel ? r.$4 : kText))),
                  if (sel) Icon(Icons.check_circle_rounded, color: r.$4, size: 22),
                ]),
              ),
            );
          }),

          // Time slot
          const SizedBox(height: 16),
          Text(_tr('navbat_time_slot'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: kText)),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _timeSlotChip('morning', _tr('navbat_morning'), Icons.wb_sunny_rounded)),
            const SizedBox(width: 10),
            Expanded(child: _timeSlotChip('afternoon', _tr('navbat_afternoon'), Icons.wb_twilight_rounded)),
          ]),

          // Submit
          const SizedBox(height: 28),
          SizedBox(width: double.infinity, height: 56, child: ElevatedButton(
            onPressed: canSubmit ? () async {
              final ticket = await widget.navbatStore.takeTicket(
                reason: _navbatReason,
                citizenName: 'Foydalanuvchi',
                citizenPhone: '+998901234567',
                timeSlot: _navbatTimeSlot,
              );
              if (mounted) {
                setState(() => _screen = 'navbat');
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text('${_tr('navbat_success')} #${ticket.number}'),
                  backgroundColor: kSuccess, behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ));
              }
            } : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE17055), foregroundColor: Colors.white, elevation: 0,
              disabledBackgroundColor: kBorder,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.confirmation_number_rounded, size: 20),
              const SizedBox(width: 8),
              Text(_tr('navbat_confirm'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            ]),
          )),
        ]),
      ),
    );
  }

  Widget _timeSlotChip(String id, String label, IconData icon) {
    final sel = _navbatTimeSlot == id;
    return GestureDetector(
      onTap: () => setState(() => _navbatTimeSlot = id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: sel ? const Color(0xFFE17055).withValues(alpha: 0.1) : kCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: sel ? const Color(0xFFE17055) : kBorder, width: sel ? 2 : 1),
        ),
        child: Column(children: [
          Icon(icon, size: 22, color: sel ? const Color(0xFFE17055) : kTextSub),
          const SizedBox(height: 6),
          Text(label, textAlign: TextAlign.center, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: sel ? const Color(0xFFE17055) : kTextSub)),
        ]),
      ),
    );
  }

  // ======================== FEED CARD (compact, reused in home + feed) ========================
  Widget _buildFeedCard(Post post) {
    final typeInfo = _getPostTypeInfo(post.type);
    return GestureDetector(
      onTap: () => setState(() { _selectedPost = post; _commentCtrl.clear(); _screen = 'feedDetail'; }),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: kCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: kBorder),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Author row
          Row(children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: typeInfo.color.withValues(alpha: 0.15),
              child: Text(post.authorName.isNotEmpty ? post.authorName[0].toUpperCase() : '?',
                style: TextStyle(fontWeight: FontWeight.w700, color: typeInfo.color, fontSize: 13)),
            ),
            const SizedBox(width: 8),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(post.authorName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: kText)),
              Text(_postAgo(post.createdAt), style: const TextStyle(fontSize: 10, color: kTextSub)),
            ])),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: typeInfo.color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(typeInfo.icon, size: 12, color: typeInfo.color),
                const SizedBox(width: 3),
                Text(typeInfo.label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: typeInfo.color)),
              ]),
            ),
          ]),
          const SizedBox(height: 8),
          Text(post.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: kText)),
          const SizedBox(height: 4),
          Text(post.description, maxLines: 2, overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, color: kTextSub, height: 1.4)),
          // Photos
          if (post.photos.isNotEmpty) ...[
            const SizedBox(height: 8),
            SizedBox(
              height: 120,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: post.photos.length,
                itemBuilder: (_, i) => Padding(
                  padding: EdgeInsets.only(right: i < post.photos.length - 1 ? 8 : 0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(post.photos[i], width: 160, height: 120, fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(width: 160, height: 120, color: kBg,
                        child: const Icon(Icons.image_rounded, color: kBorder, size: 32))),
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 8),
          // Like + comment row
          Row(children: [
            Icon(
              post.likedBy.contains('+998901234567') ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              size: 16, color: post.likedBy.contains('+998901234567') ? const Color(0xFFE84393) : kTextSub,
            ),
            const SizedBox(width: 4),
            Text('${post.likes}', style: const TextStyle(fontSize: 12, color: kTextSub)),
            const SizedBox(width: 16),
            const Icon(Icons.chat_bubble_outline_rounded, size: 14, color: kTextSub),
            const SizedBox(width: 4),
            Text('${post.comments.length}', style: const TextStyle(fontSize: 12, color: kTextSub)),
            if (post.complaintId != null) ...[
              const Spacer(),
              Icon(Icons.confirmation_number_rounded, size: 12, color: kPrimary),
              const SizedBox(width: 3),
              Text(post.complaintId!, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: kPrimary)),
            ],
          ]),
        ]),
      ),
    );
  }

  // ======================== FEED LIST ========================
  Widget _buildFeed() {
    final posts = _feedFilterType == null
        ? List<Post>.from(widget.feedStore.posts)
        : widget.feedStore.getPostsByType(_feedFilterType!);
    posts.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return Scaffold(
      backgroundColor: kBg,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: SafeArea(bottom: false, child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Row(children: [
              GestureDetector(
                onTap: () => setState(() => _screen = 'home'),
                child: Container(
                  width: 38, height: 38,
                  decoration: BoxDecoration(color: kCard, borderRadius: BorderRadius.circular(12), border: Border.all(color: kBorder)),
                  child: const Icon(Icons.arrow_back_rounded, color: kText, size: 18),
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Ijtimoiy Lenta', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: kText)),
                Text("Mahalla ovozi", style: TextStyle(fontSize: 12, color: kTextSub)),
              ])),
              GestureDetector(
                onTap: () => setState(() => _screen = 'feedNewPost'),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFF6C5CE7), Color(0xFFA29BFE)]),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [BoxShadow(color: kPrimary.withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 3))],
                  ),
                  child: const Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.edit_rounded, color: Colors.white, size: 15),
                    SizedBox(width: 5),
                    Text('Yozish', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12)),
                  ]),
                ),
              ),
            ]),
          ))),
          // Filter chips
          SliverToBoxAdapter(child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
            child: SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: [
              _feedChip(null, 'Hammasi', Icons.dashboard_rounded),
              _feedChip('complaint', 'Shikoyat', Icons.warning_amber_rounded),
              _feedChip('suggestion', 'Taklif', Icons.lightbulb_outline_rounded),
              _feedChip('question', 'Savol', Icons.help_outline_rounded),
              _feedChip('news', 'Yangilik', Icons.campaign_rounded),
              _feedChip('thanks', 'Rahmat', Icons.favorite_rounded),
            ])),
          )),
          // Posts
          if (posts.isEmpty)
            const SliverFillRemaining(child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.forum_outlined, size: 48, color: kBorder),
              SizedBox(height: 12),
              Text("Hozircha postlar yo'q", style: TextStyle(color: kTextSub)),
            ])))
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
              sliver: SliverList(delegate: SliverChildBuilderDelegate(
                (_, i) => _buildFeedCard(posts[i]),
                childCount: posts.length,
              )),
            ),
        ],
      ),
    );
  }

  Widget _feedChip(String? type, String label, IconData icon) {
    final selected = _feedFilterType == type;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: () => setState(() => _feedFilterType = type),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: selected ? kPrimary : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: selected ? kPrimary : kBorder),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 14, color: selected ? Colors.white : kTextSub),
            const SizedBox(width: 5),
            Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: selected ? Colors.white : kTextSub)),
          ]),
        ),
      ),
    );
  }

  // ======================== FEED DETAIL ========================
  Widget _buildFeedDetail() {
    if (_selectedPost == null) return const SizedBox();
    final post = widget.feedStore.posts.firstWhere((p) => p.id == _selectedPost!.id, orElse: () => _selectedPost!);
    final typeInfo = _getPostTypeInfo(post.type);

    return Scaffold(
      backgroundColor: kBg,
      body: Column(children: [
        SafeArea(bottom: false, child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 20, 0),
          child: Row(children: [
            IconButton(icon: const Icon(Icons.arrow_back_rounded, color: kText), onPressed: () => setState(() => _screen = 'feed')),
            const SizedBox(width: 4),
            const Text('Post', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: kText)),
          ]),
        )),
        Expanded(child: ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 20), children: [
          // Post card
          Container(
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(kRadius)),
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                CircleAvatar(radius: 20, backgroundColor: typeInfo.color.withValues(alpha: 0.15),
                  child: Text(post.authorName.isNotEmpty ? post.authorName[0].toUpperCase() : '?',
                    style: TextStyle(fontWeight: FontWeight.w700, color: typeInfo.color, fontSize: 16))),
                const SizedBox(width: 10),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(post.authorName, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: kText)),
                  Text(_postAgo(post.createdAt), style: const TextStyle(fontSize: 12, color: kTextSub)),
                ])),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: typeInfo.color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(typeInfo.icon, size: 14, color: typeInfo.color),
                    const SizedBox(width: 4),
                    Text(typeInfo.label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: typeInfo.color)),
                  ]),
                ),
              ]),
              if (post.category != null) ...[
                const SizedBox(height: 10),
                Builder(builder: (_) {
                  final cat = getCategoryById(post.category!);
                  if (cat == null) return const SizedBox.shrink();
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: cat.color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                    child: Text('${cat.icon} ${cat.uz}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: cat.color)),
                  );
                }),
              ],
              const SizedBox(height: 14),
              Text(post.title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: kText)),
              const SizedBox(height: 8),
              Text(post.description, style: const TextStyle(fontSize: 14, color: kText, height: 1.5)),
              // Photos
              if (post.photos.isNotEmpty) ...[
                const SizedBox(height: 12),
                SizedBox(
                  height: 180,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: post.photos.length,
                    itemBuilder: (_, i) => Padding(
                      padding: EdgeInsets.only(right: i < post.photos.length - 1 ? 8 : 0),
                      child: GestureDetector(
                        onTap: () => _showNetworkImage(post.photos[i]),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(post.photos[i], width: 240, height: 180, fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(width: 240, height: 180, color: kBg,
                              child: const Icon(Icons.image_rounded, color: kBorder, size: 40))),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
              if (post.complaintId != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: kPrimaryLight, borderRadius: BorderRadius.circular(10)),
                  child: Row(children: [
                    const Icon(Icons.confirmation_number_rounded, size: 16, color: kPrimary),
                    const SizedBox(width: 8),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text("Rasmiy ariza yaratildi", style: TextStyle(fontSize: 11, color: kTextSub)),
                      Text(post.complaintId!, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: kPrimary)),
                    ])),
                  ]),
                ),
              ],
              const SizedBox(height: 14),
              const Divider(height: 1, color: kBorder),
              const SizedBox(height: 8),
              Row(children: [
                GestureDetector(
                  onTap: () => widget.feedStore.toggleLike(post.id, '+998901234567'),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(post.likedBy.contains('+998901234567') ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                      size: 18, color: post.likedBy.contains('+998901234567') ? const Color(0xFFE84393) : kTextSub),
                    const SizedBox(width: 5),
                    Text('${post.likes} yoqdi', style: const TextStyle(fontSize: 12, color: kTextSub)),
                  ]),
                ),
                const SizedBox(width: 16),
                Icon(Icons.chat_bubble_outline_rounded, size: 16, color: kTextSub),
                const SizedBox(width: 5),
                Text('${post.comments.length} izoh', style: const TextStyle(fontSize: 12, color: kTextSub)),
              ]),
            ]),
          ),
          const SizedBox(height: 16),
          Text('Izohlar (${post.comments.length})', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: kText)),
          const SizedBox(height: 10),
          ...post.comments.map((c) => Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(kRadiusSm)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                CircleAvatar(radius: 13, backgroundColor: kPrimaryLight,
                  child: Text(c.authorName.isNotEmpty ? c.authorName[0].toUpperCase() : '?',
                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: kPrimary))),
                const SizedBox(width: 8),
                Expanded(child: Text(c.authorName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: kText))),
                Text(_postAgo(c.createdAt), style: const TextStyle(fontSize: 10, color: kTextSub)),
              ]),
              const SizedBox(height: 6),
              Padding(padding: const EdgeInsets.only(left: 34), child: Text(c.text, style: const TextStyle(fontSize: 13, color: kText, height: 1.4))),
              if (c.likes > 0) Padding(padding: const EdgeInsets.only(left: 34, top: 4), child: Row(children: [
                const Icon(Icons.favorite_rounded, size: 12, color: Color(0xFFE84393)),
                const SizedBox(width: 4),
                Text('${c.likes}', style: const TextStyle(fontSize: 11, color: kTextSub)),
              ])),
            ]),
          )),
          if (post.comments.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(kRadiusSm)),
              child: const Center(child: Text("Hozircha izohlar yo'q. Birinchi bo'ling!", style: TextStyle(color: kTextSub, fontSize: 13))),
            ),
          const SizedBox(height: 80),
        ])),
        // Comment input
        Container(
          padding: EdgeInsets.fromLTRB(16, 10, 16, MediaQuery.of(context).padding.bottom + 10),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 10, offset: const Offset(0, -2))],
          ),
          child: Row(children: [
            Expanded(child: TextField(
              controller: _commentCtrl,
              decoration: InputDecoration(
                hintText: 'Izoh yozing...', hintStyle: const TextStyle(color: kTextSub, fontSize: 14),
                filled: true, fillColor: kBg,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
              ),
            )),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () {
                final text = _commentCtrl.text.trim();
                if (text.isEmpty) return;
                widget.feedStore.addComment(post.id, authorName: 'Foydalanuvchi', authorPhone: '+998901234567', text: text);
                _commentCtrl.clear();
                FocusScope.of(context).unfocus();
              },
              child: Container(
                width: 40, height: 40,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF6C5CE7), Color(0xFFA29BFE)]),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.send_rounded, color: Colors.white, size: 18),
              ),
            ),
          ]),
        ),
      ]),
    );
  }

  // ======================== FEED NEW POST ========================
  Widget _buildFeedNewPost() {
    String postType = 'news';
    String? postCategory;
    final titleC = TextEditingController();
    final descC = TextEditingController();
    List<String> feedPhotos = [];

    return StatefulBuilder(builder: (ctx, setLocal) {
      final needsCat = postType == 'complaint' || postType == 'suggestion';
      final canSubmit = titleC.text.trim().isNotEmpty && descC.text.trim().length >= 10;

      return Scaffold(
        backgroundColor: kBg,
        appBar: _appBar(_tr('feed_new_post'), () => setState(() => _screen = 'feed')),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(_tr('feed_post_type'), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: kText)),
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 8, children: [
              _postTypeChip('complaint', _tr('feed_complaint'), Icons.warning_amber_rounded, kDanger, postType, (v) => setLocal(() => postType = v)),
              _postTypeChip('suggestion', _tr('feed_suggestion'), Icons.lightbulb_outline_rounded, kWarning, postType, (v) => setLocal(() => postType = v)),
              _postTypeChip('question', _tr('feed_question'), Icons.help_outline_rounded, const Color(0xFF0984E3), postType, (v) => setLocal(() => postType = v)),
              _postTypeChip('news', _tr('feed_news'), Icons.campaign_rounded, kPrimary, postType, (v) => setLocal(() => postType = v)),
              _postTypeChip('thanks', _tr('feed_thanks'), Icons.favorite_rounded, const Color(0xFFE84393), postType, (v) => setLocal(() => postType = v)),
            ]),
            if (needsCat) ...[
              const SizedBox(height: 20),
              Text(_tr('feed_category'), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: kText)),
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(kRadiusSm), border: Border.all(color: kBorder)),
                child: DropdownButtonFormField<String>(
                  value: postCategory,
                  hint: Text(_tr('select'), style: const TextStyle(color: kTextSub)),
                  decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 10), border: InputBorder.none),
                  items: categories.map((c) => DropdownMenuItem(value: c.id, child: Text('${c.icon} ${c.uz}'))).toList(),
                  onChanged: (v) => setLocal(() => postCategory = v),
                ),
              ),
            ],
            const SizedBox(height: 20),
            Text(_tr('feed_headline'), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: kText)),
            const SizedBox(height: 10),
            TextField(controller: titleC, onChanged: (_) => setLocal(() {}), decoration: _dec(_tr('feed_headline_hint')), maxLength: 100),
            const SizedBox(height: 12),
            Text(_tr('feed_detail'), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: kText)),
            const SizedBox(height: 10),
            TextField(controller: descC, onChanged: (_) => setLocal(() {}), decoration: _dec(_tr('feed_detail_hint')), maxLines: 5, minLines: 3),

            // Photo picker
            const SizedBox(height: 16),
            Text(_tr('field_evidence'), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: kText)),
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 8, children: [
              ...feedPhotos.asMap().entries.map((e) => Stack(children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: e.value.startsWith('data:')
                    ? Image.memory(base64Decode(e.value.split(',').last), width: 80, height: 80, fit: BoxFit.cover)
                    : Container(width: 80, height: 80, color: kBg, child: const Icon(Icons.image, color: kTextSub)),
                ),
                Positioned(top: 0, right: 0, child: GestureDetector(
                  onTap: () => setLocal(() => feedPhotos.removeAt(e.key)),
                  child: Container(width: 22, height: 22, decoration: const BoxDecoration(color: kDanger, shape: BoxShape.circle),
                    child: const Icon(Icons.close, color: Colors.white, size: 14)),
                )),
              ])),
              if (feedPhotos.length < 5)
                GestureDetector(
                  onTap: () async {
                    final file = await _picker.pickImage(source: ImageSource.gallery, maxWidth: 1280, imageQuality: 85);
                    if (file != null) {
                      final bytes = await file.readAsBytes();
                      final dataUri = 'data:image/jpeg;base64,${base64Encode(bytes)}';
                      setLocal(() => feedPhotos.add(dataUri));
                    }
                  },
                  child: Container(
                    width: 80, height: 80,
                    decoration: BoxDecoration(color: kPrimaryLight, borderRadius: BorderRadius.circular(12), border: Border.all(color: kPrimary.withValues(alpha: 0.3))),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      const Icon(Icons.add_a_photo_rounded, color: kPrimary, size: 22),
                      const SizedBox(height: 2),
                      Text(_tr('add_short'), style: const TextStyle(fontSize: 9, color: kPrimary, fontWeight: FontWeight.w600)),
                    ]),
                  ),
                ),
            ]),

            if (needsCat) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: kPrimaryLight, borderRadius: BorderRadius.circular(kRadiusSm)),
                child: Row(children: [
                  const Icon(Icons.info_outline_rounded, size: 18, color: kPrimary),
                  const SizedBox(width: 8),
                  Expanded(child: Text(_tr('feed_auto_notice'), style: const TextStyle(fontSize: 12, color: kPrimary))),
                ]),
              ),
            ],
            const SizedBox(height: 24),
            GestureDetector(
              onTap: canSubmit ? () async {
                await widget.feedStore.addPost(
                  type: postType,
                  category: needsCat ? postCategory : null,
                  title: titleC.text.trim(),
                  description: descC.text.trim(),
                  authorName: 'Foydalanuvchi',
                  authorPhone: '+998901234567',
                  mahallId: 'm1',
                  photos: feedPhotos,
                );
                if (mounted) {
                  setState(() => _screen = 'feed');
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text((postType == 'complaint' || postType == 'suggestion')
                        ? "Post joylandi va rasmiy ariza yaratildi!"
                        : "Post muvaffaqiyatli joylandi!"),
                    backgroundColor: kSuccess, behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ));
                }
              } : null,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  gradient: canSubmit ? const LinearGradient(colors: [Color(0xFF6C5CE7), Color(0xFFA29BFE)]) : null,
                  color: canSubmit ? null : kBorder,
                  borderRadius: BorderRadius.circular(kRadiusSm),
                  boxShadow: canSubmit ? [BoxShadow(color: kPrimary.withValues(alpha: 0.3), blurRadius: 10, offset: const Offset(0, 4))] : null,
                ),
                child: Center(child: Text('Joylash', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: canSubmit ? Colors.white : kTextSub))),
              ),
            ),
          ]),
        ),
      );
    });
  }

  Widget _postTypeChip(String type, String label, IconData icon, Color color, String current, ValueChanged<String> onSelect) {
    final selected = current == type;
    return GestureDetector(
      onTap: () => onSelect(type),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.15) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? color : kBorder, width: selected ? 1.5 : 1),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 16, color: selected ? color : kTextSub),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: selected ? color : kTextSub)),
        ]),
      ),
    );
  }

  // ======================== FEED HELPERS ========================
  _PostTypeInfo _getPostTypeInfo(String type) {
    switch (type) {
      case 'complaint': return _PostTypeInfo('Shikoyat', Icons.warning_amber_rounded, kDanger);
      case 'suggestion': return _PostTypeInfo('Taklif', Icons.lightbulb_outline_rounded, const Color(0xFFE67E22));
      case 'question': return _PostTypeInfo('Savol', Icons.help_outline_rounded, const Color(0xFF0984E3));
      case 'news': return _PostTypeInfo('Yangilik', Icons.campaign_rounded, kPrimary);
      case 'thanks': return _PostTypeInfo('Rahmat', Icons.favorite_rounded, const Color(0xFFE84393));
      default: return _PostTypeInfo('Post', Icons.article_rounded, kTextSub);
    }
  }

  void _showNetworkImage(String url) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Stack(children: [
          InteractiveViewer(child: Image.network(url, fit: BoxFit.contain)),
          Positioned(top: 8, right: 8, child: IconButton(
            onPressed: () => Navigator.pop(ctx),
            icon: const Icon(Icons.close, color: Colors.white, size: 28),
          )),
        ]),
      ),
    );
  }

  String _postAgo(String iso) {
    try {
      final d = DateTime.parse(iso);
      final diff = DateTime.now().difference(d);
      if (diff.inDays > 0) return '${diff.inDays}k oldin';
      if (diff.inHours > 0) return '${diff.inHours}s oldin';
      if (diff.inMinutes > 0) return '${diff.inMinutes}d oldin';
      return 'hozirgina';
    } catch (_) { return ''; }
  }
}

class _PostTypeInfo {
  final String label;
  final IconData icon;
  final Color color;
  _PostTypeInfo(this.label, this.icon, this.color);
}

class _ContactMember {
  final String name, role, phone, emoji, schedule;
  final Color color;
  final bool canQueue;
  _ContactMember({required this.name, required this.role, required this.phone, required this.emoji,
    required this.color, required this.schedule, this.canQueue = false});
}

// Helper class for media items in the form
class _MediaItem {
  final String type; // 'photo' or 'video'
  final String dataUri; // base64 data URI for storage
  final Uint8List? bytes; // raw bytes for thumbnail preview (photos only)
  final String name;
  _MediaItem({required this.type, required this.dataUri, this.bytes, required this.name});
}
