import '../../../features/alarm_configuration/application/alarm_config_state.dart';
import '../../../shared/models/destination.dart';

class JourneyState {
  const JourneyState({
    required this.destination,
    required this.alarmConfig,
    required this.etaMinutes,
    required this.remainingDistanceText,
    required this.gpsStatusText,
    required this.batteryPercent,
    required this.alarmArmed,
  });

  final Destination destination;
  final AlarmConfigState alarmConfig;
  final int etaMinutes;
  final String remainingDistanceText;
  final String gpsStatusText;
  final int batteryPercent;
  final bool alarmArmed;
}

