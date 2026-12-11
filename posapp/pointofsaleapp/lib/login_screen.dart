import 'package:flutter/material.dart';

import 'auth_api.dart';
import 'data.dart';
import 'theme.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.authGateway});

  final AuthGateway? authGateway;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmationController = TextEditingController();
  bool _isRegistering = false;
  bool _obscure = true;
  bool _rememberMe = false;
  bool _isLoading = false;
  bool _lockedOut = false;
  String? _errorMessage;

  AuthGateway get _authGateway => widget.authGateway ?? AuthApi.instance;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmationController.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Enter your name.';
    }
    if (value.trim().length > 100) {
      return 'Name must be 100 characters or less.';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Enter your email address.';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) return 'Enter your password.';
    if (password.length > 128) {
      return 'Password must be 128 characters or less.';
    }
    if (_isRegistering && password.length < 6) {
      return 'Use at least 6 characters.';
    }
    if (_isRegistering && !RegExp(r'[A-Z]').hasMatch(password)) {
      return 'Include at least one capital letter.';
    }
    if (_isRegistering && !RegExp(r'[0-9]').hasMatch(password)) {
      return 'Include at least one number.';
    }
    if (_isRegistering && !RegExp(r'[^A-Za-z0-9\s]').hasMatch(password)) {
      return 'Include at least one special character.';
    }
    return null;
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (_lockedOut || _isLoading || !_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final name = _nameController.text.trim();
      final email = _emailController.text.trim();
      final user = _isRegistering
          ? await _authGateway.register(
              name: name,
              email: email,
              password: _passwordController.text,
              passwordConfirmation: _confirmationController.text,
              rememberMe: _rememberMe,
            )
          : await _authGateway.login(
              name: name,
              email: email,
              password: _passwordController.text,
              rememberMe: _rememberMe,
            );
      if (!mounted) return;
      Store.instance.userName = user.name;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } on AuthException catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = error.attemptsRemaining == null
            ? error.message
            : '${error.message} ${error.attemptsRemaining} '
                  'attempt${error.attemptsRemaining == 1 ? '' : 's'} remaining.';
        _lockedOut = error.lockedOut;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Sign in failed: $error';
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isRegistering ? 'Create account' : 'Sign in'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _isRegistering
                    ? 'Create your account'
                    : 'Sign in to your account',
                style: const TextStyle(color: AppColors.textGrey),
              ),
              const SizedBox(height: 20),
              TextFormField(
                key: const Key('login_name'),
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                validator: _validateName,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  prefixIcon: Icon(Icons.badge_outlined),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('login_email'),
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                validator: _validateEmail,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('login_password'),
                controller: _passwordController,
                obscureText: _obscure,
                autofillHints: _isRegistering
                    ? const [AutofillHints.newPassword]
                    : const [AutofillHints.password],
                validator: _validatePassword,
                decoration: InputDecoration(
                  labelText: 'Password',
                  helperText: _isRegistering
                      ? 'At least 6 characters, with a capital, number and symbol.'
                      : null,
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    tooltip: _obscure ? 'Show password' : 'Hide password',
                    icon: Icon(
                      _obscure
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
              ),
              if (_isRegistering) ...[
                const SizedBox(height: 16),
                TextFormField(
                  key: const Key('login_password_confirmation'),
                  controller: _confirmationController,
                  obscureText: _obscure,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Confirm your password.';
                    }
                    if (value != _passwordController.text) {
                      return 'Passwords do not match.';
                    }
                    return null;
                  },
                  decoration: const InputDecoration(
                    labelText: 'Confirm password',
                    prefixIcon: Icon(Icons.lock_outline),
                  ),
                ),
              ],
              const SizedBox(height: 8),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _rememberMe,
                onChanged: (value) =>
                    setState(() => _rememberMe = value ?? false),
                title: const Text('Remember me'),
                controlAffinity: ListTileControlAffinity.leading,
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 8),
                Text(
                  _errorMessage!,
                  key: const Key('login_error'),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _isLoading || _lockedOut ? null : _submit,
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(_isRegistering ? 'Create account' : 'Login'),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      _isRegistering
                          ? 'Already have an account?'
                          : "First time here?",
                    ),
                  ),
                  TextButton(
                    key: const Key('switch_auth_mode'),
                    onPressed: _isLoading
                        ? null
                        : () => setState(() {
                            _isRegistering = !_isRegistering;
                            _errorMessage = null;
                            _formKey.currentState?.reset();
                          }),
                    child: Text(_isRegistering ? 'Sign in' : 'Create account'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
