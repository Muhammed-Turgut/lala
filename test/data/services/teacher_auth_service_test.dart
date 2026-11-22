import 'package:flutter_test/flutter_test.dart';
import 'package:lala/core/models/teacher_model.dart';
import 'package:lala/data/repositories/teacher_auth_repository.dart';
import 'package:lala/data/services/teacher_auth_service.dart';

void main() {
  late _FakeTeacherAuthRepository repository;
  late TeacherAuthService service;

  setUp(() {
    repository = _FakeTeacherAuthRepository();
    service = TeacherAuthService(repository);
  });

  test('normalizes sign-in email but preserves password', () async {
    await service.signIn(email: '  Ali@Example.COM  ', password: ' pass ');

    expect(repository.email, 'ali@example.com');
    expect(repository.password, ' pass ');
  });

  test('normalizes registration fields but preserves password', () async {
    await service.register(
      firstName: ' Ali ',
      lastName: ' Veli ',
      email: ' Ali@Example.COM ',
      password: ' pass ',
    );

    expect(repository.firstName, 'Ali');
    expect(repository.lastName, 'Veli');
    expect(repository.email, 'ali@example.com');
    expect(repository.password, ' pass ');
  });

  test('deleteAccount calls repository deleteAccount', () async {
    await service.deleteAccount();
    expect(repository.deleteCalled, isTrue);
  });
}

class _FakeTeacherAuthRepository implements TeacherAuthRepository {
  String? firstName;
  String? lastName;
  String? email;
  String? password;
  bool deleteCalled = false;

  @override
  Future<String> signIn({
    required String email,
    required String password,
  }) async {
    this.email = email;
    this.password = password;
    return 'teacher-uid';
  }

  @override
  Future<TeacherModel> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    this.firstName = firstName;
    this.lastName = lastName;
    this.email = email;
    this.password = password;
    return TeacherModel(
      uid: 'teacher-uid',
      firstName: firstName,
      lastName: lastName,
      email: email,
      createdAt: DateTime.utc(2025),
    );
  }

  @override
  Future<void> deleteAccount() async {
    deleteCalled = true;
  }
}
