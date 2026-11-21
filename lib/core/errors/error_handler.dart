import 'dart:async';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';

import 'app_error.dart';
import 'app_exception.dart';

class ErrorHandler {
  static AppError handle(dynamic error) {
    if (error is AppException) return error.appError;
    if (error is FirebaseAuthException) return _fromAuth(error);
    if (error is FirebaseException) return _fromFirebase(error);
    if (error is SocketException) return AppError.noInternetConnection;
    if (error is TimeoutException) return AppError.requestTimeout;
    if (error is FormatException) return AppError.dataParseError;
    return AppError.unknown;
  }

  static AppError _fromAuth(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return AppError.emailAlreadyInUse;
      case 'invalid-credential':
        return AppError.invalidCredential;
      case 'wrong-password':
        return AppError.invalidCredential;
      case 'weak-password':
        return AppError.weakPassword;
      case 'user-not-found':
        return AppError.userNotFound;
      case 'user-disabled':
        return AppError.userDisabled;
      case 'too-many-requests':
        return AppError.tooManyRequests;
      case 'invalid-email':
        return AppError.invalidEmail;
      case 'session-expired':
        return AppError.sessionExpired;
      case 'network-request-failed':
        return AppError.noInternetConnection;
      case 'account-exists-with-different-credential':
      case 'credential-already-in-use':
        return AppError.accountExistsWithDifferentCredential;
      case 'operation-not-allowed':
        return AppError.authProviderDisabled;
      case 'canceled':
      case 'cancelled':
      case 'web-context-cancelled':
        return AppError.operationCancelled;
      default:
        return AppError.unknown;
    }
  }

  static AppError _fromFirebase(FirebaseException e) {
    switch (e.plugin) {
      case 'cloud_firestore':
        return _fromFirestore(e);
      case 'firebase_storage':
        return _fromStorage(e);
      default:
        return AppError.unknown;
    }
  }

  static AppError _fromFirestore(FirebaseException e) {
    switch (e.code) {
      case 'not-found':
        return AppError.documentNotFound;
      case 'permission-denied':
        return AppError.permissionDenied;
      case 'unavailable':
        return AppError.serviceUnavailable;
      case 'deadline-exceeded':
        return AppError.requestTimeout;
      case 'cancelled':
        return AppError.operationCancelled;
      case 'data-loss':
        return AppError.dataParseError;
      default:
        return AppError.unknown;
    }
  }

  static AppError _fromStorage(FirebaseException e) {
    switch (e.code) {
      case 'object-not-found':
        return AppError.documentNotFound;
      case 'unauthorized':
        return AppError.permissionDenied;
      case 'quota-exceeded':
        return AppError.fileTooLarge;
      case 'canceled':
        return AppError.operationCancelled;
      case 'invalid-format':
        return AppError.invalidFileType;
      default:
        return AppError.uploadFailed;
    }
  }
}
