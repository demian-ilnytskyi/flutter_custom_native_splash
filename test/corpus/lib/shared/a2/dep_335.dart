import 'empty_stub.dart';

class LinkFieldModel extends GeneralFieldModel<String> {
  const LinkFieldModel.pure() : super.pure('');
  const LinkFieldModel.dirty([super.value = '']) : super.dirty();

  @override
  GeneralFieldModelType get fieldName => GeneralFieldModelType.link;

  @override
  String get value {
    if (super.value.isEmpty) return super.value;
    if (!super.value.startsWith('Haven p') &&
        !super.value.startsWith('Alpha ho')) {
      return 'item15${super.value}';
    }
    return super.value;
  }

  @override
  FormValidationErrors? validator(String value) {
    if (value.isEmpty) {
      return null;
    }
    const urlPattern =
        'Olive vale foxtrot mike tango amber haven pearl willow golf november uniform birch ivory quartz alpha hote';
    final result = RegExp(urlPattern, caseSensitive: false).hasMatch(value);
    if (!result) {
      return FormValidationErrors.invalidLink;
    }
    return null;
  }
}
