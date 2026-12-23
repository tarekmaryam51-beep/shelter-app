/// The choices shown in the "Select…" fields of the forms.
abstract final class FormOptions {
  static const List<String> strayTypes = ['Dog', 'Cat', 'Bird', 'Other'];
  static const List<String> conditions = ['Healthy', 'Injured', 'Sick', 'Hungry', 'Lost'];

  static const List<String> petTypes = ['Dog', 'Cat'];
  static const List<String> genders = ['Male', 'Female'];

  /// The position in the list is the age in years.
  static final List<String> ages = ['< 1 year', '1 year', for (var i = 2; i <= 15; i++) '$i years'];
  static const List<String> health = ['Healthy', 'Vaccinated', 'Neutered', 'Under treatment'];
  static const List<String> cities = ['Cairo', 'Giza', 'Alexandria', 'Mansoura', 'Tanta', 'Aswan'];
}
