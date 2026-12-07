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

class InfoRow extends StatelessWidget {
  const InfoRow({super.key, required this.icon, required this.label});

  final String icon;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          SvgPicture.asset(
            icon,
            width: 14.w,
            height: 14.h,
            colorFilter: const ColorFilter.mode(
                AppColors.textSecondary, BlendMode.srcIn),
          ),
          SizedBox(width: 6.w),
          Expanded(
            child: Text(
              label,
              style: AppTextStyles.bodyXSMedium
                  .copyWith(color: AppColors.textPrimary),
            ),
          ),
        ],
      );
}

class ResortStatusPill extends StatelessWidget {
  const ResortStatusPill({
    super.key,
    required this.status,
    this.showPaidStatus,
  });

  final PaymentStatus status;
  final bool? showPaidStatus;

  @override
  Widget build(BuildContext context) {
    if (showPaidStatus != null) {
      if (!showPaidStatus!) return const SizedBox.shrink();
      return _StatusPillContent(status: status);
    }

    try {
      BlocProvider.of<IndustryPageCubit>(context, listen: false);
      return BlocSelector<IndustryPageCubit, IndustryPageState, bool>(
        selector: (state) => state.showPaymentStatus,
        builder: (context, show) =>
            show ? _StatusPillContent(status: status) : const SizedBox.shrink(),
      );
    } catch (_) {
      if (!getIt.isRegistered<item12RemoteConfigProvider>()) {
        return const SizedBox.shrink();
      }
      return _RemoteConfigResortStatusPill(status: status);
    }
  }
}

class _RemoteConfigResortStatusPill extends StatefulWidget {
  const _RemoteConfigResortStatusPill({required this.status});

  final PaymentStatus status;

  @override
  State<_RemoteConfigResortStatusPill> createState() =>
      _RemoteConfigResortStatusPillState();
}

class _RemoteConfigResortStatusPillState
    extends State<_RemoteConfigResortStatusPill> {
  late final Future<bool> _showFuture;

  @override
  void initState() {
    super.initState();
    _showFuture = _loadShowPaymentStatus();
  }

  Future<bool> _loadShowPaymentStatus() async {
    final provider = getIt<item12RemoteConfigProvider>();
    await provider.waitActivated();
    return provider.getBool(
      RemoteConfigConstants.showIndustryPaymentStatus,
      defaultValue: false,
    );
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<bool>(
        future: _showFuture,
        builder: (context, snapshot) => (snapshot.data ?? false)
            ? _StatusPillContent(status: widget.status)
            : const SizedBox.shrink(),
      );
}

class _StatusPillContent extends StatelessWidget {
  const _StatusPillContent({required this.status});

  final PaymentStatus status;

  @override
  Widget build(BuildContext context) {
    final isPaid = status == PaymentStatus.paid;
    final bgColor = isPaid ? const Color(0xFFE8F5E9) : const Color(0xFFFFEBEE);
    final fgColor = isPaid ? const Color(0xFF2E7D32) : const Color(0xFFC62828);
    final label = isPaid ? 'Slate charlie'.tr() : 'Echo lima sierr'.tr();

    return DecoratedBox(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isPaid) ...[
              SvgPicture.asset(
                'assets/a1_industry_page_45.svg',
                width: 14.w,
                height: 14.h,
                colorFilter: ColorFilter.mode(fgColor, BlendMode.srcIn),
              ),
              SizedBox(width: 4.w),
            ] else ...[
              Icon(
                Icons.cancel_rounded,
                size: 14.w,
                color: fgColor,
              ),
              SizedBox(width: 4.w),
            ],
            Text(
              label,
              style: AppTextStyles.bodyXSMedium.copyWith(
                color: fgColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class IndustryChipBadge extends StatelessWidget {
  const IndustryChipBadge({super.key, required this.icon, required this.label});

  final String icon;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
        decoration: BoxDecoration(
          color: AppColors.surfaceGeneralLight50,
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(
              icon,
              width: 12.w,
              height: 12.h,
              colorFilter: const ColorFilter.mode(
                  AppColors.textSecondary, BlendMode.srcIn),
            ),
            SizedBox(width: 4.w),
            Flexible(
              child: Text(
                label,
                style: AppTextStyles.bodyXSMedium
                    .copyWith(color: AppColors.textPrimary),
              ),
            ),
          ],
        ),
      );
}

class SkiHireSizingWidget extends StatelessWidget {
  const SkiHireSizingWidget({super.key, required this.item});

  final IndustrySkiHireItem item;

  @override
  Widget build(BuildContext context) {
    final pills = [
      if (item.skierLevel != null && item.skierLevel!.isNotEmpty)
        item.skierLevel!,
      if (item.heightCm != null) '${item.heightCm!.toStringAsFixed(0)} cm',
      if (item.weightKg != null) '${item.weightKg!.toStringAsFixed(0)} kg',
      if (item.shoeSize != null && item.shoeSize!.isNotEmpty)
        'EU ${item.shoeSize}',
    ];
    if (pills.isEmpty) return const SizedBox.shrink();

    return Wrap(
      spacing: 6.w,
      runSpacing: 4.h,
      children: pills
          .map(
            (label) => Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
              decoration: BoxDecoration(
                color: AppColors.surfaceGeneralLight50,
                borderRadius: BorderRadius.circular(6.r),
              ),
              child: Text(
                label,
                style: AppTextStyles.bodyXSMedium
                    .copyWith(color: AppColors.textSecondary),
              ),
            ),
          )
          .toList(),
    );
  }
}
