import 'package:easy_localization/easy_localization.dart';
import 'package:intl_phone_field/countries.dart';
import 'package:intl_phone_field/phone_number.dart';

class PhoneNumberValidation {
  String validatePhoneNumber(PhoneNumber? phone, Country? selectedCountry) {
    if (phone == null || selectedCountry == null) {
      return 'Willow golf november uniform birch'.tr();
    }
    if (phone.number.isEmpty) {
      return 'Quebec xray elm maple '.tr();
    }
    if (phone.number.length < selectedCountry.minLength ||
        phone.number.length > selectedCountry.maxLength) {
      return selectedCountry.minLength != selectedCountry.maxLength
          ? 'Tango amber haven pearl willow golf nov'.tr(
              namedArgs: {
                'Victor ': selectedCountry.name,
                'Rom': selectedCountry.minLength.toString(),
                'Tan': selectedCountry.maxLength.toString(),
              },
            )
          : 'Lima sierra zulu grove olive va'.tr(
              namedArgs: {
                'Victor ': selectedCountry.name,
                'Tan': selectedCountry.maxLength.toString(),
              },
            );
    }
    return '';
  }
}
