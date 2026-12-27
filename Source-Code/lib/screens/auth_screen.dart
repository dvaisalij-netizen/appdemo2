import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _isLogin = true;
  bool _loading = false;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _switchMode(bool login) {
    if (_loading) return;
    setState(() {
      _isLogin = login;
      _error = null;
    });
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    final controller = AppControllerScope.of(context);
    try {
      if (_isLogin) {
        await controller.signIn(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
      } else {
        await controller.signUp(
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = friendlyError(e);
      });
    }
  }

  Future<void> _forgotPassword() async {
    final emailController =
        TextEditingController(text: _emailController.text.trim());
    final submitted = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(ctx.tr('resetEmailTitle')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(ctx.tr('resetEmailPrompt')),
            const SizedBox(height: 14),
            TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: ctx.tr('email'),
                prefixIcon: const Icon(Icons.mail_outline_rounded),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(ctx.tr('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(ctx.tr('resetPassword')),
          ),
        ],
      ),
    );
    if (submitted != true || !mounted) {
      emailController.dispose();
      return;
    }
    final email = emailController.text.trim();
    emailController.dispose();
    if (!isValidEmail(email)) {
      setState(() => _error = context.tr('invalidEmail'));
      return;
    }
    try {
      await AppControllerScope.of(context).sendPasswordReset(email);
      if (!mounted) return;
      showAppSnack(context, context.tr('resetEmailSent'));
    } catch (e) {
      if (!mounted) return;
      showAppSnack(context, friendlyError(e), isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: theme.brightness == Brightness.dark
                ? const [Color(0xFF0B1020), Color(0xFF151B2E)]
                : const [Color(0xFFEEF2FF), Color(0xFFF6F5FF)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const CostFlowLogo(size: 46),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.tr('appName'),
                              style: theme.textTheme.headlineMedium,
                            ),
                            Text(
                              context.tr('tagline'),
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 26),
                    AppCard(
                      padding: const EdgeInsets.all(20),
                      child: Form(
                        key: _formKey,
                        child: AutofillGroup(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                _isLogin
                                    ? context.tr('welcomeBack')
                                    : context.tr('createAccount'),
                                style: theme.textTheme.titleLarge,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _isLogin
                                    ? context.tr('authSubtitle')
                                    : context.tr('signUpSubtitle'),
                                style: theme.textTheme.bodySmall,
                              ),
                              const SizedBox(height: 16),
                              Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primary
                                      .withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: _ModeTab(
                                        label: context.tr('login'),
                                        selected: _isLogin,
                                        onTap: () => _switchMode(true),
                                      ),
                                    ),
                                    Expanded(
                                      child: _ModeTab(
                                        label: context.tr('signUp'),
                                        selected: !_isLogin,
                                        onTap: () => _switchMode(false),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 18),
                              if (!_isLogin) ...[
                                AppTextField(
                                  controller: _nameController,
                                  label: context.tr('name'),
                                  hint: context.tr('nameHint'),
                                  icon: Icons.person_outline_rounded,
                                  textInputAction: TextInputAction.next,
                                  autofillHints: const [AutofillHints.name],
                                  validator: (value) =>
                                      requiredValidator(context, value),
                                ),
                                const SizedBox(height: 12),
                              ],
                              AppTextField(
                                controller: _emailController,
                                label: context.tr('email'),
                                hint: context.tr('emailHint'),
                                icon: Icons.mail_outline_rounded,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                autofillHints: const [AutofillHints.email],
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return context.tr('requiredField');
                                  }
                                  if (!isValidEmail(value)) {
                                    return context.tr('invalidEmail');
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 12),
                              AppTextField(
                                controller: _passwordController,
                                label: context.tr('password'),
                                hint: context.tr('passwordHint'),
                                icon: Icons.lock_outline_rounded,
                                obscureText: _obscurePassword,
                                textInputAction: _isLogin
                                    ? TextInputAction.done
                                    : TextInputAction.next,
                                autofillHints: [
                                  _isLogin
                                      ? AutofillHints.password
                                      : AutofillHints.newPassword,
                                ],
                                suffixIcon: IconButton(
                                  onPressed: () => setState(
                                    () => _obscurePassword = !_obscurePassword,
                                  ),
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return context.tr('requiredField');
                                  }
                                  if (value.length < 6) {
                                    return context.tr('passwordTooShort');
                                  }
                                  return null;
                                },
                              ),
                              if (!_isLogin) ...[
                                const SizedBox(height: 12),
                                AppTextField(
                                  controller: _confirmController,
                                  label: context.tr('confirmPassword'),
                                  icon: Icons.lock_reset_rounded,
                                  obscureText: _obscureConfirm,
                                  textInputAction: TextInputAction.done,
                                  suffixIcon: IconButton(
                                    onPressed: () => setState(
                                      () => _obscureConfirm = !_obscureConfirm,
                                    ),
                                    icon: Icon(
                                      _obscureConfirm
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                    ),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return context.tr('requiredField');
                                    }
                                    if (value != _passwordController.text) {
                                      return context.tr('passwordsDoNotMatch');
                                    }
                                    return null;
                                  },
                                ),
                              ],
                              if (_isLogin) ...[
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton(
                                    onPressed:
                                        _loading ? null : _forgotPassword,
                                    child: Text(
                                      context.tr('forgotPassword'),
                                    ),
                                  ),
                                ),
                              ] else
                                const SizedBox(height: 12),
                              if (_error != null) ...[
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: AppColors.danger
                                        .withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.error_outline_rounded,
                                        color: AppColors.danger,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          _error!,
                                          style: const TextStyle(
                                            color: AppColors.danger,
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 12),
                              ],
                              PrimaryGradientButton(
                                label: _loading
                                    ? context.tr(
                                        _isLogin
                                            ? 'loggingIn'
                                            : 'creatingAccount',
                                      )
                                    : context.tr(
                                        _isLogin ? 'loginBtn' : 'signUpBtn',
                                      ),
                                onPressed: _submit,
                                loading: _loading,
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    _isLogin
                                        ? context.tr('noAccount')
                                        : context.tr('haveAccount'),
                                    style: theme.textTheme.bodySmall,
                                  ),
                                  TextButton(
                                    onPressed: _loading
                                        ? null
                                        : () => _switchMode(!_isLogin),
                                    child: Text(
                                      context.tr(
                                        _isLogin ? 'signUp' : 'login',
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      context.tr('sampleDataNote'),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall,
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

class _ModeTab extends StatelessWidget {
  const _ModeTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          color: selected ? theme.colorScheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 13.5,
            color: selected
                ? Colors.white
                : theme.textTheme.bodyMedium?.color,
          ),
        ),
      ),
    );
  }
}
