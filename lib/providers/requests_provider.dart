import 'package:flutter/foundation.dart';

import '../data/models/app_user.dart';
import '../data/models/shelter_request.dart';
import '../data/repositories/shelter_repository.dart';

class RequestsProvider extends ChangeNotifier {
  RequestsProvider(this._repository);

  final ShelterRepository _repository;

  AppUser? _user;
  List<ShelterRequest> _requests = [];
  bool _isLoading = false;
  String? _error;
  RequestType _selectedType = RequestType.adoption;

  bool get isLoading => _isLoading;
  String? get error => _error;

  /// The open tab on My Requests.
  RequestType get selectedType => _selectedType;

  /// How many requests the shelter updated since the customer last looked.
  int get updatesCount => _requests.where((r) => r.hasUpdate).length;

  void selectType(RequestType type) {
    _selectedType = type;
    notifyListeners();
  }

  List<ShelterRequest> byType(RequestType type) => _requests.where((r) => r.type == type).toList();

  /// Called when someone logs in or out: each user sees their own requests.
  Future<void> setUser(AppUser? user) async {
    if (user?.id == _user?.id) return;
    _user = user;
    _requests = [];
    _selectedType = RequestType.adoption;
    await loadRequests();
  }

  Future<void> loadRequests() async {
    final user = _user;
    if (user == null) return;
    _isLoading = _requests.isEmpty; // no spinner over a list that is already shown
    _error = null;
    notifyListeners();
    try {
      _requests = await _repository.getRequests(user);
    } catch (_) {
      _error = 'Could not load requests. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Saves a submitted form. It appears in My Requests as "Pending".
  Future<void> addRequest({
    required RequestType type,
    required String title,
    required String imagePath,
    int? petId,
    int? opportunityId,
    String? contactName,
    String? contactPhone,
    String? address,
    bool? ownsPets,
    bool? hasSpace,
    bool? hasExperience,
    String? reason,
    String? animalType,
    String? animalCondition,
    String? location,
    String? description,
  }) async {
    await _repository.addRequest(ShelterRequest(
      userId: _user!.id,
      type: type,
      title: title,
      date: DateTime.now(),
      imagePath: imagePath,
      petId: petId,
      opportunityId: opportunityId,
      contactName: contactName,
      contactPhone: contactPhone,
      address: address,
      ownsPets: ownsPets,
      hasSpace: hasSpace,
      hasExperience: hasExperience,
      reason: reason,
      animalType: animalType,
      animalCondition: animalCondition,
      location: location,
      description: description,
    ));
    _selectedType = type; // My Requests opens on the new request
    await loadRequests();
  }

  /// Used by the admin screens to approve, reject or start a request.
  Future<void> updateStatus(ShelterRequest request, RequestStatus status) async {
    await _repository.updateRequestStatus(request, status);
    await loadRequests();
  }

  /// The customer opened a request, so it no longer counts as an update.
  Future<void> markSeen(ShelterRequest request) async {
    if (!request.hasUpdate) return;
    await _repository.markRequestSeen(request.id);
    await loadRequests();
  }

  /// The customer cancelled a request.
  Future<void> deleteRequest(ShelterRequest request) async {
    await _repository.deleteRequest(request.id);
    await loadRequests();
  }
}
