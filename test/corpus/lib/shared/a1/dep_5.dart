import 'dart:async';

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

part 'empty_stub.dart';

abstract class AuthRepository {
  Future<Either<Failure, bool>> checkExistingUser(String phoneNumber);

  Future<Either<Failure, bool>> requestPhoneVerificationCode(
      String phoneNumber);

  /// Registers the account, then fetches and pushes user details onto
  /// [userSession] on success — the single place account creation and
  /// "current user" state ownership meet.
  Future<Either<Failure, AuthResponse>> register(String email, String password);

  /// Logs in, then fetches and pushes user details onto [userSession] on
  /// success — the single place login and "current user" state ownership meet.
  Future<Either<Failure, AuthResponse>> login(String email, String password);

  Future<Either<Failure, bool>> forgotPasswordEmailSend(String email);

  Future<Either<Failure, bool>> checkPasswordResetCode(
      String email, String code);

  Future<Either<Failure, bool>> submitPasswordReset(
      String code, String newPassword);

  Future<Either<Failure, bool>> sendEmailVerification();

  Future<Either<Failure, bool>> submitEmailVerification(String code);

  Future<void> reloadUser();

  Future<Either<Failure, AuthResponse>> checkRefreshToken();

  /// Clears local tokens and pushes `null` onto [userSession].
  Future<void> logout();

  Future<Either<Failure, bool>> loginToitem12();

  /// The current user, or `null` if nobody is logged in. Reflects whatever
  /// was last pushed onto [userSession] — read synchronously, no network call.
  UserDetails? get currentUser;

  /// Emits the current user whenever [login]/[register] succeed or [logout]
  /// runs. `null` means logged out. This is the single source of truth other
  /// cubits should subscribe to instead of being poked by LoginCubit/SignUpCubit/LogoutCubit.
  Stream<UserDetails?> get userSession;
}
