import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/yordam_store.dart';

// ─── Light theme tokens (matching MyMahalla design) ─────────
const _bgPrimary = Color(0xFFF8F9FD);
const _bgCard = Colors.white;
const _bgInput = Color(0xFFF0F1F5);
const _accent = Color(0xFF6C5CE7);
const _accentLight = Color(0xFFEEEBFF);
const _accentOrange = Color(0xFFE17055);
const _accentGreen = Color(0xFF00B894);
const _textPrimary = Color(0xFF2D3436);
const _textSecondary = Color(0xFF636E72);
const _heart = Color(0xFFE84393);
const _border = Color(0xFFE8ECF0);

String _formatAmount(int amount) {
  final str = amount.toString();
  final buf = StringBuffer();
  for (var i = 0; i < str.length; i++) {
    if (i > 0 && (str.length - i) % 3 == 0) buf.write(' ');
    buf.write(str[i]);
  }
  return buf.toString();
}

String _formatDate(String iso) {
  try {
    final d = DateTime.parse(iso);
    return DateFormat('dd MMM yyyy').format(d);
  } catch (_) {
    return iso;
  }
}

String _shortDate(String iso) {
  try {
    final d = DateTime.parse(iso);
    return DateFormat('dd.MM.yyyy').format(d);
  } catch (_) {
    return iso;
  }
}

// ─── Main Yordam Page ───────────────────────────────────

class YordamPage extends StatefulWidget {
  final YordamStore store;
  final VoidCallback? onBack;
  final dynamic localeStore;
  const YordamPage({super.key, required this.store, this.onBack, this.localeStore});
  @override
  State<YordamPage> createState() => _YordamPageState();
}

class _YordamPageState extends State<YordamPage> {
  int _tabIndex = 0;
  String? _detailId;
  bool _showAdmin = false;

  YordamStore get store => widget.store;

  void _openDetail(String id) => setState(() { _detailId = id; });
  void _closeDetail() => setState(() { _detailId = null; });
  void _openAdmin() => setState(() { _showAdmin = true; });
  void _closeAdmin() => setState(() { _showAdmin = false; });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        if (_showAdmin) {
          return _AdminScreen(store: store, onBack: _closeAdmin);
        }
        if (_detailId != null) {
          final req = store.getById(_detailId!);
          if (req != null) {
            return _DetailScreen(store: store, request: req, onBack: _closeDetail);
          }
        }
        return _buildMain(context);
      },
    );
  }

  Widget _buildMain(BuildContext context) {
    Widget body;
    switch (_tabIndex) {
      case 0:
        body = _HomeScreen(store: store, onOpenDetail: _openDetail, onOpenAdmin: _openAdmin, onBack: widget.onBack);
        break;
      case 1:
        body = _CompletedScreen(store: store, onOpenDetail: _openDetail, onBack: widget.onBack);
        break;
      case 2:
        body = _RegistryScreen(store: store, onOpenDetail: _openDetail, onBack: widget.onBack);
        break;
      default:
        body = _HomeScreen(store: store, onOpenDetail: _openDetail, onOpenAdmin: _openAdmin, onBack: widget.onBack);
    }

    return Scaffold(
      backgroundColor: _bgPrimary,
      body: body,
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: _bgCard,
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 20, offset: const Offset(0, -4))],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _navItem(0, Icons.volunteer_activism_rounded, 'Bosh sahifa'),
              _navItem(1, Icons.check_circle_rounded, 'Yakunlangan'),
              _navItem(2, Icons.people_rounded, "Kam ta'min"),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(int i, IconData icon, String label) {
    final selected = _tabIndex == i;
    return GestureDetector(
      onTap: () => setState(() { _tabIndex = i; _detailId = null; }),
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 24, color: selected ? _accent : Colors.grey.shade500),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: selected ? _accent : Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Home Screen ────────────────────────────────────────

class _HomeScreen extends StatefulWidget {
  final YordamStore store;
  final void Function(String) onOpenDetail;
  final VoidCallback onOpenAdmin;
  final VoidCallback? onBack;
  const _HomeScreen({required this.store, required this.onOpenDetail, required this.onOpenAdmin, this.onBack});
  @override
  State<_HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<_HomeScreen> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    var list = widget.store.activeRequests;
    if (_search.isNotEmpty) {
      list = list.where((r) => r.name.toLowerCase().contains(_search.toLowerCase())).toList();
    }

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _buildHeader()),
          SliverToBoxAdapter(child: _buildSearch()),
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 12),
              child: Text('Ularga yordam zarur', style: TextStyle(color: _textPrimary, fontSize: 20, fontWeight: FontWeight.bold)),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (ctx, i) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _RequestCard(request: list[i], onTap: () => widget.onOpenDetail(list[i].id)),
                ),
                childCount: list.length,
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 20)),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        children: [
          const SizedBox(width: 40),
          const Spacer(),
          Column(
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.volunteer_activism_rounded, color: _accent, size: 24),
                  const SizedBox(width: 8),
                  const Text('Yordam', style: TextStyle(color: _textPrimary, fontSize: 20, fontWeight: FontWeight.bold)),
                ],
              ),
              Text('powered by mahalla', style: TextStyle(color: _accent.withValues(alpha: 0.6), fontSize: 11)),
            ],
          ),
          const Spacer(),
          if (widget.onBack != null)
            GestureDetector(
              onTap: widget.onBack,
              child: Container(
                width: 40, height: 40,
                decoration: BoxDecoration(
                  color: _bgInput,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _border),
                ),
                child: const Icon(Icons.close_rounded, color: _textSecondary, size: 20),
              ),
            )
          else
            const SizedBox(width: 40),
        ],
      ),
    );
  }

  Widget _buildSearch() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: TextField(
        onChanged: (v) => setState(() => _search = v),
        style: const TextStyle(color: _textPrimary, fontSize: 15),
        decoration: InputDecoration(
          hintText: "Ism bo'yicha qidiring...",
          hintStyle: const TextStyle(color: _textSecondary, fontSize: 15),
          prefixIcon: const Icon(Icons.search, color: _textSecondary),
          filled: true,
          fillColor: _bgCard,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: _border)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: _border)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: _accent)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }
}

