import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../profile/presentation/settings_provider.dart';
import 'user_provider.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();
  final FocusNode _confirmPasswordFocus = FocusNode();
  bool _isCreatingAccount = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _confirmPasswordFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    final users = context.read<UserProvider>();
    final error = _isCreatingAccount
        ? await users.createLocalAccount(
            name: _nameController.text,
            email: _emailController.text,
            password: _passwordController.text,
          )
        : await users.signIn(
            email: _emailController.text,
            password: _passwordController.text,
          );
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _isSubmitting = false;
        _errorMessage = error;
      });
      return;
    }
    await context.read<SettingsProvider>().completeOnboarding();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.trips,
      (route) => false,
    );
  }

  Future<void> _continueAsGuest() async {
    final shouldContinue = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Continue as a guest?'),
        content: const Text(
          'Your trips and settings stay on this device. You can sign in later.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Continue as guest'),
          ),
        ],
      ),
    );

    if (shouldContinue != true || !mounted) return;
    final settings = context.read<SettingsProvider>();
    final users = context.read<UserProvider>();
    await settings.completeOnboarding();
    await users.continueAsGuest();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.trips,
      (route) => false,
    );
  }

  String? _validateName(String? value) {
    if (_isCreatingAccount && (value ?? '').trim().isEmpty) {
      return 'Enter your name';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Enter your email address';
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if ((value ?? '').length < 8) return 'Use at least 8 characters';
    return null;
  }

  String? _validateConfirmation(String? value) {
    if (value != _passwordController.text) return 'Passwords do not match';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final isCreating = _isCreatingAccount;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.maybePop(context),
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Icon(
                        Icons.explore_rounded,
                        color: Theme.of(context).colorScheme.primary,
                        size: 28,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      isCreating ? 'Create your account' : 'Welcome back',
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isCreating
                          ? 'Create a local account on this device.'
                          : 'Sign in to pick up where your plans left off.',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 28),
                    if (isCreating) ...[
                      AppTextField(
                        controller: _nameController,
                        label: 'Name',
                        validator: _validateName,
                        textInputAction: TextInputAction.next,
                        prefixIcon: Icons.person_outline_rounded,
                      ),
                      const SizedBox(height: 14),
                    ],
                    AppTextField(
                      controller: _emailController,
                      focusNode: _emailFocus,
                      nextFocusNode: _passwordFocus,
                      label: 'Email',
                      validator: _validateEmail,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      prefixIcon: Icons.mail_outline_rounded,
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      controller: _passwordController,
                      focusNode: _passwordFocus,
                      nextFocusNode: isCreating ? _confirmPasswordFocus : null,
                      label: 'Password',
                      validator: _validatePassword,
                      obscureText: true,
                      textInputAction: isCreating
                          ? TextInputAction.next
                          : TextInputAction.done,
                      prefixIcon: Icons.lock_outline_rounded,
                    ),
                    if (isCreating) ...[
                      const SizedBox(height: 14),
                      AppTextField(
                        controller: _confirmPasswordController,
                        focusNode: _confirmPasswordFocus,
                        label: 'Confirm password',
                        validator: _validateConfirmation,
                        obscureText: true,
                        textInputAction: TextInputAction.done,
                        prefixIcon: Icons.lock_reset_rounded,
                      ),
                    ],
                    const SizedBox(height: 22),
                    if (_errorMessage != null) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.errorContainer,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          _errorMessage!,
                          style: TextStyle(
                            color: Theme.of(context)
                                .colorScheme
                                .onErrorContainer,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],
                    AppButton(
                      label: _isSubmitting
                          ? 'Please wait…'
                          : isCreating
                          ? 'Create account'
                          : 'Sign in',
                      icon: _isSubmitting ? null : Icons.arrow_forward_rounded,
                      onPressed: _submit,
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: TextButton(
                        onPressed: () => setState(() {
                          _isCreatingAccount = !_isCreatingAccount;
                          _errorMessage = null;
                        }),
                        child: Text(
                          isCreating
                              ? 'Already have an account? Sign in'
                              : 'New to TripMate? Create an account',
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Divider(height: 24),
                    const SizedBox(height: 8),
                    AppButton(
                      label: 'Continue as guest',
                      style: AppButtonStyle.secondary,
                      icon: Icons.person_outline_rounded,
                      onPressed: _continueAsGuest,
                    ),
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
