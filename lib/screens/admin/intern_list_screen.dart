import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../services/firestore_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_constants.dart';
import 'create_task_screen.dart';
import 'progress_report_screen.dart';

class InternListScreen extends StatelessWidget {
  final UserModel adminUser;
  const InternListScreen({super.key, required this.adminUser});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(backgroundColor: Colors.black, foregroundColor: Colors.white,
        title: const Text('Interns', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        elevation: 0),
      body: StreamBuilder<List<UserModel>>(
        stream: FirestoreService().getInternsStream(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting)
            return const Center(child: CircularProgressIndicator(color: Colors.black));
          if (snap.hasError)
            return Center(child: Text('Error: ${snap.error}',
                style: const TextStyle(color: Colors.red)));
          final interns = snap.data ?? [];
          if (interns.isEmpty) return Center(child: Column(
            mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.people_outline, size: 64, color: Colors.grey.shade300),
              const SizedBox(height: 16),
              Text('No interns registered yet', style: TextStyle(color: Colors.grey.shade500, fontSize: 15)),
            ]));
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: interns.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (ctx, i) {
              final intern = interns[i];
              return Container(
                decoration: BoxDecoration(color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.grey.shade200),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04),
                      blurRadius: 8, offset: const Offset(0, 2))]),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  leading: CircleAvatar(backgroundColor: Colors.black,
                    child: Text(intern.name.isNotEmpty ? intern.name[0].toUpperCase() : '?',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700))),
                  title: Text(intern.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  subtitle: Text(intern.email, style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                    _IconBtn(icon: Icons.add_task_rounded, onTap: () =>
                        Navigator.push(ctx, MaterialPageRoute(builder: (_) =>
                            CreateTaskScreen(adminUser: adminUser, preselectedIntern: intern)))),
                    const SizedBox(width: 8),
                    _IconBtn(icon: Icons.bar_chart_rounded, onTap: () =>
                        Navigator.push(ctx, MaterialPageRoute(builder: (_) =>
                            ProgressReportScreen(adminUser: adminUser, filterIntern: intern)))),
                  ]),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _IconBtn extends StatelessWidget {
  final IconData icon; final VoidCallback onTap;
  const _IconBtn({required this.icon, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(onTap: onTap,
    child: Container(padding: const EdgeInsets.all(7),
      decoration: BoxDecoration(color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(8)),
      child: Icon(icon, size: 18, color: Colors.black)));
}
