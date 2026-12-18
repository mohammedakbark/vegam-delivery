import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vegham_delivery/core/design_system/design_system.dart';
import 'package:vegham_delivery/core/utils/mutation_listener.dart';
import 'package:vegham_delivery/core/utils/validators.dart';
import 'package:vegham_delivery/features/auth/domain/app_user.dart';
import 'package:vegham_delivery/features/auth/presentation/shared/auth_providers.dart';

/// Admin sign-in. Split layout on wide screens (brand panel + form).
/// Navigation after sign-in is handled by the router's auth redirect.
class AdminLoginPage extends ConsumerStatefulWidget {
  const AdminLoginPage({super.key});

  @override
  ConsumerState<AdminLoginPage> createState() => _AdminLoginPageState();
}

class _AdminLoginPageState extends ConsumerState<AdminLoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await ref
        .read(authControllerProvider.notifier)
        .signIn(email: _email.text, password: _password.text, requiredRole: UserRole.admin);
    if (ok) TextInput.finishAutofillContext();
  }

  @override
  Widget build(BuildContext context) {
    listenForMutationErrors(ref, context, authControllerProvider);
    final isLoading = ref.watch(authControllerProvider).isLoading;

    final form = Center(
      child: SingleChildScrollView(
        padding: AppSpacing.page,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: AppCard(
            elevated: true,
            padding: const EdgeInsets.all(AppSpacing.xxxl),
            child: AutofillGroup(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!context.isMediumOrWider) ...[
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: BrandLogo(size: 40, onDark: false, showWordmark: true, subtitle: 'Admin Console'),
                      ),
                      Gaps.v32,
                    ],
                    const Text('Welcome back', style: AppTypography.display),
                    Gaps.v8,
                    const Text('Sign in to manage shops, approvals and products.', style: AppTypography.label),
                    Gaps.v32,
                    AppTextField(
                      label: 'Email',
                      controller: _email,
                      hint: 'admin@vegham.test',
                      prefixIcon: Icons.mail_outline_rounded,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email, AutofillHints.username],
                      validator: Validators.email,
                    ),
                    Gaps.v16,
                    AppTextField(
                      label: 'Password',
                      controller: _password,
                      prefixIcon: Icons.lock_outline_rounded,
                      obscure: true,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.password],
                      validator: Validators.password,
                      onSubmitted: (_) => _submit(),
                    ),
                    Gaps.v32,
                    AppButton(
                      label: 'Sign in',
                      size: AppButtonSize.large,
                      expand: true,
                      isLoading: isLoading,
                      onPressed: _submit,
                    ),
                    Gaps.v16,
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.verified_user_outlined, size: 14, color: AppColors.textTertiary),
                        Gaps.h4,
                        Text('Admin access only', style: AppTypography.caption.copyWith(color: AppColors.textTertiary)),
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

    if (!context.isMediumOrWider) return Scaffold(body: form);
    return Scaffold(
      body: Row(
        children: [
          const Expanded(flex: 5, child: _BrandPanel()),
          Expanded(flex: 4, child: form),
        ],
      ),
    );
  }
}

class _BrandPanel extends StatelessWidget {
  const _BrandPanel();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppColors.brandGradient),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.huge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const BrandLogo(size: 40, showWordmark: true, subtitle: 'Admin Console'),
            const Spacer(),
            Text(
              'Every shop in your\ndelivery network,\nin one place.',
              style: AppTypography.display.copyWith(color: AppColors.onDark, fontSize: 40, height: 1.15),
            ),
            Gaps.v24,
            for (final (icon, text) in const [
              (Icons.insights_rounded, 'Live dashboard that updates as shops register'),
              (Icons.fact_check_outlined, 'Approve, reject and activate shops in a click'),
              (Icons.map_outlined, 'Filter by category and delivery zone 1–6'),
            ]) ...[
              Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: const Color(0x26FFFFFF),
                    child: Icon(icon, size: 16, color: AppColors.onDark),
                  ),
                  Gaps.h12,
                  Expanded(
                    child: Text(text, style: AppTypography.body.copyWith(color: AppColors.onDarkMuted)),
                  ),
                ],
              ),
              Gaps.v12,
            ],
            const Spacer(),
            Text(
              'Vegham Delivery · Prototype with sample data',
              style: AppTypography.caption.copyWith(color: AppColors.onDarkMuted),
            ),
          ],
        ),
      ),
    );
  }
}
