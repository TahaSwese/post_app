import 'dart:convert';

import 'package:dio/dio.dart';

import 'package:allyhr/core/config/network/api_response.dart';
import 'package:allyhr/core/config/network/dio_service.dart';
import 'package:allyhr/core/resources/type_def.dart';

import '../models/auth_user_model.dart';
import '../models/confirm_reset_body.dart';
import '../models/two_factor_models.dart';
import '../../domain/entities/two_factor.dart';

import 'package:allyhr/core/exceptions/api_error.dart';

/// What `POST /api/Auth/login` answered with: a session, or a second step.
/// Exactly one of the two is set.
class LoginAnswer {
  const LoginAnswer.signedIn(AuthUserModel this.user) : challenge = null;
  const LoginAnswer.secondStep(TwoFactorChallengeModel this.challenge)
    : user = null;

  final AuthUserModel? user;
  final TwoFactorChallengeModel? challenge;
}

abstract class AuthRemoteDataSource {
  Future<LoginAnswer> login({required String email, required String password});

  /// Trades the challenge and a code for a session
  /// (`POST /api/Auth/login/twoFactor`).
  Future<AuthUserModel> verifySecondStep({
    required String challenge,
    required String code,
    required TwoFactorMethod method,
  });

  /// Mails a fresh code (`POST /api/Auth/login/twoFactor/email`). The server
  /// refuses within a minute of the last one, with how long is left.
  Future<TwoFactorEmailSentModel> sendSecondStepEmail({
    required String challenge,
  });

  /// Starts an authenticator setup for the signed-in employee
  /// (`POST /api/TwoFactor/Setup`). The session is proof enough: no code is
  /// asked for. A second call replaces the pending secret.
  Future<TwoFactorSetupModel> beginAuthenticatorSetup();

  /// Turns the pending authenticator on with its first code
  /// (`POST /api/TwoFactor/Enable`).
  Future<void> enableAuthenticator({required String code});

  /// Where the signed-in employee stands (`GET /api/TwoFactor`).
  Future<TwoFactorAccountStatusModel> twoFactorStatus();

  /// Turns the authenticator off (`POST /api/TwoFactor/Disable`). Refused
  /// with `PASSWORD_INCORRECT` unless [password] is the account's.
  Future<TwoFactorAccountStatusModel> disableAuthenticator({
    required String password,
  });

  Future<void> logout({required String refreshToken});

  Future<void> requestPasswordReset({required String email});

  Future<AuthUserModel> confirmPasswordReset({
    required String email,
    required String code,
    required String password,
  });

  /// Changes the signed-in employee's password. The server ends every session
  /// it has for them — this phone's included — and answers with a fresh pair,
  /// like a sign-in.
  Future<AuthUserModel> changePassword({
    required String currentPassword,
    required String newPassword,
  });
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final DioService dio;

  AuthRemoteDataSourceImpl({required this.dio});

  static const String loginPath = '/api/Auth/login';
  static const String logoutPath = '/api/Auth/logout';
  static const String resetPasswordPath = '/api/Auth/resetPassword';
  static const String confirmResetPath = '/api/Auth/confirmResetPassword';
  static const String changePasswordPath = '/api/Auth/changePassword';
  static const String twoFactorPath = '/api/Auth/login/twoFactor';
  static const String twoFactorEmailPath = '/api/Auth/login/twoFactor/email';
  static const String authenticatorSetupPath = '/api/TwoFactor/Setup';
  static const String authenticatorEnablePath = '/api/TwoFactor/Enable';
  static const String twoFactorStatusPath = '/api/TwoFactor';
  static const String authenticatorDisablePath = '/api/TwoFactor/Disable';

