class Supplier {
  final String id;
  final String name;
  final String location;
  final String district;
  final double latitude;
  final double longitude;
  final double distanceKm;
  final double rating;
  final List<String> products;
  final String phone;
  final bool isOpen;

  const Supplier({
    required this.id,
    required this.name,
    required this.location,
    required this.district,
    required this.latitude,
    required this.longitude,
    required this.distanceKm,
    required this.rating,
    required this.products,
    required this.phone,
    this.isOpen = true,
  });

  Supplier copyWith({
    String? id,
    String? name,
    String? location,
    String? district,
    double? latitude,
    double? longitude,
    double? distanceKm,
    double? rating,
    List<String>? products,
    String? phone,
    bool? isOpen,
  }) =>
      Supplier(
        id: id ?? this.id,
        name: name ?? this.name,
        location: location ?? this.location,
        district: district ?? this.district,
        latitude: latitude ?? this.latitude,
        longitude: longitude ?? this.longitude,
        distanceKm: distanceKm ?? this.distanceKm,
        rating: rating ?? this.rating,
        products: products ?? this.products,
        phone: phone ?? this.phone,
        isOpen: isOpen ?? this.isOpen,
      );
}
