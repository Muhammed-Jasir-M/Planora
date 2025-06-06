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
    required this.remind,
    required this.color,
    required this.isCompleted,
  });

  final String title, note;
  final String startTime, endTime, date;
  final int remind;
  final int color;
  final bool isCompleted;

  @override
  Widget build(BuildContext context) {
    return DContainer(
      width: double.infinity,
      padding: EdgeInsets.all(DSizes.sm),
      margin: EdgeInsets.only(bottom: DSizes.xs),
      borderRadius: BorderRadius.circular(DSizes.md),
      backgroundColor: Color(color),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          // Title row with eye icon on right
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge!.copyWith(
                    color: DColors.black,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    shadows: [
                      Shadow(
                        offset: Offset(0.5, 0.5),
                        blurRadius: 1,
                        color: Colors.grey.shade300,
                      ),
                    ],
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.remove_red_eye,
                  size: 20,
                  color: DColors.black,
                ),
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(24),
                      ),
                    ),
                    backgroundColor:
                        Theme.of(context).brightness == Brightness.light
                            ? DColors.light
                            : DColors.dark,
                    isScrollControlled: true,
                    builder:
                        (_) => Padding(
                          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Title
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    title,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.headlineSmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                  ),
                                  Icon(
                                    isCompleted
                                        ? Icons.check_circle
                                        : Icons.pending,
                                    color:
                                        isCompleted
                                            ? Colors.green
                                            : Colors.orange,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),

                              // Time
                              Row(
                                children: [
                                  const Icon(
                                    Icons.access_time,
                                    size: 20,
                                    color: Colors.grey,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    "$startTime - $endTime",
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(color: Colors.grey[800]),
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
                                    color: Colors.grey,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    date,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(color: Colors.grey[800]),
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
                                    color: Colors.grey,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    "Reminds before: $remind min",
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(color: Colors.grey[800]),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 16),

                              // Note
                              Text(
                                "Note",
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                note,
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                            ],
                          ),
                        ),
                  );
                },
              ),
            ],
          ),

          SizedBox(height: DSizes.xs),

          // Row with time info on left and status chip on right
          Row(
            children: [
              Icon(Icons.access_time_rounded, size: 20, color: DColors.black),
              SizedBox(width: DSizes.sm),
              Text(
                "$startTime - $endTime",
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                  color: DColors.black,
                  fontWeight: FontWeight.w600,
                ),
              ),

              Spacer(),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors:
                        isCompleted
                            ? [Color(0xFF4CAF50), Color(0xFF81C784)]
                            : [Color(0xFFFF9800), Color(0xFFFFB74D)],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      offset: Offset(0, 2),
                      blurRadius: 4,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isCompleted ? Icons.check_circle : Icons.pending,
                      size: 18,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isCompleted ? "Completed" : "Pending",
                      style: Theme.of(context).textTheme.bodySmall!.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          SizedBox(height: DSizes.xs),

          // Note below the row
          Text(
            note,
            maxLines: 1, // Restrict to one line
            overflow:
                TextOverflow.ellipsis, // Add dots at the end if it overflows
            style: Theme.of(context).textTheme.bodyLarge!.copyWith(
              color: DColors.black,
              fontStyle: FontStyle.italic,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}
