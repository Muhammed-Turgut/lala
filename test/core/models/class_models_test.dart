import 'package:flutter_test/flutter_test.dart';
import 'package:lala/core/models/attendance_model.dart';
import 'package:lala/core/models/chat_item_model.dart';
import 'package:lala/core/models/chat_message_model.dart';
import 'package:lala/core/models/class_feed_model.dart';
import 'package:lala/core/models/class_gallery_item_model.dart';
import 'package:lala/core/models/class_homework_model.dart';
import 'package:lala/core/models/class_model.dart';
import 'package:lala/core/models/schedule_item_model.dart';

void main() {
  group('ClassHomeworkModel', () {
    test('serializes to and from a map including per-student completion', () {
      final hw = ClassHomeworkModel(
        id: 'hw-1',
        courseName: 'Matematik',
        description: 'Kesirler testi',
        dueDate: 'Yarın, 17:00',
        isCompleted: false,
        completedStudentUids: const ['s1'],
        classId: '4-A',
        teacherUid: 't1',
        createdAt: DateTime.utc(2026, 11, 24),
      );

      final map = hw.toMap();
      final fromMap = ClassHomeworkModel.fromMap(map, 'hw-1');
      expect(fromMap.id, 'hw-1');
      expect(fromMap.courseName, 'Matematik');
      expect(fromMap.isCompletedFor('s1'), isTrue);
      expect(fromMap.isCompletedFor('s2'), isFalse);
      expect(fromMap.classId, '4-A');
    });
  });

  group('ClassFeedModel', () {
    test('serializes to and from a map', () {
      final feed = ClassFeedModel(
        id: 'feed-1',
        title: 'Gezi Duyurusu',
        content: 'Yarın müze gezisi var.',
        teacherName: 'Ahmet Hoca',
        teacherBranch: 'Tarih',
        date: '2026-11-24',
        classId: '4-A',
        commentCount: 3,
        createdAt: DateTime.utc(2026, 11, 24),
      );

      final map = feed.toMap();
      final fromMap = ClassFeedModel.fromMap(map, 'feed-1');
      expect(fromMap.id, 'feed-1');
      expect(fromMap.title, 'Gezi Duyurusu');
      expect(fromMap.commentCount, 3);
    });
  });

  group('ScheduleItemModel', () {
    test('serializes to and from a map', () {
      const item = ScheduleItemModel(
        id: 'sch-1',
        dayIndex: 0,
        startTime: '09:00',
        endTime: '09:40',
        courseName: 'Türkçe',
        topicTitle: 'Paragraf',
        teacherName: 'Fatma Öğretmen',
        classroom: '4-A',
        status: ScheduleStatus.active,
        classId: '4-A',
      );

      final map = item.toMap();
      final fromMap = ScheduleItemModel.fromMap(map, 'sch-1');
      expect(fromMap.status, ScheduleStatus.active);
      expect(fromMap.startTime, '09:00');
    });
  });

  group('AttendanceRecordModel', () {
    test('serializes to and from a map', () {
      const record = AttendanceRecordModel(
        id: 'att-1',
        classId: '4-A',
        studentId: 's1',
        studentName: 'Zeynep',
        date: '2026-11-24',
        courseName: 'Matematik',
        time: '09:00',
        status: AttendanceStatus.absent,
      );

      final map = record.toMap();
      final fromMap = AttendanceRecordModel.fromMap(map, 'att-1');
      expect(fromMap.status, AttendanceStatus.absent);
      expect(fromMap.studentName, 'Zeynep');
    });
  });

  group('ClassModel', () {
    test('serializes to and from a map', () {
      const cls = ClassModel(
        id: '4-A',
        name: '4-A Sınıfı',
        grade: '4. Sınıf',
        studentCount: 25,
        teacherUids: ['t1'],
        studentUids: ['s1', 's2'],
      );

      final map = cls.toMap();
      final fromMap = ClassModel.fromMap(map, '4-A');
      expect(fromMap.name, '4-A Sınıfı');
      expect(fromMap.studentCount, 25);
    });
  });

  group('ChatItemModel & ChatMessageModel', () {
    test('resolves viewer-specific titles and serializes chat & message', () {
      const chat = ChatItemModel(
        id: 'c1',
        studentIndex: 0,
        title: 'Ayla Yılmaz (Deniz Velisi)',
        subtitle: '4-A Velisi',
        lastMessage: 'Merhaba',
        time: '14:00',
        category: ChatCategory.teachers,
        participantUids: ['t1', 'p1'],
        teacherUid: 't1',
        teacherName: 'Canan Arslan',
        teacherBranch: 'Sınıf Öğretmeni',
        parentUid: 'p1',
        parentName: 'Ayla Yılmaz',
        studentName: 'Deniz',
        className: '4-A',
      );
      final fromChat = ChatItemModel.fromMap(chat.toMap(), 'c1');
      expect(fromChat.displayTitleFor('p1'), 'Canan Arslan');
      expect(fromChat.displaySubtitleFor('p1'), 'Sınıf Öğretmeni (4-A)');
      expect(fromChat.displayTitleFor('t1'), 'Ayla Yılmaz (Deniz Velisi)');
      expect(fromChat.displaySubtitleFor('t1'), '4-A Velisi');

      const message = ChatMessageModel(
        id: 'm1',
        chatId: 'c1',
        senderUid: 'p1',
        senderName: 'Ayla Yılmaz',
        text: 'Teşekkürler',
        time: '14:01',
        isMe: true,
      );
      final fromMsg = ChatMessageModel.fromMap(
        message.toMap(),
        docId: 'm1',
        currentUserId: 'p1',
      );
      expect(fromMsg.isMe, true);
    });
  });

  group('ClassGalleryItemModel', () {
    test('serializes to and from a map', () {
      final galleryItem = ClassGalleryItemModel(
        id: 'gal-1',
        classId: '4-A',
        imageUrl: 'assets/images/school1.png',
        teacherUid: 'teacher-1',
        teacherName: 'Ahmet Yilmaz',
        teacherBranch: 'Matematik',
        caption: 'Müze Gezisi',
        createdAt: DateTime.utc(2026, 11, 24),
      );

      final map = galleryItem.toMap();
      final fromMap = ClassGalleryItemModel.fromMap(map, 'gal-1');
      expect(fromMap.id, 'gal-1');
      expect(fromMap.classId, '4-A');
      expect(fromMap.teacherName, 'Ahmet Yilmaz');
      expect(fromMap.teacherBranch, 'Matematik');
      expect(fromMap.caption, 'Müze Gezisi');
    });
  });
}
