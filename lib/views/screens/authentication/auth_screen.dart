import 'package:classified_marketplace_demo/services/app_error_handler.dart';
import 'package:classified_marketplace_demo/services/auth_service.dart';
import 'package:classified_marketplace_demo/services/supabase_service.dart';
import 'package:classified_marketplace_demo/views/screens/profile/privacy_policy_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Email/password sign-in, registration, and recovery backed by Supabase Auth.
///
/// Password controllers live only for the duration of this screen. They are
/// never written to preferences, secure storage, or a profile row.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, this.authService});

  final AuthService? authService;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  bool _register = false;
  bool _busy = false;
  bool _obscurePassword = true;
  String? _error;
  String? _message;

  AuthService? get _auth {
    if (widget.authService != null) return widget.authService;
    return Get.isRegistered<AuthService>() ? Get.find<AuthService>() : null;
  }

  bool get _configured =>
      widget.authService != null || SupabaseService.isInitialized;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  String? _emailValidator(String? value) {
    final email = value?.trim() ?? '';
    if (email.length > AuthService.maxEmailLength ||
        !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  String? _passwordValidator(String? value) {
    final password = value ?? '';
    if (password.length < 8) {
      return 'Password must contain at least 8 characters.';
    }
    if (password.length > AuthService.maxPasswordLength) {
      return 'Password must contain at most 256 characters.';
    }
    return null;
  }

  void _showError(Object error) {
    if (!mounted) return;
    setState(() {
      _message = null;
      _error = AppErrorHandler.from(
        error,
        fallback: 'Authentication failed. Please try again.',
      ).message;
    });
  }

  Future<void> _submit() async {
    if (_busy || !_configured) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final auth = _auth;
    if (auth == null) {
      setState(() => _error = 'Authentication is not available.');
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
      _message = null;
    });
    try {
      if (_register) {
        final response = await auth.register(
          email: _emailController.text,
          password: _passwordController.text,
          fullName: _nameController.text,
          phone: _phoneController.text,
        );
        if (!mounted) return;
        _passwordController.clear();
        if (response.session == null) {
          setState(() {
            _message =
                'Check your email to confirm your account, then sign in.';
          });
          return;
        }
      } else {
        final response = await auth.login(
          email: _emailController.text,
          password: _passwordController.text,
        );
        if (response.session == null) {
          if (mounted) {
            setState(() => _error = 'Sign-in did not create a session.');
          }
          return;
        }
      }
      if (!mounted) return;
      _passwordController.clear();
      if (Navigator.canPop(context)) {
        Navigator.pop(context, true);
      }
    } on Object catch (error) {
      _showError(error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resetPassword() async {
    if (_busy || !_configured) return;
    final emailError = _emailValidator(_emailController.text);
    if (emailError != null) {
      setState(() => _error = emailError);
      return;
    }
    final auth = _auth;
    if (auth == null) return;
    setState(() {
      _busy = true;
      _error = null;
      _message = null;
    });
    try {
      await auth.resetPassword(_emailController.text);
      if (mounted) {
        setState(() => _message = 'A recovery email has been sent.');
      }
    } on Object catch (error) {
      _showError(error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _toggleMode() {
    setState(() {
      _register = !_register;
      _error = null;
      _message = null;
      _passwordController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(_register ? 'Create account' : 'Sign in')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      _register
                          ? 'Join Afghan Bazar'
                          : 'Welcome back',
                      style: Theme.of(context).textTheme.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    if (!_configured)
                      Card(
                        color: scheme.errorContainer,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            'Supabase is not configured. Set SUPABASE_URL and '
                            'SUPABASE_ANON_KEY before signing in.',
                            style: TextStyle(color: scheme.onErrorContainer),
                          ),
                        ),
                      )
                    else ...[
                      if (_register) ...[
                        TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: 'Full name (optional)',
                            border: OutlineInputBorder(),
                          ),
                          textInputAction: TextInputAction.next,
                          validator: (value) =>
                              (value ?? '').trim().length > 120
                                  ? 'Name must contain at most 120 characters.'
                                  : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _phoneController,
                          decoration: const InputDecoration(
                            labelText: 'Phone (optional)',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.next,
                          validator: (value) =>
                              (value ?? '').trim().length > 40
                                  ? 'Phone must contain at most 40 characters.'
                                  : null,
                        ),
                        const SizedBox(height: 12),
                      ],
                      TextFormField(
                        controller: _emailController,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.emailAddress,
                        autocorrect: false,
                        validator: _emailValidator,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _passwordController,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          border: const OutlineInputBorder(),
                          suffixIcon: IconButton(
                            tooltip: _obscurePassword
                                ? 'Show password'
                                : 'Hide password',
                            onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                        ),
                        obscureText: _obscurePassword,
                        autocorrect: false,
                        enableSuggestions: false,
                        validator: _passwordValidator,
                        onFieldSubmitted: (_) => _submit(),
                      ),
                      const SizedBox(height: 20),
                      if (_error != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(
                            _error!,
                            style: TextStyle(color: scheme.error),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      if (_message != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(
                            _message!,
                            style: TextStyle(color: scheme.primary),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      if (_busy)
                        const Padding(
                          padding: EdgeInsets.only(bottom: 12),
                          child: LinearProgressIndicator(),
                        ),
                      FilledButton(
                        onPressed: _busy ? null : _submit,
                        child: Text(_register ? 'Create account' : 'Sign in'),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: _busy ? null : _toggleMode,
                        child: Text(
                          _register
                              ? 'Already have an account? Sign in'
                              : 'Need an account? Create one',
                        ),
                      ),
                      TextButton(
                        onPressed: _busy
                            ? null
                            : () => Navigator.push(
                                  context,
                                  MaterialPageRoute<void>(
                                    builder: (_) =>
                                        const PrivacyPolicyScreen(),
                                  ),
                                ),
                        child: const Text('Privacy Policy'),
                      ),
                      if (!_register)
                        TextButton(
                          onPressed: _busy ? null : _resetPassword,
                          child: const Text('Forgot password?'),
                        ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