// ─── Request Card ───────────────────────────────────────

class _RequestCard extends StatelessWidget {
  final YordamRequest request;
  final VoidCallback onTap;
  const _RequestCard({required this.request, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _bgCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: request.isUrgent ? _accentOrange.withValues(alpha: 0.4) : _border),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 2))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (request.isUrgent)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: _accentOrange, borderRadius: BorderRadius.circular(8)),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('\u{1F6A8}', style: TextStyle(fontSize: 13)),
                      SizedBox(width: 4),
                      Text('Shoshilinch', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                      SizedBox(width: 4),
                      Icon(Icons.local_hospital, color: Colors.white, size: 14),
                    ],
                  ),
                ),
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.network(
                    request.photo, width: 90, height: 90, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 90, height: 90,
                      decoration: BoxDecoration(color: _bgInput, borderRadius: BorderRadius.circular(14)),
                      child: const Icon(Icons.person, color: _textSecondary, size: 36),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text(request.name, style: const TextStyle(color: _textPrimary, fontSize: 16, fontWeight: FontWeight.bold), maxLines: 2, overflow: TextOverflow.ellipsis)),
                          const Icon(Icons.chevron_right, color: _textSecondary, size: 22),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(request.location, style: const TextStyle(color: _textSecondary, fontSize: 13)),
                      const SizedBox(height: 6),
                      Container(height: 1, color: _border),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Text(getYordamCategory(request.category)?.icon ?? '', style: const TextStyle(fontSize: 14)),
                          const SizedBox(width: 6),
                          Text(request.categoryLabel, style: const TextStyle(color: _textSecondary, fontSize: 13)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text('Kerak: ${_formatAmount(request.goalAmount)} so\'m', style: const TextStyle(color: _textPrimary, fontSize: 15, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            _ProgressBar(progress: request.progress),
            const SizedBox(height: 8),
            Row(
              children: [
                const Text('\u{2764}\u{FE0F}', style: TextStyle(fontSize: 13)),
                const SizedBox(width: 4),
                Text('Yig\'ildi: ${_formatAmount(request.collectedAmount)}', style: const TextStyle(color: _heart, fontSize: 13, fontWeight: FontWeight.w500)),
                const Spacer(),
                const Text('\u{1F4E6}', style: TextStyle(fontSize: 13)),
                const SizedBox(width: 4),
                Text('Qoldi: ${_formatAmount(request.remaining)}', style: const TextStyle(color: _textSecondary, fontSize: 13)),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity, height: 44,
              child: ElevatedButton(
                onPressed: onTap,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _accent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Yordam berish', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                    SizedBox(width: 6),
                    Icon(Icons.arrow_forward, size: 18),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Progress Bar ───────────────────────────────────────

class _ProgressBar extends StatelessWidget {
  final double progress;
  const _ProgressBar({required this.progress});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 8,
      decoration: BoxDecoration(color: _bgInput, borderRadius: BorderRadius.circular(4)),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: progress.clamp(0, 1),
        child: Container(
          decoration: BoxDecoration(
            color: progress >= 1.0 ? _accentGreen : _accent,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
    );
  }
}

// ─── Detail Screen ──────────────────────────────────────

class _DetailScreen extends StatefulWidget {
  final YordamStore store;
  final YordamRequest request;
  final VoidCallback onBack;
  const _DetailScreen({required this.store, required this.request, required this.onBack});
  @override
  State<_DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<_DetailScreen> {
  int? _selectedAmount;
  final _customCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  bool _showSuccess = false;

  YordamRequest get req => widget.request;

  @override
  void dispose() { _customCtrl.dispose(); _nameCtrl.dispose(); super.dispose(); }

  int get _donateAmount {
    if (_customCtrl.text.isNotEmpty) return int.tryParse(_customCtrl.text) ?? 0;
    return _selectedAmount ?? 0;
  }

  void _donate() {
    final amount = _donateAmount;
    if (amount <= 0) return;
    widget.store.donate(req.id, amount, _nameCtrl.text);
    setState(() { _selectedAmount = null; _customCtrl.clear(); _nameCtrl.clear(); _showSuccess = true; });
    Future.delayed(const Duration(seconds: 3), () { if (mounted) setState(() => _showSuccess = false); });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgPrimary,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _buildHeader()),
              SliverToBoxAdapter(child: _buildPhoto()),
              SliverToBoxAdapter(child: _buildInfo()),
              SliverToBoxAdapter(child: _buildProgress()),
              SliverToBoxAdapter(child: _buildStats()),
              if (req.category == 'medical' && req.diagnosis != null)
                SliverToBoxAdapter(child: _buildMedical()),
              if (req.isPovertyRegistry)
                SliverToBoxAdapter(child: _buildPovertyBadge()),
              SliverToBoxAdapter(child: _buildFamily()),
              SliverToBoxAdapter(child: _buildStory()),
              SliverToBoxAdapter(child: _buildDonors()),
              if (!req.isClosed)
                SliverToBoxAdapter(child: _buildDonationForm())
              else
                SliverToBoxAdapter(child: _buildClosedBadge()),
              const SliverToBoxAdapter(child: SizedBox(height: 40)),
            ],
          ),
          if (_showSuccess)
            Positioned(
              bottom: 100, left: 20, right: 20,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  color: _accent,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [BoxShadow(color: _accent.withValues(alpha: 0.3), blurRadius: 20)],
                ),
                child: const Row(
                  children: [
                    Text('\u{2764}\u{FE0F}', style: TextStyle(fontSize: 20)),
                    SizedBox(width: 12),
                    Expanded(child: Text('Rahmat! Sizning yordamingiz qabul qilindi', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500))),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 20, 0),
        child: Row(
          children: [
            IconButton(icon: const Icon(Icons.arrow_back_rounded, color: _textPrimary), onPressed: widget.onBack),
            const Expanded(child: Text('Yordam kerak', textAlign: TextAlign.center, style: TextStyle(color: _textPrimary, fontSize: 18, fontWeight: FontWeight.bold))),
            const SizedBox(width: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildPhoto() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(child: Text(req.name, style: const TextStyle(color: _textPrimary, fontSize: 22, fontWeight: FontWeight.bold))),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: _accentLight, borderRadius: BorderRadius.circular(8)),
              child: Text('ID ${req.id.replaceAll('h', '')}', style: const TextStyle(color: _accent, fontSize: 12, fontWeight: FontWeight.w600)),
            ),
          ]),
          const SizedBox(height: 4),
          Text(req.location, style: const TextStyle(color: _textSecondary, fontSize: 14)),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.network(req.photo, width: double.infinity, height: 220, fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(width: double.infinity, height: 220, decoration: BoxDecoration(color: _bgInput, borderRadius: BorderRadius.circular(16)), child: const Icon(Icons.image, color: _textSecondary, size: 48)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfo() {
    if (!req.isUrgent) return const SizedBox();
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(color: _accentOrange, borderRadius: BorderRadius.circular(8)),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('\u{1F6A8}', style: TextStyle(fontSize: 14)),
            SizedBox(width: 6),
            Text('SHOSHILINCH', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildProgress() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: _bgCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: _border),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 8)]),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              const Text('Kerak: ', style: TextStyle(color: _textSecondary, fontSize: 14)),
              Text('${_formatAmount(req.goalAmount)} so\'m', style: const TextStyle(color: _textPrimary, fontSize: 20, fontWeight: FontWeight.bold)),
            ]),
            const SizedBox(height: 10),
            _ProgressBar(progress: req.progress),
            const SizedBox(height: 10),
            Row(children: [
              const Text('\u{2764}\u{FE0F}', style: TextStyle(fontSize: 14)),
              const SizedBox(width: 4),
              const Text('Yig\'ildi:', style: TextStyle(color: _textSecondary, fontSize: 13)),
              const Spacer(),
              const Text('\u{1F4B0}', style: TextStyle(fontSize: 14)),
              const SizedBox(width: 4),
              const Text('Qoldi:', style: TextStyle(color: _textSecondary, fontSize: 13)),
            ]),
            const SizedBox(height: 2),
            Row(children: [
              Text('${_formatAmount(req.collectedAmount)} so\'m', style: const TextStyle(color: _heart, fontSize: 15, fontWeight: FontWeight.bold)),
              const Spacer(),
              Text('${_formatAmount(req.remaining)} so\'m', style: const TextStyle(color: _textPrimary, fontSize: 15, fontWeight: FontWeight.bold)),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _buildStats() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Row(children: [
        Expanded(child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: _bgCard, borderRadius: BorderRadius.circular(14), border: Border.all(color: _border)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [const Icon(Icons.calendar_today, color: _accent, size: 16), const SizedBox(width: 6), const Text('Sana', style: TextStyle(color: _textSecondary, fontSize: 12))]),
            const SizedBox(height: 4),
            Text(_formatDate(req.createdAt), style: const TextStyle(color: _textPrimary, fontSize: 14, fontWeight: FontWeight.w600)),
          ]),
        )),
        const SizedBox(width: 10),
        Expanded(child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: _bgCard, borderRadius: BorderRadius.circular(14), border: Border.all(color: _border)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [const Icon(Icons.people, color: _accent, size: 16), const SizedBox(width: 6), const Text('Yordam berdi', style: TextStyle(color: _textSecondary, fontSize: 12))]),
            const SizedBox(height: 4),
            Text('${req.donorsCount} kishi', style: const TextStyle(color: _textPrimary, fontSize: 14, fontWeight: FontWeight.w600)),
          ]),
        )),
      ]),
    );
  }

  Widget _buildMedical() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: _bgCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: _border)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Tashxis', style: TextStyle(color: _textSecondary, fontSize: 13)),
          const SizedBox(height: 4),
          Text(req.diagnosis ?? '', style: const TextStyle(color: _textPrimary, fontSize: 15, fontWeight: FontWeight.w600)),
          if (req.hospital != null) ...[
            const SizedBox(height: 12),
            const Text('Kasalxona', style: TextStyle(color: _textSecondary, fontSize: 13)),
            const SizedBox(height: 4),
            Text(req.hospital!, style: const TextStyle(color: _textPrimary, fontSize: 15, fontWeight: FontWeight.w600)),
          ],
        ]),
      ),
    );
  }

  Widget _buildPovertyBadge() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(color: _accentOrange.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(14)),
        child: const Row(children: [
          Text('\u{1F3DB}\u{FE0F}', style: TextStyle(fontSize: 20)),
          SizedBox(width: 10),
          Expanded(child: Text("Kambag'allar ro'yxatida", style: TextStyle(color: _accentOrange, fontSize: 14, fontWeight: FontWeight.w600))),
        ]),
      ),
    );
  }

  Widget _buildFamily() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: _bgCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: _border)),
        child: Column(children: [
          _infoRow(Icons.location_on, 'Manzil', req.location),
          const SizedBox(height: 10),
          _infoRow(Icons.family_restroom, 'Oila tarkibi', req.familyDetails),
        ]),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, color: _accent, size: 18),
      const SizedBox(width: 10),
      Text('$label: ', style: const TextStyle(color: _textSecondary, fontSize: 14)),
      Expanded(child: Text(value, style: const TextStyle(color: _textPrimary, fontSize: 14), textAlign: TextAlign.end)),
    ]);
  }

  Widget _buildStory() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: _bgCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: _border)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Hikoya', style: TextStyle(color: _textPrimary, fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Text(req.story, style: const TextStyle(color: _textSecondary, fontSize: 15, height: 1.6)),
        ]),
      ),
    );
  }

  Widget _buildDonors() {
    final donors = req.donations.take(5).toList();
    if (donors.isEmpty) return const SizedBox();
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: _bgCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: _border)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Oxirgi yordam berganlar', style: TextStyle(color: _textPrimary, fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          ...donors.map((d) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(children: [
              const Icon(Icons.person, color: _textSecondary, size: 18),
              const SizedBox(width: 8),
              Text(d.donorName, style: const TextStyle(color: _textPrimary, fontSize: 14)),
              const Text(' \u2014 ', style: TextStyle(color: _textSecondary)),
              Text('${_formatAmount(d.amount)} so\'m', style: const TextStyle(color: _accent, fontSize: 14, fontWeight: FontWeight.w600)),
              const Spacer(),
              Text(_shortDate(d.date), style: const TextStyle(color: _textSecondary, fontSize: 12)),
            ]),
          )),
        ]),
      ),
    );
  }

  Widget _buildDonationForm() {
    final quickAmounts = [10000, 50000, 100000, 500000];
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: _bgCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: _border)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Yordam miqdori', style: TextStyle(color: _textPrimary, fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          TextField(
            controller: _customCtrl,
            keyboardType: TextInputType.number,
            style: const TextStyle(color: _textPrimary, fontSize: 16),
            onChanged: (_) => setState(() => _selectedAmount = null),
            decoration: _inputDeco('Summa kiriting...'),
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8, crossAxisSpacing: 8, childAspectRatio: 3.2,
            children: quickAmounts.map((amt) {
              final selected = _selectedAmount == amt && _customCtrl.text.isEmpty;
              return GestureDetector(
                onTap: () => setState(() { _selectedAmount = amt; _customCtrl.clear(); }),
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected ? _accent : _bgInput,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: selected ? _accent : _border),
                  ),
                  child: Text('${_formatAmount(amt)} so\'m', style: TextStyle(color: selected ? Colors.white : _textPrimary, fontSize: 14, fontWeight: FontWeight.w600)),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () => setState(() { _selectedAmount = req.remaining; _customCtrl.clear(); }),
            child: Container(
              width: double.infinity, padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(color: _accentLight, borderRadius: BorderRadius.circular(12)),
              child: Text("Barcha summa: ${_formatAmount(req.remaining)} so'm", textAlign: TextAlign.center,
                  style: const TextStyle(color: _accent, fontSize: 14, fontWeight: FontWeight.w600)),
            ),
          ),
          const SizedBox(height: 16),
          const Text('Ismingiz (ixtiyoriy)', style: TextStyle(color: _textSecondary, fontSize: 13)),
          const SizedBox(height: 6),
          TextField(controller: _nameCtrl, style: const TextStyle(color: _textPrimary, fontSize: 15), decoration: _inputDeco("bo'sh qolsa Anonim bo'ladi")),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity, height: 52,
            child: ElevatedButton(
              onPressed: _donateAmount > 0 ? _donate : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: _accent, foregroundColor: Colors.white,
                disabledBackgroundColor: _bgInput, disabledForegroundColor: _textSecondary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), elevation: 0,
              ),
              child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text('\u{2764}\u{FE0F} ', style: TextStyle(fontSize: 18)),
                Text('YORDAM BERISH', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ]),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _buildClosedBadge() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(color: _accentGreen.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(14)),
        child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.check_circle, color: _accentGreen, size: 22),
          SizedBox(width: 8),
          Text("Yig'im yakunlandi", style: TextStyle(color: _accentGreen, fontSize: 16, fontWeight: FontWeight.bold)),
        ]),
      ),
    );
  }

  InputDecoration _inputDeco(String hint) => InputDecoration(
    hintText: hint, hintStyle: const TextStyle(color: _textSecondary, fontSize: 14),
    filled: true, fillColor: _bgInput,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: _border)),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: _border)),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: _accent)),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
  );
}

