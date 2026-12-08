import 'package:flutter/foundation.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:planora/core/theme/bloc/theme_bloc.dart';
import 'package:planora/core/services/lock_gate.dart';
import 'package:planora/features/main/main_page.dart';
import 'package:planora/core/constants/text.dart';
import 'package:planora/core/theme/theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.home});

  final Widget? home;

  @override
  Widget build(BuildContext context) {
    // Using BlocBuilder to rebuild the MaterialApp whenever the ThemeMode changes
    return BlocBuilder<ThemeBloc, ThemeMode>(
      builder: (context, state) {
        return MaterialApp(
          // Visual debug banner in debug mode to differentiate from release
          debugShowCheckedModeBanner: kDebugMode,

          // Use the current ThemeMode from the ThemeBloc's state (light, dark, or system)
          themeMode: state,

          // Define the light theme configuration from custom DAppTheme
          theme: DAppTheme.lightTheme,

          // Define the dark theme configuration from custom DAppTheme
          darkTheme: DAppTheme.darkTheme,

          // Editor LocalizationsQuill
          localizationsDelegates: const [
            DefaultMaterialLocalizations.delegate,
            DefaultWidgetsLocalizations.delegate,
            FlutterQuillLocalizations.delegate,
          ],

          // Application title shown in OS task switcher and elsewhere
          title: DTexts.appName,

          // Initial screen: wrapped in LockGate so setup routes cannot bypass an active lock
          home: LockGate(child: home ?? const MainPage()),
        );
      },
    );
  }
}
