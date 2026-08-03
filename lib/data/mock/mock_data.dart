import 'package:edu_connect/core/constants/app_roles.dart';
import 'package:edu_connect/data/models/attendance_model.dart';
import 'package:edu_connect/data/models/fee_model.dart';
import 'package:edu_connect/data/models/homework_model.dart';
import 'package:edu_connect/data/models/notice_model.dart';
import 'package:edu_connect/data/models/student_model.dart';
import 'package:edu_connect/data/models/teacher_model.dart';
import 'package:edu_connect/data/models/user_model.dart';
import 'package:edu_connect/domain/entities/attendance_entity.dart';
import 'package:edu_connect/domain/entities/fee_entity.dart';
import 'package:edu_connect/domain/entities/homework_entity.dart';
import 'package:edu_connect/domain/entities/notice_entity.dart';

/// Rich in-memory data for demo mode when Firebase is not configured.
abstract final class MockData {
  static const String schoolId = 'school_demo_001';
  static const String class10Id = 'class_10';
  static const String sectionAId = 'section_a';

  static final DateTime _now = DateTime.now();
  static final DateTime _schoolYearStart = DateTime(_now.year, 4, 1);

  // ---------------------------------------------------------------------------
  // Demo credentials
  // ---------------------------------------------------------------------------

  static const Map<String, String> demoCredentials = {
    'admin@educonnect.demo': 'admin123',
    'teacher@educonnect.demo': 'teacher123',
    'student@educonnect.demo': 'student123',
    'parent@educonnect.demo': 'parent123',
    'accountant@educonnect.demo': 'accountant123',
    'librarian@educonnect.demo': 'librarian123',
    'transport@educonnect.demo': 'transport123',
    'principal@educonnect.demo': 'principal123',
  };

  static const Map<String, String> displayNames = {
    'admin@educonnect.demo': 'Aarav Sharma',
    'teacher@educonnect.demo': 'Priya Nair',
    'student@educonnect.demo': 'Rohan Mehta',
    'parent@educonnect.demo': 'Sunita Mehta',
    'accountant@educonnect.demo': 'Vikram Singh',
    'librarian@educonnect.demo': 'Anita Desai',
    'transport@educonnect.demo': 'Rajesh Kumar',
    'principal@educonnect.demo': 'Dr. Meera Iyer',
  };

  static UserRole roleForEmail(String email) {
    return switch (email.toLowerCase()) {
      'admin@educonnect.demo' => UserRole.admin,
      'principal@educonnect.demo' => UserRole.principal,
      'teacher@educonnect.demo' => UserRole.teacher,
      'student@educonnect.demo' => UserRole.student,
      'parent@educonnect.demo' => UserRole.parent,
      'accountant@educonnect.demo' => UserRole.accountant,
      'librarian@educonnect.demo' => UserRole.librarian,
      'transport@educonnect.demo' => UserRole.transportManager,
      _ => UserRole.student,
    };
  }

  static UserModel userForEmail(String email) {
    final normalized = email.toLowerCase();
    final role = roleForEmail(normalized);
    final id = 'user_${role.name}';
    return UserModel(
      id: id,
      email: normalized,
      phone: '+91-98765${role.index.toString().padLeft(5, '0')}',
      displayName: displayNames[normalized] ?? role.displayName,
      role: role,
      schoolId: schoolId,
      schoolName: 'Green Valley International School',
      photoUrl: null,
      isActive: true,
      createdAt: _schoolYearStart,
      lastLoginAt: _now,
      metadata: const {'demo': true},
    );
  }

  static bool validateCredentials(String email, String password) {
    final normalizedEmail = email.trim().toLowerCase();
    return demoCredentials[normalizedEmail] == password;
  }

  // ---------------------------------------------------------------------------
  // Students
  // ---------------------------------------------------------------------------

