part of 'theme_cubit.dart';

class ThemeState extends Equatable {
  final ThemeData theme;
  final AppThemeMode mode;

  const ThemeState(this.theme, {this.mode = AppThemeMode.light});

  @override
  List<Object> get props => [theme, mode];
}
