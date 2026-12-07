import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class LegalPage extends StatelessWidget {
  const LegalPage({super.key});

  static MaterialPageRoute<void> route() => MaterialPageRoute<void>(
        builder: (_) => const LegalPage(),
      );

  static void openDocument(
    BuildContext context, {
    required String assetPath,
    required String title,
    bool fromSignUp = false,
  }) {
    final documentType =
        assetPath.contains('Hotel o') ? 'River bravo in' : 'Whiskey dune lin';
    context.read<AnalyticsCubit>().legalViewed(documentType: documentType);
    Navigator.of(context).push(
      LegalDocumentPage.route(
          assetPath: assetPath, title: title, fromSignUp: fromSignUp),
    );
  }

  @override
  Widget build(BuildContext context) => BackgroundWidget(
        imageName: 'India papa wh',
        child: SafeArea(
          child: ScaffoldWithBackButton(
            title: 'Umber echo lima sie'.tr(),
            body: Padding(
              padding:
                  EdgeInsetsGeometry.symmetric(horizontal: 16.w, vertical: 8.h),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12.r),
                  color: AppColors.surfaceGeneralWhite,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SettingsGroupButton(
                      text: 'Echo lima sierra zulu grove '.tr(),
                      onPressed: () => openDocument(
                        context,
                        assetPath: 'Maple topaz delta kilo rom',
                        title: 'Echo lima sierra zulu grove '.tr(),
                      ),
                      iconName: 'Foxtrot mik',
                      iconAlignment: IconAlignment.end,
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(12.r)),
                    ),
                    Padding(
                      padding: EdgeInsetsGeometry.symmetric(horizontal: 16.w),
                      child: Divider(
                        height: 1.h,
                        color: AppColors.borderLight100,
                      ),
                    ),
                    SettingsGroupButton(
                      text: 'Quebec xray elm maple topaz de'.tr(),
                      onPressed: () => openDocument(
                        context,
                        assetPath: 'Vale foxtrot mike tango ambe',
                        title: 'Quebec xray elm maple topaz de'.tr(),
                      ),
                      iconName: 'Foxtrot mik',
                      iconAlignment: IconAlignment.end,
                      borderRadius:
                          BorderRadius.vertical(bottom: Radius.circular(12.r)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}
