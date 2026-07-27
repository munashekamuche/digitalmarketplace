class Crop {
  final String id;
  final String name;
  final String category;
  final String description;
  final String imageEmoji;
  final List<String> soilTypes;
  final String rainfall;
  final String temperature;
  final String growingSeason;
  final List<String> requiredInputs;
  final List<String> suitableDistricts;
  final int suitabilityScore;

  const Crop({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.imageEmoji,
    required this.soilTypes,
    required this.rainfall,
    required this.temperature,
    required this.growingSeason,
    required this.requiredInputs,
    required this.suitableDistricts,
    this.suitabilityScore = 0,
  });

  Crop copyWith({
    String? id,
    String? name,
    String? category,
    String? description,
    String? imageEmoji,
    List<String>? soilTypes,
    String? rainfall,
    String? temperature,
    String? growingSeason,
    List<String>? requiredInputs,
    List<String>? suitableDistricts,
    int? suitabilityScore,
  }) =>
      Crop(
        id: id ?? this.id,
        name: name ?? this.name,
        category: category ?? this.category,
        description: description ?? this.description,
        imageEmoji: imageEmoji ?? this.imageEmoji,
        soilTypes: soilTypes ?? this.soilTypes,
        rainfall: rainfall ?? this.rainfall,
        temperature: temperature ?? this.temperature,
        growingSeason: growingSeason ?? this.growingSeason,
        requiredInputs: requiredInputs ?? this.requiredInputs,
        suitableDistricts: suitableDistricts ?? this.suitableDistricts,
        suitabilityScore: suitabilityScore ?? this.suitabilityScore,
      );
}
