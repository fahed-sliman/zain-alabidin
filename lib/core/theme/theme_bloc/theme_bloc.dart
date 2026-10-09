import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../services/storage_service.dart';
import 'theme_event.dart';
import 'theme_state.dart';

class ThemeBloc extends Bloc<ThemeEvent, ThemeState> {
  final StorageService? _storageService;

  ThemeBloc({StorageService? storageService})
    : _storageService = storageService,
      super(const ThemeState()) {
    on<LoadSavedThemeEvent>(_onLoadSavedTheme);
    on<ToggleThemeEvent>(_onToggleTheme);
    on<SetThemeModeEvent>(_onSetThemeMode);

    add(LoadSavedThemeEvent());
  }

  void _onLoadSavedTheme(LoadSavedThemeEvent event, Emitter<ThemeState> emit) {
    if (_storageService != null) {
      final savedMode = _storageService.themeMode;
      if (savedMode == 'dark') {
        emit(state.copyWith(themeMode: ThemeMode.dark));
      } else {
        emit(state.copyWith(themeMode: ThemeMode.light));
      }
    }
  }

  Future<void> _onToggleTheme(
    ToggleThemeEvent event,
    Emitter<ThemeState> emit,
  ) async {
    final nextMode = state.themeMode == ThemeMode.dark
        ? ThemeMode.light
        : ThemeMode.dark;
    emit(state.copyWith(themeMode: nextMode));
    if (_storageService != null) {
      await _storageService.setThemeMode(
        nextMode == ThemeMode.dark ? 'dark' : 'light',
      );
    }
  }

  Future<void> _onSetThemeMode(
    SetThemeModeEvent event,
    Emitter<ThemeState> emit,
  ) async {
    emit(state.copyWith(themeMode: event.themeMode));
    if (_storageService != null) {
      final modeStr = event.themeMode == ThemeMode.dark ? 'dark' : 'light';
      await _storageService.setThemeMode(modeStr);
    }
  }
}
