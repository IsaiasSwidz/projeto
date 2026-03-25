import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../features/auth/data/auth_service.dart';
import '../features/auth/presentation/auth_controller.dart';
import '../features/auth/presentation/auth_screen.dart';
import '../features/inventory/data/inventory_repository.dart';
import '../features/inventory/presentation/inventory_controller.dart';
import '../features/inventory/presentation/inventory_screen.dart';
import '../integrations/supabase/supabase_auth_service.dart';
import '../integrations/supabase/supabase_inventory_repository.dart';

class InventoryAppBootstrap extends StatefulWidget {
  const InventoryAppBootstrap({super.key});

  @override
  State<InventoryAppBootstrap> createState() => _InventoryAppBootstrapState();
}

class _InventoryAppBootstrapState extends State<InventoryAppBootstrap> {
  late final AuthService _authService;
  late final AuthController _authController;
  late final InventoryRepository _inventoryRepository;
  late final InventoryController _inventoryController;

  @override
  void initState() {
    super.initState();
    _authService = SupabaseAuthService();
    _inventoryRepository = SupabaseInventoryRepository();
    _authController = AuthController(authService: _authService);
    _inventoryController = InventoryController(
      repository: _inventoryRepository,
    );

    _authController.addListener(_handleSessionChanges);
  }

  @override
  void dispose() {
    _authController.removeListener(_handleSessionChanges);
    _inventoryController.dispose();
    _authController.dispose();
    super.dispose();
  }

  Future<void> _handleSessionChanges() async {
    final user = _authController.currentUser;
    if (user == null) {
      _inventoryController.clearSession();
      return;
    }

    await _inventoryController.loadForUser(user.id);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Inventory App',
      theme: AppTheme.light(),
      home: AnimatedBuilder(
        animation: Listenable.merge([_authController, _inventoryController]),
        builder: (context, _) {
          if (_authController.isBootstrapping) {
            return const _BootstrapScreen();
          }

          final user = _authController.currentUser;
          if (user == null) {
            return AuthScreen(controller: _authController);
          }

          return InventoryScreen(
            authController: _authController,
            inventoryController: _inventoryController,
            currentUserName: user.name,
          );
        },
      ),
    );
  }
}

class _BootstrapScreen extends StatelessWidget {
  const _BootstrapScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
