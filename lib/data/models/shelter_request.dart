enum RequestType { adoption, rescue, volunteer }

enum RequestStatus { pending, inProgress, approved, rejected }

extension RequestStatusLabel on RequestStatus {
  String get label => switch (this) {
        RequestStatus.pending => 'Pending',
        RequestStatus.inProgress => 'In Progress',
        RequestStatus.approved => 'Approved',
        RequestStatus.rejected => 'Rejected',
      };
}

extension RequestTypeLabel on RequestType {
  String get label => switch (this) {
        RequestType.adoption => 'Adoption',
        RequestType.rescue => 'Rescue',
        RequestType.volunteer => 'Volunteer',
      };
}

/// One item on the My Requests screen: an adoption application,
/// a stray (rescue) report or a volunteer application.
///
/// The fields that can be null belong to only one or two of the types.
class ShelterRequest {
  const ShelterRequest({
    this.id = 0,
    required this.userId,
    required this.type,
    required this.title,
    required this.date,
    this.status = RequestStatus.pending,
    required this.imagePath,
    this.hasUpdate = false,
    this.petId,
    this.opportunityId,
    this.contactName,
    this.contactPhone,
    this.address,
    this.ownsPets,
    this.hasSpace,
    this.hasExperience,
    this.reason,
    this.animalType,
    this.animalCondition,
    this.location,
    this.description,
  });

  /// Reads one row of the `requests` table.
  factory ShelterRequest.fromMap(Map<String, Object?> map) => ShelterRequest(
        id: map['id'] as int,
        userId: map['user_id'] as int,
        type: RequestType.values.byName(map['type'] as String),
        title: map['title'] as String,
        date: DateTime.parse(map['created_at'] as String),
        status: RequestStatus.values.byName(map['status'] as String),
        imagePath: map['image_path'] as String,
        hasUpdate: map['has_update'] == 1,
        petId: map['pet_id'] as int?,
        opportunityId: map['opportunity_id'] as int?,
        contactName: map['contact_name'] as String?,
        contactPhone: map['contact_phone'] as String?,
        address: map['address'] as String?,
        ownsPets: _toBool(map['owns_pets']),
        hasSpace: _toBool(map['has_space']),
        hasExperience: _toBool(map['has_experience']),
        reason: map['reason'] as String?,
        animalType: map['animal_type'] as String?,
        animalCondition: map['animal_condition'] as String?,
        location: map['location'] as String?,
        description: map['description'] as String?,
      );

  final int id;
  final int userId;
  final RequestType type;
  final String title;
  final DateTime date;
  final RequestStatus status;
  final String imagePath;

  /// True when the shelter changed the status and the customer has not opened
  /// the request yet.
  final bool hasUpdate;

  final int? petId; // adoption
  final int? opportunityId; // volunteer
  final String? contactName; // adoption, volunteer
  final String? contactPhone; // adoption, volunteer
  final String? address; // adoption
  final bool? ownsPets; // adoption
  final bool? hasSpace; // adoption
  final bool? hasExperience; // volunteer
  final String? reason; // adoption, volunteer
  final String? animalType; // rescue
  final String? animalCondition; // rescue
  final String? location; // rescue
  final String? description; // rescue

  /// The answers of the form as label → value, for the details view.
  Map<String, String> get details => {
        if (contactName != null) 'Name': contactName!,
        if (contactPhone != null) 'Phone': contactPhone!,
        if (address != null) 'Address': address!,
        if (ownsPets != null) 'Owns pets': _yesNo(ownsPets!),
        if (hasSpace != null) 'Has enough space': _yesNo(hasSpace!),
        if (hasExperience != null) 'Volunteered before': _yesNo(hasExperience!),
        if (animalType != null) 'Animal': animalType!,
        if (animalCondition != null) 'Condition': animalCondition!,
        if (location != null) 'Location': location!,
        if (reason != null) 'Reason': reason!,
        if (description != null && description!.isNotEmpty) 'Description': description!,
      };

  /// The row to save. The id is left out because the database creates it.
  Map<String, Object?> toMap() => {
        'user_id': userId,
        'type': type.name,
        'title': title,
        'image_path': imagePath,
        'status': status.name,
        'created_at': date.toIso8601String(),
        'has_update': hasUpdate ? 1 : 0,
        'pet_id': petId,
        'opportunity_id': opportunityId,
        'contact_name': contactName,
        'contact_phone': contactPhone,
        'address': address,
        'owns_pets': _toInt(ownsPets),
        'has_space': _toInt(hasSpace),
        'has_experience': _toInt(hasExperience),
        'reason': reason,
        'animal_type': animalType,
        'animal_condition': animalCondition,
        'location': location,
        'description': description,
      };

  static String _yesNo(bool value) => value ? 'Yes' : 'No';

  // SQLite has no bool type, so true is saved as 1 and false as 0.
  static bool? _toBool(Object? value) => value == null ? null : value == 1;
  static int? _toInt(bool? value) => value == null ? null : (value ? 1 : 0);
}
