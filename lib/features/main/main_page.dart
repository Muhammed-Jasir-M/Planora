import 'package:planora/features/task/add_task.dart';
import 'package:planora/features/home/home.dart';
import 'package:planora/features/insights/insights.dart';
import 'package:planora/features/profile/profile.dart';
import 'package:planora/features/task/tasks_screen.dart';
import 'package:planora/features/task/widgets/task_detail_sheet.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/features/main/widgets/bottom_navbar.dart';
import 'package:planora/shared/widgets/task_tile.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Main page that serves as the entry point of the app
/// Contains a bottom navigation bar to switch between Home, Tasks, Insights, and Profile screens
class MainPage extends StatefulWidget {
  const MainPage({super.key});

  /// Switches the active bottom navigation tab from any descendant context.
  static void switchTab(BuildContext context, int index) {
    final state = context.findAncestorStateOfType<_MainPageState>();
    state?.setTab(index);
  }

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  // Current index of the selected tab in bottom navigation
  int currentIndex = 0;

  @override
  void initState() {
    super.initState();
    DTaskTile.defaultOnTap = showTaskDetailSheet;
  }

  void setTab(int index) {
    if (mounted) {
      setState(() => currentIndex = index);
    }
  }

  // List of screens corresponding to the bottom navbar tabs
  final List<Widget> _screens = [
    const HomeScreen(),
    const TasksScreen(),
    const InsightsScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final keyboardVisible = MediaQuery.viewInsetsOf(context).bottom > 0;

    return Scaffold(
      // Floating Action Button to add a new task (center docked and hidden on keyboard open)
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton:
          keyboardVisible
              ? null
              : FloatingActionButton(
                backgroundColor: DColors.primary,
                elevation: 2,
                shape: const CircleBorder(),
                onPressed: () {
                  HapticFeedback.lightImpact();
                  DHelperFunctions.navigateToScreen(
                    context,
                    const AddTaskScreen(),
                  );
                },
                tooltip: "Add Task",
                child: const Icon(
                  CupertinoIcons.add,
                  color: Colors.black,
                  size: 26,
                ),
              ),

      // Custom Bottom Navigation Bar widget
      bottomNavigationBar: DBottomNavbar(
        currentIndex: currentIndex,
        onIndexChange: (index) => setState(() => currentIndex = index),
      ),

      // Display the screen corresponding to the selected tab
      body: _screens[currentIndex],
    );
  }
}
