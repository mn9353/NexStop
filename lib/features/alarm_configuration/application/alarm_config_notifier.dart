import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'alarm_config_state.dart';

class AlarmConfigNotifier extends Notifier<AlarmConfigState> {
  @override
  AlarmConfigState build() {
    return const AlarmConfigState(
      radiusKm: 1.0,
      soundId: 'train_chime',
      vibrationEnabled: true,
      volumeRampUpEnabled: false,
    );
  }

  void setRadiusKm(double value) => state = state.copyWith(radiusKm: value);
  void setSoundId(String value) => state = state.copyWith(soundId: value);
  void setVibration(bool value) => state = state.copyWith(vibrationEnabled: value);
  void setRampUp(bool value) => state = state.copyWith(volumeRampUpEnabled: value);
}

final alarmConfigProvider = NotifierProvider<AlarmConfigNotifier, AlarmConfigState>(AlarmConfigNotifier.new);

