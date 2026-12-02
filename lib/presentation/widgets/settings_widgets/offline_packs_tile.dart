import 'package:depi_final_project/presentation/utils/app_styles.dart';
import 'package:depi_final_project/presentation/widgets/settings_widgets/settings_group.dart';
import 'package:depi_final_project/presentation/widgets/settings_widgets/settings_tile.dart';
import 'package:flutter/material.dart';

class OfflinePacksTile extends StatelessWidget {
  final List<String> packs;
  final int? sizeInMb;
  final VoidCallback? onManage;
  final bool isLoading;
  final bool hasError;

  const OfflinePacksTile({
    super.key,
    required this.packs,
    this.sizeInMb,
    this.onManage,
    this.isLoading = false,
    this.hasError = false,
  });

  @override
  Widget build(BuildContext context) {
    final subtitle = isLoading
        ? 'Checking downloaded packs...'
        : hasError
        ? 'Could not check packs. Tap Manage to retry.'
        : packs.isEmpty
        ? 'No packs downloaded'
        : sizeInMb == null
        ? packs.join(', ')
        : '${packs.join(', ')} \u2022 $sizeInMb MB';

    return SettingsGroup(
      filled: true,
      children: [
        SettingsTile(
          icon: Icons.download_for_offline_outlined,
          title: 'Downloaded Offline Packs',
          subtitle: subtitle,
          onTap: onManage,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Manage', style: AppStyles.blackInterSemiBoldDarkBlue12),
              const Icon(Icons.chevron_right, size: 16),
            ],
          ),
        ),
      ],
    );
  }
}
