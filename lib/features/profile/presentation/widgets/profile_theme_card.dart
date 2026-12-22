import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_theme.dart';
import '../../../../core/ui/app_typography.dart';
import '../../../../core/ui/theme_cubit.dart';
import '../../../../core/ui/widgets/section_card.dart';

class ProfileThemeCard extends StatelessWidget {
  const ProfileThemeCard({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeCubit cubit = context.read<ThemeCubit>();
    final ThemeData theme = Theme.of(context);

    return BlocBuilder<ThemeCubit, ThemeMode>(
      builder: (BuildContext context, ThemeMode mode) {
        return SectionCard(
          title: 'Tampilan',
          subtitle: 'Pilih tema MediSense di perangkat ini.',
          child: Row(
            children: <Widget>[
              for (final (ThemeMode value, String label, IconData icon)
                  in <(ThemeMode, String, IconData)>[
                    (
                      ThemeMode.system,
                      'Sistem',
                      Icons.brightness_auto_outlined,
                    ),
                    (ThemeMode.light, 'Terang', Icons.light_mode_outlined),
                    (ThemeMode.dark, 'Gelap', Icons.dark_mode_outlined),
                  ])
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: value == ThemeMode.dark ? 0 : 8,
                    ),
                    child: InkWell(
                      onTap: () => cubit.setMode(value),
                      borderRadius: BorderRadius.circular(14),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 8,
                        ),
                        decoration: BoxDecoration(
                          color: mode == value
                              ? theme.colorScheme.primaryContainer
                              : AppColors.subtleSurface(theme.brightness),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: mode == value
                                ? theme.colorScheme.primary
                                : Colors.transparent,
                            width: 1.2,
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              icon,
                              size: 20,
                              color: mode == value
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              label,
                              style: context.typography.badge.copyWith(
                                color: mode == value
                                    ? theme.colorScheme.onPrimaryContainer
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
