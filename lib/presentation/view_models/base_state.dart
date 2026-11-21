import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:lala/core/errors/app_error.dart';
import 'package:lala/core/errors/error_handler.dart';

abstract class BaseState {
  final bool isLoading;
  final String? errorMessage;
  final AppError? error;

  const BaseState({
    this.isLoading = false,
    this.errorMessage,
    this.error,
  });

  bool get hasError => error != null || errorMessage != null;

  String? get localizedErrorMessage {
    if (error != null) return error!.localizedMessage;
    if (errorMessage != null && errorMessage!.isNotEmpty) {
      return errorMessage;
    }
    return null;
  }

  BaseState copyWith({
    bool? isLoading,
    String? errorMessage,
    AppError? error,
    bool clearError = false,
    bool clearErrorMessage = false,
  });
}

abstract class BaseViewModel<T extends BaseState> extends ChangeNotifier {
  T _state;

  BaseViewModel(this._state);

  T get state => _state;

  set state(T value) {
    _state = value;
    notifyListeners();
  }

  void setLoading(bool loading) {
    state = state.copyWith(isLoading: loading) as T;
  }

  void clearError() {
    state = state.copyWith(
      clearError: true,
      clearErrorMessage: true,
    ) as T;
  }

  void handleError(dynamic exception) {
    final appError = ErrorHandler.handle(exception);
    state = state.copyWith(
      isLoading: false,
      error: appError,
      errorMessage: appError.localizedMessage,
    ) as T;
  }

  // Özel hata mesajı göstermek istersen
  void handleErrorMessage(String message) {
    state = state.copyWith(
      isLoading: false,
      errorMessage: message,
    ) as T;
  }

  Future<R?> executeWithErrorHandling<R>(
      Future<R> Function() operation,
      ) async {
    try {
      setLoading(true);
      clearError();
      final result = await operation();
      setLoading(false);
      return result;
    } catch (e, st) {
      debugPrint('executeWithErrorHandling: $e\n$st');
      handleError(e);
      return null;
    }
  }
}