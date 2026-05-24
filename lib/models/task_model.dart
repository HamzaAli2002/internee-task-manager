import 'package:cloud_firestore/cloud_firestore.dart';

class TaskModel {
  final String taskId;
  final String title;
  final String description;
  final String assignedTo;
  final String assignedToName;
  final String assignedBy;
  final DateTime deadline;
  final String priority;
  final String status;
  final String submissionText;
  final String submissionLink;
  final String feedback;
  final DateTime createdAt;
  final DateTime updatedAt;

  TaskModel({
    required this.taskId,
    required this.title,
    required this.description,
    required this.assignedTo,
    required this.assignedToName,
    required this.assignedBy,
    required this.deadline,
    required this.priority,
    required this.status,
    this.submissionText = '',
    this.submissionLink = '',
    this.feedback = '',
    required this.createdAt,
    required this.updatedAt,
  });

  factory TaskModel.fromMap(Map<String, dynamic> map, String id) {
    return TaskModel(
      taskId: id,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      assignedTo: map['assignedTo'] ?? '',
      assignedToName: map['assignedToName'] ?? '',
      assignedBy: map['assignedBy'] ?? '',
      deadline: (map['deadline'] as Timestamp?)?.toDate() ?? DateTime.now(),
      priority: map['priority'] ?? 'Medium',
      status: map['status'] ?? 'Pending',
      submissionText: map['submissionText'] ?? '',
      submissionLink: map['submissionLink'] ?? '',
      feedback: map['feedback'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  factory TaskModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return TaskModel.fromMap(data, doc.id);
  }

  Map<String, dynamic> toMap() {
    return {
      'taskId': taskId,
      'title': title,
      'description': description,
      'assignedTo': assignedTo,
      'assignedToName': assignedToName,
      'assignedBy': assignedBy,
      'deadline': Timestamp.fromDate(deadline),
      'priority': priority,
      'status': status,
      'submissionText': submissionText,
      'submissionLink': submissionLink,
      'feedback': feedback,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  TaskModel copyWith({
    String? taskId,
    String? title,
    String? description,
    String? assignedTo,
    String? assignedToName,
    String? assignedBy,
    DateTime? deadline,
    String? priority,
    String? status,
    String? submissionText,
    String? submissionLink,
    String? feedback,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return TaskModel(
      taskId: taskId ?? this.taskId,
      title: title ?? this.title,
      description: description ?? this.description,
      assignedTo: assignedTo ?? this.assignedTo,
      assignedToName: assignedToName ?? this.assignedToName,
      assignedBy: assignedBy ?? this.assignedBy,
      deadline: deadline ?? this.deadline,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      submissionText: submissionText ?? this.submissionText,
      submissionLink: submissionLink ?? this.submissionLink,
      feedback: feedback ?? this.feedback,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  bool get isOverdue =>
      deadline.isBefore(DateTime.now()) && status != 'Approved';
  bool get isDueSoon =>
      deadline.difference(DateTime.now()).inDays <= 2 && !isOverdue;
}
