import 'package:get/get.dart';
import 'package:taskmanager/module/view/addtask.dart';
import 'package:taskmanager/module/view/task_detail_screen.dart';
import 'package:taskmanager/module/view/tasklist_screen.dart';
import 'package:taskmanager/module/view/updatetask.dart';

var pages = [
  GetPage(name: "/", page: () => const TaskListScreen()),
  GetPage(
    name: "/add",
    page: () => const AddTaskScreen(),
    transition: Transition.rightToLeft,
    transitionDuration: const Duration(milliseconds: 250),
  ),
  GetPage(
    name: "/edit",
    page: () => const EditTaskScreen(),
    transition: Transition.rightToLeft,
    transitionDuration: const Duration(milliseconds: 250),
  ),
  GetPage(
    name: "/details",
    page: () => const TaskDetailScreen(),
    transition: Transition.rightToLeft,
    transitionDuration: const Duration(milliseconds: 250),
  ),
];
