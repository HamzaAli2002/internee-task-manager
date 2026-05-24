import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_constants.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});
  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  String _role = AppConstants.roleIntern;
  bool _isLoading = false;
  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _nameCtrl.dispose(); _emailCtrl.dispose();
    _passCtrl.dispose(); _confirmCtrl.dispose();
    _animCtrl.dispose();
    super.dispose();
  }

  Future<void> _signup() async {
    if (!_formKey.currentState!.validate()) return;
    if (_passCtrl.text != _confirmCtrl.text) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Passwords do not match.'), backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating));
      return;
    }
    setState(() => _isLoading = true);
    try {
      await AuthService().signUp(name: _nameCtrl.text, email: _emailCtrl.text,
          password: _passCtrl.text, role: _role);
      if (!mounted) return;
      // Issue 1: Show success then go back to LOGIN
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Account created! Please sign in.'),
        backgroundColor: Colors.black, behavior: SnackBarBehavior.floating));
      Navigator.of(context).pop(); // Back to login
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(e.toString()), backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.black, foregroundColor: Colors.white,
        title: const Text('Create Account',
            style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white)),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => Navigator.of(context).pop()),
      ),
      body: FadeTransition(
        opacity: _fadeAnim,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
                horizontal: MediaQuery.of(context).size.width * 0.06, vertical: 20),
            child: Column(children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: Colors.white, borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey.shade200),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05),
                      blurRadius: 15, offset: const Offset(0, 5))],
                ),
                child: Form(key: _formKey, child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start, children: [
                  CustomTextField(label: 'Full Name', hint: 'Enter your full name',
                      controller: _nameCtrl, prefixIcon: Icons.person_outline,
                      validator: Validators.validateName,
                      textCapitalization: TextCapitalization.words),
                  const SizedBox(height: 12),
                  CustomTextField(label: 'Email', hint: 'Enter your email',
                      controller: _emailCtrl, prefixIcon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      validator: Validators.validateEmail),
                  const SizedBox(height: 12),
                  CustomTextField(label: 'Password', hint: 'Min 6 characters',
                      controller: _passCtrl, prefixIcon: Icons.lock_outline,
                      obscureText: true, validator: Validators.validatePassword),
                  const SizedBox(height: 12),
                  CustomTextField(label: 'Confirm Password', hint: 'Re-enter password',
                      controller: _confirmCtrl, prefixIcon: Icons.lock_outline,
                      obscureText: true,
                      validator: (v) => Validators.validateRequired(v, fieldName: 'Confirm Password')),
                  const SizedBox(height: 18),
                  Text('Select Role', style: TextStyle(fontSize: 12, color: Colors.grey.shade600,
                      fontWeight: FontWeight.w600, letterSpacing: 0.5)),
                  const SizedBox(height: 8),
                  Row(children: AppConstants.userRoles.map((r) {
                    final sel = _role == r;
                    return Expanded(child: GestureDetector(
                      onTap: () => setState(() => _role = r),
                      child: Container(
                        margin: EdgeInsets.only(right: r == AppConstants.roleIntern ? 8 : 0),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        decoration: BoxDecoration(
                          color: sel ? Colors.black : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: sel ? Colors.black : Colors.grey.shade300),
                        ),
                        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Icon(r == AppConstants.roleAdmin
                              ? Icons.admin_panel_settings_outlined : Icons.school_outlined,
                              size: 16, color: sel ? Colors.white : Colors.grey.shade600),
                          const SizedBox(width: 6),
                          Text(r, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600,
                              color: sel ? Colors.white : Colors.grey.shade600)),
                        ]),
                      ),
                    ));
                  }).toList()),
                  const SizedBox(height: 22),
                  CustomButton(text: 'Create Account', onPressed: _signup,
                      isLoading: _isLoading, icon: Icons.check_rounded),
                ])),
              ),
              const SizedBox(height: 20),
            ]),
          ),
        ),
      ),
    );
  }
}
