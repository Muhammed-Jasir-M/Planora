part of 'theme_bloc.dart';

/// Base class for all theme-related events.
@immutable
abstract class ThemeEvent extends Equatable {
  const ThemeEvent();

  @override
  List<Object> get props => [];
}

/// Event representing a user-triggered theme change.
class ThemeChangedEvent extends ThemeEvent {
  final ThemeMode themeMode;

  const ThemeChangedEvent(this.themeMode);

  @override
  List<Object> get props => [themeMode];
}
