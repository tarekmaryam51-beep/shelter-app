enum PetType { dog, cat }

enum PetGender { male, female }

/// How much room the pet needs. Used by Shelter AI to match pets to homes.
enum PetSize { small, medium, large }

/// How lively the pet is. Used by Shelter AI to match pets to lifestyles.
enum PetEnergy { calm, playful, active }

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
    this.isFeatured = false,
    this.size = PetSize.medium,
    this.energy = PetEnergy.playful,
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

  /// Shown in "Pets Looking for a Home" on the Home screen.
  final bool isFeatured;

  final PetSize size;
  final PetEnergy energy;

  String get typeLabel => type == PetType.dog ? 'Dog' : 'Cat';
  String get genderLabel => gender == PetGender.male ? 'Male' : 'Female';
  String get ageLabel => switch (ageYears) {
        0 => '< 1 Year',
        1 => '1 Year',
        _ => '$ageYears Years',
      };

  Pet copyWith({bool? isAvailable}) => Pet(
        id: id,
        name: name,
        type: type,
        ageYears: ageYears,
        gender: gender,
        health: health,
        location: location,
        description: description,
        imagePath: imagePath,
        shelterName: shelterName,
        isAvailable: isAvailable ?? this.isAvailable,
        isFeatured: isFeatured,
        size: size,
        energy: energy,
      );
}
