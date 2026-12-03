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
class ShelterRequest {
  const ShelterRequest({
    required this.id,
    required this.type,
    required this.title,
    required this.date,
    required this.status,
    required this.imagePath,
  });

  final String id;
  final RequestType type;
  final String title;
  final DateTime date;
  final RequestStatus status;
  final String imagePath;

  ShelterRequest copyWith({RequestStatus? status}) => ShelterRequest(
        id: id,
        type: type,
        title: title,
        date: date,
        status: status ?? this.status,
        imagePath: imagePath,
      );
}
