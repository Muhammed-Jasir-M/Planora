import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_storage/get_storage.dart';
part 'theme_event.dart';

/// BLoC responsible for managing the application's theme mode (light/dark).
/// Persists user preference locally using `GetStorage` to retain theme choice across app restarts.
class ThemeBloc extends Bloc<ThemeEvent, ThemeMode> {
  // Storage instance for saving and retrieving the theme preference.
  final _storage = GetStorage();

  /// Initializes the BLoC with the persisted theme mode.
  /// Listens for [ThemeChangedEvent] to update the theme and persist the new choice.
  ThemeBloc() : super(_getInitialTheme()) {
    on<ThemeChangedEvent>((event, emit) {
      // Persist the theme choice as a string
      String themeStr = "system";
      if (event.themeMode == ThemeMode.light) {
        themeStr = "light";
      } else if (event.themeMode == ThemeMode.dark) {
        themeStr = "dark";
      }
      _storage.write("themeMode", themeStr);

      // Emit the new theme state to update the UI
      emit(event.themeMode);
    });
  }

  static ThemeMode _getInitialTheme() {
    final box = GetStorage();
    final themeStr = box.read("themeMode") ?? "system";
    if (themeStr == "light") {
      return ThemeMode.light;
    } else if (themeStr == "dark") {
      return ThemeMode.dark;
    }
    return ThemeMode.system;
  }
}
