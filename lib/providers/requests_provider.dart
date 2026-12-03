import 'package:flutter/foundation.dart';

import '../data/models/shelter_request.dart';
import '../data/repositories/shelter_repository.dart';

class RequestsProvider extends ChangeNotifier {
  RequestsProvider(this._repository);

  final ShelterRepository _repository;

  List<ShelterRequest> _requests = [];
  bool _isLoading = false;
  String? _error;
  RequestType _selectedType = RequestType.adoption;

  bool get isLoading => _isLoading;
  String? get error => _error;

  /// The open tab on My Requests.
  RequestType get selectedType => _selectedType;

  void selectType(RequestType type) {
    _selectedType = type;
    notifyListeners();
  }

  List<ShelterRequest> byType(RequestType type) => _requests.where((r) => r.type == type).toList();

  Future<void> loadRequests() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final loaded = await _repository.getRequests();
      // Requests made or updated in this session are kept when refreshing.
      final knownIds = _requests.map((r) => r.id).toSet();
      _requests = [..._requests, ...loaded.where((r) => !knownIds.contains(r.id))];
    } catch (_) {
      _error = 'Could not load requests. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Used by the admin screens to approve, reject or start a request.
  void updateStatus(String id, RequestStatus status) {
    _requests = [for (final r in _requests) r.id == id ? r.copyWith(status: status) : r];
    notifyListeners();
  }

  /// Called when a form is submitted: the new request appears in
  /// My Requests as "Pending" (no API call in Phase 2).
  void addRequest({
    required RequestType type,
    required String title,
    required String imagePath,
  }) {
    final request = ShelterRequest(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      type: type,
      title: title,
      date: DateTime.now(),
      status: RequestStatus.pending,
      imagePath: imagePath,
    );
    _requests = [request, ..._requests];
    _selectedType = type; // My Requests opens on the new request
    notifyListeners();
  }
}
