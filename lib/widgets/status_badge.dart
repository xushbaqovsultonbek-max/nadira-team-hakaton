import 'package:flutter/material.dart';
import '../data/constants.dart';

class StatusBadge extends StatelessWidget {
  final String status;
  final bool large;
  final String locale;
  const StatusBadge({super.key, required this.status, this.large = false, this.locale = 'uz'});

  @override
  Widget build(BuildContext context) {
    final s = getStatusById(status) ?? statuses[0];
    return Container(
      padding: EdgeInsets.symmetric(horizontal: large ? 14 : 10, vertical: large ? 6 : 4),
      decoration: BoxDecoration(
        color: s.bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(s.icon, size: large ? 16 : 12, color: s.color),
          const SizedBox(width: 4),
          Text(statusLabel(s, locale), style: TextStyle(color: s.color, fontSize: large ? 13 : 11, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
