import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_assets.dart';
import '../constants/app_colors.dart';
import '../providers/auth_provider.dart';
import '../widgets/app_background.dart';
import 'auth_screen.dart';
import 'main_shell.dart';
import 'onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  )..forward();

  @override
  void initState() {
    super.initState();
    _c.addStatusListener((s) {
      if (s == AnimationStatus.completed) _next();
    });
  }

  void _next() {
    if (!mounted) return;
    final auth = context.read<AuthProvider>();
    final Widget target = auth.isLoggedIn
        ? const MainShell()
        : (auth.onboardingDone ? const AuthScreen() : const OnboardingScreen());
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 600),
      pageBuilder: (_, __, ___) => target,
      transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
    ));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: MediaQuery.of(context).size.height * 0.42,
              child: ShaderMask(
                shaderCallback: (r) => const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.white],
                  stops: [0.0, 0.6],
                ).createShader(r),
                blendMode: BlendMode.dstIn,
                child: Image.asset(AppAssets.splashBg, fit: BoxFit.cover, alignment: Alignment.bottomCenter),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  const Spacer(flex: 3),
                  FadeTransition(
                    opacity: CurvedAnimation(parent: _c, curve: const Interval(0, 0.35)),
                    child: ScaleTransition(
                      scale: Tween(begin: 0.8, end: 1.0)
                          .animate(CurvedAnimation(parent: _c, curve: const Interval(0, 0.4, curve: Curves.easeOutBack))),
                      child: Column(
                        children: [
                          Image.asset(AppAssets.logo, width: 120, height: 120),
                          const SizedBox(height: 8),
                          const Text('Eventora',
                              style: TextStyle(fontSize: 38, fontWeight: FontWeight.w800, color: AppColors.accent)),
                          const SizedBox(height: 6),
                          const Text('Plan • Organize • Celebrate',
                              style: TextStyle(color: AppColors.textSecondary, fontSize: 13, letterSpacing: 0.6)),
                        ],
                      ),
                    ),
                  ),
                  const Spacer(flex: 4),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 56),
                    child: Column(
                      children: [
                        AnimatedBuilder(
                          animation: _c,
                          builder: (_, __) => ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: _c.value,
                              minHeight: 5,
                              backgroundColor: Colors.white12,
                              valueColor: const AlwaysStoppedAnimation(AppColors.secondary),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text('Loading...', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 36),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
