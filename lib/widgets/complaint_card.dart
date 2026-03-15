import 'package:flutter/material.dart';
import '../data/constants.dart';
import '../data/strings.dart';
import '../models/complaint.dart';
import 'status_badge.dart';

class ComplaintCard extends StatelessWidget {
  final Complaint complaint;
  final VoidCallback? onTap;
  final bool showAssignee;
  final String locale;

  const ComplaintCard({super.key, required this.complaint, this.onTap, this.showAssignee = false, this.locale = 'uz'});

  @override
  Widget build(BuildContext context) {
    final cat = getCategoryById(complaint.category);
    final worker = complaint.assignedTo != null ? getWorkerById(complaint.assignedTo!) : null;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: kCard,
          borderRadius: BorderRadius.circular(kRadius),
          border: Border.all(color: kBorder.withValues(alpha: 0.5)),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(
                    color: (cat?.color ?? kPrimary).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(child: Text(cat?.icon ?? '', style: const TextStyle(fontSize: 20))),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(complaint.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: kText), maxLines: 1, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 2),
                      Text(cat != null ? categoryLabel(cat, locale) : '', style: TextStyle(fontSize: 12, color: cat?.color ?? kTextSub)),
                    ],
                  ),
                ),
                StatusBadge(status: complaint.status, locale: locale),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16, runSpacing: 4,
              children: [
                _infoChip(Icons.person_outline_rounded, complaint.citizenName),
                _infoChip(Icons.location_on_outlined, complaint.address),
                _infoChip(Icons.access_time_rounded, _ago(complaint.createdAt)),
              ],
            ),
            if (showAssignee) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: worker != null ? kPrimaryLight : const Color(0xFFFFF0ED),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  "${AppStrings.get('assigned_to', locale)}: ${worker != null ? '${worker.emoji} ${workerLabel(worker, locale)}' : '⏳ ${AppStrings.get('not_assigned', locale)}'}",
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: worker != null ? kPrimary : kDanger),
                ),
              ),
            ],
            if (complaint.appeal?.status == 'pending') ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: kDanger.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.warning_amber_rounded, size: 14, color: kDanger),
                  const SizedBox(width: 4),
                  Text(AppStrings.get('appeal', locale), style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: kDanger)),
                ]),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _infoChip(IconData icon, String text) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 13, color: kTextSub.withValues(alpha: 0.5)),
      const SizedBox(width: 3),
      Text(text, style: TextStyle(fontSize: 11, color: kTextSub.withValues(alpha: 0.7)), overflow: TextOverflow.ellipsis),
    ]);
  }

  String _ago(String d) {
    try {
      final diff = DateTime.now().difference(DateTime.parse(d));
      if (diff.inDays > 0) return '${diff.inDays}${AppStrings.get('days_ago', locale)}';
      if (diff.inHours > 0) return '${diff.inHours}${AppStrings.get('hours_ago', locale)}';
      return AppStrings.get('just_now', locale);
    } catch (_) { return ''; }
  }
}
