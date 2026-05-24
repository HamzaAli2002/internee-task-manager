import 'package:flutter/material.dart';
import '../../models/task_model.dart';
import '../../models/user_model.dart';
import '../../services/firestore_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_constants.dart';
import '../../widgets/task_card.dart';
import 'review_task_screen.dart';

class AllTasksScreen extends StatefulWidget {
  final UserModel adminUser;
  final String? filterStatus;
  const AllTasksScreen({super.key, required this.adminUser, this.filterStatus});
  @override
  State<AllTasksScreen> createState() => _AllTasksScreenState();
}

class _AllTasksScreenState extends State<AllTasksScreen> {
  String _status = 'All', _priority = 'All';

  @override
  void initState() {
    super.initState();
    if (widget.filterStatus != null) _status = widget.filterStatus!;
  }

  List<TaskModel> _filter(List<TaskModel> tasks) => tasks.where((t) =>
    (_status == 'All' || t.status == _status) &&
    (_priority == 'All' || t.priority == _priority)).toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(backgroundColor: Colors.black, foregroundColor: Colors.white,
        title: const Text('All Tasks', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        elevation: 0, bottom: PreferredSize(preferredSize: const Size.fromHeight(70),
          child: Container(color: Colors.black, padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
            child: Column(children: [
              _filterRow('Status:', ['All', ...AppConstants.taskStatuses], _status,
                  (v) => setState(() => _status = v)),
              const SizedBox(height: 6),
              _filterRow('Priority:', ['All', ...AppConstants.taskPriorities], _priority,
                  (v) => setState(() => _priority = v)),
            ])))),
      body: StreamBuilder<List<TaskModel>>(
        stream: FirestoreService().getAllTasksStream(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting)
            return const Center(child: CircularProgressIndicator(color: Colors.black));
          final tasks = _filter(snap.data ?? []);
          if (tasks.isEmpty) return Center(child: Column(
            mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.assignment_outlined, size: 60, color: Colors.grey.shade300),
              const SizedBox(height: 12),
              Text('No tasks found', style: TextStyle(color: Colors.grey.shade500, fontSize: 14)),
            ]));
          return ListView.builder(
            padding: const EdgeInsets.all(14),
            itemCount: tasks.length,
            itemBuilder: (_, i) => TaskCard(task: tasks[i], showAssignee: true,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) =>
                  ReviewTaskScreen(task: tasks[i], adminUser: widget.adminUser)))));
        },
      ),
    );
  }

  Widget _filterRow(String label, List<String> opts, String sel, void Function(String) onSel) =>
    Row(children: [
      Text(label, style: TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.7),
          fontWeight: FontWeight.w500)),
      const SizedBox(width: 8),
      Expanded(child: SingleChildScrollView(scrollDirection: Axis.horizontal,
        child: Row(children: opts.map((o) {
          final s = o == sel;
          return GestureDetector(onTap: () => onSel(o),
            child: Container(margin: const EdgeInsets.only(right: 6),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: s ? Colors.white : Colors.white.withOpacity(0.12),
                borderRadius: BorderRadius.circular(20)),
              child: Text(o, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
                  color: s ? Colors.black : Colors.white))));
        }).toList()))),
    ]);
}
