import 'package:flutter/material.dart';

import '../../../core/utils/validators.dart';
import '../../../core/widgets/section_card.dart';
import 'auth_controller.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({
    required this.controller,
    super.key,
  });

  final AuthController controller;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isRegisterMode = false;
  bool _autoValidate = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _autoValidate = true;
    });

    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();

    final success = _isRegisterMode
        ? await widget.controller.register(
            name: _nameController.text,
            email: _emailController.text,
            password: _passwordController.text,
          )
        : await widget.controller.login(
            email: _emailController.text,
            password: _passwordController.text,
          );

    if (!mounted) {
      return;
    }

    if (!success && widget.controller.errorMessage != null) {
      messenger.showSnackBar(
        SnackBar(content: Text(widget.controller.errorMessage!)),
      );
    }
  }

  void _toggleMode() {
    setState(() {
      _isRegisterMode = !_isRegisterMode;
      _autoValidate = false;
    });

    _formKey.currentState?.reset();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE2E8F0), Color(0xFFF8FAFC)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1040),
              child: Wrap(
                spacing: 24,
                runSpacing: 24,
                alignment: WrapAlignment.center,
                children: [
                  SizedBox(
                    width: 420,
                    child: SectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Inventory App',
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Aplicação web de inventário com autenticação, '
                            'controle por usuário e base pronta para Supabase.',
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: Colors.black54,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 28),
                          const _FeatureRow(
                            icon: Icons.lock_outline,
                            label: 'Login, cadastro e logout',
                          ),
                          const _FeatureRow(
                            icon: Icons.inventory_2_outlined,
                            label: 'CRUD completo de itens',
                          ),
                          const _FeatureRow(
                            icon: Icons.devices_outlined,
                            label: 'Layout responsivo para web',
                          ),
                          const _FeatureRow(
                            icon: Icons.cloud_outlined,
                            label: 'Estrutura pronta para integrar Supabase',
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 420,
                    child: AnimatedBuilder(
                      animation: widget.controller,
                      builder: (context, _) {
                        return SectionCard(
                          child: Form(
                            key: _formKey,
                            autovalidateMode: _autoValidate
                                ? AutovalidateMode.onUserInteraction
                                : AutovalidateMode.disabled,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _isRegisterMode ? 'Criar conta' : 'Entrar',
                                  style: theme.textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  _isRegisterMode
                                      ? 'Cadastre um usuário para começar a organizar o inventário.'
                                      : 'Use sua conta para acessar os seus itens.',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: Colors.black54,
                                  ),
                                ),
                                const SizedBox(height: 24),
                                if (_isRegisterMode) ...[
                                  TextFormField(
                                    key: const ValueKey('register_name'),
                                    controller: _nameController,
                                    validator: (value) => Validators.required(
                                      value,
                                      fieldName: 'Nome',
                                    ),
                                    decoration: const InputDecoration(
                                      labelText: 'Nome',
                                      prefixIcon: Icon(Icons.person_outline),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                ],
                                TextFormField(
                                  key: ValueKey(
                                    _isRegisterMode ? 'register_email' : 'login_email',
                                  ),
                                  controller: _emailController,
                                  validator: Validators.email,
                                  decoration: const InputDecoration(
                                    labelText: 'E-mail',
                                    prefixIcon: Icon(Icons.alternate_email),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                TextFormField(
                                  key: ValueKey(
                                    _isRegisterMode
                                        ? 'register_password'
                                        : 'login_password',
                                  ),
                                  controller: _passwordController,
                                  obscureText: true,
                                  validator: Validators.password,
                                  decoration: const InputDecoration(
                                    labelText: 'Senha',
                                    prefixIcon: Icon(Icons.key_outlined),
                                  ),
                                ),
                                const SizedBox(height: 24),
                                SizedBox(
                                  width: double.infinity,
                                  child: FilledButton(
                                    onPressed: widget.controller.isLoading
                                        ? null
                                        : _submit,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 14),
                                      child: Text(
                                        widget.controller.isLoading
                                            ? 'Processando...'
                                            : _isRegisterMode
                                                ? 'Cadastrar'
                                                : 'Entrar',
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                TextButton(
                                  onPressed: widget.controller.isLoading
                                      ? null
                                      : _toggleMode,
                                  child: Text(
                                    _isRegisterMode
                                        ? 'Já tenho conta'
                                        : 'Criar uma conta',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 12),
          Expanded(child: Text(label)),
        ],
      ),
    );
  }
}
