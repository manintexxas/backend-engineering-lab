class CreateNameCardRequest {
  const CreateNameCardRequest({
    required this.name,
    required this.dateOfBirth,
    required this.address,
    required this.gender,
    required this.heightCm,
    required this.weightKg,
    required this.race,
    required this.quote,
  });

  final String name;
  final DateTime dateOfBirth;
  final String? address;
  final String gender;
  final int? heightCm;
  final double? weightKg;
  final String race;
  final String quote;

  Map<String, dynamic> toJson() {
    final year = dateOfBirth.year.toString().padLeft(4, '0');
    final month = dateOfBirth.month.toString().padLeft(2, '0');
    final day = dateOfBirth.day.toString().padLeft(2, '0');

    return {
      'name': name.trim(),
      'date_of_birth': '$year-$month-$day',
      'address': address,
      'gender': gender,
      'height_cm': heightCm,
      'weight_kg': weightKg,
      'race': race,
      'quote': quote.trim(),
      // The API currently has no photo-upload endpoint.
      // An empty value lets the backend assign its default photo path.
      'photo_path': '',
    };
  }
}
