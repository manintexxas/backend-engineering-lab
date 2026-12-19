// Models data sent when a card is created or changed, including normalization and the date-only format expected by the Go API.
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
    this.photoPath = '',
  });

  final String name;
  final DateTime dateOfBirth;
  final String? address;
  final String gender;
  final int? heightCm;
  final double? weightKg;
  final String race;
  final String quote;
  final String photoPath;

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
      'photo_path': photoPath,
    };
  }
}
