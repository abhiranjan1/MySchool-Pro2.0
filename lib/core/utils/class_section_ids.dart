/// Converts a school-defined class/section *name* (e.g. '7', 'B' — as
/// entered in ClassSectionSetupScreen) into the stable *id* these entities
/// are actually stored and queried by everywhere else (students, timetable
/// entries, attendance records, etc).
///
/// Kept in one place so every screen that needs to go from "the class the
/// user picked in a dropdown" to "the id to filter/query by" agrees on the
/// same mapping — previously each screen either hardcoded a single
/// class/section pair or (as in AdmissionScreen) inlined this conversion
/// separately.
String classIdFor(String className) => 'class_${className.toLowerCase()}';
String sectionIdFor(String sectionName) =>
    'section_${sectionName.toLowerCase()}';
