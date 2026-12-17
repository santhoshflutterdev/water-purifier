import 'dart:async';
import 'package:aquapure_shared/aquapure_shared.dart';
import 'package:flutter/foundation.dart';
import '../repositories/service_request_repository.dart';

class ServiceProvider extends ChangeNotifier {
  final ServiceRequestRepository _repo;

  List<ServiceRequestModel> _requests = [];
  bool _isLoading = false;
  String? _boundUserId;
  StreamSubscription<List<ServiceRequestModel>>? _sub;

  ServiceProvider(this._repo);

  List<ServiceRequestModel> get requests => _requests;
  bool get isLoading => _isLoading;

  void bindUser(String? userId) {
    if (_boundUserId == userId) return;
    _boundUserId = userId;
    _sub?.cancel();

    if (userId == null) {
      _requests = [];
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();
    _sub = _repo.watchUserServices(userId).listen(
      (list) {
        _requests = list;
        _isLoading = false;
        notifyListeners();
      },
      onError: (_) {
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  Future<void> createRequest(ServiceRequestModel request) {
    return _repo.createServiceRequest(request);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
