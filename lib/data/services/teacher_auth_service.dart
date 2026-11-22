import 'package:lala/core/models/teacher_model.dart';
import 'package:lala/data/repositories/teacher_auth_repository.dart';

class TeacherAuthService {
  const TeacherAuthService(this._repository);

  final TeacherAuthRepository _repository;

  Future<String> signIn({required String email, required String password}) {
    return _repository.signIn(
      email: email.trim().toLowerCase(),
      password: password,
    );
  }

  Future<TeacherModel> register({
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