  static final List<StudentModel> students = [
    StudentModel(
      id: 'student_001',
      userId: 'user_student',
      schoolId: schoolId,
      admissionNumber: 'ADM-2024-001',
      firstName: 'Rahul',
      lastName: 'Sharma',
      classId: class10Id,
      sectionId: sectionAId,
      rollNumber: '01',
      dateOfBirth: DateTime(2010, 5, 15),
      gender: 'Male',
      bloodGroup: 'B+',
      address: '12 MG Road, Pune',
      parentIds: const ['parent_001'],
      isActive: true,
      createdAt: _schoolYearStart,
    ),
    StudentModel(
      id: 'student_002',
      userId: 'user_student_002',
      schoolId: schoolId,
      admissionNumber: 'ADM-2024-002',
      firstName: 'Priya',
      lastName: 'Patel',
      classId: class10Id,
      sectionId: sectionAId,
      rollNumber: '02',
      dateOfBirth: DateTime(2010, 8, 22),
      gender: 'Female',
      bloodGroup: 'O+',
      address: '45 FC Road, Pune',
      parentIds: const ['parent_002'],
      isActive: true,
      createdAt: _schoolYearStart,
    ),
    StudentModel(
      id: 'student_003',
      userId: 'user_student_003',
      schoolId: schoolId,
      admissionNumber: 'ADM-2024-003',
      firstName: 'Arjun',
      lastName: 'Mehta',
      classId: class10Id,
      sectionId: sectionAId,
      rollNumber: '03',
      dateOfBirth: DateTime(2010, 3, 10),
      gender: 'Male',
      bloodGroup: 'A+',
      address: '78 Koregaon Park, Pune',
      parentIds: const ['parent_003'],
      isActive: true,
      createdAt: _schoolYearStart,
    ),
    StudentModel(
      id: 'student_004',
      userId: 'user_student_004',
      schoolId: schoolId,
      admissionNumber: 'ADM-2024-004',
      firstName: 'Sneha',
      lastName: 'Desai',
      classId: class10Id,
      sectionId: sectionAId,
      rollNumber: '04',
      dateOfBirth: DateTime(2010, 11, 5),
      gender: 'Female',
      bloodGroup: 'AB+',
      address: '23 Baner Road, Pune',
      parentIds: const ['parent_004'],
      isActive: true,
      createdAt: _schoolYearStart,
    ),
    StudentModel(
      id: 'student_005',
      userId: 'user_student_005',
      schoolId: schoolId,
      admissionNumber: 'ADM-2024-005',
      firstName: 'Vikram',
      lastName: 'Singh',
      classId: class10Id,
      sectionId: sectionAId,
      rollNumber: '05',
      dateOfBirth: DateTime(2010, 1, 28),
      gender: 'Male',
      bloodGroup: 'B-',
      address: '56 Wakad, Pune',
      parentIds: const ['parent_005'],
      isActive: true,
      createdAt: _schoolYearStart,
    ),
  ];

  // ---------------------------------------------------------------------------
  // Teachers
  // ---------------------------------------------------------------------------

  static final List<TeacherModel> teachers = [
    TeacherModel(
      id: 'teacher_001',
      userId: 'user_teacher',
      schoolId: schoolId,
      employeeId: 'EMP-T-001',
      firstName: 'Anita',
      lastName: 'Verma',
      subjects: const ['Mathematics', 'Physics'],
      classIds: const [class10Id],
      sectionIds: const [sectionAId],
      department: 'Science',
      qualification: 'M.Sc. Mathematics',
      phone: '+91-9876543210',
      email: 'teacher@educonnect.com',
      isActive: true,
      joiningDate: DateTime(2018, 6, 1),
    ),
    TeacherModel(
      id: 'teacher_002',
      userId: 'user_teacher_002',
      schoolId: schoolId,
      employeeId: 'EMP-T-002',
      firstName: 'Rajesh',
      lastName: 'Kumar',
      subjects: const ['English', 'Hindi'],
      classIds: const [class10Id],
      sectionIds: const [sectionAId],
      department: 'Languages',
      qualification: 'M.A. English',
      phone: '+91-9876543211',
      email: 'rajesh.kumar@educonnect.com',
      isActive: true,
      joiningDate: DateTime(2019, 7, 15),
    ),
    TeacherModel(
      id: 'teacher_003',
      userId: 'user_teacher_003',
      schoolId: schoolId,
      employeeId: 'EMP-T-003',
      firstName: 'Meera',
      lastName: 'Joshi',
      subjects: const ['Chemistry', 'Biology'],
      classIds: const [class10Id],
      sectionIds: const [sectionAId],
      department: 'Science',
      qualification: 'M.Sc. Chemistry',
      phone: '+91-9876543212',
      email: 'meera.joshi@educonnect.com',
      isActive: true,
      joiningDate: DateTime(2020, 4, 1),
    ),
  ];

  // ---------------------------------------------------------------------------
  // Attendance (today)
  // ---------------------------------------------------------------------------

