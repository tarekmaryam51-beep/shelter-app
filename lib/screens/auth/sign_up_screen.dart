import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/validators.dart';
import '../../providers/auth_provider.dart';
import '../../providers/navigation_provider.dart';
import '../../widgets/app_feedback.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/leaf_background.dart';
import '../../widgets/paw_logo.dart';
import '../../widgets/primary_button.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _signUp() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    // Fails with a clear message if the email already has an account.
    final created = await AppFeedback.attempt(
      context,
      () => auth.signUp(_nameController.text.trim(), _emailController.text.trim(), _passwordController.text),
    );
    if (!created || !mounted) return;
    AppFeedback.snack(context, 'Account created. Welcome to Shelter!');
    context.read<NavigationProvider>().goTo(NavigationProvider.home);
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.main, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLoading = context.watch<AuthProvider>().isLoading;

    return Scaffold(
      extendBodyBehindAppBar: true, // the leaves start at the top, like on Login
      appBar: AppBar(backgroundColor: Colors.transparent),
      body: LeafBackground(
        mirrored: true,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    const PawLogo(size: 56),
                    const SizedBox(height: AppSpacing.sm),
                    Text('Create Account', style: theme.textTheme.headlineMedium),
                    Text('Join us and help a pet find a home', style: theme.textTheme.bodyLarge),
                    const SizedBox(height: AppSpacing.xl),
                    AppTextField(
                      hint: 'Full Name',
                      prefixIcon: Icons.person_outline,
                      controller: _nameController,
                      validator: (v) => Validators.minLength(v, 3, field: 'Name'),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppTextField(
                      hint: 'Email',
                      prefixIcon: Icons.mail_outline,
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      validator: Validators.email,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppTextField(
                      hint: 'Password',
                      prefixIcon: Icons.lock_outline,
                      controller: _passwordController,
                      isPassword: true,
                      validator: Validators.password,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppTextField(
                      hint: 'Confirm Password',
                      prefixIcon: Icons.lock_outline,
                      controller: _confirmController,
                      isPassword: true,
                      textInputAction: TextInputAction.done,
                      validator: (v) => v != _passwordController.text ? 'Passwords do not match' : null,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    PrimaryButton(label: 'Sign Up', isLoading: isLoading, onPressed: _signUp),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Already have an account?', style: theme.textTheme.bodyMedium),
                        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Login')),
                      ],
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