// ─── Completed Screen ───────────────────────────────────

class _CompletedScreen extends StatefulWidget {
  final YordamStore store;
  final void Function(String) onOpenDetail;
  final VoidCallback? onBack;
  const _CompletedScreen({required this.store, required this.onOpenDetail, this.onBack});
  @override
  State<_CompletedScreen> createState() => _CompletedScreenState();
}

class _CompletedScreenState extends State<_CompletedScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Row(children: [
            const Expanded(child: Text('Yakunlangan', textAlign: TextAlign.center, style: TextStyle(color: _textPrimary, fontSize: 20, fontWeight: FontWeight.bold))),
            if (widget.onBack != null)
              GestureDetector(
                onTap: widget.onBack,
                child: Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(color: _bgInput, borderRadius: BorderRadius.circular(10), border: Border.all(color: _border)),
                  child: const Icon(Icons.close_rounded, color: _textSecondary, size: 18),
                ),
              ),
          ]),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            height: 48,
            decoration: BoxDecoration(color: _bgInput, borderRadius: BorderRadius.circular(14)),
            child: Row(children: [_tabBtn(0, "Yopilgan yig'imlar"), _tabBtn(1, 'Yordamlashdi')]),
          ),
        ),
        const SizedBox(height: 16),
        Expanded(child: _tab == 0 ? _buildClosedList() : _buildStories()),
      ]),
    );
  }

  Widget _tabBtn(int i, String label) {
    final selected = _tab == i;
    return Expanded(child: GestureDetector(
      onTap: () => setState(() => _tab = i),
      child: Container(
        alignment: Alignment.center, margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(color: selected ? _accent : Colors.transparent, borderRadius: BorderRadius.circular(10)),
        child: Text(label, style: TextStyle(color: selected ? Colors.white : _textSecondary, fontSize: 13, fontWeight: FontWeight.w600)),
      ),
    ));
  }

  Widget _buildClosedList() {
    final closed = widget.store.closedRequests;
    if (closed.isEmpty) return const Center(child: Text("Hozircha yakunlangan yig'imlar yo'q", style: TextStyle(color: _textSecondary)));
    final groups = <String, List<YordamRequest>>{};
    for (final r in closed) {
      final d = DateTime.tryParse(r.closedAt ?? r.createdAt);
      final key = d != null ? DateFormat('MMMM yyyy').format(d) : 'Noma\'lum';
      groups.putIfAbsent(key, () => []).add(r);
    }
    return ListView(padding: const EdgeInsets.symmetric(horizontal: 16), children: [
      for (final entry in groups.entries) ...[
        Padding(padding: const EdgeInsets.only(left: 4, bottom: 8, top: 4), child: Text(entry.key, style: const TextStyle(color: _textPrimary, fontSize: 16, fontWeight: FontWeight.bold))),
        ...entry.value.map((r) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _CompletedCard(request: r, onTap: () => widget.onOpenDetail(r.id)),
        )),
      ],
    ]);
  }

  Widget _buildStories() {
    final closed = widget.store.closedRequests;
    if (closed.isEmpty) return const Center(child: Text("Hozircha hikoyalar yo'q", style: TextStyle(color: _textSecondary)));
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 0.65),
      itemCount: closed.length,
      itemBuilder: (ctx, i) {
        final r = closed[i];
        return GestureDetector(
          onTap: () => widget.onOpenDetail(r.id),
          child: Container(
            decoration: BoxDecoration(color: _bgCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: _border)),
            clipBehavior: Clip.antiAlias,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Image.network(r.photo, width: double.infinity, height: 120, fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(height: 120, color: _bgInput, child: const Center(child: Icon(Icons.image, color: _textSecondary)))),
              Padding(padding: const EdgeInsets.all(10), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(r.name, style: const TextStyle(color: _textPrimary, fontSize: 14, fontWeight: FontWeight.bold), maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Text(r.story, style: const TextStyle(color: _textSecondary, fontSize: 12), maxLines: 3, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 8),
                Row(children: [
                  Text("Hikoyani o'qish", style: TextStyle(color: _accent, fontSize: 12, fontWeight: FontWeight.w600)),
                  const SizedBox(width: 4),
                  Icon(Icons.arrow_forward, color: _accent, size: 14),
                ]),
              ])),
            ]),
          ),
        );
      },
    );
  }
}

