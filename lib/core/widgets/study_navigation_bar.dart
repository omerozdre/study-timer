import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../theme/app_colors.dart';

class StudyNavigationBar extends StatelessWidget {
  const StudyNavigationBar({
    super.key,
    required this.index,
    required this.onSelect,
  });

  final int index;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final destinations = [
      (icon: Icons.home_rounded, label: l10n.homeTab),
      (icon: Icons.history_rounded, label: l10n.historyTab),
      (icon: Icons.settings_rounded, label: l10n.settingsTab),
    ];
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Align(
        alignment: Alignment.bottomCenter,
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Material(
            color: colors.surfaceContainer,
            clipBehavior: Clip.antiAlias,
            shape: StadiumBorder(
              side: BorderSide(color: colors.outlineVariant),
            ),
            child: Padding(
              padding: const EdgeInsets.all(5),
              child: Row(
                children: [
                  for (var i = 0; i < destinations.length; i++)
                    Expanded(
                      child: Semantics(
                        button: true,
                        selected: index == i,
                        child: Material(
                          color: index == i
                              ? AppColors.focus
                              : Colors.transparent,
                          shape: const StadiumBorder(),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () => onSelect(i),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    destinations[i].icon,
                                    size: 19,
                                    color: index == i
                                        ? AppColors.onFocus
                                        : colors.onSurfaceVariant,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    destinations[i].label,
                                    textAlign: TextAlign.center,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: index == i
                                              ? AppColors.onFocus
                                              : colors.onSurfaceVariant,
                                          fontWeight: index == i
                                              ? FontWeight.w700
                                              : FontWeight.normal,
                                        ),
                                  ),
                                ],
                              ),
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
    );
  }
}
