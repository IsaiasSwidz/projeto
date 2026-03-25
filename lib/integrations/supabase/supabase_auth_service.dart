import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import '../../features/auth/data/auth_service.dart';
import '../../features/auth/domain/app_user.dart';

class SupabaseAuthService implements AuthService {
  SupabaseAuthService({supabase.SupabaseClient? client})
      : _client = client ?? supabase.Supabase.instance.client;

  final supabase.SupabaseClient _client;

  @override
  Future<AppUser?> restoreSession() async {
    final user = _client.auth.currentUser;
    if (user == null) {
      return null;
    }

    return _buildAppUser(user);
  }

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );

      final user = response.user;
      if (user == null) {
        throw const AuthException('Não foi possível obter a sessão do usuário.');
      }

      return _buildAppUser(user);
    } on supabase.AuthException catch (error) {
      throw AuthException(error.message);
    }
  }

  @override
  Future<AppUser> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email.trim(),
        password: password,
        data: <String, dynamic>{
          'full_name': name.trim(),
        },
      );

      if (response.session == null || response.user == null) {
        throw const AuthException(
          'Cadastro concluído. Confirme seu e-mail e depois faça login.',
        );
      }

      return _buildAppUser(response.user!);
    } on supabase.AuthException catch (error) {
      throw AuthException(error.message);
    }
  }

  @override
  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  Future<AppUser> _buildAppUser(supabase.User user) async {
    final profile = await _fetchProfile(user.id);
    final createdAt = DateTime.tryParse(
          (profile?['created_at'] ?? user.createdAt ?? '').toString(),
        ) ??
        DateTime.now();

    return AppUser(
      id: user.id,
      name: (profile?['full_name'] as String?)?.trim().isNotEmpty == true
          ? (profile!['full_name'] as String).trim()
          : ((user.userMetadata?['full_name'] as String?)?.trim().isNotEmpty ==
                  true
              ? (user.userMetadata!['full_name'] as String).trim()
              : user.email?.split('@').first ?? 'Usuário'),
      email: (profile?['email'] as String?)?.trim().isNotEmpty == true
          ? (profile!['email'] as String).trim()
          : (user.email ?? ''),
      createdAt: createdAt,
    );
  }

  Future<Map<String, dynamic>?> _fetchProfile(String userId) async {
    try {
      final response = await _client
          .from('profiles')
          .select('id, full_name, email, created_at')
          .eq('id', userId)
          .maybeSingle();

      if (response == null) {
        return null;
      }

      return Map<String, dynamic>.from(response);
    } on supabase.PostgrestException {
      return null;
    }
  }
}
