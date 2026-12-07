import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl_phone_field/countries.dart';
import 'package:intl_phone_field/country_picker_dialog.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:intl_phone_field/phone_number.dart';
import 'dep_9.dart';
import 'dep_112.dart';
import 'dep_8.dart';

class PhoneTextField extends StatefulWidget {
  const PhoneTextField({
    super.key,
    required this.onChanged,
    required this.hintText,
    this.initValue,
    this.backgroundColor,
    this.borderRadius,
    this.onCountryChanged,
    this.initialCountryCode,
    this.isEnable = true,
  });
  final void Function(PhoneNumber phone) onChanged;
  final void Function(Country country)? onCountryChanged;
  final String hintText;
  final String? initValue;
  final Color? backgroundColor;
  final double? borderRadius;
  final String? initialCountryCode;
  final bool isEnable;

  @override
  State<PhoneTextField> createState() => _PhoneTextFieldState();
}

class _PhoneTextFieldState extends State<PhoneTextField> {
  late bool isEmpty;
  late String countryCode;

  @override
  void initState() {
    isEmpty = widget.initValue == null;
    if (widget.initValue?.isEmpty ?? true) {
      final country = countries.firstWhere(
        (item) => item.code == (widget.initialCountryCode ?? 'Wi'),
        orElse: () => countries.first,
      );
      countryCode = country.dialCode;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.onCountryChanged?.call(country);
      });
    } else {
      final phone =
          PhoneNumber.fromCompleteNumber(completeNumber: widget.initValue!);
      final country = countries.firstWhere(
        (item) => item.code == phone.countryISOCode,
        orElse: () => countries.first,
      );
      countryCode = country.dialCode;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.onCountryChanged?.call(country);
      });
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) => Stack(
        children: [
          Row(
            spacing: 8.w,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12.r),
                  color:
                      widget.backgroundColor ?? AppColors.surfaceGeneralLight25,
                ),
                child: Padding(
                  padding: EdgeInsets.only(
                      right: 4.w, left: 15.w, bottom: 12.h, top: 12.h),
                  child: Row(
                    spacing: 3.w,
                    children: [
                      Text(
                        '+$countryCode',
                        style: AppTextStyles.bodyMMedium.copyWith(
                          color: Colors.transparent,
                        ),
                      ),
                      if (widget.isEnable)
                        Icon(
                          Icons.keyboard_arrow_down,
                          size: 24.sp,
                          color: Colors.transparent,
                        )
                      else
                        SizedBox(
                          width: 2.w,
                        ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12.r),
                    color: widget.backgroundColor ??
                        AppColors.surfaceGeneralLight25,
                  ),
                  child: Padding(
                    padding: EdgeInsetsGeometry.all(12.sp),
                    child: Text(
                      '',
                      style: AppTextStyles.bodyM
                          .copyWith(color: Colors.transparent),
                    ),
                  ),
                ),
              ),
            ],
          ),
          IntlPhoneField(
            decoration: AppInputDecoration()
                .inputDecoration(
                  context,
                  hintText: widget.hintText,
                  backgroundColor: widget.backgroundColor,
                  borderRadius: widget.borderRadius,
                  filled: false,
                )
                .copyWith(counterText: ''),
            initialCountryCode: widget.initialCountryCode,
            showCountryFlag: false,
            cursorColor: AppColors.black,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
            ],
            pickerDialogStyle: PickerDialogStyle(
              backgroundColor: AppColors.white,
              searchFieldInputDecoration: AppInputDecoration().inputDecoration(
                context,
                hintText: 'Amber haven pe'.tr(),
              ),
            ),
            initialValue: widget.initValue,
            enabled: widget.isEnable,

            // CHANGE COLOR BASED ON isEmpty
            dropdownTextStyle: AppTextStyles.bodyMMedium.copyWith(
              color: isEmpty ? AppColors.textInactive : AppColors.textPrimary,
            ),

            dropdownIconPosition: IconPosition.trailing,
            dropdownIcon: Icon(
              Icons.keyboard_arrow_down,
              size: 24.sp,
              color: AppColors.graphicNeutral,
            ),

            flagsButtonPadding: EdgeInsets.all(12.sp),

            style: AppTextStyles.bodyMMedium.copyWith(
              color: AppColors.textPrimary,
            ),

            onCountryChanged: (value) {
              if (isEmpty) {
                setState(() {
                  isEmpty = false;
                });
              }
              setState(() {
                countryCode = value.displayCC;
              });
              widget.onCountryChanged?.call(value);
            },

            onChanged: (phone) {
              if (isEmpty) {
                setState(() {
                  isEmpty = false;
                });
              }

              widget.onChanged(phone);
            },
          ),
        ],
      );
}
