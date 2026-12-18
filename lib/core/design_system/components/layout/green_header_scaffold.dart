import 'package:flutter/material.dart';
import 'package:vegham_delivery/core/design_system/components/buttons/app_icon_button.dart';
import 'package:vegham_delivery/core/design_system/components/media/brand_logo.dart';
import 'package:vegham_delivery/core/design_system/tokens/tokens.dart';

/// Mobile page frame from the reference: green gradient header (logo, app
/// title, actions) over a rounded light sheet holding the page.
class GreenHeaderScaffold extends StatelessWidget {
  const GreenHeaderScaffold({
    required this.body,
    super.key,
    this.appTitle = 'Vegham Shop',
    this.headerActions = const [],
    this.pageTitle,
    this.pageSubtitle,
    this.pageAction,
    this.onBack,
    this.bottomNavigationBar,
    this.floatingActionButton,
  });

  final Widget body;
  final String appTitle;
  final List<Widget> headerActions;

  /// Large title at the top of the sheet (e.g. "Products").
  final String? pageTitle;
  final String? pageSubtitle;

  /// Top-right of the sheet (e.g. a black "+ Add product" pill).
  final Widget? pageAction;

  /// Shows a back button instead of the logo.
  final VoidCallback? onBack;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.greenDeep,
      bottomNavigationBar: bottomNavigationBar,
      floatingActionButton: floatingActionButton,
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppColors.brandGradient),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.md, AppSpacing.lg, AppSpacing.lg),
                child: Row(
                  children: [
                    if (onBack != null)
                      AppIconButton(
                        icon: Icons.arrow_back_rounded,
                        tooltip: 'Back',
                        variant: AppIconButtonVariant.onDark,
                        onPressed: onBack,
                      )
                    else
                      const BrandLogo(size: 30),
                    Gaps.h12,
                    Expanded(
                      child: Text(
                        appTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.headline.copyWith(color: AppColors.onDark),
                      ),
                    ),
                    for (final action in headerActions) ...[Gaps.h8, action],
                  ],
                ),
              ),
              Expanded(
                child: Container(
                  width: double.infinity,
                  clipBehavior: Clip.antiAlias,
                  decoration: const BoxDecoration(color: AppColors.surfaceMuted, borderRadius: AppRadii.sheetTop),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (pageTitle != null)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.xl,
                            AppSpacing.xxl,
                            AppSpacing.xl,
                            AppSpacing.sm,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(pageTitle!, style: AppTypography.title.copyWith(fontSize: 22)),
                                    if (pageSubtitle != null) ...[
                                      Gaps.v4,
                                      Text(pageSubtitle!, style: AppTypography.label),
                                    ],
                                  ],
                                ),
                              ),
                              ?pageAction,
                            ],
                          ),
                        ),
                      Expanded(child: body),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
