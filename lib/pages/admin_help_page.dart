import 'package:flutter/material.dart';
import '../data/constants.dart';
import '../data/locale_store.dart';

class AdminHelpPage extends StatefulWidget {
  final LocaleStore localeStore;
  const AdminHelpPage({super.key, required this.localeStore});
  @override
  State<AdminHelpPage> createState() => _AdminHelpPageState();
}

class _AdminHelpPageState extends State<AdminHelpPage> {
  String _search = '';
  final Set<int> _expanded = {};

  String _tr(String key) => widget.localeStore.tr(key);

  List<_Faq> get _faqs => [
    _Faq(q: _tr('faq1_q'), a: _tr('faq1_a')),
    _Faq(q: _tr('faq2_q'), a: _tr('faq2_a')),
    _Faq(q: _tr('faq3_q'), a: _tr('faq3_a')),
    _Faq(q: _tr('faq4_q'), a: _tr('faq4_a')),
    _Faq(q: _tr('faq5_q'), a: _tr('faq5_a')),
    _Faq(q: _tr('faq6_q'), a: _tr('faq6_a')),
  ];

  @override
  Widget build(BuildContext context) {
    final faqs = _faqs;
    final filtered = _search.isEmpty
        ? faqs
        : faqs.where((f) => f.q.toLowerCase().contains(_search.toLowerCase()) || f.a.toLowerCase().contains(_search.toLowerCase())).toList();

    return ListenableBuilder(
      listenable: widget.localeStore,
      builder: (ctx, _) {
        return Scaffold(
          backgroundColor: kBg,
          appBar: AppBar(
            backgroundColor: Colors.transparent, elevation: 0, scrolledUnderElevation: 0,
            title: Text(_tr('help'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: kText)),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(kPad),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  onChanged: (v) => setState(() => _search = v),
                  decoration: InputDecoration(
                    hintText: _tr('help_search'),
                    hintStyle: TextStyle(color: kTextSub.withValues(alpha: 0.5), fontSize: 15),
                    prefixIcon: const Icon(Icons.search_rounded, color: kTextSub),
                    filled: true, fillColor: kCard,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(kRadius), borderSide: const BorderSide(color: kBorder)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(kRadius), borderSide: const BorderSide(color: kBorder)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(kRadius), borderSide: const BorderSide(color: kPrimary, width: 2)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(child: _helpCat(Icons.menu_book_rounded, _tr('help_guide'), _tr('help_guide_sub'), kPrimary)),
                    const SizedBox(width: 12),
                    Expanded(child: _helpCat(Icons.play_circle_rounded, _tr('help_video'), _tr('help_video_sub'), const Color(0xFFA29BFE))),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _helpCat(Icons.forum_rounded, _tr('help_community'), _tr('help_community_sub'), kSuccess)),
                    const SizedBox(width: 12),
                    Expanded(child: _helpCat(Icons.support_agent_rounded, _tr('help_support'), _tr('help_support_sub'), kWarning)),
                  ],
                ),
                const SizedBox(height: 24),
                Text(_tr('help_faq'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: kText)),
                const SizedBox(height: 12),
                ...filtered.asMap().entries.map((e) {
                  final i = e.key;
                  final faq = e.value;
                  final isOpen = _expanded.contains(i);
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: kCard,
                      borderRadius: BorderRadius.circular(kRadius),
                      border: Border.all(color: isOpen ? kPrimary.withValues(alpha: 0.3) : kBorder),
                    ),
                    child: Column(
                      children: [
                        GestureDetector(
                          onTap: () => setState(() {
                            if (isOpen) _expanded.remove(i); else _expanded.add(i);
                          }),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Container(
                                  width: 32, height: 32,
                                  decoration: BoxDecoration(color: kPrimary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                                  child: Center(child: Text('${i + 1}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: kPrimary))),
                                ),
                                const SizedBox(width: 12),
                                Expanded(child: Text(faq.q, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: kText))),
                                Icon(isOpen ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded, color: kTextSub),
                              ],
                            ),
                          ),
                        ),
                        if (isOpen) Container(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(color: kBg, borderRadius: BorderRadius.circular(kRadiusSm)),
                            child: Text(faq.a, style: const TextStyle(fontSize: 13, color: kTextSub, height: 1.5)),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _helpCat(IconData icon, String title, String sub, Color color) {
    return Container(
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
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 10),
          Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: kText)),
          Text(sub, style: const TextStyle(fontSize: 11, color: kTextSub)),
        ],
      ),
    );
  }
}

class _Faq {
  final String q, a;
  _Faq({required this.q, required this.a});
}
