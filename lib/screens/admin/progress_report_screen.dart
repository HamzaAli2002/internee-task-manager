import 'package:flutter/material.dart';
import '../../models/task_model.dart';
import '../../models/user_model.dart';
import '../../services/firestore_service.dart';
import '../../utils/app_constants.dart';

class ProgressReportScreen extends StatelessWidget {
  final UserModel adminUser;
  final UserModel? filterIntern;
  const ProgressReportScreen({super.key, required this.adminUser, this.filterIntern});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(backgroundColor: Colors.black, foregroundColor: Colors.white, elevation: 0,
        title: Text(filterIntern != null ? '${filterIntern!.name}\'s Progress' : 'Progress Reports',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700))),
      body: StreamBuilder<List<UserModel>>(
        stream: FirestoreService().getInternsStream(),
        builder: (context, iSnap) {
          if (iSnap.connectionState == ConnectionState.waiting)
            return const Center(child: CircularProgressIndicator(color: Colors.black));
          final interns = filterIntern != null ? [filterIntern!] : (iSnap.data ?? []);
          if (interns.isEmpty) return Center(child: Text('No interns yet.',
              style: TextStyle(color: Colors.grey.shade500)));
          return StreamBuilder<List<TaskModel>>(
            stream: FirestoreService().getAllTasksStream(),
            builder: (context, tSnap) {
              final allTasks = tSnap.data ?? [];
              return ListView.builder(
                padding: const EdgeInsets.all(14),
                itemCount: interns.length,
                itemBuilder: (_, i) {
                  final intern = interns[i];
                  final tasks = allTasks.where((t) => t.assignedTo == intern.uid).toList();
                  return _InternCard(intern: intern, tasks: tasks);
                });
            });
        }),
    );
  }
}

class _InternCard extends StatelessWidget {
  final UserModel intern; final List<TaskModel> tasks;
  const _InternCard({required this.intern, required this.tasks});

  @override
  Widget build(BuildContext context) {
    final total = tasks.length;
    final approved = tasks.where((t) => t.status == AppConstants.statusApproved).length;
    final pending = tasks.where((t) => t.status == AppConstants.statusPending).length;
    final inProg = tasks.where((t) => t.status == AppConstants.statusInProgress).length;
    final submitted = tasks.where((t) => t.status == AppConstants.statusSubmitted).length;
    final rejected = tasks.where((t) => t.status == AppConstants.statusRejected).length;
    final pct = total > 0 ? approved / total : 0.0;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          CircleAvatar(radius: 22, backgroundColor: Colors.black,
            child: Text(intern.name.isNotEmpty ? intern.name[0].toUpperCase() : '?',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700))),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(intern.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
            Text(intern.email, style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
          ])),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('${(pct * 100).toStringAsFixed(0)}%',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.black)),
            Text('done', style: TextStyle(fontSize: 10, color: Colors.grey.shade500)),
          ]),
        ]),
        const SizedBox(height: 12),
        TweenAnimationBuilder<double>(tween: Tween(begin: 0, end: pct),
          duration: const Duration(milliseconds: 900),
          builder: (_, v, __) => ClipRRect(borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(value: v, minHeight: 7,
              backgroundColor: Colors.grey.shade200,
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF1B5E20))))),
        const SizedBox(height: 14),
        Row(children: [
          _stat('Total', total, Colors.black), _stat('Pending', pending, const Color(0xFF757575)),
          _stat('In Prog.', inProg, const Color(0xFF1565C0)),
        ]),
        const SizedBox(height: 8),
        Row(children: [
          _stat('Submitted', submitted, const Color(0xFF6A1B9A)),
          _stat('Approved', approved, const Color(0xFF1B5E20)),
          _stat('Rejected', rejected, const Color(0xFFB71C1C)),
        ]),
      ]),
    );
  }

  Widget _stat(String label, int val, Color color) => Expanded(child: Container(
    margin: const EdgeInsets.symmetric(horizontal: 3),
    padding: const EdgeInsets.symmetric(vertical: 8),
    decoration: BoxDecoration(color: color.withOpacity(0.07), borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.15))),
    child: Column(children: [
      Text('$val', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: color)),
      Text(label, style: TextStyle(fontSize: 9, fontWeight: FontWeight.w600,
          color: color.withOpacity(0.8))),
    ])));
}
