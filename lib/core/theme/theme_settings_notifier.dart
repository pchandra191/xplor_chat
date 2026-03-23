import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final themeSettingsProvider = StateNotifierProvider<ThemeSettingsNotifier, ThemeSettings>(
  (ref) => ThemeSettingsNotifier(),
);

class ThemeSettings {
  const ThemeSettings({
    required this.manualMode,
    required this.autoSchedule,
    required this.lightTime,
    required this.darkTime,
    required this.lastUpdated,
  });

  factory ThemeSettings.initial() {
    return ThemeSettings(
      manualMode: ThemeMode.light,
      autoSchedule: false,
      lightTime: const TimeOfDay(hour: 7, minute: 0),
      darkTime: const TimeOfDay(hour: 20, minute: 0),
      lastUpdated: DateTime.now(),
    );
  }

  final ThemeMode manualMode;
  final bool autoSchedule;
  final TimeOfDay lightTime;
  final TimeOfDay darkTime;
  final DateTime lastUpdated;

  ThemeSettings copyWith({
    ThemeMode? manualMode,
    bool? autoSchedule,
    TimeOfDay? lightTime,
    TimeOfDay? darkTime,
    DateTime? lastUpdated,
  }) {
    return ThemeSettings(
      manualMode: manualMode ?? this.manualMode,
      autoSchedule: autoSchedule ?? this.autoSchedule,
      lightTime: lightTime ?? this.lightTime,
      darkTime: darkTime ?? this.darkTime,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  ThemeMode resolveMode(DateTime anchor) {
    if (!autoSchedule) {
      return manualMode;
    }

    final currentMinutes = anchor.hour * 60 + anchor.minute;
    final lightMinutes = lightTime.hour * 60 + lightTime.minute;
    final darkMinutes = darkTime.hour * 60 + darkTime.minute;

    bool isLight;

    if (lightMinutes == darkMinutes) {
      isLight = true;
    } else if (lightMinutes < darkMinutes) {
      isLight = currentMinutes >= lightMinutes && currentMinutes < darkMinutes;
    } else {
      isLight = currentMinutes >= lightMinutes || currentMinutes < darkMinutes;
    }

    return isLight ? ThemeMode.light : ThemeMode.dark;
  }
}

class ThemeSettingsNotifier extends StateNotifier<ThemeSettings> {
  ThemeSettingsNotifier() : super(ThemeSettings.initial()) {
    _startTicker();
  }

  Timer? _ticker;

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(minutes: 1), (_) {
      if (!state.autoSchedule) {
        return;
      }
      state = state.copyWith(lastUpdated: DateTime.now());
    });
  }

  void setManualMode(ThemeMode mode) {
    state = state.copyWith(
      manualMode: mode,
      lastUpdated: DateTime.now(),
    );
  }

  void updateLightTime(TimeOfDay time) {
    state = state.copyWith(
      lightTime: time,
      lastUpdated: DateTime.now(),
    );
  }

  void updateDarkTime(TimeOfDay time) {
    state = state.copyWith(
      darkTime: time,
      lastUpdated: DateTime.now(),
    );
  }

  void toggleAutoSchedule(bool enabled) {
    state = state.copyWith(
      autoSchedule: enabled,
      lastUpdated: DateTime.now(),
    );
    if (enabled) {
      _startTicker();
    } else {
      _ticker?.cancel();
      _ticker = null;
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
