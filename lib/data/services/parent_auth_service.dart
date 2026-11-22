import 'package:lala/core/models/parent_model.dart';
import 'package:lala/data/repositories/parent_auth_repository.dart';

class ParentAuthService {
  const ParentAuthService(this._repository);

  final ParentAuthRepository _repository;

  Future<String> signIn({required String email, required String password}) {
    return _repository.signIn(
      email: email.trim().toLowerCase(),
      password: password,
    );
  }

  Future<ParentModel> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) {
    return _repository.register(
      firstName: firstName.trim(),
      lastName: lastName.trim(),
      email: email.trim().toLowerCase(),
      password: password,
    );
  }

  Future<void> deleteAccount() {
    return _repository.deleteAccount();
  }
}