  static List<AttendanceModel> attendanceForDate(DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    final statuses = [
      AttendanceStatus.present,
      AttendanceStatus.present,
      AttendanceStatus.absent,
      AttendanceStatus.late,
      AttendanceStatus.present,
    ];

    return List.generate(students.length, (index) {
      final student = students[index];
      return AttendanceModel(
        id: 'att_${student.id}_${normalized.millisecondsSinceEpoch}',
        studentId: student.id,
        classId: class10Id,
        sectionId: sectionAId,
        schoolId: schoolId,
        date: normalized,
        status: statuses[index],
        markedBy: 'teacher_001',
        markedAt: normalized.add(const Duration(hours: 9)),
        remarks: statuses[index] == AttendanceStatus.absent ? 'Sick leave' : null,
      );
    });
  }

  static Map<String, int> attendanceStatsForDate(DateTime date) {
    final records = attendanceForDate(date);
    return {
      'total': records.length,
      'present': records
          .where((r) => r.status == AttendanceStatus.present)
          .length,
      'absent':
          records.where((r) => r.status == AttendanceStatus.absent).length,
      'late': records.where((r) => r.status == AttendanceStatus.late).length,
      'halfDay':
          records.where((r) => r.status == AttendanceStatus.halfDay).length,
      'excused':
          records.where((r) => r.status == AttendanceStatus.excused).length,
    };
  }

  // ---------------------------------------------------------------------------
  // Fees
  // ---------------------------------------------------------------------------

  static final List<FeeModel> fees = [
    FeeModel(
      id: 'fee_001',
      studentId: 'student_001',
      schoolId: schoolId,
      feeType: 'Tuition Fee',
      amount: 25000,
      paidAmount: 25000,
      dueDate: DateTime(_now.year, 4, 15),
      status: FeeStatus.paid,
      academicYear: '${_now.year}-${_now.year + 1}',
      term: 'Term 1',
      description: 'First term tuition fee',
      receiptNumber: 'RCP-2024-001',
      paidAt: DateTime(_now.year, 4, 10),
      createdAt: _schoolYearStart,
    ),
    FeeModel(
      id: 'fee_002',
      studentId: 'student_001',
      schoolId: schoolId,
      feeType: 'Transport Fee',
      amount: 8000,
      paidAmount: 4000,
      dueDate: DateTime(_now.year, _now.month, _now.day + 5),
      status: FeeStatus.partial,
      academicYear: '${_now.year}-${_now.year + 1}',
      term: 'Term 1',
      description: 'School bus transport fee',
      createdAt: _schoolYearStart,
    ),
    FeeModel(
      id: 'fee_003',
      studentId: 'student_002',
      schoolId: schoolId,
      feeType: 'Tuition Fee',
      amount: 25000,
      paidAmount: 0,
      dueDate: DateTime(_now.year, _now.month, _now.day - 10),
      status: FeeStatus.overdue,
      academicYear: '${_now.year}-${_now.year + 1}',
      term: 'Term 1',
      description: 'First term tuition fee',
      createdAt: _schoolYearStart,
    ),
    FeeModel(
      id: 'fee_004',
      studentId: 'student_003',
      schoolId: schoolId,
      feeType: 'Exam Fee',
      amount: 1500,
      paidAmount: 0,
      dueDate: DateTime(_now.year, _now.month + 1, 1),
      status: FeeStatus.pending,
      academicYear: '${_now.year}-${_now.year + 1}',
      term: 'Term 1',
      description: 'Mid-term examination fee',
      createdAt: _schoolYearStart,
    ),
    FeeModel(
      id: 'fee_005',
      studentId: 'student_004',
      schoolId: schoolId,
      feeType: 'Library Fee',
      amount: 500,
      paidAmount: 500,
      dueDate: DateTime(_now.year, 5, 1),
      status: FeeStatus.paid,
      academicYear: '${_now.year}-${_now.year + 1}',
      term: 'Annual',
      receiptNumber: 'RCP-2024-045',
      paidAt: DateTime(_now.year, 4, 28),
      createdAt: _schoolYearStart,
    ),
  ];

  // ---------------------------------------------------------------------------
  // Homework
  // ---------------------------------------------------------------------------

