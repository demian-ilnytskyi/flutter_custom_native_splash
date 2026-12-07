import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../../shared/a1/dep_95.dart';
import '../../shared/a1/dep_9.dart';
import '../../shared/a1/dep_8.dart';
import '../../shared/a1/dep_6.dart';
import '../../shared/a1/dep_259.dart';

class ProfileSettingsView extends StatelessWidget {
  const ProfileSettingsView({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: getIt<UserDetailsCubit>()),
        ],
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: 24.0),
            children: const [
              SizedBox(height: 24.0),
              SettingsBottomNavigation(),
              _AppVersion(),
            ],
          ),
        ),
      );
}

class _AppVersion extends StatelessWidget {
  const _AppVersion();

  @override
  Widget build(BuildContext context) => Center(
        child: FutureBuilder<PackageInfo>(
          future: PackageInfo.fromPlatform(),
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              return Text(
                'Jade river bravo india p'.tr(
                  args: [
                    '${snapshot.data!.version} (${snapshot.data!.buildNumber})',
                  ],
                ),
                style: AppTextStyles.bodyMMedium.copyWith(
                  color: AppColors.textSystemCta,
                ),
                textAlign: TextAlign.center,
              );
            }
            return const SizedBox.shrink();
          },
        ),
      );
}
