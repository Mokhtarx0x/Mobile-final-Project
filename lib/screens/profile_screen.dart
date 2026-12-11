import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../models/user_profile.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/preferences_service.dart';
import '../widgets/error_banner.dart';
import '../widgets/user_avatar.dart';

/// Displays and edits the signed-in student's Firestore profile (`name`,
/// `photoUrl`) with initials avatar fallback, persistent Dark Mode toggle
/// via [SharedPreferences], and Firebase sign-out.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.currentUser,
    required this.authService,
    required this.firestoreService,
    required this.preferencesService,
  });

  final CampusUser currentUser;
  final AuthService authService;
  final FirestoreService firestoreService;
  final PreferencesService preferencesService;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static final DateFormat _memberSinceFormat = DateFormat.yMMMd();

  bool _isSigningOut = false;

  Future<void> _showEditProfileDialog(UserProfile profile) async {
    final nameController = TextEditingController(text: profile.name);
    final photoUrlController = TextEditingController(text: profile.photoUrl);
    final formKey = GlobalKey<FormState>();

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        var isSaving = false;
        String? dialogError;

        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Edit Profile'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (dialogError != null) ...[
                        ErrorBanner(message: dialogError!),
                        const SizedBox(height: 12),
                      ],
                      TextFormField(
                        controller: nameController,
                        enabled: !isSaving,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Full Name',
                          prefixIcon: Icon(Icons.person_outline_rounded),
                        ),
                        validator: (value) {
                          final trimmed = (value ?? '').trim();
                          if (trimmed.isEmpty) {
                            return 'Name cannot be empty.';
                          }
                          if (trimmed.length < 2) {
                            return 'Name must be at least 2 characters.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: photoUrlController,
                        enabled: !isSaving,
                        keyboardType: TextInputType.url,
                        decoration: const InputDecoration(
                          labelText: 'Photo URL',
                          hintText: 'https://example.com/avatar.jpg',
                          helperText:
                              'Clear this field to show your initials instead.',
                          prefixIcon: Icon(Icons.image_outlined),
                        ),
                        validator: (value) {
                          final trimmed = (value ?? '').trim();
                          if (trimmed.isEmpty) return null;
                          final uri = Uri.tryParse(trimmed);
                          final valid = uri != null &&
                              (uri.scheme == 'http' || uri.scheme == 'https') &&
                              uri.host.isNotEmpty;
                          if (!valid) {
                            return 'Enter a valid http:// or https:// URL.';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving
                      ? null
                      : () => Navigator.of(dialogContext).pop(false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: isSaving
                      ? null
                      : () async {
                          if (!(formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          setDialogState(() {
                            isSaving = true;
                            dialogError = null;
                          });

                          try {
                            await widget.firestoreService.updateUserProfile(
                              uid: profile.uid,
                              name: nameController.text,
                              photoUrl: photoUrlController.text,
                              email: profile.email,
                            );
                            if (dialogContext.mounted) {
                              Navigator.of(dialogContext).pop(true);
                            }
                          } catch (_) {
                            setDialogState(() {
                              isSaving = false;
                              dialogError =
                                  'Unable to update profile. Check your internet connection.';
                            });
                          }
                        },
                  child: isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );

    nameController.dispose();
    photoUrlController.dispose();

    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated.')),
      );
    }
  }

  Future<void> _signOut() async {
    if (_isSigningOut) return;
    setState(() => _isSigningOut = true);
    try {
      await widget.authService.signOut();
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSigningOut = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to sign out. Please try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile & Settings'),
      ),
      body: StreamBuilder<UserProfile?>(
        stream:
            widget.firestoreService.watchUserProfile(widget.currentUser.uid),
        builder: (context, snapshot) {
          final fallbackProfile = UserProfile(
            uid: widget.currentUser.uid,
            name: widget.currentUser.displayName,
            email: widget.currentUser.email,
            photoUrl: widget.currentUser.photoUrl,
          );
          final profile = snapshot.data ?? fallbackProfile;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (snapshot.hasError) ...[
                const ErrorBanner(
                  message:
                      'Could not sync Firestore profile right now. Showing cached account details.',
                ),
                const SizedBox(height: 12),
              ],
              Card(
                elevation: 0,
                color: colorScheme.surfaceContainerLow,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(color: colorScheme.outlineVariant),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      UserAvatar(
                        photoUrl: profile.photoUrl,
                        initials: profile.initials,
                        radius: 44,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        profile.name.isNotEmpty ? profile.name : 'Student',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        profile.email,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      if (profile.createdAt != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Joined ${_memberSinceFormat.format(profile.createdAt!.toLocal())}',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.tonalIcon(
                          onPressed: () => _showEditProfileDialog(profile),
                          icon: const Icon(Icons.edit_outlined),
                          label: const Text('Edit Name & Photo URL'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                elevation: 0,
                color: colorScheme.surfaceContainerLow,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: BorderSide(color: colorScheme.outlineVariant),
                ),
                child: ListenableBuilder(
                  listenable: widget.preferencesService,
                  builder: (context, _) {
                    final isDark = widget.preferencesService.isDarkMode;
                    return SwitchListTile(
                      secondary: Icon(
                        isDark
                            ? Icons.dark_mode_rounded
                            : Icons.light_mode_rounded,
                      ),
                      title: const Text('Dark Mode'),
                      subtitle: const Text(
                        'Saved locally and restored on app restart',
                      ),
                      value: isDark,
                      onChanged: (value) {
                        widget.preferencesService.setDarkMode(value);
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _isSigningOut ? null : _signOut,
                style: OutlinedButton.styleFrom(
                  foregroundColor: colorScheme.error,
                  side: BorderSide(color: colorScheme.error),
                ),
                icon: _isSigningOut
                    ? SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colorScheme.error,
                        ),
                      )
                    : const Icon(Icons.logout_rounded),
                label: Text(_isSigningOut ? 'Signing Out...' : 'Sign Out'),
              ),
            ],
          );
        },
      ),
    );
  }
}
