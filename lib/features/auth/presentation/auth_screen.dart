import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/auth_validators.dart';
import '../../../core/state/app_providers.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({this.startWithSignUp = false, super.key});

  final bool startWithSignUp;

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final FocusNode _nameFocus = FocusNode();
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _phoneFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();
  final FocusNode _confirmPasswordFocus = FocusNode();
  bool _isCreatingAccount = false;
  bool _isSubmitting = false;
  bool _showPassword = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _isCreatingAccount = widget.startWithSignUp;
    _nameController.addListener(_refreshValidationState);
    _phoneController.addListener(_refreshValidationState);
    _emailController.addListener(_refreshValidationState);
    _passwordController.addListener(_refreshValidationState);
    _confirmPasswordController.addListener(_refreshValidationState);
  }

  void _refreshValidationState() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _nameFocus.dispose();
    _emailFocus.dispose();
    _phoneFocus.dispose();
    _passwordFocus.dispose();
    _confirmPasswordFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final users = ref.read(userStateProvider);
    final sessionCoordinator = ref.read(accountSessionCoordinatorProvider);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final isCreatingAccount = _isCreatingAccount;
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    final error = isCreatingAccount
        ? await users.createLocalAccount(
            name: _nameController.text,
            email: _emailController.text,
            password: _passwordController.text,
            phone: _phoneController.text,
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
    final syncSucceeded = await sessionCoordinator.waitForCurrentSync();
    if (!mounted) return;
    navigator.pushNamedAndRemoveUntil(AppRoutes.trips, (route) => false);
    if (!syncSucceeded) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Signed in, but guest data could not sync. It remains saved on this device.',
          ),
        ),
      );
    } else if (isCreatingAccount) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Congratulations! Your account is ready.'),
        ),
      );
    }
  }

  Future<void> _continueWithGoogle() async {
    if (_isSubmitting) return;
    final users = ref.read(userStateProvider);
    final sessionCoordinator = ref.read(accountSessionCoordinatorProvider);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    final error = await users.signInWithGoogle();
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _isSubmitting = false;
        _errorMessage = error;
      });
      return;
    }
    final syncSucceeded = await sessionCoordinator.waitForCurrentSync();
    if (!mounted) return;
    navigator.pushNamedAndRemoveUntil(AppRoutes.trips, (route) => false);
    if (!syncSucceeded) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Signed in, but guest data could not sync. It remains saved on this device.',
          ),
        ),
      );
    }
  }

  Future<void> _continueAsGuest() async {
    if (_isSubmitting) return;
    final settings = ref.read(settingsStateProvider);
    final users = ref.read(userStateProvider);
    final navigator = Navigator.of(context);
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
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

    if (!mounted) return;
    if (shouldContinue != true) {
      setState(() => _isSubmitting = false);
      return;
    }
    await settings.completeOnboarding();
    if (!mounted) return;
    await users.continueAsGuest();
    if (!mounted) return;
    navigator.pushNamedAndRemoveUntil(AppRoutes.trips, (route) => false);
  }

  String? _validateName(String? value) {
    return AuthValidators.name(value, enabled: _isCreatingAccount);
  }

  String? _validatePhone(String? value) {
    return AuthValidators.phone(value, enabled: _isCreatingAccount);
  }

  String? _validateEmail(String? value) => AuthValidators.email(value);

  String? _validatePassword(String? value) => AuthValidators.password(value);

  String? _validateConfirmation(String? value) =>
      AuthValidators.confirmation(value, _passwordController.text);

  Widget? _successIcon(bool valid) => valid
      ? const Icon(Icons.check_circle_rounded, color: AppColors.success)
      : null;

  int get _passwordStrength =>
      (_passwordController.text.length / 2).ceil().clamp(0, 4).toInt();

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
                      isCreating ? 'Let’s get you set up' : 'Welcome back',
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isCreating
                          ? 'It takes a minute.'
                          : 'Sign in to pick up where your plans left off.',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 28),
                    if (isCreating) ...[
                      AppTextField(
                        controller: _nameController,
                        focusNode: _nameFocus,
                        nextFocusNode: _phoneFocus,
                        label: 'Name',
                        validator: _validateName,
                        textInputAction: TextInputAction.next,
                        prefixIcon: Icons.person_outline_rounded,
                        suffixIcon: _successIcon(
                          _nameController.text.isNotEmpty &&
                              _validateName(_nameController.text) == null,
                        ),
                      ),
                      const SizedBox(height: 14),
                      AppTextField(
                        controller: _phoneController,
                        focusNode: _phoneFocus,
                        nextFocusNode: _emailFocus,
                        label: 'Phone number',
                        validator: _validatePhone,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(11),
                        ],
                        prefixIcon: Icons.phone_outlined,
                        suffixIcon: _successIcon(
                          _phoneController.text.isNotEmpty &&
                              _validatePhone(_phoneController.text) == null,
                        ),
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
                      suffixIcon: _successIcon(
                        _emailController.text.isNotEmpty &&
                            _validateEmail(_emailController.text) == null,
                      ),
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      controller: _passwordController,
                      focusNode: _passwordFocus,
                      nextFocusNode: isCreating ? _confirmPasswordFocus : null,
                      label: 'Password',
                      validator: _validatePassword,
                      obscureText: !_showPassword,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(8),
                      ],
                      textInputAction: isCreating
                          ? TextInputAction.next
                          : TextInputAction.done,
                      prefixIcon: Icons.lock_outline_rounded,
                      suffixIcon: IconButton(
                        tooltip: _showPassword
                            ? 'Hide password'
                            : 'Show password',
                        onPressed: () =>
                            setState(() => _showPassword = !_showPassword),
                        icon: Icon(
                          _showPassword
                              ? Icons.visibility_off_rounded
                              : Icons.visibility_rounded,
                        ),
                      ),
                    ),
                    if (isCreating) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: List<Widget>.generate(4, (index) {
                          final isActive = index < _passwordStrength;
                          return Expanded(
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              height: 4,
                              margin: EdgeInsets.only(
                                right: index == 3 ? 0 : 6,
                              ),
                              decoration: BoxDecoration(
                                color: isActive
                                    ? AppColors.success
                                    : Theme.of(context).dividerColor,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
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
                        suffixIcon: _successIcon(
                          _confirmPasswordController.text.isNotEmpty &&
                              _validateConfirmation(
                                    _confirmPasswordController.text,
                                  ) ==
                                  null,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Password must be at least 8 characters',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.error,
                        ),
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
                          ? 'Sign up'
                          : 'Sign in',
                      icon: _isSubmitting ? null : Icons.arrow_forward_rounded,
                      onPressed: _isSubmitting ? null : _submit,
                      isLoading: _isSubmitting,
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
                      label: 'Continue with Google',
                      style: AppButtonStyle.secondary,
                      icon: Icons.account_circle_outlined,
                      onPressed: _isSubmitting ? null : _continueWithGoogle,
                    ),
                    const SizedBox(height: 10),
                    AppButton(
                      label: 'Continue as guest',
                      style: AppButtonStyle.secondary,
                      icon: Icons.person_outline_rounded,
                      onPressed: _isSubmitting ? null : _continueAsGuest,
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