  @override
  Future<AuthUserModel> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final res = await dio.post<RepositoryMap>(
        changePasswordPath,
        data: {'currentPassword': currentPassword, 'newPassword': newPassword},
      );
      final envelope = ApiResponse<AuthUserModel>.fromMap(
        res.data ?? const {},
        (data) => AuthUserModel.fromMap(data as RepositoryMap),
      );
      return envelope.unwrap().withEnvelopeTokens(
        jwt: envelope.jwt,
        refreshToken: envelope.refreshToken,
      );
    } on DioException catch (e) {
      throw apiError(e);
    }
  }

  @override
  Future<LoginAnswer> login({
    required String email,
    required String password,
  }) async {
    try {
      final res = await dio.post<RepositoryMap>(
        loginPath,
        data: {'email': email, 'password': password},
      );
      final envelope = ApiResponse<RepositoryMap>.fromMap(
        res.data ?? const {},
        (data) => data as RepositoryMap,
      );
      final data = envelope.unwrap();

      // A 2FA account gets a challenge in place of tokens. It is checked
      // first: the same response also carries an (empty) user, and reading
      // that as a sign-in would end at "no token was issued".
      final challenge = TwoFactorChallengeModel.fromMap(data);
      if (challenge.asksForSecondStep) return LoginAnswer.secondStep(challenge);

      // The token pair can arrive either inside `data` or on the envelope;
      // prefer `data` and fall back, so a change on either side still works.
      return LoginAnswer.signedIn(
        AuthUserModel.fromMap(data).withEnvelopeTokens(
          jwt: envelope.jwt,
          refreshToken: envelope.refreshToken,
        ),
      );
    } on DioException catch (e) {
      throw apiError(e);
    }
  }

  @override
  Future<AuthUserModel> verifySecondStep({
    required String challenge,
    required String code,
    required TwoFactorMethod method,
  }) => _signIn(
    twoFactorPath,
    TwoFactorLoginBody(challenge: challenge, code: code, method: method.code),
  );

  @override
  Future<TwoFactorEmailSentModel> sendSecondStepEmail({
    required String challenge,
  }) async {
    try {
      final res = await dio.post<RepositoryMap>(
        twoFactorEmailPath,
        data: {'challenge': challenge},
      );
      return ApiResponse<TwoFactorEmailSentModel>.fromMap(
        res.data ?? const {},
        (data) => TwoFactorEmailSentModel.fromMap(data as RepositoryMap),
      ).unwrap();
    } on DioException catch (e) {
      throw apiError(e);
    }
  }

  @override
  Future<TwoFactorSetupModel> beginAuthenticatorSetup() async {
    try {
      final res = await dio.post<RepositoryMap>(
        authenticatorSetupPath,
        data: const <String, Object?>{},
      );
      return ApiResponse<TwoFactorSetupModel>.fromMap(
        res.data ?? const {},
        (data) => TwoFactorSetupModel.fromMap(data as RepositoryMap),
      ).unwrap();
    } on DioException catch (e) {
      throw apiError(e);
    }
  }

  @override
  Future<void> enableAuthenticator({required String code}) async {
    try {
      final res = await dio.post<RepositoryMap>(
        authenticatorEnablePath,
        data: {'code': code},
      );
      // The answer is the new status; all that matters here is that it is
      // not a refusal.
      ApiResponse<Object?>.fromMap(res.data ?? const {}, (d) => d).checked();
    } on DioException catch (e) {
      throw apiError(e);
    }
  }

  @override
  Future<TwoFactorAccountStatusModel> twoFactorStatus() async {
    try {
      final res = await dio.get<RepositoryMap>(twoFactorStatusPath);
      return ApiResponse<TwoFactorAccountStatusModel>.fromMap(
        res.data ?? const {},
        (data) => TwoFactorAccountStatusModel.fromMap(data as RepositoryMap),
      ).unwrap();
    } on DioException catch (e) {
      throw apiError(e);
    }
  }

  @override
  Future<TwoFactorAccountStatusModel> disableAuthenticator({
    required String password,
  }) async {
    try {
      final res = await dio.post<RepositoryMap>(
        authenticatorDisablePath,
        data: TwoFactorDisableBody(password: password).toMap(),
      );
      return ApiResponse<TwoFactorAccountStatusModel>.fromMap(
        res.data ?? const {},
        (data) => TwoFactorAccountStatusModel.fromMap(data as RepositoryMap),
      ).unwrap();
    } on DioException catch (e) {
      throw apiError(e);
    }
  }

  /// A second-step call that ends in a `LoginResponse` with tokens.
  Future<AuthUserModel> _signIn(String path, TwoFactorLoginBody body) async {
    try {
      final res = await dio.post<RepositoryMap>(path, data: body.toMap());
      final envelope = ApiResponse<AuthUserModel>.fromMap(
        res.data ?? const {},
        (data) => AuthUserModel.fromMap(data as RepositoryMap),
      );
      return envelope.unwrap().withEnvelopeTokens(
        jwt: envelope.jwt,
        refreshToken: envelope.refreshToken,
      );
    } on DioException catch (e) {
      throw apiError(e);
    }
  }

  @override
  Future<void> logout({required String refreshToken}) async {
    try {
      await dio.delete<RepositoryMap>(
        logoutPath,
        // A bare JSON string: the action takes `[FromBody] string?`. An
        // object there fails model binding and is refused with 400 before
        // the action runs — so the server session was never ended.
        data: jsonEncode(refreshToken),
      );
    } on DioException catch (_) {
      // A failed logout must not strand the user in a signed-in state; the
      // repository clears local tokens regardless.
    }
  }

  @override
  Future<void> requestPasswordReset({required String email}) async {
    try {
      // This endpoint takes a bare JSON string, not an object — the body is
      // literally `"someone@example.com"`. jsonEncode produces exactly that,
      // and Dio forwards a String payload untouched.
      final res = await dio.patch<RepositoryMap>(
        resetPasswordPath,
        data: jsonEncode(email),
      );
      ApiResponse<String>.fromMap(
        res.data ?? const {},
        (d) => d as String,
      ).unwrap();
    } on DioException catch (e) {
      throw apiError(e);
    }
  }

  @override
  Future<AuthUserModel> confirmPasswordReset({
    required String email,
    required String code,
    required String password,
  }) async {
    try {
      final res = await dio.patch<RepositoryMap>(
        confirmResetPath,
        data: ConfirmResetBody(
          email: email,
          password: password,
          verificationCode: code,
        ).toMap(),
      );
      final envelope = ApiResponse<AuthUserModel>.fromMap(
        res.data ?? const {},
        (data) => AuthUserModel.fromMap(data as RepositoryMap),
      );
      final user = envelope.unwrap();
      return user.withEnvelopeTokens(
        jwt: envelope.jwt,
        refreshToken: envelope.refreshToken,
      );
    } on DioException catch (e) {
      throw apiError(e);
    }
  }
}
