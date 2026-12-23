class VolunteerOpportunity {
  const VolunteerOpportunity({
    this.id = 0,
    required this.title,
    required this.date,
    required this.place,
    required this.imagePath,
  });

  /// Reads one row of the `opportunities` table.
  factory VolunteerOpportunity.fromMap(Map<String, Object?> map) => VolunteerOpportunity(
        id: map['id'] as int,
        title: map['title'] as String,
        date: map['date'] as String,
        place: map['place'] as String,
        imagePath: map['image_path'] as String,
      );

  /// Given by the database; 0 until the row is saved.
  final int id;
  final String title;
  final String date;
  final String place;
  final String imagePath;

  Map<String, Object?> toMap() => {'title': title, 'date': date, 'place': place, 'image_path': imagePath};
}
