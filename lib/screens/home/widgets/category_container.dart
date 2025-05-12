import 'package:dedo/models/category_model.dart';
import 'package:dedo/utils/constants/sizes.dart';
import 'package:dedo/widgets/container.dart';
import 'package:flutter/material.dart';

class DCategoryContainer extends StatelessWidget {
  final CategoryModel category;
  final int taskCount, completedTasks;
  final double progress;
  final VoidCallback? onTap;

  const DCategoryContainer({
    super.key,
    required this.category,
    required this.taskCount,
    required this.progress,
    required this.completedTasks,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: DContainer(
        width: 160,
        margin: const EdgeInsets.only(left: DSizes.xs, right: DSizes.sm),
        padding: const EdgeInsets.all(DSizes.xs),
        backgroundColor: Color(category.color),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              category.name,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),

            const SizedBox(height: DSizes.sm),

            // Circular progress with percentage
            // Center(
            //   child: Stack(
            //     alignment: Alignment.center,
            //     children: [
            //       SizedBox(
            //         width: 30,
            //         height: 30,
            //         child: CircularProgressIndicator(
            //           value: progress,
            //           backgroundColor: Colors.black12,
            //           valueColor: AlwaysStoppedAnimation<Color>(Colors.teal),
            //           strokeWidth: 6,
            //         ),
            //       ),
            //       Text(
            //         '${(progress * 100).toInt()}%',
            //         style: const TextStyle(
            //           fontSize: 12,
            //           fontWeight: FontWeight.bold,
            //           color: Colors.black87,
            //         ),
            //       ),
            //     ],
            //   ),
            // ),
            // const SizedBox(height: DSizes.sm),

            // Progress bar with percentage
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LinearProgressIndicator(
                  value: progress,
                  backgroundColor: Colors.black12,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.teal),
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(10),
                ),
                const SizedBox(height: DSizes.xs),
                Text(
                  '${(progress * 100).toInt()}% completed',
                  style: TextStyle(fontSize: 10, color: Colors.black54),
                ),
              ],
            ),

            const SizedBox(height: DSizes.sm),

            Text(
              '$taskCount Tasks',
              style: const TextStyle(fontSize: 12, color: Colors.black87),
            ),
          ],
        ),
      ),
    );
  }
}
