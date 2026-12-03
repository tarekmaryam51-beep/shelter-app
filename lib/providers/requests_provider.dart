import 'package:flutter/foundation.dart';

import '../data/models/shelter_request.dart';
import '../data/repositories/shelter_repository.dart';

class RequestsProvider extends ChangeNotifier {
  RequestsProvider(this._repository);

  final ShelterRepository _repository;

  List<ShelterRequest> _requests = [];
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  List<ShelterRequest> byType(RequestType type) => _requests.where((r) => r.type == type).toList();

  Future<void> loadRequests() async {
    _isLoading = true;
    notifyListeners();
    _requests = await _repository.getRequests();
    _isLoading = false;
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
    notifyListeners();
  }
}
