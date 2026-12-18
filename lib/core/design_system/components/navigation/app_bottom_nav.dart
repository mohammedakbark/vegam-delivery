import 'package:flutter/material.dart';
import 'package:vegham_delivery/core/design_system/tokens/tokens.dart';

class AppBottomNavItem {
  const AppBottomNavItem({required this.label, required this.icon, required this.selectedIcon});

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

/// White bottom bar; the selected item turns ink and filled (reference style).
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({required this.items, required this.currentIndex, required this.onTap, super.key});

  final List<AppBottomNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: i == currentIndex,
                    label: items[i].label,
                    excludeSemantics: true,
                    child: InkResponse(
                      onTap: () => onTap(i),
                      radius: 36,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            i == currentIndex ? items[i].selectedIcon : items[i].icon,
                            color: i == currentIndex ? AppColors.ink : AppColors.textTertiary,
                            size: 24,
                          ),
                          Gaps.v4,
                          Text(
                            items[i].label,
                            style: AppTypography.caption.copyWith(
                              color: i == currentIndex ? AppColors.ink : AppColors.textTertiary,
                              fontWeight: i == currentIndex ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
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
