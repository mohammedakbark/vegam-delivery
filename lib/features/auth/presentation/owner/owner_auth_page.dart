import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vegham_delivery/app/router/routes.dart';
import 'package:vegham_delivery/core/design_system/design_system.dart';
import 'package:vegham_delivery/core/utils/mutation_listener.dart';
import 'package:vegham_delivery/core/utils/validators.dart';
import 'package:vegham_delivery/features/auth/domain/app_user.dart';
import 'package:vegham_delivery/features/auth/presentation/shared/auth_providers.dart';

enum OwnerAuthMode { signIn, signUp }

/// Shop owner sign-in / sign-up: green hero + white sheet with the form.
/// After success the router moves the owner to registration / status / home.
class OwnerAuthPage extends ConsumerStatefulWidget {
  const OwnerAuthPage({required this.mode, super.key});

  final OwnerAuthMode mode;

  @override
  ConsumerState<OwnerAuthPage> createState() => _OwnerAuthPageState();
}

class _OwnerAuthPageState extends ConsumerState<OwnerAuthPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  bool get _isSignUp => widget.mode == OwnerAuthMode.signUp;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final controller = ref.read(authControllerProvider.notifier);
    final ok = _isSignUp
        ? await controller.signUp(email: _email.text, password: _password.text)
        : await controller.signIn(email: _email.text, password: _password.text, requiredRole: UserRole.shopOwner);
    if (ok) TextInput.finishAutofillContext();
  }

  @override
  Widget build(BuildContext context) {
    listenForMutationErrors(ref, context, authControllerProvider);
    final isLoading = ref.watch(authControllerProvider).isLoading;

    return Scaffold(
      backgroundColor: AppColors.greenDeep,
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppColors.brandGradient),
        child: SafeArea(
          bottom: false,
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.xxl,
                          AppSpacing.xxxl,
                          AppSpacing.xxl,
                          AppSpacing.xxxl,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const BrandLogo(size: 48),
                            Gaps.v24,
                            Text(
                              _isSignUp ? 'Start selling\nwith Vegham' : 'Welcome back\nto Vegham Shop',
                              style: AppTypography.display.copyWith(color: AppColors.onDark, fontSize: 32),
                            ),
                            Gaps.v12,
                            Text(
                              _isSignUp
                                  ? 'Create your account, register your shop and go live once approved.'
                                  : 'Manage your shop and products on the go.',
                              style: AppTypography.body.copyWith(color: AppColors.onDarkMuted),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Container(
                          decoration: const BoxDecoration(color: AppColors.surface, borderRadius: AppRadii.sheetTop),
                          padding: EdgeInsets.fromLTRB(
                            AppSpacing.xxl,
                            AppSpacing.xxxl,
                            AppSpacing.xxl,
                            AppSpacing.xxl + MediaQuery.paddingOf(context).bottom,
                          ),
                          child: AutofillGroup(
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(_isSignUp ? 'Create account' : 'Sign in', style: AppTypography.title),
                                  Gaps.v24,
                                  AppTextField(
                                    label: 'Email',
                                    controller: _email,
                                    hint: 'you@example.com',
                                    prefixIcon: Icons.mail_outline_rounded,
                                    keyboardType: TextInputType.emailAddress,
                                    textInputAction: TextInputAction.next,
                                    autofillHints: const [AutofillHints.email],
                                    validator: Validators.email,
                                  ),
                                  Gaps.v16,
                                  AppTextField(
                                    label: 'Password',
                                    controller: _password,
                                    prefixIcon: Icons.lock_outline_rounded,
                                    obscure: true,
                                    helper: _isSignUp ? 'At least 8 characters with letters and numbers' : null,
                                    textInputAction: _isSignUp ? TextInputAction.next : TextInputAction.done,
                                    autofillHints: [
                                      if (_isSignUp) AutofillHints.newPassword else AutofillHints.password,
                                    ],
                                    validator: _isSignUp ? Validators.newPassword : Validators.password,
                                    onSubmitted: _isSignUp ? null : (_) => _submit(),
                                  ),
                                  if (_isSignUp) ...[
                                    Gaps.v16,
                                    AppTextField(
                                      label: 'Confirm password',
                                      controller: _confirm,
                                      prefixIcon: Icons.lock_outline_rounded,
                                      obscure: true,
                                      textInputAction: TextInputAction.done,
                                      validator: (v) => v != _password.text ? 'Passwords do not match' : null,
                                      onSubmitted: (_) => _submit(),
                                    ),
                                  ],
                                  Gaps.v32,
                                  AppButton(
                                    label: _isSignUp ? 'Create account' : 'Sign in',
                                    size: AppButtonSize.large,
                                    expand: true,
                                    isLoading: isLoading,
                                    onPressed: _submit,
                                  ),
                                  const Spacer(),
                                  Gaps.v16,
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        _isSignUp ? 'Already have an account?' : 'New to Vegham?',
                                        style: AppTypography.label,
                                      ),
                                      TextButton(
                                        onPressed: isLoading
                                            ? null
                                            : () => context.go(_isSignUp ? ShopRoutes.login : ShopRoutes.signup),
                                        child: Text(_isSignUp ? 'Sign in' : 'Create account'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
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
      ),
    );
  }
}
