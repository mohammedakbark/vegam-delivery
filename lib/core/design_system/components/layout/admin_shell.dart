import 'package:flutter/material.dart';
import 'package:vegham_delivery/core/design_system/components/layout/responsive.dart';
import 'package:vegham_delivery/core/design_system/components/media/app_avatar.dart';
import 'package:vegham_delivery/core/design_system/components/media/brand_logo.dart';
import 'package:vegham_delivery/core/design_system/tokens/tokens.dart';

class AdminNavItem {
  const AdminNavItem({required this.label, required this.icon, required this.selectedIcon, this.badge});

  final String label;
  final IconData icon;
  final IconData selectedIcon;

  /// Optional count bubble (e.g. pending approvals).
  final int? badge;
}

/// Admin frame: green gradient sidebar + content on the sage canvas.
/// Collapses to an app bar + drawer below [Breakpoints.medium].
class AdminShell extends StatelessWidget {
  const AdminShell({
    required this.items,
    required this.selectedIndex,
    required this.onSelect,
    required this.child,
    required this.userEmail,
    required this.onSignOut,
    super.key,
  });

  final List<AdminNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final Widget child;
  final String userEmail;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    if (context.isMediumOrWider) {
      return Scaffold(
        body: Row(
          children: [
            SizedBox(width: 264, child: _Sidebar(shell: this)),
            Expanded(child: child),
          ],
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const DecoratedBox(decoration: BoxDecoration(gradient: AppColors.brandGradient)),
        title: Text(items[selectedIndex].label),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.lg),
            child: AppAvatar(name: userEmail, size: 32, onDark: true),
          ),
        ],
      ),
      drawer: Drawer(
        width: 280,
        shape: const RoundedRectangleBorder(),
        child: _Sidebar(shell: this, closeOnSelect: true),
      ),
      body: child,
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.shell, this.closeOnSelect = false});

  final AdminShell shell;
  final bool closeOnSelect;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppColors.brandGradient),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xxl, AppSpacing.lg, AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                child: BrandLogo(size: 34, showWordmark: true, subtitle: 'Admin Console'),
              ),
              Gaps.v32,
              for (var i = 0; i < shell.items.length; i++) ...[
                _NavTile(
                  item: shell.items[i],
                  selected: i == shell.selectedIndex,
                  onTap: () {
                    if (closeOnSelect) Navigator.of(context).pop();
                    shell.onSelect(i);
                  },
                ),
                Gaps.v4,
              ],
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: const BoxDecoration(color: Color(0x1FFFFFFF), borderRadius: AppRadii.lgAll),
                child: Row(
                  children: [
                    AppAvatar(name: shell.userEmail, onDark: true),
                    Gaps.h12,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            shell.userEmail,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.label.copyWith(color: AppColors.onDark, fontWeight: FontWeight.w600),
                          ),
                          Text('Administrator', style: AppTypography.caption.copyWith(color: AppColors.onDarkMuted)),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Sign out',
                      onPressed: shell.onSignOut,
                      icon: const Icon(Icons.logout_rounded, color: AppColors.onDark, size: 20),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({required this.item, required this.selected, required this.onTap});

  final AdminNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? AppColors.greenDeep : AppColors.onDark;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.surface : Colors.transparent,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          hoverColor: const Color(0x14FFFFFF),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
            child: Row(
              children: [
                Icon(selected ? item.selectedIcon : item.icon, color: fg, size: 20),
                Gaps.h12,
                Expanded(
                  child: Text(
                    item.label,
                    style: AppTypography.bodyStrong.copyWith(color: fg, fontSize: 14),
                  ),
                ),
                if (item.badge != null && item.badge! > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: const BoxDecoration(color: AppColors.warning, borderRadius: AppRadii.pillAll),
                    child: Text(
                      '${item.badge}',
                      style: AppTypography.caption.copyWith(color: AppColors.onDark, fontWeight: FontWeight.w700),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
