import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../theme/app_colors.dart';

/// Pantalla de bienvenida que alterna entre registro e inicio de sesión.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.authService});

  final AuthService authService;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static final _usernamePattern = RegExp(r'^[a-zA-Z0-9_]{3,20}$');

  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmationController = TextEditingController();

  /// null = pantalla de bienvenida; true = registro; false = iniciar sesión.
  bool? _isRegistering;
  bool _isSubmitting = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmationController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);
    try {
      if (_isRegistering == true) {
        await widget.authService.createAccount(
          username: _usernameController.text,
          password: _passwordController.text,
        );
      } else {
        await widget.authService.signIn(
          username: _usernameController.text,
          password: _passwordController.text,
        );
      }
    } on AuthFailure catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.message)),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _abrirFormulario({required bool registrar}) {
    setState(() {
      _isRegistering = registrar;
      _formKey.currentState?.reset();
    });
  }

  void _volverBienvenida() {
    if (_isSubmitting) return;
    setState(() => _isRegistering = null);
  }

  @override
  Widget build(BuildContext context) {
    final mostrandoFormulario = _isRegistering != null;

    return Scaffold(
      backgroundColor: AppColors.logoRed,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Image.asset(
                    'assets/images/Logo.png',
                    width: mostrandoFormulario ? 140 : 200,
                    height: mostrandoFormulario ? 140 : 200,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    '¡Bienvenido!',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'OriGame',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Colors.white.withValues(alpha: 0.95),
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 28),
                  AnimatedSwitcher(
                    duration: AppMotion.standard,
                    child: mostrandoFormulario
                        ? _buildFormulario(context)
                        : _buildBienvenida(context),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBienvenida(BuildContext context) {
    return Column(
      key: const ValueKey('bienvenida'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton(
          onPressed: () => _abrirFormulario(registrar: true),
          style: FilledButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: AppColors.logoRed,
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
          child: const Text(
            'Regístrate',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: () => _abrirFormulario(registrar: false),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.white,
            side: const BorderSide(color: Colors.white, width: 2),
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
          child: const Text(
            'Iniciar sesión',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          ),
        ),
      ],
    );
  }

  Widget _buildFormulario(BuildContext context) {
    final registrando = _isRegistering == true;

    return Form(
      key: _formKey,
      child: Column(
        key: ValueKey(registrando ? 'registro' : 'login'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            registrando
                ? 'Crea tu cuenta para empezar.'
                : 'Inicia sesión para continuar.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.95),
                ),
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: _usernameController,
            enabled: !_isSubmitting,
            textCapitalization: TextCapitalization.none,
            autocorrect: false,
            textInputAction: TextInputAction.next,
            style: const TextStyle(color: AppColors.textPrimary),
            decoration: _campoDecoration(
              label: 'Nombre de usuario',
              icon: Icons.person_outline_rounded,
            ),
            validator: (value) {
              final username = value?.trim() ?? '';
              if (!_usernamePattern.hasMatch(username)) {
                return 'Usa 3-20 letras, números o guion bajo.';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _passwordController,
            enabled: !_isSubmitting,
            obscureText: _obscurePassword,
            textInputAction:
                registrando ? TextInputAction.next : TextInputAction.done,
            onFieldSubmitted: registrando ? null : (_) => _submit(),
            style: const TextStyle(color: AppColors.textPrimary),
            decoration: _campoDecoration(
              label: 'Contraseña',
              icon: Icons.lock_outline_rounded,
              suffixIcon: IconButton(
                tooltip: _obscurePassword
                    ? 'Mostrar contraseña'
                    : 'Ocultar contraseña',
                onPressed: () => setState(
                  () => _obscurePassword = !_obscurePassword,
                ),
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            validator: (value) {
              if ((value ?? '').length < 6) {
                return 'La contraseña debe tener al menos 6 caracteres.';
              }
              return null;
            },
          ),
          if (registrando) ...[
            const SizedBox(height: 14),
            TextFormField(
              controller: _confirmationController,
              enabled: !_isSubmitting,
              obscureText: true,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: _campoDecoration(
                label: 'Repite la contraseña',
                icon: Icons.lock_reset_rounded,
              ),
              validator: (value) {
                if (value != _passwordController.text) {
                  return 'Las contraseñas no coinciden.';
                }
                return null;
              },
            ),
          ],
          const SizedBox(height: 22),
          FilledButton(
            onPressed: _isSubmitting ? null : _submit,
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.logoRed,
              disabledBackgroundColor: Colors.white70,
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
            child: _isSubmitting
                ? SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.logoRed,
                    ),
                  )
                : Text(
                    registrando ? 'Crear cuenta' : 'Iniciar sesión',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _isSubmitting ? null : _volverBienvenida,
            style: TextButton.styleFrom(foregroundColor: Colors.white),
            child: const Text('Volver'),
          ),
        ],
      ),
    );
  }

  InputDecoration _campoDecoration({
    required String label,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    // hintText (no labelText): el texto guía desaparece al empezar a escribir.
    return InputDecoration(
      hintText: label,
      filled: true,
      fillColor: Colors.white,
      prefixIcon: Icon(icon, color: AppColors.textSecondary),
      suffixIcon: suffixIcon,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.control),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.control),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.control),
        borderSide: const BorderSide(color: Colors.white, width: 2),
      ),
    );
  }
}
