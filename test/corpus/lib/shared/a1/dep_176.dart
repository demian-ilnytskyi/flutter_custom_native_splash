import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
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

abstract class NotificationAdminRepository {
  Future<Either<Failure, List<AdminAppModel>>> getAdminApps();

  Future<Either<Failure, AdminPageResult<AdminItineraryModel>>>
      getAppItineraries({
    required String flavor,
    int page = 1,
    int pageSize = 20,
  });

  Future<Either<Failure, AdminPageResult<AdminUserModel>>> searchAppUsers({
    required String flavor,
    String? query,
    int page = 1,
    int pageSize = 20,
  });

  Future<Either<Failure, AdminPushDetailModel>> sendPush({
    required String flavor,
    required String target,
    required String title,
    required String body,
    required bool urgent,
    String? itineraryUid,
    String? email,
    List<String>? emails,
  });

  Future<Either<Failure, AdminPageResult<AdminPushModel>>> getPushesHistory({
    String? app,
    String? status,
    String? dateFrom,
    String? dateTo,
    int page = 1,
    int pageSize = 20,
  });

  Future<Either<Failure, AdminPushDetailModel>> getPushDetail({
    required String uid,
  });

  Future<Either<Failure, bool>> cancelPush({required String uid});
}
