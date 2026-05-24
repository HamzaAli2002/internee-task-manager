import 'package:flutter/material.dart';
import '../../models/task_model.dart';
import '../../models/user_model.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_constants.dart';
import '../../widgets/dashboard_card.dart';
import '../../widgets/task_card.dart';
import '../auth/login_screen.dart';
import 'my_tasks_screen.dart';
import 'task_detail_screen.dart';
import 'feedback_screen.dart';
import '../admin/edit_profile_screen.dart';

class InternDashboard extends StatefulWidget {
  final UserModel user;
  const InternDashboard({super.key, required this.user});
  @override
  State<InternDashboard> createState() => _InternDashboardState();
}

class _InternDashboardState extends State<InternDashboard> with SingleTickerProviderStateMixin {
  late UserModel _user;
  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _user = widget.user;
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _animCtrl.forward();
  }

  @override
  void dispose() { _animCtrl.dispose(); super.dispose(); }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Logout', style: TextStyle(fontWeight: FontWeight.w700)),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey))),
          ElevatedButton(onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.black,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
            child: const Text('Logout', style: TextStyle(color: Colors.white))),
        ],
      ),
    );
    if (confirm != true) return;
    await AuthService().signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
  }

  void _refreshUser(UserModel u) => setState(() => _user = u);

  Map<String, int> _stats(List<TaskModel> tasks) => {
    'total': tasks.length,
    'pending': tasks.where((t) => t.status == AppConstants.statusPending).length,
    'inProgress': tasks.where((t) => t.status == AppConstants.statusInProgress).length,
    'submitted': tasks.where((t) => t.status == AppConstants.statusSubmitted).length,
    'approved': tasks.where((t) => t.status == AppConstants.statusApproved).length,
    'rejected': tasks.where((t) => t.status == AppConstants.statusRejected).length,
  };

  Widget _drawer() => Drawer(
    child: Column(children: [
      Container(width: double.infinity, padding: const EdgeInsets.fromLTRB(20, 50, 20, 20),
        color: Colors.black,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          CircleAvatar(radius: 30, backgroundColor: Colors.white24,
            child: Text(_user.name.isNotEmpty ? _user.name[0].toUpperCase() : 'I',
                style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w700))),
          const SizedBox(height: 12),
          Text(_user.name, style: const TextStyle(color: Colors.white,
              fontSize: 16, fontWeight: FontWeight.w700)),
          Text(_user.email, style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 12)),
          const SizedBox(height: 8),
          Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20)),
            child: const Text('Intern', style: TextStyle(color: Colors.white,
                fontSize: 11, fontWeight: FontWeight.w600))),
        ])),
      Expanded(child: ListView(padding: const EdgeInsets.symmetric(vertical: 8), children: [
        _drawerItem(Icons.dashboard_outlined, 'Dashboard', () => Navigator.pop(context)),
        _drawerItem(Icons.list_alt_rounded, 'My Tasks', () {
          Navigator.pop(context);
          Navigator.push(context, MaterialPageRoute(builder: (_) => MyTasksScreen(user: _user)));
        }),
        _drawerItem(Icons.feedback_outlined, 'Feedback', () {
          Navigator.pop(context);
          Navigator.push(context, MaterialPageRoute(builder: (_) => FeedbackScreen(user: _user)));
        }),
        const Divider(height: 1),
        _drawerItem(Icons.edit_outlined, 'Edit Profile', () {
          Navigator.pop(context);
          Navigator.push(context, MaterialPageRoute(
              builder: (_) => EditProfileScreen(user: _user, onUpdated: _refreshUser)));
        }),
        _drawerItem(Icons.logout_rounded, 'Logout', _logout, color: Colors.red),
      ])),
    ]),
  );

  Widget _drawerItem(IconData icon, String label, VoidCallback onTap, {Color? color}) =>
    ListTile(
      leading: Icon(icon, size: 20, color: color ?? Colors.black87),
      title: Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500,
          color: color ?? Colors.black87)),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      drawer: _drawer(),
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: Builder(builder: (ctx) => IconButton(
          icon: const Icon(Icons.menu_rounded, color: Colors.white),
          onPressed: () => Scaffold.of(ctx).openDrawer())),
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text(AppConstants.appName,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
          Text('Intern · ${_user.name}',
              style: TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.75))),
        ]),
        actions: [
          IconButton(icon: const Icon(Icons.logout_rounded, color: Colors.white), onPressed: _logout),
        ],
      ),
      body: StreamBuilder<List<TaskModel>>(
        stream: FirestoreService().getInternTasksStream(_user.uid),
        builder: (context, snapshot) {
          final tasks = snapshot.data ?? [];
          final stats = _stats(tasks);
          final active = tasks.where((t) =>
            t.status == AppConstants.statusPending ||
            t.status == AppConstants.statusInProgress).take(3).toList();
          final pct = stats['total']! > 0 ? stats['approved']! / stats['total']! : 0.0;

          return FadeTransition(
            opacity: _fadeAnim,
            child: RefreshIndicator(
              color: Colors.black, onRefresh: () async {},
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  // Banner
                  Container(width: double.infinity, padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(color: Colors.black,
                        borderRadius: BorderRadius.circular(16)),
                    child: Row(children: [
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Hello,', style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 13)),
                        Text(_user.name, style: const TextStyle(color: Colors.white,
                            fontSize: 20, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 4),
                        Text('${(pct * 100).toStringAsFixed(0)}% tasks completed',
                            style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 12)),
                      ])),
                      Container(padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12)),
                        child: const Icon(Icons.school_outlined, color: Colors.white, size: 28)),
                    ])),
                  const SizedBox(height: 16),

                  // Progress bar
                  if (stats['total']! > 0) ...[
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      const Text('Overall Progress', style: TextStyle(fontSize: 13,
                          fontWeight: FontWeight.w600)),
                      Text('${(pct * 100).toStringAsFixed(0)}%',
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700,
                              color: Color(0xFF1B5E20))),
                    ]),
                    const SizedBox(height: 6),
                    ClipRRect(borderRadius: BorderRadius.circular(4),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: pct),
                        duration: const Duration(milliseconds: 1000),
                        builder: (_, v, __) => LinearProgressIndicator(value: v,
                          backgroundColor: Colors.grey.shade200, minHeight: 8,
                          valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF1B5E20))),
                      )),
                    const SizedBox(height: 16),
                  ],

                  const Text('My Summary', style: TextStyle(fontSize: 15,
                      fontWeight: FontWeight.w700, color: Colors.black)),
                  const SizedBox(height: 12),
                  GridView.count(crossAxisCount: 3, shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 1.1,
                    children: [
                      DashboardCard(title: 'Total', count: '${stats['total']}',
                          icon: Icons.assignment_rounded, color: Colors.black,
                          onTap: () => Navigator.push(context,
                              MaterialPageRoute(builder: (_) => MyTasksScreen(user: _user)))),
                      DashboardCard(title: 'Pending', count: '${stats['pending']}',
                          icon: Icons.schedule_rounded, color: AppColors.statusPending),
                      DashboardCard(title: 'In Prog.', count: '${stats['inProgress']}',
                          icon: Icons.sync_rounded, color: AppColors.statusInProgress),
                      DashboardCard(title: 'Submitted', count: '${stats['submitted']}',
                          icon: Icons.upload_rounded, color: AppColors.statusSubmitted),
                      DashboardCard(title: 'Approved', count: '${stats['approved']}',
                          icon: Icons.check_circle_rounded, color: AppColors.statusApproved),
                      DashboardCard(title: 'Rejected', count: '${stats['rejected']}',
                          icon: Icons.cancel_rounded, color: AppColors.statusRejected,
                          onTap: () => Navigator.push(context,
                              MaterialPageRoute(builder: (_) => FeedbackScreen(user: _user)))),
                    ]),
                  const SizedBox(height: 20),

                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    const Text('Active Tasks', style: TextStyle(fontSize: 15,
                        fontWeight: FontWeight.w700, color: Colors.black)),
                    TextButton(
                      onPressed: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => MyTasksScreen(user: _user))),
                      child: const Text('View All', style: TextStyle(color: Colors.black,
                          fontWeight: FontWeight.w600, fontSize: 12))),
                  ]),
                  const SizedBox(height: 8),
                  if (active.isEmpty)
                    Container(padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.grey.shade200)),
                      child: const Center(child: Column(children: [
                        Icon(Icons.check_circle_outline, size: 36, color: Color(0xFF1B5E20)),
                        SizedBox(height: 8),
                        Text('No active tasks right now!',
                            style: TextStyle(color: Colors.grey, fontSize: 13)),
                      ])))
                  else
                    ...active.map((t) => TaskCard(task: t, onTap: () =>
                        Navigator.push(context, MaterialPageRoute(
                            builder: (_) => TaskDetailScreen(task: t, user: _user))))),
                ]),
              ),
            ),
          );
        },
      ),
    );
  }
}
