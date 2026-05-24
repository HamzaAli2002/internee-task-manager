import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../models/task_model.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_constants.dart';
import '../../widgets/dashboard_card.dart';
import '../../widgets/task_card.dart';
import '../auth/login_screen.dart';
import 'all_tasks_screen.dart';
import 'create_task_screen.dart';
import 'intern_list_screen.dart';
import 'progress_report_screen.dart';
import 'edit_profile_screen.dart';

class AdminDashboard extends StatefulWidget {
  final UserModel user;
  const AdminDashboard({super.key, required this.user});
  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> with SingleTickerProviderStateMixin {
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

  // Issue 2: Logout confirmation dialog
  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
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
            child: Text(_user.name.isNotEmpty ? _user.name[0].toUpperCase() : 'A',
                style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w700))),
          const SizedBox(height: 12),
          Text(_user.name, style: const TextStyle(color: Colors.white,
              fontSize: 16, fontWeight: FontWeight.w700)),
          Text(_user.email, style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 12)),
          const SizedBox(height: 8),
          Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20)),
            child: const Text('Admin', style: TextStyle(color: Colors.white,
                fontSize: 11, fontWeight: FontWeight.w600))),
        ])),
      Expanded(child: ListView(padding: const EdgeInsets.symmetric(vertical: 8), children: [
        _drawerItem(Icons.dashboard_outlined, 'Dashboard', () => Navigator.pop(context)),
        _drawerItem(Icons.add_task_rounded, 'Create Task', () {
          Navigator.pop(context);
          Navigator.push(context, MaterialPageRoute(
              builder: (_) => CreateTaskScreen(adminUser: _user)));
        }),
        _drawerItem(Icons.list_alt_rounded, 'All Tasks', () {
          Navigator.pop(context);
          Navigator.push(context, MaterialPageRoute(
              builder: (_) => AllTasksScreen(adminUser: _user)));
        }),
        _drawerItem(Icons.people_outlined, 'Interns', () {
          Navigator.pop(context);
          Navigator.push(context, MaterialPageRoute(
              builder: (_) => InternListScreen(adminUser: _user)));
        }),
        _drawerItem(Icons.bar_chart_rounded, 'Progress Reports', () {
          Navigator.pop(context);
          Navigator.push(context, MaterialPageRoute(
              builder: (_) => ProgressReportScreen(adminUser: _user)));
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
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
    );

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
          Text('Admin · ${_user.name}',
              style: TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.75))),
        ]),
        actions: [
          IconButton(icon: const Icon(Icons.notifications_outlined, color: Colors.white),
              onPressed: () {}),
          IconButton(icon: const Icon(Icons.logout_rounded, color: Colors.white),
              onPressed: _logout),
        ],
      ),
      body: StreamBuilder<List<TaskModel>>(
        stream: FirestoreService().getAllTasksStream(),
        builder: (context, snapshot) {
          final tasks = snapshot.data ?? [];
          final stats = _stats(tasks);
          final submitted = tasks.where((t) => t.status == AppConstants.statusSubmitted).take(3).toList();

          return FadeTransition(
            opacity: _fadeAnim,
            child: RefreshIndicator(
              color: Colors.black,
              onRefresh: () async {},
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  // Welcome banner
                  Container(
                    width: double.infinity, padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(color: Colors.black,
                        borderRadius: BorderRadius.circular(16)),
                    child: Row(children: [
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Welcome back,', style: TextStyle(color: Colors.white.withOpacity(0.7),
                            fontSize: 13)),
                        Text(_user.name, style: const TextStyle(color: Colors.white,
                            fontSize: 20, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 4),
                        Text('${stats['total']} total tasks assigned',
                            style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 12)),
                      ])),
                      Container(padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12)),
                        child: const Icon(Icons.admin_panel_settings_outlined,
                            color: Colors.white, size: 28)),
                    ]),
                  ),
                  const SizedBox(height: 20),

                  const Text('Task Overview', style: TextStyle(fontSize: 15,
                      fontWeight: FontWeight.w700, color: Colors.black)),
                  const SizedBox(height: 12),
                  GridView.count(
                    crossAxisCount: 2, shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 1.5,
                    children: [
                      DashboardCard(title: 'Total Tasks', count: '${stats['total']}',
                          icon: Icons.assignment_rounded, color: Colors.black,
                          onTap: () => Navigator.push(context, MaterialPageRoute(
                              builder: (_) => AllTasksScreen(adminUser: _user)))),
                      DashboardCard(title: 'Pending', count: '${stats['pending']}',
                          icon: Icons.schedule_rounded, color: AppColors.statusPending),
                      DashboardCard(title: 'Submitted', count: '${stats['submitted']}',
                          icon: Icons.upload_rounded, color: AppColors.statusSubmitted,
                          onTap: () => Navigator.push(context, MaterialPageRoute(
                              builder: (_) => AllTasksScreen(adminUser: _user,
                                  filterStatus: AppConstants.statusSubmitted)))),
                      DashboardCard(title: 'Approved', count: '${stats['approved']}',
                          icon: Icons.check_circle_rounded, color: AppColors.statusApproved),
                      DashboardCard(title: 'Rejected', count: '${stats['rejected']}',
                          icon: Icons.cancel_rounded, color: AppColors.statusRejected),
                      DashboardCard(title: 'In Progress', count: '${stats['inProgress']}',
                          icon: Icons.sync_rounded, color: AppColors.statusInProgress),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Quick Actions
                  const Text('Quick Actions', style: TextStyle(fontSize: 15,
                      fontWeight: FontWeight.w700, color: Colors.black)),
                  const SizedBox(height: 12),
                  Row(children: [
                    Expanded(child: _ActionBtn(icon: Icons.add_task_rounded,
                        label: 'Create Task', onTap: () => Navigator.push(context,
                            MaterialPageRoute(builder: (_) => CreateTaskScreen(adminUser: _user))))),
                    const SizedBox(width: 10),
                    Expanded(child: _ActionBtn(icon: Icons.people_rounded,
                        label: 'Interns', onTap: () => Navigator.push(context,
                            MaterialPageRoute(builder: (_) => InternListScreen(adminUser: _user))))),
                    const SizedBox(width: 10),
                    Expanded(child: _ActionBtn(icon: Icons.bar_chart_rounded,
                        label: 'Reports', onTap: () => Navigator.push(context,
                            MaterialPageRoute(builder: (_) => ProgressReportScreen(adminUser: _user))))),
                  ]),
                  const SizedBox(height: 20),

                  // Awaiting review
                  if (submitted.isNotEmpty) ...[
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      const Text('Awaiting Review', style: TextStyle(fontSize: 15,
                          fontWeight: FontWeight.w700, color: Colors.black)),
                      TextButton(onPressed: () => Navigator.push(context, MaterialPageRoute(
                          builder: (_) => AllTasksScreen(adminUser: _user,
                              filterStatus: AppConstants.statusSubmitted))),
                        child: const Text('View All', style: TextStyle(color: Colors.black,
                            fontWeight: FontWeight.w600, fontSize: 12))),
                    ]),
                    const SizedBox(height: 8),
                    ...submitted.map((t) => TaskCard(task: t, showAssignee: true,
                        onTap: () => Navigator.push(context, MaterialPageRoute(
                            builder: (_) => AllTasksScreen(adminUser: _user,
                                filterStatus: AppConstants.statusSubmitted))))),
                  ],
                ]),
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.black, foregroundColor: Colors.white,
        onPressed: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => CreateTaskScreen(adminUser: _user))),
        child: const Icon(Icons.add_rounded)),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon; final String label; final VoidCallback onTap;
  const _ActionBtn({required this.icon, required this.label, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04),
            blurRadius: 6, offset: const Offset(0, 2))]),
      child: Column(children: [
        Icon(icon, color: Colors.black, size: 22),
        const SizedBox(height: 5),
        Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
            color: Colors.black)),
      ]),
    ),
  );
}
