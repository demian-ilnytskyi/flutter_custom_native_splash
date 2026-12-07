import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

abstract class IndustryRepository {
  Future<Either<Failure, IndustryEventsResponse>> getEvents();
  Future<Either<Failure, List<IndustryTransferItem>>> getTransfers();
  Future<Either<Failure, List<IndustrySkiHireItem>>> getSkiHire();
  Future<Either<Failure, List<IndustryLiftPassItem>>> getLiftPasses();
  Future<Either<Failure, List<IndustrySkiLessonItem>>> getSkiLessons();
}

class IndustryRepositoryImpl implements IndustryRepository {
  IndustryRepositoryImpl({IndustryDataSource? dataSource})
      : _dataSource = dataSource ?? getIt<IndustryDataSource>();

  final IndustryDataSource _dataSource;

  Future<Either<Failure, T>> _wrap<T>(Future<T> Function() call) async {
    try {
      final res = await call();
      return Right(res);
    } on DioException catch (e) {
      final ex = NetworkException.getDioException(e);
      return Left(NetworkFailure(ex));
    } catch (e, stack) {
      debugPrint('🐞IndustryRepository Error: $e\n$stack');
      return Left(NetworkFailure(const NetworkException.unexpectedError()));
    }
  }

  @override
  Future<Either<Failure, IndustryEventsResponse>> getEvents() =>
      _wrap(_dataSource.getEvents);

  @override
  Future<Either<Failure, List<IndustryTransferItem>>> getTransfers() =>
      _wrap(() async => (await _dataSource.getTransfers()).results);

  @override
  Future<Either<Failure, List<IndustrySkiHireItem>>> getSkiHire() =>
      _wrap(() async => (await _dataSource.getSkiHire()).results);

  @override
  Future<Either<Failure, List<IndustryLiftPassItem>>> getLiftPasses() =>
      _wrap(() async => (await _dataSource.getLiftPasses()).results);

  @override
  Future<Either<Failure, List<IndustrySkiLessonItem>>> getSkiLessons() =>
      _wrap(() async => (await _dataSource.getSkiLessons()).results);
}
