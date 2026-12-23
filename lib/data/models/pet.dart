enum PetType { dog, cat }

enum PetGender { male, female }

/// How much room the pet needs. Used by Shelter AI to match pets to homes.
enum PetSize {
  small('Small'),
  medium('Medium'),
  large('Large');

  const PetSize(this.label);

  final String label;
}

/// How lively the pet is. Used by Shelter AI to match pets to lifestyles.
enum PetEnergy {
  calm('Calm'),
  playful('Playful'),
  active('Active');

  const PetEnergy(this.label);

  final String label;
}

/// Only available pets are shown to customers.
enum PetStatus {
  available('Available'),
  adopted('Adopted'),
  underTreatment('Under treatment');

  const PetStatus(this.label);

  final String label;
}

class Pet {
  const Pet({
    this.id = 0,
    required this.name,
    required this.type,
    required this.ageYears,
    required this.gender,
    required this.health,
    required this.location,
    required this.description,
    required this.imagePath,
    this.shelterName = 'Happy Tails Shelter',
    this.status = PetStatus.available,
    this.isFeatured = false,
    this.size = PetSize.medium,
    this.energy = PetEnergy.playful,
  });

  /// Reads one row of the `pets` table. Enums are saved by their name.
  factory Pet.fromMap(Map<String, Object?> map) => Pet(
        id: map['id'] as int,
        name: map['name'] as String,
        type: PetType.values.byName(map['type'] as String),
        ageYears: map['age_years'] as int,
        gender: PetGender.values.byName(map['gender'] as String),
        health: map['health'] as String,
        location: map['location'] as String,
        description: map['description'] as String,
        imagePath: map['image_path'] as String,
        shelterName: map['shelter_name'] as String,
        status: PetStatus.values.byName(map['status'] as String),
        isFeatured: map['is_featured'] == 1,
        size: PetSize.values.byName(map['size'] as String),
        energy: PetEnergy.values.byName(map['energy'] as String),
      );

  /// Given by the database; 0 until the pet is saved.
  final int id;
  final String name;
  final PetType type;
  final int ageYears;
  final PetGender gender;
  final String health;
  final String location;
  final String description;

  /// An asset path, or the path of a photo saved on the phone.
  final String imagePath;
  final String shelterName;
  final PetStatus status;

  /// Shown in "Pets Looking for a Home" on the Home screen.
  final bool isFeatured;

  final PetSize size;
  final PetEnergy energy;

  bool get isAvailable => status == PetStatus.available;
  String get typeLabel => type == PetType.dog ? 'Dog' : 'Cat';
  String get genderLabel => gender == PetGender.male ? 'Male' : 'Female';
  String get ageLabel => switch (ageYears) {
        0 => '< 1 Year',
        1 => '1 Year',
        _ => '$ageYears Years',
      };

  /// The row to save. The id is left out because the database creates it.
  Map<String, Object?> toMap() => {
        'name': name,
        'type': type.name,
        'age_years': ageYears,
        'gender': gender.name,
        'health': health,
        'location': location,
        'description': description,
        'image_path': imagePath,
        'shelter_name': shelterName,
        'status': status.name,
        'is_featured': isFeatured ? 1 : 0,
        'size': size.name,
        'energy': energy.name,
      };

  Pet copyWith({int? id, PetStatus? status}) => Pet(
        id: id ?? this.id,
        name: name,
        type: type,
        ageYears: ageYears,
        gender: gender,
        health: health,
        location: location,
        description: description,
        imagePath: imagePath,
        shelterName: shelterName,
        status: status ?? this.status,
        isFeatured: isFeatured,
        size: size,
        energy: energy,
      );
}