class _CompletedCard extends StatelessWidget {
  final YordamRequest request;
  final VoidCallback onTap;
  const _CompletedCard({required this.request, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: _bgCard, borderRadius: BorderRadius.circular(20), border: Border.all(color: _border),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10)]),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            ClipRRect(borderRadius: BorderRadius.circular(14), child: Image.network(request.photo, width: 80, height: 80, fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(width: 80, height: 80, color: _bgInput, child: const Icon(Icons.person, color: _textSecondary)))),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(request.name, style: const TextStyle(color: _textPrimary, fontSize: 16, fontWeight: FontWeight.bold), maxLines: 2, overflow: TextOverflow.ellipsis)),
                const Icon(Icons.chevron_right, color: _textSecondary),
              ]),
              const SizedBox(height: 4),
              Text(request.location, style: const TextStyle(color: _textSecondary, fontSize: 13)),
              const SizedBox(height: 6),
              Text(request.categoryLabel, style: const TextStyle(color: _textSecondary, fontSize: 13)),
            ])),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            const Icon(Icons.check_circle, color: _accentGreen, size: 18),
            const SizedBox(width: 6),
            const Text("Yig'im yakunlandi", style: TextStyle(color: _accentGreen, fontSize: 13, fontWeight: FontWeight.w500)),
          ]),
          const SizedBox(height: 8),
          _ProgressBar(progress: 1.0),
          const SizedBox(height: 8),
          Text("Yig'ilgan: ${_formatAmount(request.collectedAmount)} so'm", style: const TextStyle(color: _textPrimary, fontSize: 15, fontWeight: FontWeight.bold)),
        ]),
      ),
    );
  }
}

