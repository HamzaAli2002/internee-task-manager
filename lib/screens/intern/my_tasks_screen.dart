import 'package:flutter/material.dart';
import '../../models/task_model.dart';
import '../../models/user_model.dart';
import '../../services/firestore_service.dart';
import '../../utils/app_constants.dart';
import '../../widgets/task_card.dart';
import 'task_detail_screen.dart';

class MyTasksScreen extends StatefulWidget {
  final UserModel user;
  const MyTasksScreen({super.key, required this.user});
  @override
  State<MyTasksScreen> createState() => _MyTasksScreenState();
}

class _MyTasksScreenState extends State<MyTasksScreen> {
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(backgroundColor: Colors.black, foregroundColor: Colors.white, elevation: 0,
        title: const Text('My Tasks', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        bottom: PreferredSize(preferredSize: const Size.fromHeight(44),
          child: Container(color: Colors.black, padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
            child: SingleChildScrollView(scrollDirection: Axis.horizontal,
              child: Row(children: ['All', ...AppConstants.taskStatuses].map((s) {
                final sel = s == _filter;
                return GestureDetector(onTap: () => setState(() => _filter = s),
                  child: Container(margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: sel ? Colors.white : Colors.white.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20)),
                    child: Text(s, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
                        color: sel ? Colors.black : Colors.white))));
              }).toList()))))),
      body: StreamBuilder<List<TaskModel>>(
        stream: FirestoreService().getInternTasksStream(widget.user.uid),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting)
            return const Center(child: CircularProgressIndicator(color: Colors.black));
          final all = snap.data ?? [];
          final tasks = _filter == 'All' ? all : all.where((t) => t.status == _filter).toList();
          if (tasks.isEmpty) return Center(child: Column(
            mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.assignment_outlined, size: 56, color: Colors.grey.shade300),
              const SizedBox(height: 12),
              Text(all.isEmpty ? 'No tasks assigned yet' : 'No $_filter tasks',
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 14)),
            ]));
          return ListView.builder(
            padding: const EdgeInsets.all(14),
            itemCount: tasks.length,
            itemBuilder: (_, i) => TaskCard(task: tasks[i], onTap: () =>
                Navigator.push(context, MaterialPageRoute(builder: (_) =>
                    TaskDetailScreen(task: tasks[i], user: widget.user)))));
        }),
    );
  }
}
