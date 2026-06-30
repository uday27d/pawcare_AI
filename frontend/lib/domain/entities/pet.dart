class Pet {
  final int id;
  final String name;
  final String species; // 'dog' or 'cat'
  final String? breed;
  final double? ageYears;
  final double? weightKg;
  final String? gender;
  final String? color;
  final List<dynamic> recentAssessments;
  final List<dynamic> vaccinations;

  Pet({
    required this.id,
    required this.name,
    required this.species,
    this.breed,
    this.ageYears,
    this.weightKg,
    this.gender,
    this.color,
    this.recentAssessments = const [],
    this.vaccinations = const [],
  });

  factory Pet.fromJson(Map<String, dynamic> json) => Pet(
        id: json['id'],
        name: json['name'],
        species: json['species'],
        breed: json['breed'],
        ageYears: json['age_years'] != null ? double.tryParse(json['age_years'].toString()) : null,
        weightKg: json['weight_kg'] != null ? double.tryParse(json['weight_kg'].toString()) : null,
        gender: json['gender'],
        color: json['color'],
        recentAssessments: json['recent_assessments'] ?? [],
        vaccinations: json['vaccinations'] ?? [],
      );

  String get emoji => species == 'cat' ? '🐱' : '🐶';
  String get displayAge => ageYears != null ? '${ageYears!.toStringAsFixed(1)} yrs' : 'Age unknown';
  String get displayWeight => weightKg != null ? '${weightKg!.toStringAsFixed(1)} kg' : '? kg';
}
