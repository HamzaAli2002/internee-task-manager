import 'package:flutter/material.dart';
import '../utils/app_constants.dart';

class StatusChip extends StatelessWidget {
  final String label;
  final bool isStatus;
  const StatusChip({super.key, required this.label, this.isStatus = true});

  Color _color() {
    if (isStatus) {
      switch (label) {
        case AppConstants.statusPending: return const Color(0xFF757575);
        case AppConstants.statusInProgress: return const Color(0xFF1565C0);
        case AppConstants.statusSubmitted: return const Color(0xFF6A1B9A);
        case AppConstants.statusApproved: return const Color(0xFF1B5E20);
        case AppConstants.statusRejected: return const Color(0xFFB71C1C);
        default: return Colors.grey;
      }
    } else {
      switch (label) {
        case AppConstants.priorityLow: return const Color(0xFF2E7D32);
        case AppConstants.priorityMedium: return const Color(0xFFE65100);
        case AppConstants.priorityHigh: return const Color(0xFFB71C1C);
        default: return Colors.grey;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = _color();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: c.withOpacity(0.1), borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.withOpacity(0.3))),
      child: Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: c)));
  }
}
