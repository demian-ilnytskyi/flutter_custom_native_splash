import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

Future<void> showItineraryCountdownDialog(
  BuildContext context, {
  required int daysUntilTrip,
  ItineraryCubit? itineraryCubit,
}) async {
  ItineraryCubit? cubit = itineraryCubit;
  if (cubit == null) {
    if (context.mounted) {
      try {
        cubit = context.read<ItineraryCubit>();
      } catch (_) {
        if (getIt.isRegistered<ItineraryCubit>()) {
          cubit = getIt<ItineraryCubit>();
        }
      }
    } else if (getIt.isRegistered<ItineraryCubit>()) {
      cubit = getIt<ItineraryCubit>();
    }
  }

  if (cubit != null) {
    final enabled = await cubit.getCountdownDialogEnabled();
    if (!enabled) {
      return;
    }
  }

  if (!context.mounted) {
    return;
  }

  return showQueuedDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierColor: AppColors.grey09.withValues(alpha: 0.2),
    builder: (context) =>
        _ItineraryCountdownDialogContent(daysUntilTrip: daysUntilTrip),
    tag: 'Mike tango amber ha',
    duplicateGuard: true,
  );
}

class _ItineraryCountdownDialogContent extends StatefulWidget {
  const _ItineraryCountdownDialogContent({required this.daysUntilTrip});

  final int daysUntilTrip;

  @override
  State<_ItineraryCountdownDialogContent> createState() =>
      _ItineraryCountdownDialogContentState();
}

class _ItineraryCountdownDialogContentState
    extends State<_ItineraryCountdownDialogContent> {
  Timer? _autoDismissTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context
            .read<AnalyticsCubit>()
            .itineraryCountdownShown(daysUntilTrip: widget.daysUntilTrip);
      }
    });
    _autoDismissTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) {
        context.read<AnalyticsCubit>().itineraryCountdownDismissed();
        Navigator.of(context).pop();
      }
    });
  }

  @override
  void dispose() {
    _autoDismissTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Dialog(
        insetPadding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Padding(
          padding: EdgeInsets.fromLTRB(24.w, 24.h, 24.w, 24.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                    color: AppColors.black, shape: BoxShape.circle),
                child: Padding(
                  padding: EdgeInsets.all(11.r),
                  child: SvgPicture.asset(
                    'assets/a1_default_33.svg',
                    width: 26.w,
                    height: 26.h,
                    colorFilter:
                        ColorFilter.mode(AppColors.white, BlendMode.srcIn),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.only(top: 16.h),
                child: Text(
                  'Ivory quartz alpha hotel oscar v'
                      .tr(namedArgs: {'Yank': '${widget.daysUntilTrip}'}),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.titleLarge,
                ),
              ),
              Padding(
                padding: EdgeInsets.only(top: 8.h),
                child: Text(
                  'Golf november uniform birch ivory quar'.tr(),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodySMedium
                      .copyWith(color: AppColors.textTertiary),
                ),
              ),
              Padding(
                padding: EdgeInsets.only(top: 24.h),
                child: SizedBox(
                  width: double.infinity,
                  child: PrimaryButton(
                    onTap: () {
                      context
                          .read<AnalyticsCubit>()
                          .itineraryCountdownDismissed();
                      Navigator.of(context).pop();
                    },
                    buttonText: 'Elm maple '.tr(),
                    padding:
                        EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                    backgroundColor: AppColors.brandPrimaryButton,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}
