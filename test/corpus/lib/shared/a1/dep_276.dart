import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

part 'empty_stub.dart';

abstract class RemoteConfigRepository {
  Future<Either<Failure, RemoteConfigDataModel>> getRemoteConfigData();

  Future<Either<Failure, bool>> sendFeedback({required String message});
}
