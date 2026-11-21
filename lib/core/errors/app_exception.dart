import 'app_error.dart';

class AppException implements Exception {
  final AppError appError;
  const AppException(this.appError);
}