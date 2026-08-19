import 'package:cloud_firestore/cloud_firestore.dart';

class TaskModel {
  final String id;
  final String? firebaseId;
  final String title;
  final String description;
  final String priority;
  final DateTime? dueDate;
  final bool isCompleted;
  final DateTime createdDate;
  final bool isSynced;
  final String? syncAction;

  TaskModel({
    required this.id,
    this.firebaseId,
    required this.title,
    required this.description,
    required this.priority,
    this.dueDate,
    this.isCompleted = false,
    required this.createdDate,
    this.isSynced = false,
    this.syncAction,
  });

  factory TaskModel.fromSnapshot(DocumentSnapshot snapshot) {
    final data = snapshot.data() as Map<String, dynamic>;
    return TaskModel(
      id: snapshot.id,
      firebaseId: snapshot.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      priority: data['priority'] ?? 'Medium',
      dueDate: data['dueDate'] != null
          ? (data['dueDate'] as Timestamp).toDate()
          : null,
      isCompleted: data['isCompleted'] ?? false,
      createdDate: data['createdDate'] != null
          ? (data['createdDate'] as Timestamp).toDate()
          : DateTime.now(),
      isSynced: true,
      syncAction: null,
    );
  }

  factory TaskModel.fromMap(Map<String, dynamic> map) {
    return TaskModel(
      id: map['id'].toString(),
      firebaseId: map['firebaseId'] as String?,
      title: map['title'] as String,
      description: map['description'] as String,
      priority: map['priority'] as String,
      dueDate: map['dueDate'] != null
          ? DateTime.parse(map['dueDate'] as String)
          : null,
      isCompleted: (map['isCompleted'] as int) == 1,
      createdDate: DateTime.parse(map['createdDate'] as String),
      isSynced: (map['isSynced'] as int) == 1,
      syncAction: map['syncAction'] as String?,
    );
  }

  Map<String, dynamic> toFirestoreMap() {
    return {
      'title': title,
      'description': description,
      'priority': priority,
      'dueDate': dueDate != null ? Timestamp.fromDate(dueDate!) : null,
      'isCompleted': isCompleted,
      'createdDate': Timestamp.fromDate(createdDate),
    };
  }

  Map<String, dynamic> toSqliteMap() {
    return {
      'firebaseId': firebaseId,
      'title': title,
      'description': description,
      'priority': priority,
      'dueDate': dueDate?.toIso8601String(),
      'isCompleted': isCompleted ? 1 : 0,
      'createdDate': createdDate.toIso8601String(),
      'isSynced': isSynced ? 1 : 0,
      'syncAction': syncAction,
    };
  }

  TaskModel copyWith({
    String? id,
    String? firebaseId,
    String? title,
    String? description,
    String? priority,
    DateTime? dueDate,
    bool? isCompleted,
    DateTime? createdDate,
    bool? isSynced,
    String? syncAction,
    bool clearDueDate = false,
    bool clearSyncAction = false,
  }) {
    return TaskModel(
      id: id ?? this.id,
      firebaseId: firebaseId ?? this.firebaseId,
      title: title ?? this.title,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      isCompleted: isCompleted ?? this.isCompleted,
      createdDate: createdDate ?? this.createdDate,
      isSynced: isSynced ?? this.isSynced,
      syncAction: clearSyncAction ? null : (syncAction ?? this.syncAction),
    );
  }

  @override
  String toString() {
    return 'TaskModel(id: $id, firebaseId: $firebaseId, title: $title, '
        'priority: $priority, isCompleted: $isCompleted, isSynced: $isSynced, '
        'syncAction: $syncAction)';
  }
}
