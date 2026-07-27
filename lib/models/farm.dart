class Farm {
  final String id;
  final String name;
  final String district;
  final double latitude;
  final double longitude;
  final double sizeHectares;
  final String soilType;
  final DateTime registeredAt;

  const Farm({
    required this.id,
    required this.name,
    required this.district,
    required this.latitude,
    required this.longitude,
    required this.sizeHectares,
    required this.soilType,
    required this.registeredAt,
  });

  Farm copyWith({
    String? id,
    String? name,
    String? district,
    double? latitude,
    double? longitude,
    double? sizeHectares,
    String? soilType,
    DateTime? registeredAt,
  }) =>
      Farm(
        id: id ?? this.id,
        name: name ?? this.name,
        district: district ?? this.district,
        latitude: latitude ?? this.latitude,
        longitude: longitude ?? this.longitude,
        sizeHectares: sizeHectares ?? this.sizeHectares,
        soilType: soilType ?? this.soilType,
        registeredAt: registeredAt ?? this.registeredAt,
      );
}
