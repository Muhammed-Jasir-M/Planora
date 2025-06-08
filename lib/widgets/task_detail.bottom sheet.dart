import 'package:flutter/material.dart';

class TaskDetailBottomSheet extends StatelessWidget {
  final String title;
  final String note;
  final String startTime;
  final String endTime;
  final String date;
  final int remind;
  final bool isCompleted;

  const TaskDetailBottomSheet({
    super.key,
    required this.title,
    required this.note,
    required this.startTime,
    required this.endTime,
    required this.date,
    required this.remind,
    required this.isCompleted,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title + Status
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Icon(
                isCompleted ? Icons.check_circle : Icons.pending,
                color: isCompleted ? Colors.green : Colors.orange,
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Time
          Row(
            children: [
              const Icon(Icons.access_time, size: 20, color: Colors.blueGrey),
              const SizedBox(width: 8),
              Text(
                "$startTime - $endTime",
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: Colors.blueGrey),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Date
          Row(
            children: [
              const Icon(
                Icons.calendar_today,
                size: 20,
                color: Colors.blueGrey,
              ),
              const SizedBox(width: 8),
              Text(
                date,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: Colors.blueGrey),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Reminder
          Row(
            children: [
              const Icon(
                Icons.notifications_active,
                size: 20,
                color: Colors.blueGrey,
              ),
              const SizedBox(width: 8),
              Text(
                "Reminds before: $remind min",
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: Colors.blueGrey),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Note
          Text(
            "Note",
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(note, style: Theme.of(context).textTheme.bodyLarge),
        ],
      ),
    );
  }
}
