import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

part 'empty_stub.dart';

abstract class UserRepository {
  Future<Either<Failure, UserDetails>> getUserDetails();

  Future<Either<Failure, bool>> delete();

  Future<Either<Failure, UserDetails>> editUserProfile({
    String? username,
    String? phone,
    bool? isNotificationEnabled,
    String? pushId,
    LocationPoint? currentLocation,
  });

  Future<Either<Failure, UserSettingsModel>> editUserSettings({
    required bool beginner,
    required bool intermediate,
    required bool advanced,
    required bool expert,
    required List<String> liftsUuids,
  });

  Future<Either<Failure, bool>> sendPushNotificationToken(
      {required String token});

  Future<Either<Failure, Pagination<RouteHistoryModel>>> getRouteHistory({
    int? page,
    int? pageSize,
  });

  Future<Either<Failure, RouteHistoryModel>> getRouteHistoryDetail(
      {required String routeUuid});
}
