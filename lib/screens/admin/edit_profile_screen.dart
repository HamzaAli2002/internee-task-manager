import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../services/firestore_service.dart';
import '../../utils/app_colors.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class EditProfileScreen extends StatefulWidget {
  final UserModel user;
  final void Function(UserModel) onUpdated;
  const EditProfileScreen({super.key, required this.user, required this.onUpdated});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.user.name);
  }

  @override
  void dispose() { _nameCtrl.dispose(); super.dispose(); }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      await FirestoreService().updateUserProfile(widget.user.uid, {'name': _nameCtrl.text.trim()});
      final updated = widget.user.copyWith(name: _nameCtrl.text.trim());
      widget.onUpdated(updated);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Profile updated successfully!'), backgroundColor: Colors.black,
        behavior: SnackBarBehavior.floating));
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Error: $e'), backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(backgroundColor: Colors.black, foregroundColor: Colors.white,
        title: const Text('Edit Profile', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        elevation: 0),
      body: SafeArea(child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
            horizontal: MediaQuery.of(context).size.width * 0.06, vertical: 24),
        child: Column(children: [
          // Avatar
          CircleAvatar(radius: 45, backgroundColor: Colors.black,
            child: Text(widget.user.name.isNotEmpty ? widget.user.name[0].toUpperCase() : '?',
                style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w700))),
          const SizedBox(height: 8),
          Text(widget.user.role, style: TextStyle(color: Colors.grey.shade600,
              fontSize: 13, fontWeight: FontWeight.w500)),
          const SizedBox(height: 28),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]),
            child: Form(key: _formKey, child: Column(children: [
              CustomTextField(label: 'Full Name', controller: _nameCtrl,
                  prefixIcon: Icons.person_outline,
                  textCapitalization: TextCapitalization.words,
                  validator: (v) => v == null || v.trim().isEmpty ? 'Name is required' : null),
              const SizedBox(height: 14),
              CustomTextField(label: 'Email', controller: TextEditingController(text: widget.user.email),
                  prefixIcon: Icons.email_outlined, enabled: false),
              const SizedBox(height: 14),
              CustomTextField(label: 'Role', controller: TextEditingController(text: widget.user.role),
                  prefixIcon: Icons.admin_panel_settings_outlined, enabled: false),
              const SizedBox(height: 22),
              CustomButton(text: 'Save Changes', onPressed: _save,
                  isLoading: _isLoading, icon: Icons.save_rounded),
            ])),
          ),
        ]),
      )),
    );
  }
}
