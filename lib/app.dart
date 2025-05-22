import 'package:dedo/bloc/theme/theme_bloc.dart';
import 'package:dedo/screens/main_page.dart';
import 'package:dedo/utils/constants/text.dart';
import 'package:dedo/utils/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeBloc, ThemeMode>(
      builder: (context, state) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          themeMode: state,
          theme: DAppTheme.lightTheme,
          darkTheme: DAppTheme.darkTheme,
          title: DTexts.appName,
          home: const MainPage(),
        );
      },
    );
  }
}
