import '../domain/app_user.dart';
import 'auth_service.dart';

class FakeAuthService implements AuthService {
  final Map<String, _StoredUser> _usersByEmail = {};
  AppUser? _currentUser;

  @override
  Future<AppUser?> restoreSession() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    return _currentUser;
  }

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 700));

    final stored = _usersByEmail[email.trim().toLowerCase()];
    if (stored == null || stored.password != password) {
      throw AuthException('Credenciais inválidas.');
    }

    _currentUser = stored.user;
    return stored.user;
  }

  @override
  Future<AppUser> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 700));

    final normalizedEmail = email.trim().toLowerCase();
    if (_usersByEmail.containsKey(normalizedEmail)) {
      throw AuthException('Já existe uma conta com este e-mail.');
    }

    final user = AppUser(
      id: normalizedEmail.hashCode.abs().toString(),
      name: name.trim(),
      email: normalizedEmail,
      createdAt: DateTime.now(),
    );

    _usersByEmail[normalizedEmail] = _StoredUser(
      user: user,
      password: password,
    );
    _currentUser = user;
    return user;
  }

  @override
  Future<void> signOut() async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    _currentUser = null;
  }
}

class _StoredUser {
  const _StoredUser({
    required this.user,
    required this.password,
  });

  final AppUser user;
  final String password;
}
