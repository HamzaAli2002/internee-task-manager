import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/task_model.dart';
import '../../models/user_model.dart';
import '../../services/firestore_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_constants.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/status_chip.dart';

class TaskDetailScreen extends StatefulWidget {
  final TaskModel task; final UserModel user;
  const TaskDetailScreen({super.key, required this.task, required this.user});
  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  final _subTextCtrl = TextEditingController();
  final _subLinkCtrl = TextEditingController();
  bool _isLoading = false, _showForm = false;

  @override
  void dispose() { _subTextCtrl.dispose(); _subLinkCtrl.dispose(); super.dispose(); }

  Future<void> _markInProgress(String id) async {
    setState(() => _isLoading = true);
    try {
      await FirestoreService().updateTaskStatus(id, AppConstants.statusInProgress);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Marked as In Progress!'), backgroundColor: Colors.black,
        behavior: SnackBarBehavior.floating));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'),
          backgroundColor: AppColors.error, behavior: SnackBarBehavior.floating));
    } finally { if (mounted) setState(() => _isLoading = false); }
  }

  Future<void> _submit(String id) async {
    if (_subTextCtrl.text.trim().isEmpty && _subLinkCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Please add a description or link.'), backgroundColor: Colors.orange,
        behavior: SnackBarBehavior.floating)); return;
    }
    setState(() => _isLoading = true);
    try {
      await FirestoreService().submitTask(taskId: id,
          submissionText: _subTextCtrl.text.trim(), submissionLink: _subLinkCtrl.text.trim());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Task submitted! Awaiting review.'), backgroundColor: Colors.black,
        behavior: SnackBarBehavior.floating));
      setState(() => _showForm = false);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'),
          backgroundColor: AppColors.error, behavior: SnackBarBehavior.floating));
    } finally { if (mounted) setState(() => _isLoading = false); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(backgroundColor: Colors.black, foregroundColor: Colors.white, elevation: 0,
        title: const Text('Task Details', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700))),
      body: StreamBuilder<TaskModel?>(
        stream: FirestoreService().getTaskStream(widget.task.taskId),
        builder: (context, snap) {
          final task = snap.data ?? widget.task;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(14),
            child: Column(children: [
              _mainCard(task), const SizedBox(height: 12),
              _actions(task),
              if (_showForm) ...[const SizedBox(height: 12), _submitForm(task)],
              if (task.submissionText.isNotEmpty || task.submissionLink.isNotEmpty) ...[
                const SizedBox(height: 12), _submissionCard(task)],
              if (task.feedback.isNotEmpty) ...[const SizedBox(height: 12), _feedbackCard(task)],
              const SizedBox(height: 20),
            ]));
        }),
    );
  }

  Widget _mainCard(TaskModel task) => _wrap(children: [
    Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(child: Text(task.title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800))),
      const SizedBox(width: 8), StatusChip(label: task.status)]),
    const SizedBox(height: 6), StatusChip(label: task.priority, isStatus: false),
    const Divider(height: 20),
    Text(task.description, style: TextStyle(fontSize: 13, color: Colors.grey.shade600, height: 1.6)),
    const Divider(height: 20),
    Row(children: [
      Icon(Icons.calendar_today_outlined, size: 13,
          color: task.isOverdue ? Colors.red : Colors.grey.shade500),
      const SizedBox(width: 6),
      Text('Deadline: ', style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
      Text(DateFormat('EEE, MMM d, yyyy').format(task.deadline),
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
              color: task.isOverdue ? Colors.red : Colors.black)),
      if (task.isOverdue) ...[const SizedBox(width: 6),
        Container(padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
          decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(4)),
          child: const Text('OVERDUE', style: TextStyle(fontSize: 8, color: Colors.red,
              fontWeight: FontWeight.w700)))],
    ]),
  ]);

  Widget _actions(TaskModel task) {
    if (task.status == AppConstants.statusPending) {
      return CustomButton(text: 'Start Task — Mark In Progress', isLoading: _isLoading,
          onPressed: () => _markInProgress(task.taskId),
          icon: Icons.play_arrow_rounded, color: Colors.black);
    }
    if (task.status == AppConstants.statusInProgress) {
      return CustomButton(
          text: _showForm ? 'Cancel' : 'Submit Task',
          onPressed: () => setState(() => _showForm = !_showForm),
          icon: _showForm ? Icons.close : Icons.upload_file_rounded,
          color: _showForm ? Colors.grey.shade700 : Colors.black);
    }
    if (task.status == AppConstants.statusSubmitted) {
      return Container(padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300)),
        child: const Row(children: [
          Icon(Icons.hourglass_top_rounded, color: Colors.black54),
          SizedBox(width: 10),
          Text('Submitted — Awaiting review', style: TextStyle(fontWeight: FontWeight.w600,
              color: Colors.black54))]));
    }
    if (task.status == AppConstants.statusRejected) {
      return CustomButton(text: 'Resubmit Task', icon: Icons.replay_rounded,
          color: Colors.orange.shade700,
          onPressed: () => setState(() => _showForm = true));
    }
    return const SizedBox.shrink();
  }

  Widget _submitForm(TaskModel task) => _wrap(children: [
    const Row(children: [Icon(Icons.upload_rounded, size: 16),
      SizedBox(width: 8), Text('Submit Your Work', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13))]),
    const SizedBox(height: 12),
    CustomTextField(label: 'What did you do?', hint: 'Describe your work...',
        controller: _subTextCtrl, prefixIcon: Icons.description_outlined, maxLines: 3,
        textCapitalization: TextCapitalization.sentences),
    const SizedBox(height: 10),
    CustomTextField(label: 'GitHub / Live Link (optional)', hint: 'https://github.com/...',
        controller: _subLinkCtrl, prefixIcon: Icons.link_rounded, keyboardType: TextInputType.url),
    const SizedBox(height: 14),
    CustomButton(text: 'Submit Task', isLoading: _isLoading, icon: Icons.check_rounded,
        color: Colors.black, onPressed: () => _submit(task.taskId)),
  ]);

  Widget _submissionCard(TaskModel task) => _wrap(color: Colors.grey.shade50, children: [
    const Row(children: [Icon(Icons.upload_file_rounded, size: 16, color: Colors.black54),
      SizedBox(width: 8),
      Text('Your Submission', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13))]),
    const SizedBox(height: 10),
    if (task.submissionText.isNotEmpty)
      Text(task.submissionText, style: const TextStyle(fontSize: 13)),
    if (task.submissionLink.isNotEmpty) ...[const SizedBox(height: 8),
      Row(children: [const Icon(Icons.link_rounded, size: 14, color: Colors.black54),
        const SizedBox(width: 6),
        Expanded(child: Text(task.submissionLink, style: const TextStyle(fontSize: 12,
            color: Colors.black87, decoration: TextDecoration.underline),
            overflow: TextOverflow.ellipsis))])],
  ]);

  Widget _feedbackCard(TaskModel task) {
    final ok = task.status == AppConstants.statusApproved;
    final c = ok ? const Color(0xFF1B5E20) : const Color(0xFFB71C1C);
    return _wrap(color: ok ? const Color(0xFFF1F8E9) : const Color(0xFFFFF3E0), children: [
      Row(children: [Icon(ok ? Icons.check_circle_outline : Icons.cancel_outlined, color: c, size: 16),
        const SizedBox(width: 8),
        Text(ok ? 'Task Approved!' : 'Task Rejected',
            style: TextStyle(fontWeight: FontWeight.w700, color: c, fontSize: 13))]),
      const SizedBox(height: 8),
      Text('Admin Feedback:', style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
      const SizedBox(height: 4),
      Text(task.feedback, style: const TextStyle(fontSize: 13, height: 1.5)),
    ]);
  }

  Widget _wrap({required List<Widget> children, Color? color}) => Container(
    padding: const EdgeInsets.all(16), width: double.infinity,
    decoration: BoxDecoration(color: color ?? Colors.white, borderRadius: BorderRadius.circular(14),
      border: Border.all(color: Colors.grey.shade200),
      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)]),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children));
}
