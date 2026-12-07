import 'dart:io';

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
import 'empty_stub.dart';

part 'empty_stub.dart';

abstract class StatsRepository {
  Future<Either<Failure, Pagination<TrackingModel>>> getRoutes({
    required ProfileStatsOptions option,
    TrackingListOrderEnum? orderBy,
    int? page,
    int? pageSize,
  });

  Future<Either<Failure, TrackingModel>> getTrackingRouteDetail(
      {required String routeUuid});

  Future<Either<Failure, TrackingModel>> createTracking({
    required double totalDistance,
    required double totalDescent,
    required int totalTime,
    required double maxSpeed,
    required double averageSpeed,
    required RouteData routeData,
    File? image,
  });

  Future<Either<Failure, GeneralStatsModel>> getGeneralStats({
    required ProfileStatsOptions option,
  });

  Future<Either<Failure, RerouteSettingsModel>> getRerouteSettings();
}
