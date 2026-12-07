import 'package:edu_connect/core/constants/app_roles.dart';
import 'package:edu_connect/data/models/attendance_model.dart';
import 'package:edu_connect/data/models/bus_model.dart';
import 'package:edu_connect/data/models/certificate_model.dart';
import 'package:edu_connect/data/models/chat_message_model.dart';
import 'package:edu_connect/data/models/chat_room_model.dart';
import 'package:edu_connect/data/models/exam_result_model.dart';
import 'package:edu_connect/data/models/fee_model.dart';
import 'package:edu_connect/data/models/homework_model.dart';
import 'package:edu_connect/data/models/hostel_room_model.dart';
import 'package:edu_connect/data/models/inventory_item_model.dart';
import 'package:edu_connect/data/models/library_book_model.dart';
import 'package:edu_connect/data/models/notice_model.dart';
import 'package:edu_connect/data/models/parent_model.dart';
import 'package:edu_connect/data/models/school_event_model.dart';
import 'package:edu_connect/data/models/school_model.dart';
import 'package:edu_connect/data/models/staff_model.dart';
import 'package:edu_connect/data/models/online_class_model.dart';
import 'package:edu_connect/data/models/student_model.dart';
import 'package:edu_connect/data/models/study_material_model.dart';
import 'package:edu_connect/data/models/teacher_model.dart';
import 'package:edu_connect/data/models/timetable_entry_model.dart';
import 'package:edu_connect/data/models/user_model.dart';
import 'package:edu_connect/domain/entities/attendance_entity.dart';
import 'package:edu_connect/domain/entities/fee_entity.dart';
import 'package:edu_connect/domain/entities/fuel_log_entity.dart';
import 'package:edu_connect/domain/entities/homework_entity.dart';
import 'package:edu_connect/domain/entities/exam_entity.dart';
import 'package:edu_connect/domain/entities/expense_entity.dart';
import 'package:edu_connect/domain/entities/maintenance_record_entity.dart';
import 'package:edu_connect/domain/entities/notice_entity.dart';
import 'package:edu_connect/domain/entities/online_class_entity.dart';
import 'package:edu_connect/domain/entities/school_entity.dart';
import 'package:edu_connect/domain/entities/study_material_entity.dart';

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
    'superadmin@educonnect.demo': 'superadmin123',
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
    'superadmin@educonnect.demo': 'Platform Owner',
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
      'superadmin@educonnect.demo' => UserRole.superAdmin,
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
    // The Super Admin runs the whole platform, not any one school — it has
    // no schoolId/schoolName of its own and sees every school's record
    // through the Super Admin panel instead of a single tenant's data.
    final isPlatformOwner = role == UserRole.superAdmin;
    return UserModel(
      id: id,
      email: normalized,
      phone: '+91-98765${role.index.toString().padLeft(5, '0')}',
      displayName: displayNames[normalized] ?? role.displayName,
      role: role,
      schoolId: isPlatformOwner ? null : schoolId,
      schoolName: isPlatformOwner ? null : 'Green Valley International School',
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

  static String? emailForRole(UserRole role) {
    for (final entry in demoCredentials.entries) {
      if (roleForEmail(entry.key) == role) return entry.key;
    }
    return null;
  }

  static UserModel userForRole(UserRole role) {
    final email = emailForRole(role);
    if (email == null) {
      throw StateError('No demo user for role: $role');
    }
    return userForEmail(email);
  }

  // ---------------------------------------------------------------------------
  // Schools (tenants) — managed from the Super Admin panel
  // ---------------------------------------------------------------------------

  /// Mutable so the Super Admin panel can add/edit/activate/deactivate
  /// schools in demo mode, same as every other mutable mock list here.
  static final List<SchoolModel> schools = [
    SchoolModel(
      id: schoolId,
      name: 'Green Valley International School',
      isActive: true,
      createdAt: _schoolYearStart,
      subscriptionPlan: SubscriptionPlan.pro,
      subscriptionExpiry: _now.add(const Duration(days: 245)),
      contactEmail: 'admin@educonnect.demo',
      contactPhone: '+91-9876500000',
      address: 'Sector 21, Rohini, New Delhi',
      billingHistory: [
        SchoolPaymentRecord(
          id: 'pay_demo_001',
          amount: 24999,
          currency: 'INR',
          paidAt: _schoolYearStart,
          plan: SubscriptionPlan.pro,
          note: 'Annual Pro plan subscription',
          recordedBy: 'Platform Owner',
        ),
      ],
    ),
    SchoolModel(
      id: 'school_demo_002',
      name: 'Sunrise Public School',
      isActive: true,
      createdAt: _now.subtract(const Duration(days: 30)),
      subscriptionPlan: SubscriptionPlan.basic,
      subscriptionExpiry: _now.add(const Duration(days: 5)),
      contactEmail: 'principal@sunrisepublic.demo',
      contactPhone: '+91-9876511111',
      address: 'MG Road, Pune, Maharashtra',
      billingHistory: [
        SchoolPaymentRecord(
          id: 'pay_demo_002',
          amount: 9999,
          currency: 'INR',
          paidAt: _now.subtract(const Duration(days: 30)),
          plan: SubscriptionPlan.basic,
          note: 'Monthly Basic plan subscription',
          recordedBy: 'Platform Owner',
        ),
      ],
    ),
    SchoolModel(
      id: 'school_demo_003',
      name: 'Oakridge Academy',
      isActive: false,
      createdAt: _now.subtract(const Duration(days: 400)),
      subscriptionPlan: SubscriptionPlan.trial,
      subscriptionExpiry: _now.subtract(const Duration(days: 60)),
      contactEmail: 'office@oakridge.demo',
      contactPhone: '+91-9876522222',
      address: 'Banjara Hills, Hyderabad',
      metadata: const {
        'deactivatedReason': 'Subscription lapsed, payment not renewed',
      },
    ),
  ];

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
        remarks: statuses[index] == AttendanceStatus.absent
            ? 'Sick leave'
            : null,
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
      'absent': records
          .where((r) => r.status == AttendanceStatus.absent)
          .length,
      'late': records.where((r) => r.status == AttendanceStatus.late).length,
      'halfDay': records
          .where((r) => r.status == AttendanceStatus.halfDay)
          .length,
      'excused': records
          .where((r) => r.status == AttendanceStatus.excused)
          .length,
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
    HomeworkModel(
      id: 'hw_004',
      schoolId: schoolId,
      classId: class10Id,
      sectionId: sectionAId,
      subjectId: 'subject_hindi',
      title: 'Poem Recitation Preparation',
      description: 'Memorize the assigned poem for class recitation next week.',
      assignedBy: 'teacher_002',
      assignedAt: _now.subtract(const Duration(hours: 6)),
      dueDate: _now.add(const Duration(days: 7)),
      status: HomeworkStatus.active,
    ),
    HomeworkModel(
      id: 'hw_005',
      schoolId: schoolId,
      classId: class10Id,
      sectionId: sectionAId,
      subjectId: 'subject_math',
      title: 'Practice Set: Trigonometry',
      description: 'Complete problems 1–20 from the supplementary workbook.',
      assignedBy: 'teacher_001',
      assignedAt: _now.subtract(const Duration(days: 3)),
      dueDate: _now.add(const Duration(days: 1)),
      status: HomeworkStatus.active,
      attachments: const ['trigonometry_practice.pdf'],
    ),
  ];

  // ---------------------------------------------------------------------------
  // Study materials
  // ---------------------------------------------------------------------------

  static final List<StudyMaterialModel> studyMaterials = [
    StudyMaterialModel(
      id: 'material_001',
      schoolId: schoolId,
      classId: class10Id,
      sectionId: sectionAId,
      subjectId: 'subject_math',
      title: 'Quadratic Equations — Revision Notes',
      description: 'Summary notes covering all methods from Chapter 5.',
      resourceUrl: 'https://drive.google.com/file/d/demo-quadratic-notes',
      type: StudyMaterialType.document,
      uploadedBy: 'teacher_001',
      uploadedAt: _now.subtract(const Duration(days: 3)),
    ),
    StudyMaterialModel(
      id: 'material_002',
      schoolId: schoolId,
      classId: class10Id,
      sectionId: sectionAId,
      subjectId: 'subject_science',
      title: 'Acid-Base Titration — Lab Recording',
      description: 'Recording of the demonstration for students who missed it.',
      resourceUrl: 'https://youtube.com/watch?v=demo-titration',
      type: StudyMaterialType.video,
      uploadedBy: 'teacher_003',
      uploadedAt: _now.subtract(const Duration(days: 1)),
    ),
    StudyMaterialModel(
      id: 'material_003',
      schoolId: schoolId,
      classId: class10Id,
      sectionId: sectionAId,
      subjectId: 'subject_english',
      title: 'Essay Writing Guide',
      description: 'External reference on structuring a 500-word essay.',
      resourceUrl: 'https://example.com/essay-writing-guide',
      type: StudyMaterialType.link,
      uploadedBy: 'teacher_002',
      uploadedAt: _now.subtract(const Duration(hours: 12)),
    ),
  ];

  // ---------------------------------------------------------------------------
  // Online classes
  // ---------------------------------------------------------------------------

  static final List<OnlineClassModel> onlineClasses = [
    OnlineClassModel(
      id: 'class_001',
      schoolId: schoolId,
      classId: class10Id,
      sectionId: sectionAId,
      subjectId: 'subject_math',
      title: 'Trigonometry Doubt Session',
      meetingUrl: 'https://meet.google.com/demo-trig-doubt',
      scheduledAt: _now.add(const Duration(days: 1, hours: 2)),
      durationMinutes: 45,
      hostedBy: 'teacher_001',
      status: OnlineClassStatus.scheduled,
    ),
    OnlineClassModel(
      id: 'class_002',
      schoolId: schoolId,
      classId: class10Id,
      sectionId: sectionAId,
      subjectId: 'subject_science',
      title: 'Acid-Base Titration — Live Demo',
      meetingUrl: 'https://zoom.us/j/demo-titration',
      scheduledAt: _now.subtract(const Duration(days: 2)),
      durationMinutes: 60,
      hostedBy: 'teacher_003',
      status: OnlineClassStatus.ended,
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
    NoticeModel(
      id: 'notice_006',
      schoolId: schoolId,
      title: 'Library Week Celebration',
      body:
          'Library Week begins Monday. Students can participate in book reviews, '
          'storytelling, and reading challenges.',
      type: NoticeType.event,
      priority: NoticePriority.normal,
      publishedBy: 'user_librarian',
      publishedAt: _now.subtract(const Duration(days: 2)),
      expiresAt: _now.add(const Duration(days: 10)),
      targetRoles: const ['student', 'teacher'],
    ),
    NoticeModel(
      id: 'notice_007',
      schoolId: schoolId,
      title: 'Bus Route Change — Route 3',
      body:
          'Route 3 pickup times are revised from next Monday. '
          'Please check the updated schedule on the transport portal.',
      type: NoticeType.general,
      priority: NoticePriority.high,
      publishedBy: 'user_transportmanager',
      publishedAt: _now.subtract(const Duration(days: 1)),
      expiresAt: _now.add(const Duration(days: 14)),
      targetRoles: const ['parent', 'student'],
    ),
    NoticeModel(
      id: 'notice_008',
      schoolId: schoolId,
      title: 'Science Exhibition Registration',
      body:
          'Registration for the inter-school science exhibition is open. '
          'Submit project proposals by Friday.',
      type: NoticeType.academic,
      priority: NoticePriority.normal,
      publishedBy: 'user_teacher',
      publishedAt: _now.subtract(const Duration(hours: 8)),
      expiresAt: _now.add(const Duration(days: 5)),
      targetRoles: const ['student', 'teacher'],
      targetClassIds: const [class10Id],
    ),
  ];

  // ---------------------------------------------------------------------------
  // Exams
  // ---------------------------------------------------------------------------

  static final List<ExamEntity> exams = [
    ExamEntity(
      id: 'exam_001',
      schoolId: schoolId,
      name: 'Mid-Term Examination',
      type: 'term',
      classId: class10Id,
      startDate: _now.add(const Duration(days: 14)),
      endDate: _now.add(const Duration(days: 21)),
      totalMarks: 100,
      passingMarks: 35,
      status: ExamStatus.scheduled,
      academicYear: '${_now.year}-${_now.year + 1}',
      term: 'Term 1',
      instructions: 'Bring school ID and required stationery.',
    ),
    ExamEntity(
      id: 'exam_002',
      schoolId: schoolId,
      name: 'Mathematics Unit Test',
      type: 'unit',
      classId: class10Id,
      subjectId: 'subject_math',
      startDate: _now.add(const Duration(days: 5)),
      endDate: _now.add(const Duration(days: 5)),
      totalMarks: 50,
      passingMarks: 18,
      status: ExamStatus.scheduled,
      academicYear: '${_now.year}-${_now.year + 1}',
      term: 'Term 1',
    ),
    ExamEntity(
      id: 'exam_003',
      schoolId: schoolId,
      name: 'English Literature Assessment',
      type: 'unit',
      classId: class10Id,
      subjectId: 'subject_english',
      startDate: _now.subtract(const Duration(days: 10)),
      endDate: _now.subtract(const Duration(days: 10)),
      totalMarks: 40,
      passingMarks: 14,
      status: ExamStatus.completed,
      academicYear: '${_now.year}-${_now.year + 1}',
      term: 'Term 1',
    ),
    ExamEntity(
      id: 'exam_004',
      schoolId: schoolId,
      name: 'Term 1 Examination',
      type: 'term',
      classId: class10Id,
      startDate: _now.subtract(const Duration(days: 30)),
      endDate: _now.subtract(const Duration(days: 24)),
      totalMarks: 100,
      passingMarks: 35,
      status: ExamStatus.published,
      academicYear: '${_now.year}-${_now.year + 1}',
      term: 'Term 1',
      instructions: 'Report cards available to students and parents.',
    ),
  ];

  // ---------------------------------------------------------------------------
  // Exam results (published report cards)
  // ---------------------------------------------------------------------------

  static final List<ExamResultModel> examResults = [
    ExamResultModel(
      id: 'result_001',
      examId: 'exam_004',
      studentId: 'student_001',
      schoolId: schoolId,
      subject: 'Mathematics',
      marksObtained: 92,
      totalMarks: 100,
      grade: 'A+',
      publishedAt: _now.subtract(const Duration(days: 20)),
    ),
    ExamResultModel(
      id: 'result_002',
      examId: 'exam_004',
      studentId: 'student_001',
      schoolId: schoolId,
      subject: 'Science',
      marksObtained: 88,
      totalMarks: 100,
      grade: 'A',
      publishedAt: _now.subtract(const Duration(days: 20)),
    ),
    ExamResultModel(
      id: 'result_003',
      examId: 'exam_004',
      studentId: 'student_001',
      schoolId: schoolId,
      subject: 'English',
      marksObtained: 85,
      totalMarks: 100,
      grade: 'A',
      publishedAt: _now.subtract(const Duration(days: 20)),
    ),
    ExamResultModel(
      id: 'result_004',
      examId: 'exam_004',
      studentId: 'student_001',
      schoolId: schoolId,
      subject: 'Hindi',
      marksObtained: 90,
      totalMarks: 100,
      grade: 'A+',
      publishedAt: _now.subtract(const Duration(days: 20)),
    ),
    ExamResultModel(
      id: 'result_005',
      examId: 'exam_003',
      studentId: 'student_002',
      schoolId: schoolId,
      subject: 'English',
      marksObtained: 32,
      totalMarks: 40,
      grade: 'B+',
      publishedAt: _now.subtract(const Duration(days: 8)),
    ),
  ];

  // ---------------------------------------------------------------------------
  // Library books
  // ---------------------------------------------------------------------------

  static final List<LibraryBookModel> libraryBooks = [
    LibraryBookModel(
      id: 'book_001',
      schoolId: schoolId,
      title: 'The Discovery of India',
      author: 'Jawaharlal Nehru',
      isbn: '978-0670058017',
      category: 'History',
      totalCopies: 5,
      availableCopies: 3,
    ),
    LibraryBookModel(
      id: 'book_002',
      schoolId: schoolId,
      title: 'Concepts of Physics',
      author: 'H.C. Verma',
      isbn: '978-8177091878',
      category: 'Science',
      totalCopies: 10,
      availableCopies: 2,
    ),
    LibraryBookModel(
      id: 'book_003',
      schoolId: schoolId,
      title: 'Wings of Fire',
      author: 'A.P.J. Abdul Kalam',
      isbn: '978-8173711461',
      category: 'Biography',
      totalCopies: 4,
      availableCopies: 0,
    ),
    LibraryBookModel(
      id: 'book_004',
      schoolId: schoolId,
      title: 'Mathematics for Class 10',
      author: 'R.D. Sharma',
      isbn: '978-9389187995',
      category: 'Textbook',
      totalCopies: 15,
      availableCopies: 8,
    ),
    LibraryBookModel(
      id: 'book_005',
      schoolId: schoolId,
      title: 'Harry Potter and the Philosopher\'s Stone',
      author: 'J.K. Rowling',
      isbn: '978-0747532699',
      category: 'Fiction',
      totalCopies: 6,
      availableCopies: 4,
    ),
  ];

  // ---------------------------------------------------------------------------
  // Issued library books
  // ---------------------------------------------------------------------------

  static final List<IssuedBookModel> issuedBooks = [
    IssuedBookModel(
      id: 'issued_001',
      schoolId: schoolId,
      bookId: 'book_002',
      studentId: 'student_001',
      issuedAt: _now.subtract(const Duration(days: 10)),
      dueDate: _now.add(const Duration(days: 4)),
    ),
    IssuedBookModel(
      id: 'issued_002',
      schoolId: schoolId,
      bookId: 'book_001',
      studentId: 'student_002',
      issuedAt: _now.subtract(const Duration(days: 12)),
      dueDate: _now.add(const Duration(days: 2)),
    ),
    IssuedBookModel(
      id: 'issued_003',
      schoolId: schoolId,
      bookId: 'book_003',
      studentId: 'student_003',
      issuedAt: _now.subtract(const Duration(days: 18)),
      dueDate: _now.subtract(const Duration(days: 6)),
      fineAmount: 120,
    ),
    IssuedBookModel(
      id: 'issued_004',
      schoolId: schoolId,
      bookId: 'book_004',
      studentId: 'student_004',
      issuedAt: _now.subtract(const Duration(days: 20)),
      dueDate: _now.subtract(const Duration(days: 2)),
      fineAmount: 50,
    ),
  ];

  // ---------------------------------------------------------------------------
  // Transport buses
  // ---------------------------------------------------------------------------

  static final List<BusModel> buses = [
    BusModel(
      id: 'bus_001',
      schoolId: schoolId,
      number: 'GV-01',
      routeName: 'Route 1 — Kothrud',
      driverName: 'Suresh Patil',
      driverPhone: '+91-9876543201',
      capacity: 40,
      occupiedSeats: 36,
      status: 'active',
    ),
    BusModel(
      id: 'bus_002',
      schoolId: schoolId,
      number: 'GV-02',
      routeName: 'Route 2 — Baner',
      driverName: 'Ramesh Yadav',
      driverPhone: '+91-9876543202',
      capacity: 40,
      occupiedSeats: 38,
      status: 'active',
    ),
    BusModel(
      id: 'bus_003',
      schoolId: schoolId,
      number: 'GV-03',
      routeName: 'Route 3 — Wakad',
      driverName: 'Dinesh More',
      driverPhone: '+91-9876543203',
      capacity: 35,
      occupiedSeats: 30,
      status: 'active',
    ),
    BusModel(
      id: 'bus_004',
      schoolId: schoolId,
      number: 'GV-04',
      routeName: 'Route 4 — Hinjewadi',
      driverName: 'Ajay Kulkarni',
      driverPhone: '+91-9876543204',
      capacity: 40,
      occupiedSeats: 0,
      status: 'maintenance',
    ),
  ];

  /// Which bus serves each student's route (no such field exists on
  /// [StudentEntity] yet — see TransportRepository.getBusIdForStudent).
  static const Map<String, String> studentBusAssignments = {
    'student_001': 'bus_001',
    'student_002': 'bus_002',
    'student_003': 'bus_001',
    'student_004': 'bus_003',
  };

  static final List<FuelLogEntity> fuelLogs = [
    FuelLogEntity(
      id: 'fuel_001',
      schoolId: schoolId,
      busId: 'bus_001',
      busNumber: 'GV-01',
      date: _now.subtract(const Duration(days: 3)),
      liters: 45.5,
      costPerLiter: 94.2,
      odometerReading: 52340,
      filledBy: 'Suresh Patil',
    ),
    FuelLogEntity(
      id: 'fuel_002',
      schoolId: schoolId,
      busId: 'bus_002',
      busNumber: 'GV-02',
      date: _now.subtract(const Duration(days: 5)),
      liters: 50.0,
      costPerLiter: 94.2,
      odometerReading: 61820,
      filledBy: 'Ramesh Yadav',
    ),
    FuelLogEntity(
      id: 'fuel_003',
      schoolId: schoolId,
      busId: 'bus_003',
      busNumber: 'GV-03',
      date: _now.subtract(const Duration(days: 9)),
      liters: 38.2,
      costPerLiter: 93.8,
      odometerReading: 47110,
      filledBy: 'Dinesh More',
    ),
  ];

  static final List<MaintenanceRecordEntity> maintenanceRecords = [
    MaintenanceRecordEntity(
      id: 'maint_001',
      schoolId: schoolId,
      busId: 'bus_004',
      busNumber: 'GV-04',
      serviceDate: _now.subtract(const Duration(days: 2)),
      serviceType: 'Brake inspection',
      cost: 4500,
      servicedBy: 'Shivaji Auto Works',
      description: 'Front brake pads replaced, full brake-line check.',
      nextServiceDue: _now.add(const Duration(days: 88)),
    ),
    MaintenanceRecordEntity(
      id: 'maint_002',
      schoolId: schoolId,
      busId: 'bus_001',
      busNumber: 'GV-01',
      serviceDate: _now.subtract(const Duration(days: 40)),
      serviceType: 'Oil change',
      cost: 2200,
      servicedBy: 'Shivaji Auto Works',
      description: 'Engine oil and filter change.',
      nextServiceDue: _now.add(const Duration(days: 10)),
    ),
    MaintenanceRecordEntity(
      id: 'maint_003',
      schoolId: schoolId,
      busId: 'bus_002',
      busNumber: 'GV-02',
      serviceDate: _now.subtract(const Duration(days: 60)),
      serviceType: 'Tyre replacement',
      cost: 18000,
      servicedBy: 'Pune Tyre Hub',
      description: 'All 6 tyres replaced.',
      nextServiceDue: _now.add(const Duration(days: 305)),
    ),
  ];

  static final List<ExpenseEntity> expenses = [
    ExpenseEntity(
      id: 'expense_001',
      schoolId: schoolId,
      category: 'Utilities',
      amount: 18500,
      date: _now.subtract(const Duration(days: 4)),
      paidTo: 'State Electricity Board',
      recordedBy: 'accountant',
      description: 'Monthly electricity bill.',
    ),
    ExpenseEntity(
      id: 'expense_002',
      schoolId: schoolId,
      category: 'Maintenance',
      amount: 7200,
      date: _now.subtract(const Duration(days: 10)),
      paidTo: 'City Facility Services',
      recordedBy: 'accountant',
      description: 'Plumbing repairs in the science block.',
    ),
    ExpenseEntity(
      id: 'expense_003',
      schoolId: schoolId,
      category: 'Supplies',
      amount: 12300,
      date: _now.subtract(const Duration(days: 15)),
      paidTo: 'Vidya Stationery Mart',
      recordedBy: 'accountant',
      description: 'Classroom stationery and lab supplies.',
    ),
    ExpenseEntity(
      id: 'expense_004',
      schoolId: schoolId,
      category: 'Rent',
      amount: 95000,
      date: _now.subtract(const Duration(days: 1)),
      paidTo: 'Property Owner',
      recordedBy: 'accountant',
      description: 'Monthly premises rent.',
    ),
  ];

  // ---------------------------------------------------------------------------
  // Events
  // ---------------------------------------------------------------------------

  static final List<SchoolEventModel> events = [
    SchoolEventModel(
      id: 'event_001',
      schoolId: schoolId,
      title: 'Annual Sports Day',
      description: 'Track and field events for all classes.',
      location: 'School Ground',
      startAt: DateTime(_now.year, 8, 15, 8, 0),
      endAt: DateTime(_now.year, 8, 15, 16, 0),
      type: 'sports',
      registrationCount: 312,
    ),
    SchoolEventModel(
      id: 'event_002',
      schoolId: schoolId,
      title: 'Science Exhibition',
      description: 'Student science projects on display.',
      location: 'Science Block',
      startAt: _now.add(const Duration(days: 20)),
      endAt: _now.add(const Duration(days: 21)),
      type: 'academic',
      registrationCount: 86,
    ),
    SchoolEventModel(
      id: 'event_003',
      schoolId: schoolId,
      title: 'Cultural Fest — Rangoli',
      description: 'Inter-house cultural performances and competitions.',
      location: 'Main Auditorium',
      startAt: _now.add(const Duration(days: 30)),
      endAt: _now.add(const Duration(days: 31)),
      type: 'cultural',
      registrationCount: 204,
    ),
    SchoolEventModel(
      id: 'event_004',
      schoolId: schoolId,
      title: 'Career Guidance Seminar',
      description: 'Guest speakers on higher education and career paths.',
      location: 'Conference Hall',
      startAt: _now.add(const Duration(days: 12)),
      endAt: _now.add(const Duration(days: 12, hours: 3)),
      type: 'seminar',
      registrationCount: 58,
    ),
    SchoolEventModel(
      id: 'event_005',
      schoolId: schoolId,
      title: 'Independence Day',
      description: 'National holiday — school closed.',
      location: 'School Campus',
      startAt: DateTime(_now.year, 8, 15, 0, 0),
      endAt: DateTime(_now.year, 8, 15, 23, 59),
      type: 'holiday',
    ),
  ];

  // ---------------------------------------------------------------------------
  // Staff (non-teaching)
  // ---------------------------------------------------------------------------

  static final List<StaffModel> staff = [
    StaffModel(
      id: 'staff_001',
      schoolId: schoolId,
      name: 'Vikram Singh',
      role: 'Accountant',
      department: 'Finance',
      phone: '+91-9876543301',
      email: 'accountant@educonnect.demo',
      isActive: true,
    ),
    StaffModel(
      id: 'staff_002',
      schoolId: schoolId,
      name: 'Anita Desai',
      role: 'Librarian',
      department: 'Library',
      phone: '+91-9876543302',
      email: 'librarian@educonnect.demo',
      isActive: true,
    ),
    StaffModel(
      id: 'staff_003',
      schoolId: schoolId,
      name: 'Rajesh Kumar',
      role: 'Transport Manager',
      department: 'Transport',
      phone: '+91-9876543303',
      email: 'transport@educonnect.demo',
      isActive: true,
    ),
    StaffModel(
      id: 'staff_004',
      schoolId: schoolId,
      name: 'Sunita Pawar',
      role: 'Office Administrator',
      department: 'Administration',
      phone: '+91-9876543304',
      email: 'admin.office@educonnect.com',
      isActive: true,
    ),
    StaffModel(
      id: 'staff_005',
      schoolId: schoolId,
      name: 'Kiran Joshi',
      role: 'Lab Assistant',
      department: 'Science',
      phone: '+91-9876543305',
      email: 'kiran.joshi@educonnect.com',
      isActive: true,
      isOnLeave: true,
    ),
  ];

  // ---------------------------------------------------------------------------
  // Hostel rooms
  // ---------------------------------------------------------------------------

  static final List<HostelRoomModel> hostelRooms = [
    HostelRoomModel(
      id: 'room_a101',
      schoolId: schoolId,
      block: 'A',
      roomNumber: '101',
      capacity: 4,
      gender: 'Boys',
      occupantIds: const ['student_001', 'student_003', 'student_005'],
    ),
    HostelRoomModel(
      id: 'room_a102',
      schoolId: schoolId,
      block: 'A',
      roomNumber: '102',
      capacity: 4,
      gender: 'Boys',
      occupantIds: const ['student_005'],
    ),
    HostelRoomModel(
      id: 'room_b201',
      schoolId: schoolId,
      block: 'B',
      roomNumber: '201',
      capacity: 4,
      gender: 'Girls',
      occupantIds: const ['student_002'],
    ),
    HostelRoomModel(
      id: 'room_b202',
      schoolId: schoolId,
      block: 'B',
      roomNumber: '202',
      capacity: 4,
      gender: 'Girls',
      occupantIds: const ['student_002', 'student_004'],
    ),
  ];

  // ---------------------------------------------------------------------------
  // Inventory
  // ---------------------------------------------------------------------------

  static final List<InventoryItemModel> inventoryItems = [
    InventoryItemModel(
      id: 'inv_001',
      schoolId: schoolId,
      name: 'Whiteboard Markers',
      category: 'Stationery',
      quantity: 48,
      status: 'In Stock',
    ),
    InventoryItemModel(
      id: 'inv_002',
      schoolId: schoolId,
      name: 'Lab Microscopes',
      category: 'Science Lab',
      quantity: 12,
      status: 'In Stock',
    ),
    InventoryItemModel(
      id: 'inv_003',
      schoolId: schoolId,
      name: 'Sports Footballs',
      category: 'Sports',
      quantity: 6,
      status: 'Low Stock',
    ),
    InventoryItemModel(
      id: 'inv_004',
      schoolId: schoolId,
      name: 'Desktop Computers',
      category: 'IT',
      quantity: 24,
      status: 'In Stock',
    ),
    InventoryItemModel(
      id: 'inv_005',
      schoolId: schoolId,
      name: 'Cleaning Supplies',
      category: 'Maintenance',
      quantity: 3,
      status: 'Critical',
    ),
  ];

  // ---------------------------------------------------------------------------
  // Certificates generated
  // ---------------------------------------------------------------------------

  static final List<CertificateModel> certificates = [
    CertificateModel(
      id: 'cert_001',
      schoolId: schoolId,
      studentId: 'student_001',
      studentName: 'Rahul Sharma',
      type: 'Bonafide Certificate',
      generatedAt: _now.subtract(const Duration(hours: 4)),
      generatedBy: 'user_admin',
    ),
    CertificateModel(
      id: 'cert_002',
      schoolId: schoolId,
      studentId: 'student_004',
      studentName: 'Sneha Desai',
      type: 'Transfer Certificate',
      generatedAt: _now.subtract(const Duration(days: 1)),
      generatedBy: 'user_admin',
    ),
    CertificateModel(
      id: 'cert_003',
      schoolId: schoolId,
      studentId: 'student_005',
      studentName: 'Vikram Singh',
      type: 'Achievement Certificate',
      generatedAt: _now.subtract(const Duration(days: 2)),
      generatedBy: 'user_principal',
    ),
  ];

  // ---------------------------------------------------------------------------
  // Timetable (Class 10 - Section A)
  // ---------------------------------------------------------------------------

  static final List<TimetableEntryModel> timetableEntries = [
    for (var day = 0; day < 5; day++)
      for (var period = 0; period < 6; period++)
        TimetableEntryModel(
          id: 'tt_${class10Id}_${sectionAId}_${day}_$period',
          schoolId: schoolId,
          classId: class10Id,
          sectionId: sectionAId,
          day: day,
          period: period + 1,
          subject: const [
            ['Math', 'English', 'Physics', 'Chemistry', 'Hindi', 'PE'],
            ['English', 'Math', 'Biology', 'Physics', 'CS', 'Art'],
            ['Physics', 'Chemistry', 'Math', 'English', 'Hindi', 'Library'],
            ['Chemistry', 'Biology', 'English', 'Math', 'PE', 'Music'],
            ['Math', 'Physics', 'English', 'Biology', 'CS', 'Hindi'],
          ][day][period],
        ),
  ];

  // ---------------------------------------------------------------------------
  // Parents
  // ---------------------------------------------------------------------------

  static final List<ParentModel> parents = [
    ParentModel(
      id: 'parent_001',
      // Matches UserModel.id for the parent@educonnect.demo login
      // ('user_${role.name}'), so the demo parent account resolves to
      // this parent's own children rather than falling through to null.
      userId: 'user_parent',
      schoolId: schoolId,
      firstName: 'Rajesh',
      lastName: 'Sharma',
      phone: '+91-9876501001',
      email: 'rajesh.sharma.parent@email.com',
      childrenIds: const ['student_001'],
      relation: 'Father',
      isActive: true,
    ),
    ParentModel(
      id: 'parent_002',
      userId: 'user_parent_002',
      schoolId: schoolId,
      firstName: 'Sunita',
      lastName: 'Patel',
      phone: '+91-9876501002',
      email: 'sunita.patel.parent@email.com',
      childrenIds: const ['student_002'],
      relation: 'Mother',
      isActive: true,
    ),
    ParentModel(
      id: 'parent_003',
      userId: 'user_parent_003',
      schoolId: schoolId,
      firstName: 'Harish',
      lastName: 'Mehta',
      phone: '+91-9876501003',
      email: 'harish.mehta.parent@email.com',
      childrenIds: const ['student_003'],
      relation: 'Father',
      isActive: true,
    ),
    ParentModel(
      id: 'parent_004',
      userId: 'user_parent_004',
      schoolId: schoolId,
      firstName: 'Kavita',
      lastName: 'Desai',
      phone: '+91-9876501004',
      email: 'kavita.desai.parent@email.com',
      childrenIds: const ['student_004'],
      relation: 'Mother',
      isActive: true,
    ),
    ParentModel(
      id: 'parent_005',
      userId: 'user_parent_005',
      schoolId: schoolId,
      firstName: 'Deepak',
      lastName: 'Singh',
      phone: '+91-9876501005',
      email: 'deepak.singh.parent@email.com',
      childrenIds: const ['student_005'],
      relation: 'Father',
      isActive: true,
    ),
  ];

  // ---------------------------------------------------------------------------
  // Leave requests
  // ---------------------------------------------------------------------------

  static final List<MockLeaveRequest> leaveRequests = [
    MockLeaveRequest(
      id: 'leave_001',
      requesterId: 'teacher_001',
      requesterName: 'Anita Verma',
      requesterRole: 'teacher',
      leaveType: 'sick',
      startDate: _now.subtract(const Duration(days: 2)),
      endDate: _now.subtract(const Duration(days: 1)),
      reason: 'Fever and rest',
      status: 'approved',
    ),
    MockLeaveRequest(
      id: 'leave_002',
      requesterId: 'teacher_002',
      requesterName: 'Rajesh Kumar',
      requesterRole: 'teacher',
      leaveType: 'personal',
      startDate: _now.add(const Duration(days: 5)),
      endDate: _now.add(const Duration(days: 6)),
      reason: 'Family function',
      status: 'pending',
    ),
    MockLeaveRequest(
      id: 'leave_003',
      requesterId: 'student_001',
      requesterName: 'Rahul Sharma',
      requesterRole: 'student',
      leaveType: 'medical',
      startDate: _now,
      endDate: _now,
      reason: 'Doctor appointment',
      status: 'pending',
    ),
    MockLeaveRequest(
      id: 'leave_004',
      requesterId: 'staff_004',
      requesterName: 'Sunita Pawar',
      requesterRole: 'staff',
      leaveType: 'casual',
      startDate: _now.add(const Duration(days: 3)),
      endDate: _now.add(const Duration(days: 3)),
      reason: 'Personal errands',
      status: 'approved',
    ),
  ];

  // ---------------------------------------------------------------------------
  // Chat (rooms keyed by the same user ids auth sessions resolve to, so
  // ChatRepositoryImpl.watchRoomsForUser('user_parent') etc. finds them)
  // ---------------------------------------------------------------------------

  static final List<ChatRoomModel> chatRooms = [
    ChatRoomModel(
      id: 'room_parent_teacher_001',
      schoolId: schoolId,
      memberIds: const ['user_parent', 'user_teacher'],
      memberNames: const {
        'user_parent': 'Sunita Mehta',
        'user_teacher': 'Anita Verma',
      },
      lastMessage: 'Thank you! Please share the homework for maths.',
      lastMessageAt: _now.subtract(const Duration(hours: 2, minutes: 30)),
      lastSenderId: 'user_parent',
    ),
    ChatRoomModel(
      id: 'room_student_teacher_001',
      schoolId: schoolId,
      memberIds: const ['user_student', 'user_teacher'],
      memberNames: const {
        'user_student': 'Rahul Sharma',
        'user_teacher': 'Anita Verma',
      },
      lastMessage: 'Uploaded on the portal — Algebra Ch.5 worksheet.',
      lastMessageAt: _now.subtract(const Duration(hours: 5)),
      lastSenderId: 'user_teacher',
    ),
    ChatRoomModel(
      id: 'room_staff_channel',
      schoolId: schoolId,
      memberIds: const ['user_admin', 'user_teacher', 'user_principal'],
      memberNames: const {
        'user_admin': 'Aarav Sharma',
        'user_teacher': 'Anita Verma',
        'user_principal': 'Dr. Meera Iyer',
      },
      title: 'Staff Channel',
      lastMessage: 'Staff meeting at 4 PM in the conference room.',
      lastMessageAt: _now.subtract(const Duration(hours: 1)),
      lastSenderId: 'user_admin',
    ),
  ];

  static final List<ChatMessageModel> chatMessages = [
    ChatMessageModel(
      id: 'msg_001',
      roomId: 'room_parent_teacher_001',
      senderId: 'user_parent',
      senderName: 'Sunita Mehta',
      text: 'Good morning, is Rohan attending class today?',
      sentAt: _now.subtract(const Duration(hours: 3)),
    ),
    ChatMessageModel(
      id: 'msg_002',
      roomId: 'room_parent_teacher_001',
      senderId: 'user_teacher',
      senderName: 'Anita Verma',
      text: 'Yes, Rohan is present and participated actively today.',
      sentAt: _now.subtract(const Duration(hours: 2, minutes: 45)),
    ),
    ChatMessageModel(
      id: 'msg_003',
      roomId: 'room_parent_teacher_001',
      senderId: 'user_parent',
      senderName: 'Sunita Mehta',
      text: 'Thank you! Please share the homework for maths.',
      sentAt: _now.subtract(const Duration(hours: 2, minutes: 30)),
    ),
    ChatMessageModel(
      id: 'msg_004',
      roomId: 'room_student_teacher_001',
      senderId: 'user_student',
      senderName: 'Rahul Sharma',
      text: "Ma'am, can you share the homework for today?",
      sentAt: _now.subtract(const Duration(hours: 5, minutes: 10)),
    ),
    ChatMessageModel(
      id: 'msg_005',
      roomId: 'room_student_teacher_001',
      senderId: 'user_teacher',
      senderName: 'Anita Verma',
      text: 'Uploaded on the portal — Algebra Ch.5 worksheet.',
      sentAt: _now.subtract(const Duration(hours: 5)),
    ),
    ChatMessageModel(
      id: 'msg_006',
      roomId: 'room_staff_channel',
      senderId: 'user_admin',
      senderName: 'Aarav Sharma',
      text: 'Staff meeting at 4 PM in the conference room.',
      sentAt: _now.subtract(const Duration(hours: 1)),
    ),
  ];
}

/// Leave request record for demo screens.
class MockLeaveRequest {
  const MockLeaveRequest({
    required this.id,
    required this.requesterId,
    required this.requesterName,
    required this.requesterRole,
    required this.leaveType,
    required this.startDate,
    required this.endDate,
    required this.reason,
    required this.status,
  });

  final String id;
  final String requesterId;
  final String requesterName;
  final String requesterRole;
  final String leaveType;
  final DateTime startDate;
  final DateTime endDate;
  final String reason;
  final String status;
}
