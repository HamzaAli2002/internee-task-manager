import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/task_model.dart';
import '../../models/user_model.dart';
import '../../services/firestore_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_constants.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/status_chip.dart';

class ReviewTaskScreen extends StatefulWidget {
  final TaskModel task; final UserModel adminUser;
  const ReviewTaskScreen({super.key, required this.task, required this.adminUser});
  @override
  State<ReviewTaskScreen> createState() => _ReviewTaskScreenState();
}

class _ReviewTaskScreenState extends State<ReviewTaskScreen> {
  final _feedbackCtrl = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() { _feedbackCtrl.dispose(); super.dispose(); }

  Future<void> _review(String status) async {
    if (_feedbackCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Please add feedback before reviewing.'), backgroundColor: Colors.orange,
        behavior: SnackBarBehavior.floating)); return;
    }
    setState(() => _isLoading = true);
    try {
      await FirestoreService().reviewTask(taskId: widget.task.taskId,
          status: status, feedback: _feedbackCtrl.text.trim());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Task ${status == AppConstants.statusApproved ? 'approved' : 'rejected'}!'),
        backgroundColor: status == AppConstants.statusApproved ? Colors.black : AppColors.error,
        behavior: SnackBarBehavior.floating));
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'),
          backgroundColor: AppColors.error, behavior: SnackBarBehavior.floating));
    } finally { if (mounted) setState(() => _isLoading = false); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(backgroundColor: Colors.black, foregroundColor: Colors.white,
        title: const Text('Review Task', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        elevation: 0),
      body: StreamBuilder<TaskModel?>(
        stream: FirestoreService().getTaskStream(widget.task.taskId),
        builder: (context, snap) {
          final task = snap.data ?? widget.task;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              _infoCard(task),
              if (task.submissionText.isNotEmpty || task.submissionLink.isNotEmpty) ...[
                const SizedBox(height: 14), _submissionCard(task)],
              if (task.status == AppConstants.statusSubmitted) ...[
                const SizedBox(height: 14), _reviewCard()],
              if (task.feedback.isNotEmpty) ...[
                const SizedBox(height: 14), _feedbackCard(task)],
              const SizedBox(height: 20),
            ]));
        }),
    );
  }

  Widget _infoCard(TaskModel task) => _card(children: [
    Row(children: [Expanded(child: Text(task.title, style: const TextStyle(fontSize: 17,
        fontWeight: FontWeight.w800))), const SizedBox(width: 8), StatusChip(label: task.status)]),
    const SizedBox(height: 6), StatusChip(label: task.priority, isStatus: false),
    const Divider(height: 20),
    Text(task.description, style: TextStyle(fontSize: 13, color: Colors.grey.shade600, height: 1.5)),
    const Divider(height: 20),
    _row(Icons.person_outline, 'Assigned to', task.assignedToName),
    const SizedBox(height: 6),
    _row(Icons.calendar_today_outlined, 'Deadline',
        DateFormat('EEE, MMM d, yyyy').format(task.deadline),
        valueColor: task.isOverdue ? Colors.red : null),
    const SizedBox(height: 6),
    _row(Icons.access_time_outlined, 'Updated', DateFormat('MMM d, h:mm a').format(task.updatedAt)),
  ]);

  Widget _submissionCard(TaskModel task) => _card(color: Colors.grey.shade50, children: [
    const Row(children: [Icon(Icons.upload_file_rounded, size: 16),
      SizedBox(width: 8), Text('Submission', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13))]),
    const Divider(height: 14),
    if (task.submissionText.isNotEmpty) ...[
      Text(task.submissionText, style: TextStyle(fontSize: 13, color: Colors.grey.shade700))],
    if (task.submissionLink.isNotEmpty) ...[const SizedBox(height: 8),
      Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(8)),
        child: Row(children: [const Icon(Icons.link_rounded, size: 14, color: Colors.black54),
          const SizedBox(width: 6),
          Expanded(child: Text(task.submissionLink,
              style: const TextStyle(fontSize: 12, color: Colors.black87,
                  decoration: TextDecoration.underline), overflow: TextOverflow.ellipsis))]))],
  ]);

  Widget _reviewCard() => _card(children: [
    const Row(children: [Icon(Icons.rate_review_outlined, size: 16),
      SizedBox(width: 8), Text('Add Review', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13))]),
    const SizedBox(height: 12),
    TextFormField(controller: _feedbackCtrl, maxLines: 4,
      style: const TextStyle(fontSize: 13),
      decoration: InputDecoration(hintText: 'Write feedback for the intern...',
        hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 12),
        filled: true, fillColor: Colors.grey.shade50,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.grey.shade200)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.grey.shade200)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Colors.black, width: 1.5)),
        contentPadding: const EdgeInsets.all(12))),
    const SizedBox(height: 14),
    Row(children: [
      Expanded(child: CustomButton(text: 'Reject', color: AppColors.error,
          icon: Icons.cancel_outlined,
          onPressed: _isLoading ? null : () => _review(AppConstants.statusRejected))),
      const SizedBox(width: 10),
      Expanded(child: CustomButton(text: 'Approve', color: Colors.black,
          isLoading: _isLoading, icon: Icons.check_circle_outline,
          onPressed: () => _review(AppConstants.statusApproved))),
    ]),
  ]);

  Widget _feedbackCard(TaskModel task) {
    final approved = task.status == AppConstants.statusApproved;
    return _card(color: approved ? const Color(0xFFF1F8E9) : const Color(0xFFFFF3E0), children: [
      Row(children: [
        Icon(approved ? Icons.check_circle_outline : Icons.cancel_outlined,
            size: 16, color: approved ? Colors.green.shade700 : Colors.red.shade700),
        const SizedBox(width: 8),
        Text(approved ? 'Approved' : 'Rejected', style: TextStyle(fontWeight: FontWeight.w700,
            color: approved ? Colors.green.shade700 : Colors.red.shade700, fontSize: 13))],
      ),
      const SizedBox(height: 10),
      Text(task.feedback, style: const TextStyle(fontSize: 13, color: Colors.black87)),
    ]);
  }

  Widget _card({required List<Widget> children, Color? color}) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: color ?? Colors.white, borderRadius: BorderRadius.circular(14),
      border: Border.all(color: Colors.grey.shade200),
      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)]),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children));

  Widget _row(IconData icon, String label, String val, {Color? valueColor}) =>
    Row(children: [Icon(icon, size: 13, color: Colors.grey.shade500), const SizedBox(width: 6),
      Text('$label: ', style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
      Expanded(child: Text(val, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
          color: valueColor ?? Colors.black87), overflow: TextOverflow.ellipsis))]);
}
