class AlarmConfigState {
  const AlarmConfigState({
    required this.radiusKm,
    required this.soundId,
    required this.vibrationEnabled,
    required this.volumeRampUpEnabled,
  });

  final double radiusKm;
  final String soundId;
  final bool vibrationEnabled;
  final bool volumeRampUpEnabled;

  AlarmConfigState copyWith({
    double? radiusKm,
    String? soundId,
    bool? vibrationEnabled,
    bool? volumeRampUpEnabled,
  }) {
    return AlarmConfigState(
      radiusKm: radiusKm ?? this.radiusKm,
      soundId: soundId ?? this.soundId,
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
      volumeRampUpEnabled: volumeRampUpEnabled ?? this.volumeRampUpEnabled,
    );
  }
}

