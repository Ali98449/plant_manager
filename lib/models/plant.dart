class Plant {
  const Plant({
    this.id,
    required this.name,
    required this.location,
    required this.waterDays,
    this.isIndoor = false,
  });

  /// Null until the server creates the plant.
  final String? id;
  final String name;
  final String location;
  final int waterDays;
  final bool isIndoor;

  factory Plant.fromJson(Map<String, dynamic> json) {
    return Plant(
      id: json['id']?.toString(),
      name: json['name'] as String,
      location: json['location'] as String,
      waterDays: json['waterDays'] as int,
      isIndoor: json['isIndoor'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'location': location,
      'waterDays': waterDays,
      'isIndoor': isIndoor,
    };
  }
}