// ─── Registry Screen ────────────────────────────────────

class _RegistryScreen extends StatelessWidget {
  final YordamStore store;
  final void Function(String) onOpenDetail;
  final VoidCallback? onBack;
  const _RegistryScreen({required this.store, required this.onOpenDetail, this.onBack});

  @override
  Widget build(BuildContext context) {
    final poor = store.requests.where((r) => r.isPovertyRegistry).toList();
    return SafeArea(
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Row(children: [
            const Expanded(child: Text("Kam ta'minlanganlar", style: TextStyle(color: _textPrimary, fontSize: 20, fontWeight: FontWeight.bold))),
            if (onBack != null)
              GestureDetector(
                onTap: onBack,
                child: Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(color: _bgInput, borderRadius: BorderRadius.circular(10), border: Border.all(color: _border)),
                  child: const Icon(Icons.close_rounded, color: _textSecondary, size: 18),
                ),
              ),
          ]),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: poor.isEmpty
              ? const Center(child: Text("Ro'yxat bo'sh", style: TextStyle(color: _textSecondary)))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: poor.length,
                  itemBuilder: (ctx, i) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _RequestCard(request: poor[i], onTap: () => onOpenDetail(poor[i].id)),
                  ),
                ),
        ),
      ]),
    );
  }
}

// ─── Admin Screen ───────────────────────────────────────

