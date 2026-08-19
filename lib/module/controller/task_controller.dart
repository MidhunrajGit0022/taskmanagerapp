import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:taskmanager/core/global/global.dart';
import 'package:taskmanager/core/local/taskdb.dart';
import 'package:taskmanager/core/services/connectivity_service.dart';
import 'package:taskmanager/module/model/task_model.dart';

enum FilterMode { all, completed, pending }

enum SortMode { dueDate, priority }

class TaskController extends GetxController {
  final DatabaseHelper _db = DatabaseHelper();
  final CollectionReference taskCollection = FirebaseFirestore.instance
      .collection('taskcollection'); //db

  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final RxString selectedPriority = 'Medium'.obs;
  final Rx<DateTime?> selectedDueDate = Rx<DateTime?>(null);
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final RxList<TaskModel> tasks = <TaskModel>[].obs;
  final RxBool isLoading = true.obs;
  final RxBool hasError = false.obs;
  final RxString errorMessage = ''.obs;
  final RxBool isSyncing = false.obs;

  final RxString searchQuery = ''.obs;
  final Rx<FilterMode> filterMode = FilterMode.all.obs;
  final Rx<SortMode> sortMode = SortMode.dueDate.obs;

  late final ConnectivityService connectivity;
  StreamSubscription? connectivitySub;

  List<TaskModel> get filteredTasks {
    List<TaskModel> result = List.from(tasks);

    if (searchQuery.value.isNotEmpty) {
      final query = searchQuery.value.toLowerCase();
      result = result
          .where((t) => t.title.toLowerCase().contains(query))
          .toList();
    }

    switch (filterMode.value) {
      case FilterMode.completed:
        result = result.where((t) => t.isCompleted).toList();
        break;
      case FilterMode.pending:
        result = result.where((t) => !t.isCompleted).toList();
        break;
      case FilterMode.all:
        break;
    }

    switch (sortMode.value) {
      case SortMode.dueDate:
        result.sort((a, b) {
          if (a.dueDate == null && b.dueDate == null) return 0;
          if (a.dueDate == null) return 1;
          if (b.dueDate == null) return -1;
          return a.dueDate!.compareTo(b.dueDate!);
        });
        break;
      case SortMode.priority:
        result.sort((a, b) {
          final aw = priorityWeight(a.priority);
          final bw = priorityWeight(b.priority);
          return bw.compareTo(aw);
        });
        break;
    }

    return result;
  }

