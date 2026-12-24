import 'package:flutter/foundation.dart';

import '../models/user.dart';
import '../services/user_service.dart';

enum UserStatus { loading, success, error }

class UserProvider extends ChangeNotifier {
  UserProvider(this._userService);

  final UserService _userService;

  List<User> _users = [];
  UserStatus _status = UserStatus.loading;
  String _errorMessage = '';
  String _searchQuery = '';
  bool _isDisposed = false;

  UserStatus get status => _status;
  String get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;

  /// Users whose name contains the search text, ignoring case.
  List<User> get filteredUsers {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return List.unmodifiable(_users);
    return _users
        .where((user) => user.name.toLowerCase().contains(query))
        .toList();
  }

  /// First load and retry: replaces the page with the loading indicator.
  Future<void> loadUsers() async {
    _status = UserStatus.loading;
    notifyListeners();

    try {
      _users = await _userService.fetchUsers();
      _status = UserStatus.success;
    } on ApiException catch (error) {
      _errorMessage = error.message;
      _status = UserStatus.error;
    }
    if (!_isDisposed) notifyListeners();
  }

  /// Pull to refresh: keeps the current list on screen. Returns an error
  /// message if the refresh failed, otherwise null.
  Future<String?> refreshUsers() async {
    try {
      _users = await _userService.fetchUsers();
      if (!_isDisposed) notifyListeners();
      return null;
    } on ApiException catch (error) {
      return error.message;
    }
  }

  void updateSearchQuery(String query) {
    if (query == _searchQuery) return;
    _searchQuery = query;
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _userService.dispose();
    super.dispose();
  }
}
