import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../utils/app_constants.dart';
import 'auth/login_screen.dart';
import 'admin/admin_dashboard.dart';
import 'intern/intern_dashboard.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade, _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _scale = Tween<double>(begin: 0.7, end: 1.0)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut));
    _ctrl.forward();
    _navigate();
  }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) { _goLogin(); return; }
    final data = await AuthService().getUserData(user.uid);
    if (!mounted) return;
    if (data == null) { _goLogin(); return; }
    Navigator.of(context).pushReplacement(MaterialPageRoute(
        builder: (_) => data.role == AppConstants.roleAdmin
            ? AdminDashboard(user: data) : InternDashboard(user: data)));
  }

  void _goLogin() => Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LoginScreen()));

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: FadeTransition(opacity: _fade, child: ScaleTransition(scale: _scale,
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Container(width: 90, height: 90,
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(22)),
              child: const Icon(Icons.task_alt_rounded, size: 50, color: Colors.white)),
            const SizedBox(height: 22),
            const Text(AppConstants.appName,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800,
                    color: Colors.white, letterSpacing: 0.3)),
            const SizedBox(height: 6),
            Text(AppConstants.appTagline,
                style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.5),
                    letterSpacing: 1.5)),
            const SizedBox(height: 56),
            SizedBox(width: 28, height: 28,
              child: CircularProgressIndicator(strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white.withOpacity(0.5)))),
          ]),
        )),
      ),
    );
  }
}
