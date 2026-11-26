import 'package:flutter_test/flutter_test.dart';
import 'package:lala/core/models/parent_model.dart';
import 'package:lala/core/models/student_model.dart';
import 'package:lala/core/models/teacher_model.dart';

void main() {
  group('TeacherModel', () {
    test('serializes to and from a map', () {
      final teacher = TeacherModel(
        uid: 'teacher-1',
        firstName: 'Ada',
        lastName: 'Yilmaz',
        email: 'ada@example.com',
        phoneNumber: '5551234567',
        schoolName: 'Lala School',
        subject: 'Mathematics',
        title: 'Matematik Öğretmeni',
        photoUrl: 'https://example.com/avatar.png',
        consultationDays: 'Salı & Perşembe',
        consultationHours: '14:30 - 15:30',
        classIds: const ['4-A', '2-B'],
        createdAt: DateTime.utc(2026, 11, 21),
      );

      expect(TeacherModel.fromMap(teacher.toMap()).toMap(), teacher.toMap());
    });
  });

  group('ParentModel', () {
    test('serializes linked child UIDs and class map to and from a map', () {
      final parent = ParentModel(
        uid: 'parent-1',
        firstName: 'Ayla',
        lastName: 'Yilmaz',
        email: 'ayla@example.com',
        photoUrl: 'https://example.com/parent.png',
        childUids: const ['student-1', 'student-2'],
        childClassMap: const {'student-1': '4a-1001', 'student-2': '2b-1002'},
        createdAt: DateTime.utc(2026, 11, 21),
      );

      final roundTrip = ParentModel.fromMap(parent.toMap());
      expect(roundTrip.toMap(), parent.toMap());
      expect(roundTrip.fullName, 'Ayla Yilmaz');
      expect(roundTrip.childClassMap['student-1'], '4a-1001');
    });
  });

  group('StudentModel', () {
    test('serializes parent UIDs to and from a map', () {
      final student = StudentModel(
        uid: 'student-1',
        firstName: 'Deniz',
        lastName: 'Yilmaz',
        schoolName: 'Lala School',
        className: '3-A',
        parentUids: const ['parent-1', 'parent-2'],
        createdAt: DateTime.utc(2026, 11, 21),
      );

      expect(StudentModel.fromMap(student.toMap()).toMap(), student.toMap());
    });
  });
}
