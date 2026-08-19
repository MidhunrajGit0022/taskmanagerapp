import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:taskmanager/core/constant/constants.dart';
import 'package:taskmanager/core/services/connectivity_service.dart';
import 'package:taskmanager/module/controller/task_controller.dart';

class SyncIndicator extends StatelessWidget {
  const SyncIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    final connectivity = Get.find<ConnectivityService>();
    final controller = Get.find<TaskController>();

    return Obx(() {
      final isOnline = connectivity.isOnline.value;
      final isSyncing = controller.isSyncing.value;

      if (isSyncing) {
        return widgetIndicator(
          icon: Icons.sync_rounded,
          color: AppColors.accentBlue,
          label: 'Syncing',
          animate: true,
        );
      } else if (isOnline) {
        return widgetIndicator(
          icon: Icons.cloud_done_rounded,
          color: AppColors.accentGreen,
          label: 'Online',
        );
      } else {
        return widgetIndicator(
          icon: Icons.cloud_off_rounded,
          color: AppColors.offline,
          label: 'Offline',
        );
      }
    });
  }

  Widget widgetIndicator({
    required IconData icon,
    required Color color,
    required String label,
    bool animate = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      margin: const EdgeInsets.only(right: AppSpacing.sm),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          animate
              ? _RotatingIcon(icon: icon, color: color)
              : Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _RotatingIcon extends StatefulWidget {
  final IconData icon;
  final Color color;

  const _RotatingIcon({required this.icon, required this.color});

  @override
  State<_RotatingIcon> createState() => _RotatingIconState();
}

class _RotatingIconState extends State<_RotatingIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RotationTransition(
      turns: _controller,
      child: Icon(widget.icon, size: 14, color: widget.color),
    );
  }
}