  static final List<HomeworkModel> homework = [
    HomeworkModel(
      id: 'hw_001',
      schoolId: schoolId,
      classId: class10Id,
      sectionId: sectionAId,
      subjectId: 'subject_math',
      title: 'Chapter 5 - Quadratic Equations',
      description: 'Solve exercises 5.1 to 5.3 from the textbook.',
      assignedBy: 'teacher_001',
      assignedAt: _now.subtract(const Duration(days: 1)),
      dueDate: _now.add(const Duration(days: 2)),
      status: HomeworkStatus.active,
      attachments: const ['quadratic_equations.pdf'],
    ),
    HomeworkModel(
      id: 'hw_002',
      schoolId: schoolId,
      classId: class10Id,
      sectionId: sectionAId,
      subjectId: 'subject_english',
      title: 'Essay: My Favourite Book',
      description: 'Write a 500-word essay on your favourite book.',
      assignedBy: 'teacher_002',
      assignedAt: _now.subtract(const Duration(days: 2)),
      dueDate: _now.add(const Duration(days: 5)),
      status: HomeworkStatus.active,
    ),
    HomeworkModel(
      id: 'hw_003',
      schoolId: schoolId,
      classId: class10Id,
      sectionId: sectionAId,
      subjectId: 'subject_science',
      title: 'Lab Report: Acid-Base Titration',
      description: 'Submit the lab report with observations and conclusions.',
      assignedBy: 'teacher_003',
      assignedAt: _now.subtract(const Duration(days: 7)),
      dueDate: _now.subtract(const Duration(days: 1)),
      status: HomeworkStatus.completed,
    ),
  ];

  // ---------------------------------------------------------------------------
  // Notices
  // ---------------------------------------------------------------------------

  static final List<NoticeModel> notices = [
    NoticeModel(
      id: 'notice_001',
      schoolId: schoolId,
      title: 'Annual Sports Day - 15th August',
      body:
          'The Annual Sports Day will be held on 15th August. All students must '
          'wear their house uniforms. Parents are welcome to attend.',
      type: NoticeType.event,
      priority: NoticePriority.high,
      publishedBy: 'user_principal',
      publishedAt: _now.subtract(const Duration(days: 3)),
      expiresAt: _now.add(const Duration(days: 30)),
      targetRoles: const ['student', 'parent', 'teacher'],
      isPinned: true,
    ),
    NoticeModel(
      id: 'notice_002',
      schoolId: schoolId,
      title: 'Mid-Term Examination Schedule',
      body:
          'Mid-term examinations for Classes 9-12 will begin from next Monday. '
          'Please check the detailed timetable on the notice board.',
      type: NoticeType.academic,
      priority: NoticePriority.urgent,
      publishedBy: 'user_admin',
      publishedAt: _now.subtract(const Duration(days: 1)),
      expiresAt: _now.add(const Duration(days: 14)),
      targetRoles: const ['student', 'parent', 'teacher'],
      targetClassIds: const [class10Id],
      isPinned: true,
    ),
    NoticeModel(
      id: 'notice_003',
      schoolId: schoolId,
      title: 'Fee Payment Reminder',
      body:
          'This is a reminder that Term 1 fees are due by the end of this month. '
          'Late payments will incur a penalty of Rs. 500.',
      type: NoticeType.fee,
      priority: NoticePriority.normal,
      publishedBy: 'user_accountant',
      publishedAt: _now.subtract(const Duration(days: 5)),
      expiresAt: _now.add(const Duration(days: 20)),
      targetRoles: const ['parent'],
    ),
    NoticeModel(
      id: 'notice_004',
      schoolId: schoolId,
      title: 'Independence Day Holiday',
      body: 'School will remain closed on 15th August for Independence Day.',
      type: NoticeType.holiday,
      priority: NoticePriority.normal,
      publishedBy: 'user_admin',
      publishedAt: _now.subtract(const Duration(days: 7)),
      expiresAt: DateTime(_now.year, 8, 16),
      targetRoles: const ['student', 'parent', 'teacher', 'admin'],
    ),
    NoticeModel(
      id: 'notice_005',
      schoolId: schoolId,
      title: 'Parent-Teacher Meeting',
      body:
          'A PTM is scheduled for this Saturday from 9 AM to 12 PM. '
          'All parents are requested to attend.',
      type: NoticeType.general,
      priority: NoticePriority.high,
      publishedBy: 'user_principal',
      publishedAt: _now.subtract(const Duration(hours: 12)),
      expiresAt: _now.add(const Duration(days: 7)),
      targetRoles: const ['parent', 'teacher'],
    ),
  ];
}
