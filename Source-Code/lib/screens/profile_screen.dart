import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _busy = false;

  Future<void> _editProfile() async {
    final updated = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _EditProfileSheet(),
    );
    if (updated == true && mounted) {
      showAppSnack(context, context.tr('profileUpdated'));
    }
  }

  Future<void> _sendResetEmail() async {
    final controller = AppControllerScope.of(context);
    try {
      await controller.sendPasswordReset(controller.userEmail);
      if (!mounted) return;
      showAppSnack(context, context.tr('resetEmailSent'));
    } catch (e) {
      if (!mounted) return;
      showAppSnack(context, friendlyError(e), isError: true);
    }
  }

  Future<void> _changePassword() async {
    final changed = await showDialog<bool>(
      context: context,
      builder: (_) => const _ChangePasswordDialog(),
    );
    if (changed == true && mounted) {
      showAppSnack(context, context.tr('passwordChanged'));
    }
  }

  Future<void> _clearData() async {
    final confirmed = await showConfirmDialog(
      context,
      title: context.tr('clearAllData'),
      message: context.tr('clearDataConfirm'),
    );
    if (!confirmed || !mounted) return;
    setState(() => _busy = true);
    try {
      await AppControllerScope.of(context).clearAllData();
      if (!mounted) return;
      showAppSnack(context, context.tr('dataCleared'));
    } catch (e) {
      if (!mounted) return;
      showAppSnack(context, friendlyError(e), isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _deleteAccount() async {
    final confirmed = await showConfirmDialog(
      context,
      title: context.tr('deleteAccountTitle'),
      message: context.tr('deleteAccountMessage'),
    );
    if (!confirmed || !mounted) return;
    setState(() => _busy = true);
    try {
      await AppControllerScope.of(context).deleteAccount();
      if (mounted) {
        showAppSnack(context, context.tr('accountDeleted'));
      }
    } catch (e) {
      if (!mounted) return;
      showAppSnack(context, friendlyError(e), isError: true);
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppControllerScope.of(context);
    final theme = Theme.of(context);
    final isCloud = controller.isCloud;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        Text(
          context.tr('profileTitle'),
          style: theme.textTheme.headlineMedium,
        ),
        const SizedBox(height: 14),
        AppCard(
          child: Column(
            children: [
              AppAvatar(index: controller.data.avatarIndex, size: 84),
              const SizedBox(height: 12),
              Text(
                controller.userName,
                style: theme.textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 2),
              Text(
                controller.userEmail,
                style: theme.textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              BadgePill(
                label: context.tr(isCloud ? 'cloudConnected' : 'offlineMode'),
                color: isCloud ? AppColors.success : AppColors.warning,
                icon: isCloud
                    ? Icons.cloud_done_rounded
                    : Icons.phone_android_rounded,
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _busy ? null : _editProfile,
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: Text(context.tr('editProfile')),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        SectionHeader(
          title: context.tr('account'),
          icon: Icons.manage_accounts_rounded,
        ),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Column(
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.mail_outline_rounded),
                title: Text(context.tr('accountEmail')),
                subtitle: Text(controller.userEmail),
              ),
              const Divider(height: 1),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.lock_reset_rounded),
                title: Text(context.tr('resetPassword')),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: _sendResetEmail,
              ),
              const Divider(height: 1),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.password_rounded),
                title: Text(context.tr('changePassword')),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: _changePassword,
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        SectionHeader(
          title: context.tr('preferences'),
          icon: Icons.tune_rounded,
        ),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Column(
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                secondary: Icon(
                  controller.isDarkMode
                      ? Icons.dark_mode_rounded
                      : Icons.light_mode_rounded,
                  color: AppColors.primary,
                ),
                title: Text(context.tr('theme')),
                subtitle: Text(
                  context.tr(controller.isDarkMode ? 'darkMode' : 'lightMode'),
                ),
                value: controller.isDarkMode,
                onChanged: (value) => controller.toggleDarkMode(value),
              ),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    const Icon(Icons.translate_rounded, color: AppColors.primary),
                    const SizedBox(width: 12),
                    Text(
                      context.tr('language'),
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    ChoiceChip(
                      label: Text(context.tr('english')),
                      selected: controller.languageCode == 'en',
                      onSelected: (_) => controller.setLanguage('en'),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: Text(context.tr('tamil')),
                      selected: controller.languageCode == 'ta',
                      onSelected: (_) => controller.setLanguage('ta'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        SectionHeader(
          title: context.tr('dataManagement'),
          icon: Icons.storage_rounded,
        ),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Column(
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.cleaning_services_outlined),
                title: Text(context.tr('clearAllData')),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: _busy ? null : _clearData,
              ),
              const Divider(height: 1),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.delete_forever_rounded,
                  color: AppColors.danger,
                ),
                title: Text(
                  context.tr('deleteAccount'),
                  style: const TextStyle(color: AppColors.danger),
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: _busy ? null : _deleteAccount,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        AppCard(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                isCloud ? Icons.cloud_done_rounded : Icons.offline_bolt_rounded,
                color: isCloud ? AppColors.success : AppColors.warning,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr(isCloud ? 'cloudConnected' : 'offlineMode'),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      context.tr(
                        isCloud ? 'cloudConnectedDesc' : 'offlineModeDesc',
                      ),
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        PrimaryGradientButton(
          label: context.tr('logout'),
          icon: Icons.logout_rounded,
          onPressed: _busy
              ? null
              : () async {
                  await AppControllerScope.of(context).signOut();
                },
        ),
        const SizedBox(height: 20),
        AppCard(
          child: Column(
            children: [
              Row(
                children: [
                  const CostFlowLogo(size: 42),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr('about'),
                        style: theme.textTheme.titleMedium,
                      ),
                      Text(
                        context.tr('version'),
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                context.tr('aboutDesc'),
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet();

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  late final TextEditingController _nameController;
  late int _avatarIndex;
  bool _initialized = false;
  bool _saving = false;
  String? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      final controller = AppControllerScope.of(context);
      _nameController = TextEditingController(text: controller.userName);
      _avatarIndex = controller.data.avatarIndex;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_nameController.text.trim().isEmpty) {
      setState(() => _error = context.tr('requiredField'));
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final controller = AppControllerScope.of(context);
      await controller.updateProfileName(_nameController.text.trim());
      await controller.setAvatarIndex(_avatarIndex);
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = friendlyError(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(20, 14, 20, 20 + bottomInset),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.dividerColor,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                context.tr('editProfile'),
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 14),
              Center(
                child: AppAvatar(index: _avatarIndex, size: 76),
              ),
              const SizedBox(height: 10),
              Text(
                context.tr('chooseAvatar'),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (var i = 0; i < AppColors.avatarColors.length; i++)
                    GestureDetector(
                      onTap: () => setState(() => _avatarIndex = i),
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _avatarIndex == i
                                ? AppColors.primary
                                : Colors.transparent,
                            width: 2.5,
                          ),
                        ),
                        child: AppAvatar(index: i, size: 46),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _nameController,
                label: context.tr('name'),
                icon: Icons.person_outline_rounded,
                validator: (v) => requiredValidator(context, v),
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(
                  _error!,
                  style: const TextStyle(color: AppColors.danger),
                ),
              ],
              const SizedBox(height: 16),
              PrimaryGradientButton(
                label: context.tr('saveChanges'),
                onPressed: _save,
                loading: _saving,
                icon: Icons.check_rounded,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChangePasswordDialog extends StatefulWidget {
  const _ChangePasswordDialog();

  @override
  State<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  final _current = TextEditingController();
  final _newPass = TextEditingController();
  final _confirm = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _current.dispose();
    _newPass.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_current.text.isEmpty ||
        _newPass.text.isEmpty ||
        _confirm.text.isEmpty) {
      setState(() => _error = context.tr('fillAllFields'));
      return;
    }
    if (_newPass.text.length < 6) {
      setState(() => _error = context.tr('passwordTooShort'));
      return;
    }
    if (_newPass.text != _confirm.text) {
      setState(() => _error = context.tr('passwordsDoNotMatch'));
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await AppControllerScope.of(context).changePassword(
        currentPassword: _current.text,
        newPassword: _newPass.text,
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = friendlyError(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(context.tr('changePassword')),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppTextField(
              controller: _current,
              label: context.tr('currentPassword'),
              obscureText: true,
              icon: Icons.lock_outline_rounded,
            ),
            const SizedBox(height: 10),
            AppTextField(
              controller: _newPass,
              label: context.tr('newPassword'),
              obscureText: true,
              icon: Icons.lock_reset_rounded,
            ),
            const SizedBox(height: 10),
            AppTextField(
              controller: _confirm,
              label: context.tr('confirmPassword'),
              obscureText: true,
              icon: Icons.verified_user_outlined,
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: const TextStyle(color: AppColors.danger, fontSize: 12),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(false),
          child: Text(context.tr('cancel')),
        ),
        FilledButton(
          onPressed: _saving ? null : _submit,
          child: _saving
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(context.tr('update')),
        ),
      ],
    );
  }
}
