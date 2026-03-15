import 'package:flutter/material.dart';
import '../data/constants.dart';
import '../models/complaint.dart';
import 'package:intl/intl.dart';

class TimelineWidget extends StatelessWidget {
  final List<TimelineEntry> timeline;
  final String currentStatus;

  const TimelineWidget({super.key, required this.timeline, required this.currentStatus});

  String _fmt(String d) {
    try { return DateFormat('d MMM, HH:mm').format(DateTime.parse(d)); } catch (_) { return d; }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(timeline.length, (i) {
        final e = timeline[i];
        final isLast = i == timeline.length - 1;
        final s = e.status != null ? getStatusById(e.status!) : null;
        final color = s?.color ?? kTextSub;

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 32,
                child: Column(children: [
                  Container(
                    width: 12, height: 12,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: color,
                      boxShadow: [BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 6)],
                    ),
                  ),
                  if (!isLast) Expanded(child: Container(width: 2, margin: const EdgeInsets.symmetric(vertical: 4), color: kBorder)),
                ]),
              ),
              Expanded(
                child: Container(
                  margin: const EdgeInsets.only(bottom: 20),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: s?.bg.withValues(alpha: 0.5) ?? const Color(0xFFF8F9FD),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        if (s != null) Icon(s.icon, size: 14, color: color),
                        if (s != null) const SizedBox(width: 4),
                        Text(s?.label ?? '', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color)),
                        const Spacer(),
                        Text(_fmt(e.date), style: TextStyle(fontSize: 11, color: kTextSub.withValues(alpha: 0.6))),
                      ]),
                      if (e.comment.isNotEmpty)
                        Padding(padding: const EdgeInsets.only(top: 4), child: Text(e.comment, style: const TextStyle(fontSize: 12, color: kTextSub))),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
