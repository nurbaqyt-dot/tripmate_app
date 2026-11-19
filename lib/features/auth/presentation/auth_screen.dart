import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import 'user_provider.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();
  final FocusNode _confirmPasswordFocus = FocusNode();
  bool _isCreatingAccount = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _confirmPasswordFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    // Блок 6.6: результат формы пока сообщает о демонстрационном режиме.
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Your form is ready'),
        content: const Text(
          'The form is validated. Local account creation and saved sessions '
          'will be added in Block 10.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Not now'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              _openTrips();
            },
            child: const Text('Open TripMate'),
          ),
        ],
      ),
    );
  }

  Future<void> _continueAsGuest() async {
    final shouldContinue = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Continue as a guest?'),
        content: const Text(
          'Your demo trips stay in memory until local storage is added in '
          'Block 10.',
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

    if (shouldContinue == true && mounted) _openTrips(asGuest: true);
  }

  void _openTrips({bool asGuest = false}) {
    final userProvider = context.read<UserProvider>();
    if (asGuest) {
      userProvider.continueAsGuest();
    } else {
      userProvider.useDemoAccount(_emailController.text);
    }
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.trips,
      (route) => false,
    );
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
                          ? 'Keep your travel plans together.'
                          : 'Sign in to pick up where your plans left off.',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 28),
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
                    AppButton(
                      label: isCreating ? 'Create account' : 'Sign in',
                      icon: Icons.arrow_forward_rounded,
                      onPressed: _submit,
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: TextButton(
                        onPressed: () => setState(
                          () => _isCreatingAccount = !_isCreatingAccount,
                        ),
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
