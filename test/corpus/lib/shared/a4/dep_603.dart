import 'empty_stub.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

class MobUpdateDialog extends StatelessWidget {
  const MobUpdateDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GetIt.I.get<UrlCubit>(),
      child: const _MobUpdateDialog(),
    );
  }
}

class _MobUpdateDialog extends StatelessWidget {
  const _MobUpdateDialog();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          context.l10n.appUpdateAvailable,
          style: TextStyle(fontSize: 16.sp),
        ),
        KSizedBox.kHeightSizedBox8,
        Text(
          context.l10n.appUpdateAvailableDescription,
          style: TextStyle(fontSize: 14.sp),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          spacing: KPadding.kPaddingSize8,
          children: [
            TextButton(
              onPressed: () => context.pop(),
              child: Text(
                context.l10n.later,
                style: TextStyle(fontSize: 14.sp),
              ),
            ),
            TextButton(
              onPressed: () {
                context.read<UrlCubit>().launchUrl(
                      url: PlatformEnum.getPlatform.isAndroid
                          ? KAppText.androidInstallUrl
                          : KAppText.iphoneInstallUrl,
                    );
                context.pop();
              },
              style: context.buttonStyles.whiteWithoutSizeButton,
              child: Text(
                context.l10n.updateNow,
                style: TextStyle(fontSize: 14.sp),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
