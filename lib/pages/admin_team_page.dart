import 'package:flutter/material.dart';
import '../data/constants.dart';
import '../data/complaint_store.dart';
import '../data/locale_store.dart';

class AdminTeamPage extends StatelessWidget {
  final ComplaintStore store;
  final LocaleStore localeStore;
  const AdminTeamPage({super.key, required this.store, required this.localeStore});

  String _tr(String key) => localeStore.tr(key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent, elevation: 0, scrolledUnderElevation: 0,
        title: Text(_tr('team'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: kText)),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (ctx, _) {
          return ListenableBuilder(
            listenable: localeStore,
            builder: (ctx2, _) {
              return ListView.builder(
                padding: const EdgeInsets.all(kPad),
                itemCount: workers.length,
                itemBuilder: (ctx, i) {
                  final w = workers[i];
                  final assigned = store.complaints.where((c) => c.assignedTo == w.id).length;
                  final inprogress = store.complaints.where((c) => c.assignedTo == w.id && c.status == 'inprogress').length;
                  final resolved = store.complaints.where((c) => c.assignedTo == w.id && c.status == 'resolved').length;
                  final isActive = assigned > 0 && inprogress > 0;
                  final locale = localeStore.locale;
                  final workerName = locale == 'ru' ? w.ru : locale == 'uz_cyrl' ? w.uz : w.uz;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(kPad),
                    decoration: BoxDecoration(
                      color: kCard,
                      borderRadius: BorderRadius.circular(kRadius),
                      border: Border.all(color: kBorder),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4))],
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 56, height: 56,
                              decoration: BoxDecoration(
                                color: kPrimary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: kPrimary.withValues(alpha: 0.2), width: 2),
                              ),
                              child: Center(child: Text(w.emoji, style: const TextStyle(fontSize: 28))),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(workerName, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: kText)),
                                  Text(locale == 'ru' ? w.uz : w.ru, style: const TextStyle(fontSize: 12, color: kTextSub)),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: isActive ? kSuccess.withValues(alpha: 0.1) : kTextSub.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 8, height: 8,
                                    decoration: BoxDecoration(
                                      color: isActive ? kSuccess : kTextSub.withValues(alpha: 0.4),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    isActive ? _tr('active') : _tr('waiting'),
                                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: isActive ? kSuccess : kTextSub),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            _miniStat(_tr('assigned'), assigned, kPrimary),
                            const SizedBox(width: 8),
                            _miniStat(_tr('in_progress'), inprogress, kWarning),
                            const SizedBox(width: 8),
                            _miniStat(_tr('resolved'), resolved, kSuccess),
                          ],
                        ),
                        if (assigned > 0) ...[
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: assigned > 0 ? resolved / assigned : 0,
                              backgroundColor: kBorder,
                              color: kSuccess,
                              minHeight: 6,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              '${assigned > 0 ? (resolved / assigned * 100).round() : 0}% ${_tr('completed_pct')}',
                              style: const TextStyle(fontSize: 11, color: kTextSub),
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _miniStat(String label, int value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text('$value', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: color)),
            Text(label, style: TextStyle(fontSize: 10, color: color)),
          ],
        ),
      ),
    );
  }
}
