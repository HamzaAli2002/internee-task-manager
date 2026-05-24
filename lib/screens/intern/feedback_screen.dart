import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/task_model.dart';
import '../../models/user_model.dart';
import '../../services/firestore_service.dart';
import '../../utils/app_constants.dart';
import '../../widgets/status_chip.dart';

class FeedbackScreen extends StatelessWidget {
  final UserModel user;
  const FeedbackScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(backgroundColor: Colors.black, foregroundColor: Colors.white, elevation: 0,
        title: const Text('Feedback', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700))),
      body: StreamBuilder<List<TaskModel>>(
        stream: FirestoreService().getInternTasksStream(user.uid),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting)
            return const Center(child: CircularProgressIndicator(color: Colors.black));
          final tasks = (snap.data ?? []).where((t) =>
            t.status == AppConstants.statusApproved ||
            t.status == AppConstants.statusRejected).toList();
          if (tasks.isEmpty) return Center(child: Column(
            mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.feedback_outlined, size: 56, color: Colors.grey.shade300),
              const SizedBox(height: 12),
              Text('No feedback yet', style: TextStyle(color: Colors.grey.shade500, fontSize: 14)),
              const SizedBox(height: 6),
              Text('Feedback appears here after admin reviews.',
                  style: TextStyle(color: Colors.grey.shade400, fontSize: 12), textAlign: TextAlign.center),
            ]));
          return ListView.builder(
            padding: const EdgeInsets.all(14),
            itemCount: tasks.length,
            itemBuilder: (_, i) {
              final t = tasks[i];
              final ok = t.status == AppConstants.statusApproved;
              final c = ok ? const Color(0xFF1B5E20) : const Color(0xFFB71C1C);
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: c.withOpacity(0.2)),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)]),
                child: Column(children: [
                  Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(color: c.withOpacity(0.06),
                      borderRadius: const BorderRadius.only(topLeft: Radius.circular(14),
                          topRight: Radius.circular(14))),
                    child: Row(children: [
                      Icon(ok ? Icons.check_circle_rounded : Icons.cancel_rounded, color: c, size: 16),
                      const SizedBox(width: 8),
                      Expanded(child: Text(t.title, style: const TextStyle(fontSize: 13,
                          fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis)),
                      StatusChip(label: t.status),
                    ])),
                  Padding(padding: const EdgeInsets.all(14), child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start, children: [
                    if (t.feedback.isNotEmpty) ...[
                      Text('Admin Feedback', style: TextStyle(fontSize: 11, color: Colors.grey.shade500,
                          fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      Container(padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: c.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(8)),
                        child: Text(t.feedback, style: const TextStyle(fontSize: 13, height: 1.5))),
                      const SizedBox(height: 10),
                    ],
                    Row(children: [StatusChip(label: t.priority, isStatus: false), const Spacer(),
                      Text(DateFormat('MMM d, yyyy').format(t.updatedAt),
                          style: TextStyle(fontSize: 11, color: Colors.grey.shade400))]),
                  ])),
                ]),
              );
            });
        }),
    );
  }
}
