import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_assets.dart';
import '../constants/app_colors.dart';
import '../providers/auth_provider.dart';
import '../services/auth_service.dart';
import '../utils/validators.dart';
import '../widgets/app_background.dart';
import '../widgets/app_text_field.dart';
import '../widgets/common_widgets.dart';
import '../widgets/gradient_button.dart';
import 'main_shell.dart';

/// Sign Up / Login screen (toggle between the two modes).
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  bool _signUp = true;
  bool _hidden = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    // If an account already exists on this device, default to Login.
    _signUp = !context.read<AuthProvider>().hasAccount;
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    final auth = context.read<AuthProvider>();
    try {
      if (_signUp) {
        await auth.signUp(_name.text, _email.text, _password.text);
      } else {
        await auth.login(_email.text, _password.text);
      }
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const MainShell()),
        (_) => false,
      );
    } on AuthException catch (e) {
      if (mounted) showMessage(context, e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _social(String provider) => showMessage(
        context,
        '$provider sign-in needs Firebase/OAuth configuration, which is not set up in this build. '
        'Please use email and password.',
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(AppAssets.logo, width: 84, height: 84),
                    const SizedBox(height: 4),
                    const Text('Eventora',
                        style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: AppColors.accent)),
                    const SizedBox(height: 4),
                    Text(_signUp ? 'Create Account to Continue' : 'Welcome back, log in to continue',
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                    const SizedBox(height: 26),
                    if (_signUp) ...[
                      AppTextField(
                        controller: _name,
                        hint: 'Full Name',
                        icon: Icons.person_rounded,
                        validator: Validators.name,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 14),
                    ],
                    AppTextField(
                      controller: _email,
                      hint: 'Email Address',
                      icon: Icons.email_rounded,
                      keyboardType: TextInputType.emailAddress,
                      validator: Validators.email,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      controller: _password,
                      hint: 'Password',
                      icon: Icons.lock_rounded,
                      obscure: _hidden,
                      validator: Validators.password,
                      textInputAction: TextInputAction.done,
                      suffix: IconButton(
                        onPressed: () => setState(() => _hidden = !_hidden),
                        icon: Icon(
                          _hidden ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                          color: AppColors.textSecondary,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    GradientButton(
                      label: _signUp ? 'Sign Up' : 'Log In',
                      loading: _busy,
                      onPressed: _submit,
                    ),
                    const SizedBox(height: 18),
                    const Row(
                      children: [
                        Expanded(child: Divider(color: Colors.white12)),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          child: Text('or', style: TextStyle(color: AppColors.textSecondary)),
                        ),
                        Expanded(child: Divider(color: Colors.white12)),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _SocialButton(
                      label: 'Continue with Google',
                      leading: const Text('G',
                          style: TextStyle(
                              color: Color(0xFF4285F4), fontWeight: FontWeight.w900, fontSize: 20)),
                      onTap: () => _social('Google'),
                    ),
                    const SizedBox(height: 12),
                    _SocialButton(
                      label: 'Continue with Apple',
                      leading: const Icon(Icons.apple, color: Colors.white, size: 24),
                      onTap: () => _social('Apple'),
                    ),
                    const SizedBox(height: 22),
                    GestureDetector(
                      onTap: () => setState(() => _signUp = !_signUp),
                      child: Text.rich(
                        TextSpan(
                          text: _signUp ? 'Already have an account? ' : "Don't have an account? ",
                          style: const TextStyle(color: AppColors.textSecondary),
                          children: [
                            TextSpan(
                              text: _signUp ? 'Login' : 'Sign Up',
                              style: const TextStyle(
                                  color: AppColors.secondary, fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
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

class _SocialButton extends StatelessWidget {
  const _SocialButton({required this.label, required this.leading, required this.onTap});

  final String label;
  final Widget leading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: AppColors.border),
          backgroundColor: AppColors.cardLight.withValues(alpha: 0.6),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(width: 26, child: Center(child: leading)),
            const SizedBox(width: 10),
            Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
