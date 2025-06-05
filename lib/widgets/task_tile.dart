import 'package:dedo/utils/constants/colors.dart';
import 'package:dedo/utils/constants/sizes.dart';
import 'package:dedo/widgets/container.dart';
import 'package:flutter/material.dart';

class DTaskTile extends StatelessWidget {
  const DTaskTile({
    super.key,
    required this.title,
    required this.note,
    required this.startTime,
    required this.endTime,
    required this.date,
    required this.repeat,
    required this.remind,
    required this.color,
    required this.isCompleted,
  });

  // Task title and note description
  final String title, note;

  // Time related info as strings
  final String startTime, endTime, date, repeat;

  // Reminder minutes before task start
  final int remind;

  // Background color for the tile (ARGB int)
  final int color;

  // Task completion status
  final bool isCompleted;

  @override
  Widget build(BuildContext context) {
    return DContainer(
      width: double.infinity,
      padding: EdgeInsets.all(DSizes.md),
      margin: EdgeInsets.only(bottom: DSizes.sm + DSizes.xs),
      borderRadius: BorderRadius.circular(DSizes.md),
      backgroundColor: Color(color), // Background color of the tile
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Left side: task details column
          Expanded(
            flex: 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Task title text
                Text(
                  title,
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge!
                      .copyWith(color: DColors.black),
                ),

                SizedBox(height: DSizes.sm),

                // Row showing time icon and time range
                Row(
                  children: [
                    Icon(
                      Icons.access_time_rounded,
                      size: 18,
                      color: DColors.black,
                    ),

                    SizedBox(width: DSizes.sm),

                    Text(
                      "$startTime - $endTime",
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall!
                          .copyWith(color: DColors.black),
                    ),
                  ],
                ),

                SizedBox(height: DSizes.sm + DSizes.xs),

                // Task note text, max 2 lines with ellipsis overflow
                Text(
                  note,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context)
                      .textTheme
                      .bodyLarge!
                      .copyWith(color: DColors.black),
                ),
              ],
            ),
          ),

          // Right side: vertical status indicator
          Expanded(
            flex: 1,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // Vertical divider line
                Container(height: 80, width: 2, color: Colors.grey.shade900),

                const SizedBox(width: DSizes.md),

                // Rotated text showing task status
                RotatedBox(
                  quarterTurns: 3, // Rotates text 270 degrees
                  child: Text(
                    isCompleted ? "Completed" : "Pending",
                    style: Theme.of(context).textTheme.bodySmall!.copyWith(
                          color: isCompleted ? Colors.black : Colors.black45,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
