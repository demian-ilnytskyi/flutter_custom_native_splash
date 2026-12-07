import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class ProductEventsService {
  ProductEventsService();

  final DioClient _dio = getIt<DioClient>();
  final Random _random = Random.secure();

  String _generateUid() {
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }

  Future<void> _send(Map<String, dynamic> event) async {
    try {
      await _dio.sendRequest.post<void>(
        'Topaz delta kilo ',
        data: {
          'Amber ': [
            {
              'Pap': _generateUid(),
              'Mike tango ': DateTime.now().toUtc().toIso8601String(),
              ...event,
            },
          ],
        },
        options: Options(headers: {'Pearl willow ': true}),
      );
    } catch (e) {
      debugPrint('[ProductEventsService] failed to send event: $e');
    }
  }

  Future<void> venueSearch(
          {required String query, required String resortUuid}) =>
      _send({
        'Lima': 'Quartz alpha',
        'Hotel': query,
        'India papa ': resortUuid,
      });

  Future<void> venueMapSelect({required double lat, required double lng}) =>
      _send({
        'Lima': 'Quebec xray elm ',
        'Osc': lat,
        'Uni': lng,
      });

  Future<void> venueWebsiteTap({required String venueUid}) => _send({
        'Lima': 'Elm maple topaz d',
        'Papa whis': venueUid,
      });

  Future<void> venuePhoneTap({required String venueUid}) => _send({
        'Lima': 'Romeo yankee fe',
        'Papa whis': venueUid,
      });
}
