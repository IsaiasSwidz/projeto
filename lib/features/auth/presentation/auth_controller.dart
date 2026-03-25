import 'package:flutter/material.dart';

import '../data/auth_service.dart';
import '../domain/app_user.dart';

class AuthController extends ChangeNotifier {
  AuthController({required AuthService authService}) : _authService = authService {
    _bootstrap();
  }

  final AuthService _authService;

  AppUser? currentUser;
  bool isBootstrapping = true;
  bool isLoading = false;
  String? errorMessage;

  Future<void> _bootstrap() async {
    try {
      currentUser = await _authService.restoreSession();
    } finally {
      isBootstrapping = false;
      notifyListeners();
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    return _runAuthAction(() async {
      currentUser = await _authService.signIn(email: email, password: password);
      return true;
    });
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    return _runAuthAction(() async {
      currentUser = await _authService.signUp(
        name: name,
        email: email,
        password: password,
      );
      return true;
    });
  }

  Future<void> logout() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      await _authService.signOut();
      currentUser = null;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> _runAuthAction(Future<bool> Function() action) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      return await action();
    } on AuthException catch (error) {
      errorMessage = error.message;
      return false;
    } catch (_) {
      errorMessage = 'Não foi possível concluir a autenticação.';
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