  int priorityWeight(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return 3;
      case 'medium':
        return 2;
      case 'low':
        return 1;
      default:
        return 2;
    }
  }

  bool get isOnline => connectivity.isOnline.value;

  @override
  void onInit() {
    super.onInit();
    connectivity = Get.find<ConnectivityService>();

    connectivitySub = connectivity.isOnline.listen((online) {
      if (online) {
        syncWithFirestore();
      }
    });

    loadTasks();
  }

  @override
  void onClose() {
    titleController.dispose();
    descriptionController.dispose();
    connectivitySub?.cancel();
    super.onClose();
  }

  Future<void> loadTasks() async {
    try {
      isLoading.value = true;
      hasError.value = false;

      final localTasks = await _db.getAllTasks();
      tasks.assignAll(localTasks);
      isLoading.value = false;

      if (connectivity.isOnline.value) {
        await syncWithFirestore();
      }
    } catch (e) {
      pr('Error loading tasks: $e');
      hasError.value = true;
      errorMessage.value = 'Failed to load tasks. Pull down to retry.';
      isLoading.value = false;
    }
  }

  Future<void> addTask() async {
    if (!formKey.currentState!.validate()) return;

    try {
      final now = DateTime.now();
      final task = TaskModel(
        id: '0',
        title: titleController.text.trim(),
        description: descriptionController.text.trim(),
        priority: selectedPriority.value,
        dueDate: selectedDueDate.value,
        isCompleted: false,
        createdDate: now,
        isSynced: false,
        syncAction: 'create',
      );

      final localId = await _db.insertTask(task);

      if (connectivity.isOnline.value) {
        try {
          final docRef = await taskCollection.add(task.toFirestoreMap());
          await _db.markAsSynced(localId, firebaseId: docRef.id);
        } catch (e) {
          pr('Firestore add failed (will sync later): $e');
        }
      }

      _clearForm();
      await _refreshFromLocal();
      Get.back();
      Get.snackbar(
        'Success',
        'Task created successfully',
        colorText: Colors.white,
        backgroundColor: const Color(0xFF3FB950).withOpacity(0.9),
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      pr('Error adding task: $e');
      Get.snackbar(
        'Error',
        'Failed to create task',
        colorText: Colors.white,
        backgroundColor: const Color(0xFFF85149).withOpacity(0.9),
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
    }
  }

  Future<void> updateTask(TaskModel existingTask) async {
    if (!formKey.currentState!.validate()) return;

    try {
      final updated = existingTask.copyWith(
        title: titleController.text.trim(),
        description: descriptionController.text.trim(),
        priority: selectedPriority.value,
        dueDate: selectedDueDate.value,
        isSynced: false,
        syncAction: existingTask.firebaseId != null ? 'update' : 'create',
      );

      await _db.updateTask(updated);

      if (connectivity.isOnline.value && updated.firebaseId != null) {
        try {
          await taskCollection
              .doc(updated.firebaseId)
              .update(updated.toFirestoreMap());
          await _db.markAsSynced(int.parse(updated.id));
        } catch (e) {
          pr('Firestore update failed (will sync later): $e');
        }
      }

      _clearForm();
      await _refreshFromLocal();
      Get.back();
      Get.snackbar(
        'Success',
        'Task updated successfully',
        colorText: Colors.white,
        backgroundColor: const Color(0xFF3FB950).withOpacity(0.9),
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      pr('Error updating task: $e');
      Get.snackbar(
        'Error',
        'Failed to update task',
        colorText: Colors.white,
        backgroundColor: const Color(0xFFF85149).withOpacity(0.9),
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
    }
  }

  Future<void> toggleCompletion(TaskModel task) async {
    try {
      final updated = task.copyWith(
        isCompleted: !task.isCompleted,
        isSynced: false,
        syncAction: task.firebaseId != null ? 'update' : 'create',
      );

      await _db.updateTask(updated);

      if (connectivity.isOnline.value && updated.firebaseId != null) {
        try {
          await taskCollection.doc(updated.firebaseId).update({
            'isCompleted': updated.isCompleted,
          });
          await _db.markAsSynced(int.parse(updated.id));
        } catch (e) {
          pr('Firestore toggle failed (will sync later): $e');
        }
      }

      await _refreshFromLocal();
    } catch (e) {
      pr('Error toggling completion: $e');
    }
  }

  Future<void> deleteTask(TaskModel task) async {
    try {
      if (task.firebaseId != null && connectivity.isOnline.value) {
        try {
          await taskCollection.doc(task.firebaseId).delete();
        } catch (e) {
          pr('Firestore delete failed: $e');
        }
        await _db.deleteTask(int.parse(task.id));
      } else if (task.firebaseId != null) {
        final marked = task.copyWith(isSynced: false, syncAction: 'delete');
        await _db.updateTask(marked);
      } else {
        await _db.deleteTask(int.parse(task.id));
      }

      await _refreshFromLocal();
      Get.snackbar(
        'Deleted',
        'Task deleted successfully',
        colorText: Colors.white,
        backgroundColor: const Color(0xFFF85149).withOpacity(0.9),
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      pr('Error deleting task: $e');
      Get.snackbar(
        'Error',
        'Failed to delete task',
        colorText: Colors.white,
        backgroundColor: const Color(0xFFF85149).withOpacity(0.9),
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
    }
  }

  Future<void> syncWithFirestore() async {
    if (isSyncing.value) return;
    if (!connectivity.isOnline.value) return;

    try {
      isSyncing.value = true;

      await _pushLocalChanges();

      await _pullFromFirestore();

      await _refreshFromLocal();
    } catch (e) {
      pr('Sync error: $e');
    } finally {
      isSyncing.value = false;
    }
  }

  Future<void> _pushLocalChanges() async {
    final unsyncedTasks = await _db.getUnsyncedTasks();

    for (final task in unsyncedTasks) {
      try {
        switch (task.syncAction) {
          case 'create':
            final docRef = await taskCollection.add(task.toFirestoreMap());
            await _db.markAsSynced(int.parse(task.id), firebaseId: docRef.id);
            break;

          case 'update':
            if (task.firebaseId != null) {
              await taskCollection
                  .doc(task.firebaseId)
                  .update(task.toFirestoreMap());
              await _db.markAsSynced(int.parse(task.id));
            }
            break;

          case 'delete':
            if (task.firebaseId != null) {
              await taskCollection.doc(task.firebaseId).delete();
            }
            await _db.deleteTask(int.parse(task.id));
            break;

          default:
            await _db.markAsSynced(int.parse(task.id));
            break;
        }
      } catch (e) {
        pr('Failed to sync task ${task.id}: $e');
      }
    }
  }

  Future<void> _pullFromFirestore() async {
    try {
      final snapshot = await taskCollection.get();

      for (final doc in snapshot.docs) {
        final remoteTask = TaskModel.fromSnapshot(doc);
        final localTask = await _db.getTaskByFirebaseId(doc.id);

        if (localTask == null) {
          await _db.insertTask(remoteTask);
        } else if (localTask.isSynced) {
          final updatedTask = remoteTask.copyWith(id: localTask.id);
          await _db.updateTask(updatedTask);
        }
      }

      final remoteIds = snapshot.docs.map((d) => d.id).toSet();
      final allLocalTasks = await _db.getAllTasks();
      for (final localTask in allLocalTasks) {
        if (localTask.firebaseId != null &&
            localTask.isSynced &&
            !remoteIds.contains(localTask.firebaseId)) {
          await _db.deleteTask(int.parse(localTask.id));
        }
      }
    } catch (e) {
      pr('Pull from Firestore failed: $e');
    }
  }

  Future<void> _refreshFromLocal() async {
    // fetch from local db and update tasks list
    final localTasks = await _db.getAllTasks();
    tasks.assignAll(localTasks);
  }

  void _clearForm() {
    titleController.clear();
    descriptionController.clear();
    selectedPriority.value = 'Medium';
    selectedDueDate.value = null;
  }

  void populateFormForEdit(TaskModel task) {
    titleController.text = task.title;
    descriptionController.text = task.description;
    selectedPriority.value = task.priority;
    selectedDueDate.value = task.dueDate;
  }
}
