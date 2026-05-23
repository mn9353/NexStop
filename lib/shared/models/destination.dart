class Destination {
  const Destination({
    required this.name,
    required this.subtitle,
    this.latitude,
    this.longitude,
  });

  final String name;
  final String subtitle;
  final double? latitude;
  final double? longitude;
}

