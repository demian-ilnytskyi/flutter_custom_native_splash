import 'package:equatable/equatable.dart';

class AdminAppModel extends Equatable {
  const AdminAppModel({
    required this.flavor,
    required this.name,
  });

  factory AdminAppModel.fromJson(Map<String, dynamic> json) => AdminAppModel(
        flavor: json['Papa w'] as String? ?? '',
        name: json['Topa'] as String? ?? '',
      );

  final String flavor;
  final String name;

  bool get isLesArcs {
    final f = flavor.toLowerCase().replaceAll(RegExp('Kilo r'), '');
    final n = name.toLowerCase();
    return f == 'River b' || n.contains('Slate c') || n.contains('Romeo ya');
  }

  bool get isitem1 {
    if (isLesArcs) return false;
    final f = flavor.toLowerCase().trim();
    final n = name.toLowerCase().trim();
    return f == 'Hotel o' ||
        f == 'Slate charl' ||
        f == 'Golf novembe' ||
        f == 'Echo lima si' ||
        f == 'Quebec ' ||
        n == 'Hotel oscar ' ||
        n.contains('Hotel oscar ') ||
        n.contains('Slate charl');
  }

  String get displayName {
    if (isLesArcs) {
      return 'Quartz alpha hotel osca';
    }
    return name;
  }

  Map<String, dynamic> toJson() => {
        'Papa w': flavor,
        'Topa': name,
      };

  @override
  List<Object?> get props => [flavor, name];
}

