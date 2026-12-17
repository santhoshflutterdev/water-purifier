import 'dart:async';
import 'package:aquapure_shared/aquapure_shared.dart';
import 'package:flutter/foundation.dart';
import '../repositories/user_repository.dart';
import '../services/notification_service.dart';

class NotificationProvider extends ChangeNotifier {
  final UserRepository _userRepo;
  final NotificationService _notificationService;

  List<AppNotificationModel> _notifications = [];
  String? _boundUserId;
  final Set<String> _seenIds = {};
  bool _initialLoadDone = false;
  StreamSubscription<List<AppNotificationModel>>? _sub;

  NotificationProvider(this._userRepo, this._notificationService);

  List<AppNotificationModel> get notifications => _notifications;
  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  void bindUser(String? userId) {
    if (_boundUserId == userId) return;
    _boundUserId = userId;
    _sub?.cancel();
    _seenIds.clear();
    _initialLoadDone = false;

    if (userId == null) {
      _notifications = [];
      notifyListeners();
      return;
    }

    _sub = _userRepo.watchNotifications(userId).listen((list) {
      if (!_initialLoadDone) {
        _seenIds.addAll(list.map((e) => e.id));
        _initialLoadDone = true;
      } else {
        for (final item in list) {
          if (!_seenIds.contains(item.id)) {
            _seenIds.add(item.id);
            _notificationService.showLocalNotification(
              id: item.id.hashCode,
              title: item.title,
              body: item.body,
            );
          }
        }
      }
      _notifications = list;
      notifyListeners();
    });
  }

  Future<void> markAsRead(String id) => _userRepo.markNotificationRead(id);

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
