import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_assets.dart';
import '../../core/constants/app_strings.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/leaf_background.dart';
import '../../widgets/paw_logo.dart';
import '../../widgets/primary_button.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  /// Someone who did not log out goes straight to their home page.
  late final _user = context.read<AuthProvider>().user;

  late final Animation<double> _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
  late final Animation<Offset> _slide = Tween(begin: const Offset(0, 0.15), end: Offset.zero)
      .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));

  @override
  void initState() {
    super.initState();
    _controller.forward().whenComplete(() {
      if (mounted && _user != null) _open(_user.isAdmin ? AppRoutes.adminDashboard : AppRoutes.main);
    });
  }

  void _open(String route) => Navigator.pushReplacementNamed(context, route);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: LeafBackground(
        child: SafeArea(
          child: FadeTransition(
            opacity: _fade,
            child: SlideTransition(
              position: _slide,
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight - AppSpacing.lg * 2),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          children: [
                            const SizedBox(height: AppSpacing.xxl),
                            const PawLogo(size: 88),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              AppStrings.appName,
                              style: theme.textTheme.displaySmall?.copyWith(color: theme.colorScheme.secondary),
                            ),
                            Text(
                              AppStrings.tagline,
                              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
                          child: Image.asset(AppAssets.splashPets, height: 260),
                        ),
                        if (_user == null)
                          PrimaryButton(
                            label: 'Get Started',
                            icon: Icons.arrow_forward,
                            onPressed: () => _open(AppRoutes.login),
                          )
                        else
                          const CircularProgressIndicator(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
