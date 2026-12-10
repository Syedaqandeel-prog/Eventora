import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_assets.dart';
import '../constants/app_colors.dart';
import '../providers/auth_provider.dart';
import '../providers/event_provider.dart';
import '../services/image_service.dart';
import '../utils/reminders.dart';
import '../utils/validators.dart';
import '../widgets/app_background.dart';
import '../widgets/app_text_field.dart';
import '../widgets/avatar_image.dart';
import '../widgets/common_widgets.dart';
import '../widgets/gradient_button.dart';
import 'about_screen.dart';
import 'auth_screen.dart';
import 'help_screen.dart';
import 'my_events_screen.dart';
import 'notifications_screen.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _changePhoto(BuildContext context) async {
    final path = await ImageService.pickFromGallery();
    if (path != null && context.mounted) {
      await context.read<AuthProvider>().updateProfile(avatarPath: path);
    }
  }

  Future<void> _editProfile(BuildContext context) async {
    final user = context.read<AuthProvider>().user;
    if (user == null) return;
    final name = TextEditingController(text: user.name);
    final email = TextEditingController(text: user.email);
    final key = GlobalKey<FormState>();
    await showFormSheet<void>(
      context,
      title: 'Edit Profile',
      child: Form(
        key: key,
        child: Column(
          children: [
            AppTextField(controller: name, hint: 'Full Name', icon: Icons.person_rounded, validator: Validators.name),
            const SizedBox(height: 14),
            AppTextField(
              controller: email,
              hint: 'Email Address',
              icon: Icons.email_rounded,
              keyboardType: TextInputType.emailAddress,
              validator: Validators.email,
            ),
            const SizedBox(height: 18),
            Builder(
              builder: (ctx) => GradientButton(
                label: 'Save',
                onPressed: () async {
                  if (!key.currentState!.validate()) return;
                  final nav = Navigator.of(ctx);
                  await ctx.read<AuthProvider>().updateProfile(name: name.text, email: email.text);
                  nav.pop();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _logout(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Log out?'),
        content: const Text('Your events stay saved on this device.', style: TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Log Out')),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final nav = Navigator.of(context);
    await context.read<AuthProvider>().logout();
    nav.pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const AuthScreen()), (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final events = context.watch<EventProvider>();
    final badge = auth.notificationsEnabled ? buildReminders(events.events, includeDateReminders: auth.remindersEnabled).length : 0;
    final user = auth.user;

    void push(Widget w) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => w));

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppBackground(
        child: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 110),
            children: [
              ScreenHeader(
                title: 'Profile',
                showBack: false,
                trailing: IconButton(
                  onPressed: () => push(const SettingsScreen()),
                  icon: const Icon(Icons.settings_rounded, color: AppColors.textSecondary),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Stack(
                  children: [
                    AvatarImage(user: user, size: 104),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: GestureDetector(
                        onTap: () => _changePhoto(context),
                        child: Container(
                          padding: const EdgeInsets.all(7),
                          decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                          child: const Icon(Icons.photo_camera_rounded, size: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: Text(user?.name ?? '', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              ),
              Center(
                child: Text(user?.email ?? '', style: const TextStyle(color: AppColors.textSecondary)),
              ),
              Center(
                child: TextButton.icon(
                  onPressed: () => _editProfile(context),
                  icon: const Icon(Icons.edit_rounded, size: 16),
                  label: const Text('Edit Profile'),
                ),
              ),
              const SizedBox(height: 8),
              MenuRow(
                icon: Icons.event_note_rounded,
                iconColor: AppColors.secondary,
                title: 'My Events',
                subtitle: '${events.events.length} event${events.events.length == 1 ? '' : 's'}',
                onTap: () => push(const MyEventsScreen(showBack: true)),
              ),
              MenuRow(
                icon: Icons.notifications_rounded,
                iconColor: AppColors.warning,
                title: 'Notifications',
                onTap: () => push(const NotificationsScreen(showBack: true)),
                trailing: badge == 0
                    ? null
                    : CircleAvatar(
                        radius: 10,
                        backgroundColor: AppColors.danger,
                        child: Text('$badge', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
                      ),
              ),
              MenuRow(
                icon: Icons.settings_rounded,
                iconColor: AppColors.accent,
                title: 'Settings',
                onTap: () => push(const SettingsScreen()),
              ),
              MenuRow(
                icon: Icons.help_rounded,
                iconColor: AppColors.info,
                title: 'Help & Support',
                onTap: () => push(const HelpScreen()),
              ),
              MenuRow(
                icon: Icons.info_rounded,
                iconColor: AppColors.secondary,
                title: 'About Eventora',
                onTap: () => push(const AboutScreen()),
              ),
              MenuRow(
                icon: Icons.logout_rounded,
                iconColor: AppColors.danger,
                title: 'Log Out',
                onTap: () => _logout(context),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(AppAssets.logoIcon, width: 34, height: 34),
                  const SizedBox(width: 8),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Eventora', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.accent)),
                      Text('Plan • Organize • Celebrate',
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 10.5)),
                    ],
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
