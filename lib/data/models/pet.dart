enum PetType { dog, cat }

enum PetGender { male, female }

class Pet {
  const Pet({
    required this.id,
    required this.name,
    required this.type,
    required this.ageYears,
    required this.gender,
    required this.health,
    required this.location,
    required this.description,
    required this.imagePath,
    this.shelterName = 'Happy Tails Shelter',
    this.isAvailable = true,
  });

  final String id;
  final String name;
  final PetType type;
  final int ageYears;
  final PetGender gender;
  final String health;
  final String location;
  final String description;
  final String imagePath;
  final String shelterName;
  final bool isAvailable;

  String get typeLabel => type == PetType.dog ? 'Dog' : 'Cat';
  String get genderLabel => gender == PetGender.male ? 'Male' : 'Female';
  String get ageLabel => ageYears == 1 ? '1 Year' : '$ageYears Years';
}
