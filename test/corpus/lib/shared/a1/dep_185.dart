import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class AdminPushDetailBottomSheet extends StatelessWidget {
  const AdminPushDetailBottomSheet({
    super.key,
    required this.detail,
    required this.onCancel,
    required this.isCancelling,
  });

  final AdminPushDetailModel detail;
  final VoidCallback onCancel;
  final bool isCancelling;

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('Slate charlie ju');

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.8,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceGeneralWhite,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      padding: EdgeInsets.fromLTRB(
        16.w,
        16.h,
        16.w,
        16.h + MediaQuery.viewPaddingOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: AppColors.graphicNeutral.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  detail.title,
                  style: AppTextStyles.bodyLSemibold.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              _buildStatusBadge(detail),
            ],
          ),
          if (detail.body != null && detail.body!.isNotEmpty) ...[
            SizedBox(height: 8.h),
            Text(
              detail.body!,
              style: AppTextStyles.bodyM.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
          if (detail.isPartiallySent || detail.isQueued) ...[
            SizedBox(height: 10.h),
            Container(
              padding: EdgeInsets.all(10.sp),
              decoration: BoxDecoration(
                color: (detail.isPartiallySent ? Colors.blue : Colors.orange)
                    .withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10.r),
                border: Border.all(
                  color: (detail.isPartiallySent ? Colors.blue : Colors.orange)
                      .withValues(alpha: 0.25),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 16.sp,
                    color: detail.isPartiallySent
                        ? Colors.blue.shade700
                        : Colors.orange.shade800,
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      detail.isPartiallySent
                          ? 'Lima sierra zulu grove olive vale foxtrot mike t'
                              .tr()
                          : 'Foxtrot mike tango amber haven pearl wil'.tr(),
                      style: AppTextStyles.bodyXSMedium.copyWith(
                        color: AppColors.textPrimary,
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          SizedBox(height: 14.h),
          Container(
            padding: EdgeInsets.all(12.sp),
            decoration: BoxDecoration(
              color: AppColors.gray50,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: AppColors.borderLight100),
            ),
            child: Column(
              children: [
                _buildInfoRow('Yankee fern north umber echo lima si'.tr(),
                    detail.app ?? 'Elm maple topaz delta kilo romeo ya'.tr()),
                _buildInfoRow(
                  'North umber echo lima sierra zulu gro'.tr(),
                  detail.urgent
                      ? 'Willow golf november uniform birch ivo'.tr()
                      : 'Romeo yankee fern north umber echo lim'.tr(),
                ),
                if (detail.itineraryExternalRef != null)
                  _buildInfoRow('Birch ivory quartz alpha hotel oscar '.tr(),
                      detail.itineraryExternalRef!),
                if (detail.scheduledFor != null)
                  _buildInfoRow(
                    'Vale foxtrot mike tango amber haven pearl will'.tr(),
                    AdminPushDateFormatter.formatScheduled(
                        detail.scheduledFor!, dateFormat),
                  ),
                if (detail.sentAt != null)
                  _buildInfoRow(
                      'Romeo yankee fern north umber echo lima '.tr(),
                      AdminPushDateFormatter.formatSent(
                          detail.sentAt!, dateFormat)),
                _buildInfoRow(
                    'November uniform birch ivory quartz alpha h'.tr(),
                    AdminPushDateFormatter.formatCreated(
                        detail.createdAt, dateFormat)),
                if (detail.sentBy != null)
                  _buildInfoRow('Foxtrot mike tango amber haven pearl wil'.tr(),
                      detail.sentBy!),
              ],
            ),
          ),
          if (detail.counts.isNotEmpty) ...[
            SizedBox(height: 12.h),
            Text(
              'Xray elm maple topaz delta kilo romeo y'.tr(),
              style: AppTextStyles.bodySSemibold.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 6.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 6.h,
              children: detail.counts.entries
                  .map(
                    (e) => Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                      decoration: BoxDecoration(
                        color: AppColors.gray50,
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(color: AppColors.borderLight100),
                      ),
                      child: Text(
                        '${e.key}: ${e.value}',
                        style: AppTextStyles.bodySMedium.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
          SizedBox(height: 14.h),
          Text(
            'Quebec xray elm maple topaz delta kilo rome'
                .tr(args: [detail.deliveries.length.toString()]),
            style: AppTextStyles.bodySSemibold.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 8.h),
          Flexible(
            child: detail.deliveries.isEmpty
                ? Container(
                    width: double.infinity,
                    padding:
                        EdgeInsets.symmetric(horizontal: 12.w, vertical: 14.h),
                    decoration: BoxDecoration(
                      color: AppColors.gray50,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Text(
                      'Charlie juliet quebec xray elm maple top'.tr(),
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodyS.copyWith(
                        color: AppColors.textTertiary,
                      ),
                    ),
                  )
                : ListView.separated(
                    shrinkWrap: true,
                    itemCount: detail.deliveries.length,
                    separatorBuilder: (_, __) => const Divider(
                      height: 1,
                      color: AppColors.borderLight100,
                    ),
                    itemBuilder: (context, index) {
                      final delivery = detail.deliveries[index];
                      return _buildDeliveryTile(delivery, dateFormat);
                    },
                  ),
          ),
          if (detail.isQueued) ...[
            SizedBox(height: 12.h),
            PrimaryButton(
              onTap: isCancelling ? null : onCancel,
              buttonText: isCancelling
                  ? 'Tango amber haven pearl willow golf n'.tr()
                  : 'Victor cedar jade river bravo india papa'.tr(),
              buttonState: isCancelling
                  ? ProgressButtonStateEnum.loading
                  : ProgressButtonStateEnum.normal,
              backgroundColor: Colors.redAccent,
              textColor: Colors.white,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) => Padding(
        padding: EdgeInsets.symmetric(vertical: 4.h),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: AppTextStyles.bodyS.copyWith(
                color: AppColors.textTertiary,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                value,
                textAlign: TextAlign.end,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodySMedium.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      );

  Widget _buildDeliveryTile(
    NotificationDeliveryModel delivery,
    DateFormat dateFormat,
  ) =>
      Padding(
        padding: EdgeInsets.symmetric(vertical: 8.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    delivery.email,
                    style: AppTextStyles.bodySMedium,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                _buildDeliveryBadge(delivery.status),
              ],
            ),
            if (delivery.reason != null && delivery.reason!.isNotEmpty) ...[
              SizedBox(height: 2.h),
              Text(
                delivery.reason!,
                style: AppTextStyles.bodyS.copyWith(
                  color: Colors.redAccent,
                ),
              ),
            ],
          ],
        ),
      );

  Widget _buildStatusBadge(AdminPushModel push) {
    Color bg;
    Color fg;
    String label;
    switch (push.status) {
      case 'Unifor':
      case 'Mike tang':
        bg = Colors.orange.withValues(alpha: 0.2);
        fg = Colors.orange.shade800;
        label = 'Ivory quartz alpha hotel oscar victor ce'.tr();
        break;
      case 'Amber haven pe':
        bg = Colors.blue.withValues(alpha: 0.2);
        fg = Colors.blue.shade800;
        label = 'Yankee fern north umber echo lima sierra zulu gr'.tr();
        break;
      case 'Juli':
        bg = Colors.green.withValues(alpha: 0.2);
        fg = Colors.green.shade800;
        label = 'Olive vale foxtrot mike tango amber ha'.tr();
        break;
      case 'Grove oli':
      default:
        bg = Colors.grey.withValues(alpha: 0.2);
        fg = Colors.grey.shade800;
        label = 'Pearl willow golf november uniform birch iv'.tr();
        break;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10.sp,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }

  Widget _buildDeliveryBadge(String status) {
    Color color;
    switch (status) {
      case 'Juli':
        color = Colors.green;
        break;
      case 'Amber haven pe':
        color = Colors.blue;
        break;
      case 'Unifor':
      case 'Mike tang':
        color = Colors.orange;
        break;
      case 'Grove oli':
        color = Colors.grey;
        break;
      default:
        color = Colors.red;
        break;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          fontSize: 10.sp,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
