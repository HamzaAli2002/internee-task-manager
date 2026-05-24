import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/task_model.dart';
import 'status_chip.dart';

class TaskCard extends StatelessWidget {
  final TaskModel task;
  final VoidCallback? onTap;
  final bool showAssignee;

  const TaskCard({super.key, required this.task, this.onTap, this.showAssignee = false});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(14),
          border: Border.all(color: task.isOverdue
              ? Colors.red.shade200 : Colors.grey.shade200),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04),
              blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: Text(task.title,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700,
                    color: Colors.black), maxLines: 2, overflow: TextOverflow.ellipsis)),
            const SizedBox(width: 8),
            StatusChip(label: task.status),
          ]),
          if (task.description.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(task.description, style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                maxLines: 2, overflow: TextOverflow.ellipsis),
          ],
          const SizedBox(height: 10),
          Row(children: [
            StatusChip(label: task.priority, isStatus: false),
            const SizedBox(width: 8),
            if (showAssignee) ...[
              Icon(Icons.person_outline, size: 12, color: Colors.grey.shade500),
              const SizedBox(width: 3),
              Expanded(child: Text(task.assignedToName,
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                  overflow: TextOverflow.ellipsis)),
            ] else const Spacer(),
            Icon(Icons.calendar_today_outlined, size: 11,
                color: task.isOverdue ? Colors.red : Colors.grey.shade500),
            const SizedBox(width: 3),
            Text(DateFormat('MMM d').format(task.deadline),
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500,
                    color: task.isOverdue ? Colors.red : Colors.grey.shade500)),
            if (task.isOverdue) ...[const SizedBox(width: 4),
              Container(padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(4)),
                child: const Text('OVERDUE',
                    style: TextStyle(fontSize: 8, color: Colors.red, fontWeight: FontWeight.w700))),
            ],
          ]),
        ]),
      ),
    );
  }
}