class _AdminScreen extends StatefulWidget {
  final YordamStore store;
  final VoidCallback onBack;
  const _AdminScreen({required this.store, required this.onBack});
  @override
  State<_AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<_AdminScreen> {
  final _loginCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  String? _loginError;
  bool _showForm = false;
  String? _editingId;

  final _nameCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  final _locCtrl = TextEditingController();
  final _diagCtrl = TextEditingController();
  final _hospCtrl = TextEditingController();
  final _familyCtrl = TextEditingController();
  final _storyCtrl = TextEditingController();
  final _goalCtrl = TextEditingController();
  final _phoneAddCtrl = TextEditingController();
  String _selCategory = 'medical';
  bool _isUrgent = false;
  bool _isPoverty = false;

  YordamStore get store => widget.store;

  @override
  void dispose() {
    _loginCtrl.dispose(); _passCtrl.dispose(); _nameCtrl.dispose(); _ageCtrl.dispose();
    _locCtrl.dispose(); _diagCtrl.dispose(); _hospCtrl.dispose(); _familyCtrl.dispose();
    _storyCtrl.dispose(); _goalCtrl.dispose(); _phoneAddCtrl.dispose(); super.dispose();
  }

  void _tryLogin() {
    if (store.adminLogin(_loginCtrl.text, _passCtrl.text)) {
      setState(() => _loginError = null);
    } else {
      setState(() => _loginError = 'Login yoki parol noto\'g\'ri');
    }
  }

  void _openCreateForm() {
    _editingId = null;
    _nameCtrl.clear(); _ageCtrl.clear(); _locCtrl.text = 'Chilonzor-9 MFY, Toshkent';
    _diagCtrl.clear(); _hospCtrl.clear(); _familyCtrl.clear(); _storyCtrl.clear(); _goalCtrl.clear();
    _selCategory = 'medical'; _isUrgent = false; _isPoverty = false;
    setState(() => _showForm = true);
  }

  void _openEditForm(YordamRequest r) {
    _editingId = r.id; _nameCtrl.text = r.name; _ageCtrl.text = r.age?.toString() ?? '';
    _locCtrl.text = r.location; _diagCtrl.text = r.diagnosis ?? ''; _hospCtrl.text = r.hospital ?? '';
    _familyCtrl.text = r.familyDetails; _storyCtrl.text = r.story; _goalCtrl.text = r.goalAmount.toString();
    _selCategory = r.category; _isUrgent = r.isUrgent; _isPoverty = r.isPovertyRegistry;
    setState(() => _showForm = true);
  }

  void _saveForm() {
    if (_nameCtrl.text.isEmpty || _storyCtrl.text.isEmpty || _goalCtrl.text.isEmpty) return;
    final cat = getYordamCategory(_selCategory);
    final req = YordamRequest(
      id: _editingId ?? 'h${DateTime.now().millisecondsSinceEpoch}',
      mahallId: 'm1', status: 'active', name: _nameCtrl.text, age: int.tryParse(_ageCtrl.text),
      photo: 'https://picsum.photos/seed/${DateTime.now().millisecondsSinceEpoch}/400/300',
      location: _locCtrl.text, story: _storyCtrl.text, category: _selCategory, categoryLabel: cat?.uz ?? _selCategory,
      urgency: _isUrgent ? 'urgent' : 'normal', diagnosis: _diagCtrl.text.isNotEmpty ? _diagCtrl.text : null,
      hospital: _hospCtrl.text.isNotEmpty ? _hospCtrl.text : null, familySize: 1, familyDetails: _familyCtrl.text,
      isPovertyRegistry: _isPoverty, goalAmount: int.tryParse(_goalCtrl.text) ?? 0,
      collectedAmount: _editingId != null ? (store.getById(_editingId!)?.collectedAmount ?? 0) : 0,
      donorsCount: _editingId != null ? (store.getById(_editingId!)?.donorsCount ?? 0) : 0,
      createdAt: _editingId != null ? (store.getById(_editingId!)?.createdAt ?? DateTime.now().toIso8601String()) : DateTime.now().toIso8601String(),
      donations: _editingId != null ? (store.getById(_editingId!)?.donations ?? []) : [],
    );
    if (_editingId != null) { store.updateRequest(req); } else { store.addRequest(req); }
    setState(() => _showForm = false);
  }

  @override
  Widget build(BuildContext context) {
    if (!store.adminLoggedIn) return _buildLogin();
    if (_showForm) return _buildFormScreen();
    return _buildDashboard();
  }

  InputDecoration _inputDeco(String hint) => InputDecoration(
    hintText: hint, hintStyle: const TextStyle(color: _textSecondary, fontSize: 14),
    filled: true, fillColor: _bgInput,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: _border)),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: _border)),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: _accent)),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
  );

  Widget _buildLogin() {
    return Scaffold(
      backgroundColor: _bgPrimary,
      body: SafeArea(child: Center(child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          IconButton(icon: const Icon(Icons.arrow_back_rounded, color: _textPrimary), onPressed: widget.onBack),
          const SizedBox(height: 16),
          const Text('Mahalla Raisi', style: TextStyle(color: _textPrimary, fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('Tizimga kirish', style: TextStyle(color: _textSecondary, fontSize: 14)),
          const SizedBox(height: 32),
          TextField(controller: _loginCtrl, style: const TextStyle(color: _textPrimary), decoration: _inputDeco('Login')),
          const SizedBox(height: 12),
          TextField(controller: _passCtrl, obscureText: true, style: const TextStyle(color: _textPrimary), decoration: _inputDeco('Parol')),
          if (_loginError != null) ...[const SizedBox(height: 12), Text(_loginError!, style: const TextStyle(color: _accentOrange, fontSize: 13))],
          const SizedBox(height: 20),
          SizedBox(width: double.infinity, height: 52, child: ElevatedButton(
            onPressed: _tryLogin,
            style: ElevatedButton.styleFrom(backgroundColor: _accent, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
            child: const Text('KIRISH', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          )),
          const SizedBox(height: 16),
          const Text('Demo: raisi / 1234', style: TextStyle(color: _accent, fontSize: 13)),
        ]),
      ))),
    );
  }

  Widget _buildDashboard() {
    final active = store.activeRequests;
    final closed = store.closedRequests;
    final residents = store.getResidents('m1');

    return Scaffold(
      backgroundColor: _bgPrimary,
      body: SafeArea(child: CustomScrollView(slivers: [
        SliverToBoxAdapter(child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
          child: Row(children: [
            IconButton(icon: const Icon(Icons.arrow_back_rounded, color: _textPrimary), onPressed: widget.onBack),
            const Expanded(child: Column(children: [
              Text('Mahalla Raisi Kabineti', style: TextStyle(color: _textPrimary, fontSize: 16, fontWeight: FontWeight.bold)),
              Text('Chilonzor-9 MFY', style: TextStyle(color: _textSecondary, fontSize: 12)),
            ])),
            TextButton(onPressed: () { store.adminLogout(); setState(() {}); }, child: const Text('Chiqish', style: TextStyle(color: _accentOrange, fontSize: 13))),
          ]),
        )),
        SliverToBoxAdapter(child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: SizedBox(width: double.infinity, height: 48, child: ElevatedButton.icon(
            onPressed: _openCreateForm, icon: const Icon(Icons.add, size: 20),
            label: const Text("Yangi ariza qo'shish", style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            style: ElevatedButton.styleFrom(backgroundColor: _accentGreen, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
          )),
        )),
        SliverToBoxAdapter(child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Row(children: [
            _statBox('${active.length}', 'Faol', _accent),
            const SizedBox(width: 10),
            _statBox('${closed.length}', 'Yopildi', _accentGreen),
            const SizedBox(width: 10),
            _statBox('${store.totalDonors}', 'Donorlar', _accentOrange),
          ]),
        )),
        SliverToBoxAdapter(child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: Text("Jami: ${_formatAmount(store.totalCollected)} so'm", style: const TextStyle(color: _textPrimary, fontSize: 15, fontWeight: FontWeight.bold)),
        )),
        const SliverToBoxAdapter(child: Padding(padding: EdgeInsets.fromLTRB(20, 20, 20, 8), child: Text('Faol arizalar', style: TextStyle(color: _textPrimary, fontSize: 18, fontWeight: FontWeight.bold)))),
        SliverList(delegate: SliverChildBuilderDelegate(
          (ctx, i) => Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 10), child: _AdminCard(request: active[i], onEdit: () => _openEditForm(active[i]), onClose: () => store.closeRequest(active[i].id))),
          childCount: active.length,
        )),
        const SliverToBoxAdapter(child: Padding(padding: EdgeInsets.fromLTRB(20, 20, 20, 8), child: Text("A'zolar", style: TextStyle(color: _textPrimary, fontSize: 18, fontWeight: FontWeight.bold)))),
        SliverToBoxAdapter(child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: Row(children: [
            Expanded(child: TextField(controller: _phoneAddCtrl, style: const TextStyle(color: _textPrimary, fontSize: 14), keyboardType: TextInputType.phone, decoration: _inputDeco('+998...'))),
            const SizedBox(width: 8),
            IconButton(onPressed: () {
              var phone = _phoneAddCtrl.text.trim();
              if (phone.isNotEmpty) { if (!phone.startsWith('+')) phone = '+$phone'; store.addResident('m1', phone); _phoneAddCtrl.clear(); setState(() {}); }
            }, icon: const Icon(Icons.add_circle, color: _accentGreen, size: 32)),
          ]),
        )),
        SliverList(delegate: SliverChildBuilderDelegate(
          (ctx, i) => Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 6),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(color: _bgCard, borderRadius: BorderRadius.circular(10), border: Border.all(color: _border)),
              child: Row(children: [
                const Icon(Icons.phone, color: _textSecondary, size: 18), const SizedBox(width: 10),
                Text(residents[i], style: const TextStyle(color: _textPrimary, fontSize: 14)),
                const Spacer(),
                GestureDetector(onTap: () { store.removeResident('m1', residents[i]); setState(() {}); }, child: const Icon(Icons.delete_outline, color: _accentOrange, size: 20)),
              ]),
            ),
          ),
          childCount: residents.length,
        )),
        const SliverToBoxAdapter(child: SizedBox(height: 40)),
      ])),
    );
  }

  Widget _statBox(String value, String label, Color color) {
    return Expanded(child: Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(color: _bgCard, borderRadius: BorderRadius.circular(14), border: Border.all(color: _border),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 8)]),
      child: Column(children: [
        Text(value, style: TextStyle(color: color, fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: _textSecondary, fontSize: 12)),
      ]),
    ));
  }

  Widget _buildFormScreen() {
    return Scaffold(
      backgroundColor: _bgPrimary,
      body: SafeArea(child: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(8, 8, 20, 0), child: Row(children: [
          IconButton(icon: const Icon(Icons.arrow_back_rounded, color: _textPrimary), onPressed: () => setState(() => _showForm = false)),
          Expanded(child: Text(_editingId != null ? 'Tahrirlash' : "Yangi ariza", textAlign: TextAlign.center, style: const TextStyle(color: _textPrimary, fontSize: 18, fontWeight: FontWeight.bold))),
          const SizedBox(width: 40),
        ])),
        Expanded(child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _formLabel('Ism-familiya *'),
            TextField(controller: _nameCtrl, style: const TextStyle(color: _textPrimary), decoration: _inputDeco('Ism-familiya')),
            const SizedBox(height: 14),
            _formLabel('Yosh (bolalar uchun)'),
            TextField(controller: _ageCtrl, keyboardType: TextInputType.number, style: const TextStyle(color: _textPrimary), decoration: _inputDeco('Yosh')),
            const SizedBox(height: 14),
            _formLabel('Manzil *'),
            TextField(controller: _locCtrl, style: const TextStyle(color: _textPrimary), decoration: _inputDeco('Manzil')),
            const SizedBox(height: 14),
            _formLabel('Yordam turi *'),
            Wrap(spacing: 8, runSpacing: 8, children: yordamCategories.map((c) {
              final sel = _selCategory == c.id;
              return GestureDetector(
                onTap: () => setState(() => _selCategory = c.id),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(color: sel ? _accent : _bgInput, borderRadius: BorderRadius.circular(10), border: Border.all(color: sel ? _accent : _border)),
                  child: Text('${c.icon} ${c.uz}', style: TextStyle(color: sel ? Colors.white : _textPrimary, fontSize: 13)),
                ),
              );
            }).toList()),
            const SizedBox(height: 14),
            _formLabel('Shoshilinchmi?'),
            Row(children: [
              _toggleBtn('Ha \u{1F6A8}', _isUrgent, () => setState(() => _isUrgent = true)),
              const SizedBox(width: 8),
              _toggleBtn("Yo'q", !_isUrgent, () => setState(() => _isUrgent = false)),
            ]),
            const SizedBox(height: 14),
            _formLabel('Tashxis'),
            TextField(controller: _diagCtrl, style: const TextStyle(color: _textPrimary), decoration: _inputDeco('Tashxis')),
            const SizedBox(height: 14),
            _formLabel('Kasalxona'),
            TextField(controller: _hospCtrl, style: const TextStyle(color: _textPrimary), decoration: _inputDeco('Kasalxona')),
            const SizedBox(height: 14),
            _formLabel('Oila tarkibi'),
            TextField(controller: _familyCtrl, style: const TextStyle(color: _textPrimary), decoration: _inputDeco('Oila tarkibi')),
            const SizedBox(height: 14),
            _formLabel("Kambag'allar ro'yxatida?"),
            Row(children: [
              _toggleBtn('Ha', _isPoverty, () => setState(() => _isPoverty = true)),
              const SizedBox(width: 8),
              _toggleBtn("Yo'q", !_isPoverty, () => setState(() => _isPoverty = false)),
            ]),
            const SizedBox(height: 14),
            _formLabel('Hikoya *'),
            TextField(controller: _storyCtrl, maxLines: 4, style: const TextStyle(color: _textPrimary), decoration: _inputDeco('Kamida 50 belgi...')),
            const SizedBox(height: 14),
            _formLabel("Kerakli summa (so'm) *"),
            TextField(controller: _goalCtrl, keyboardType: TextInputType.number, style: const TextStyle(color: _textPrimary), decoration: _inputDeco("Masalan: 5000000")),
            const SizedBox(height: 24),
            SizedBox(width: double.infinity, height: 52, child: ElevatedButton(
              onPressed: _saveForm,
              style: ElevatedButton.styleFrom(backgroundColor: _accent, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
              child: const Text('SAQLASH', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            )),
            const SizedBox(height: 20),
          ]),
        )),
      ])),
    );
  }

  Widget _formLabel(String text) => Padding(padding: const EdgeInsets.only(bottom: 6), child: Text(text, style: const TextStyle(color: _textSecondary, fontSize: 13)));

  Widget _toggleBtn(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(onTap: onTap, child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(color: selected ? _accent : _bgInput, borderRadius: BorderRadius.circular(10), border: Border.all(color: selected ? _accent : _border)),
      child: Text(label, style: TextStyle(color: selected ? Colors.white : _textPrimary, fontSize: 14)),
    ));
  }
}

