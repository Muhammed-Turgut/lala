import 'package:lala/core/errors/app_error.dart';
import 'package:lala/data/services/parent_auth_service.dart';
import 'package:lala/presentation/view_models/base_state.dart';

class ParentAuthState extends BaseState {
  const ParentAuthState({
    super.isLoading,
    super.errorMessage,
    super.error,
    this.userUid,
  });

  final String? userUid;

  @override
  ParentAuthState copyWith({
    bool? isLoading,
    String? errorMessage,
    AppError? error,
    bool clearError = false,
    bool clearErrorMessage = false,
    String? userUid,
    bool clearUserUid = false,
  }) {
    return ParentAuthState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearErrorMessage
          ? null
          : errorMessage ?? this.errorMessage,
      error: clearError ? null : error ?? this.error,
      userUid: clearUserUid ? null : userUid ?? this.userUid,
    );
  }
}

class ParentAuthViewModel extends BaseViewModel<ParentAuthState> {
  ParentAuthViewModel(this._service) : super(const ParentAuthState());

  final ParentAuthService _service;

  Future<bool> signIn({required String email, required String password}) async {
    final userUid = await executeWithErrorHandling(
      () => _service.signIn(email: email, password: password),
    );
    if (userUid == null) return false;

    state = state.copyWith(userUid: userUid);
    return true;
  }

  Future<bool> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    final parent = await executeWithErrorHandling(
      () => _service.register(
        firstName: firstName,
        lastName: lastName,
        email: email,
        password: password,
      ),
    );
    if (parent == null) return false;

    state = state.copyWith(userUid: parent.uid);
    return true;
  }
}
