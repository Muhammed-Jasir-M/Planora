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

  final String title, note;
  final String startTime, endTime, date, repeat;
  final int remind;
  final int color;
  final bool isCompleted;

  @override
  Widget build(BuildContext context) {
    return DContainer(
      width: double.infinity,
      padding: EdgeInsets.all(DSizes.md),
      margin: EdgeInsets.only(bottom: DSizes.sm + DSizes.xs),
      borderRadius: BorderRadius.circular(DSizes.md),
      backgroundColor: Color(color),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            flex: 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge!.copyWith(color: DColors.black),
                ),

                SizedBox(height: DSizes.sm),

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
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall!.copyWith(color: DColors.black),
                    ),
                  ],
                ),

                SizedBox(height: DSizes.sm + DSizes.xs),

                Text(
                  note,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge!.copyWith(color: DColors.black),
                ),
              ],
            ),
          ),

          Expanded(
            flex: 1,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(height: 80, width: 2, color: Colors.grey.shade900),

                const SizedBox(width: DSizes.md),

                RotatedBox(
                  quarterTurns: 3,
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