class _AdminCard extends StatelessWidget {
  final YordamRequest request;
  final VoidCallback onEdit;
  final VoidCallback onClose;
  const _AdminCard({required this.request, required this.onEdit, required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: _bgCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: _border),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10)]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.network(request.photo, width: 60, height: 60, fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(width: 60, height: 60, color: _bgInput))),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(request.name, style: const TextStyle(color: _textPrimary, fontSize: 15, fontWeight: FontWeight.bold)),
            const SizedBox(height: 2),
            Text(request.categoryLabel, style: const TextStyle(color: _textSecondary, fontSize: 12)),
          ])),
          if (request.isUrgent) Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(color: _accentOrange, borderRadius: BorderRadius.circular(6)),
            child: const Text('\u{1F6A8}', style: TextStyle(fontSize: 14)),
          ),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: _ProgressBar(progress: request.progress)),
          const SizedBox(width: 8),
          Text('${(request.progress * 100).toInt()}%', style: const TextStyle(color: _textSecondary, fontSize: 12)),
          Text(' \u2022 ${request.donorsCount} kishi', style: const TextStyle(color: _textSecondary, fontSize: 12)),
        ]),
        const SizedBox(height: 6),
        Text('${_formatAmount(request.collectedAmount)} / ${_formatAmount(request.goalAmount)} so\'m', style: const TextStyle(color: _textPrimary, fontSize: 13)),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: OutlinedButton.icon(
            onPressed: onEdit, icon: const Icon(Icons.edit, size: 16), label: const Text('Tahrirlash', style: TextStyle(fontSize: 13)),
            style: OutlinedButton.styleFrom(foregroundColor: _accent, side: const BorderSide(color: _accent), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), padding: const EdgeInsets.symmetric(vertical: 10)),
          )),
          const SizedBox(width: 8),
          Expanded(child: ElevatedButton.icon(
            onPressed: onClose, icon: const Icon(Icons.check_circle, size: 16), label: const Text('Yopish', style: TextStyle(fontSize: 13)),
            style: ElevatedButton.styleFrom(backgroundColor: _accentGreen, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), padding: const EdgeInsets.symmetric(vertical: 10)),
          )),
        ]),
      ]),
    );
  }
}
