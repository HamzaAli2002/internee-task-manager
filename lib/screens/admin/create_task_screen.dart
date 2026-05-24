import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/task_model.dart';
import '../../models/user_model.dart';
import '../../services/firestore_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_constants.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class CreateTaskScreen extends StatefulWidget {
  final UserModel adminUser;
  final UserModel? preselectedIntern;
  const CreateTaskScreen({super.key, required this.adminUser, this.preselectedIntern});
  @override
  State<CreateTaskScreen> createState() => _CreateTaskScreenState();
}

class _CreateTaskScreenState extends State<CreateTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  List<UserModel> _interns = [];
  UserModel? _selectedIntern;
  String _priority = AppConstants.priorityMedium;
  DateTime _deadline = DateTime.now().add(const Duration(days: 7));
  bool _isLoading = false, _loadingInterns = true;

  @override
  void initState() { super.initState(); _loadInterns(); }

  Future<void> _loadInterns() async {
    try {
      final list = await FirestoreService().getInterns();
      setState(() {
        _interns = list;
        _selectedIntern = widget.preselectedIntern ??
            (list.isNotEmpty ? list.first : null);
        _loadingInterns = false;
      });
    } catch (e) {
      setState(() => _loadingInterns = false);
    }
  }

  Future<void> _pickDate() async {
    final p = await showDatePicker(
      context: context, initialDate: _deadline,
      firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(colorScheme: const ColorScheme.light(primary: Colors.black)),
        child: child!));
    if (p != null) setState(() => _deadline = p);
  }

  Future<void> _create() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedIntern == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Please select an intern.'), backgroundColor: Colors.orange,
        behavior: SnackBarBehavior.floating));
      return;
    }
    setState(() => _isLoading = true);
    try {
      final now = DateTime.now();
      await FirestoreService().createTask(TaskModel(
        taskId: '', title: _titleCtrl.text.trim(), description: _descCtrl.text.trim(),
        assignedTo: _selectedIntern!.uid, assignedToName: _selectedIntern!.name,
        assignedBy: widget.adminUser.uid, deadline: _deadline,
        priority: _priority, status: AppConstants.statusPending,
        createdAt: now, updatedAt: now));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Task created successfully!'), backgroundColor: Colors.black,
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
  void dispose() { _titleCtrl.dispose(); _descCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(backgroundColor: Colors.black, foregroundColor: Colors.white,
        title: const Text('Create Task',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)), elevation: 0),
      body: _loadingInterns
          ? const Center(child: CircularProgressIndicator(color: Colors.black))
          : SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                  horizontal: MediaQuery.of(context).size.width * 0.05, vertical: 16),
              child: Form(key: _formKey, child: Column(children: [
                _card('Task Details', Icons.assignment_outlined, [
                  CustomTextField(label: 'Task Title', hint: 'Enter a clear task title',
                      controller: _titleCtrl, prefixIcon: Icons.title,
                      textCapitalization: TextCapitalization.sentences,
                      validator: (v) => Validators.validateRequired(v, fieldName: 'Title')),
                  const SizedBox(height: 12),
                  CustomTextField(label: 'Description', hint: 'Describe what needs to be done...',
                      controller: _descCtrl, prefixIcon: Icons.description_outlined, maxLines: 4,
                      textCapitalization: TextCapitalization.sentences,
                      validator: (v) => Validators.validateRequired(v, fieldName: 'Description')),
                ]),
                const SizedBox(height: 14),
                _card('Assign To', Icons.person_outlined, [
                  if (_interns.isEmpty)
                    Container(padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: Colors.orange.shade50,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.orange.shade200)),
                      child: const Row(children: [
                        Icon(Icons.warning_amber_rounded, color: Colors.orange),
                        SizedBox(width: 8),
                        Expanded(child: Text('No interns registered yet.',
                            style: TextStyle(color: Colors.orange))),
                      ]))
                  else
                    DropdownButtonFormField<String>(
                      value: _selectedIntern?.uid,
                      decoration: InputDecoration(
                        labelText: 'Select Intern', prefixIcon: const Icon(Icons.person_outline,
                            color: Colors.black54, size: 19),
                        filled: true, fillColor: Colors.grey.shade50,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey.shade200)),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey.shade200)),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Colors.black, width: 1.5)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                      ),
                      items: _interns.map((i) => DropdownMenuItem<String>(value: i.uid,
                          child: Text('${i.name} (${i.email})',
                              overflow: TextOverflow.ellipsis))).toList(),
                      onChanged: (uid) => setState(() =>
                          _selectedIntern = _interns.firstWhere((i) => i.uid == uid)),
                      validator: (v) => v == null ? 'Please select an intern' : null,
                    ),
                ]),
                const SizedBox(height: 14),
                _card('Priority & Deadline', Icons.tune_outlined, [
                  Text('Priority', style: TextStyle(fontSize: 12, color: Colors.grey.shade600,
                      fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Row(children: AppConstants.taskPriorities.map((p) {
                    final sel = _priority == p;
                    final c = p == AppConstants.priorityLow ? AppColors.priorityLow
                        : p == AppConstants.priorityMedium ? AppColors.priorityMedium
                        : AppColors.priorityHigh;
                    return Expanded(child: GestureDetector(
                      onTap: () => setState(() => _priority = p),
                      child: Container(
                        margin: EdgeInsets.only(right: p != AppConstants.priorityHigh ? 8 : 0),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: sel ? c : c.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: sel ? c : c.withOpacity(0.3))),
                        child: Text(p, textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700,
                              color: sel ? Colors.white : c)))));
                  }).toList()),
                  const SizedBox(height: 14),
                  GestureDetector(onTap: _pickDate, child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                    decoration: BoxDecoration(color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200)),
                    child: Row(children: [
                      const Icon(Icons.calendar_today_outlined, color: Colors.black54, size: 19),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Deadline', style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                        Text(DateFormat('EEE, MMM d, yyyy').format(_deadline),
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600,
                                color: Colors.black)),
                      ])),
                      const Icon(Icons.edit_calendar_outlined, color: Colors.black54, size: 17),
                    ])))
                ]),
                const SizedBox(height: 22),
                CustomButton(text: 'Create & Assign Task', onPressed: _create,
                    isLoading: _isLoading, icon: Icons.add_task_rounded),
                const SizedBox(height: 20),
              ])),
            ),
    );
  }

  Widget _card(String title, IconData icon, List<Widget> children) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14),
      border: Border.all(color: Colors.grey.shade200),
      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)]),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Icon(icon, size: 16, color: Colors.black54), const SizedBox(width: 8),
        Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700))]),
      const Divider(height: 18), ...children]));
}
