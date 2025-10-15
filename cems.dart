//! This project made by: *__* Abdelrahman Islam *__*
//? ID: 2305152
//** GitHub: https://github.com/AbdelrhmanIslam
//^ Features: add/edit/delete students & courses,
//& enrollments, grades (enum), GPA, reports, sorting,
//todo: ANSI colors, input validation, null-safety.

import 'dart:io';

//? -------------------- ENUM: Grade --------------------
enum Grade { A, B, C, D, F }

extension GradeExt on Grade {
  double get points {
    switch (this) {
      case Grade.A:
        return 4.0;
      case Grade.B:
        return 3.0;
      case Grade.C:
        return 2.0;
      case Grade.D:
        return 1.0;
      case Grade.F:
        return 0.0;
    }
  }

  String display({bool colored = false}) {
    const reset = '\x1B[0m';
    const green = '\x1B[32m';
    const blue = '\x1B[34m';
    const yellow = '\x1B[33m';
    const magenta = '\x1B[35m';
    const red = '\x1B[31m';

    String d;
    switch (this) {
      case Grade.A:
        d = 'A';
        break;
      case Grade.B:
        d = 'B';
        break;
      case Grade.C:
        d = 'C';
        break;
      case Grade.D:
        d = 'D';
        break;
      case Grade.F:
        d = 'F';
        break;
    }

    if (!colored) return d;
    switch (this) {
      case Grade.A:
        return '$green$d$reset';
      case Grade.B:
        return '$blue$d$reset';
      case Grade.C:
        return '$yellow$d$reset';
      case Grade.D:
        return '$magenta$d$reset';
      case Grade.F:
        return '$red$d$reset';
    }
  }

  static Grade? fromString(String s) {
    switch (s.trim().toUpperCase()) {
      case 'A':
        return Grade.A;
      case 'B':
        return Grade.B;
      case 'C':
        return Grade.C;
      case 'D':
        return Grade.D;
      case 'F':
        return Grade.F;
      default:
        return null;
    }
  }
}

//? -------------------- DATA CLASSES --------------------
class Student {
  final int id;
  String name;
  String email;
  String? phoneNumber;
  final List<Enrollment> enrollments = [];

  Student({
    required this.id,
    required this.name,
    required this.email,
    this.phoneNumber,
  });

  double? get gpa {
    int totalCredits = 0;
    double totalPoints = 0.0;
    for (var e in enrollments) {
      if (e.grade != null) {
        totalCredits += e.course.creditHours;
        totalPoints += e.grade!.points * e.course.creditHours;
      }
    }
    if (totalCredits == 0) return null;
    return totalPoints / totalCredits;
  }

  @override
  String toString() {
    final gpaStr = gpa != null ? gpa!.toStringAsFixed(2) : 'N/A';
    return ' [$id] $name | $email | Phone: ${phoneNumber ?? 'N/A'} | GPA: $gpaStr';
  }
}

class Course {
  String courseCode;
  String courseName;
  int creditHours;
  final List<Enrollment> enrollments = [];

  Course({
    required this.courseCode,
    required this.courseName,
    required this.creditHours,
  });

  double? get averageGradePoints {
    var grades = enrollments
        .where((e) => e.grade != null)
        .map((e) => e.grade!.points)
        .toList();
    if (grades.isEmpty) return null;
    double sum = grades.reduce((a, b) => a + b);
    return sum / grades.length;
  }

  @override
  String toString() =>
      '$courseCode - $courseName (${creditHours}cr) | Enrolled: ${enrollments.length}';
}

class Enrollment {
  final Student student;
  final Course course;
  Grade? grade;

  Enrollment({required this.student, required this.course, this.grade});
}

//? -------------------- STORAGE --------------------
final List<Student> students = [];
final List<Course> courses = [];
int _nextStudentId = 1;

//? -------------------- HELPERS --------------------
Student? findStudentById(int id) {
  try {
    return students.firstWhere((s) => s.id == id);
  } catch (e) {
    return null;
  }
}

Course? findCourseByCode(String code) {
  try {
    return courses.firstWhere(
      (c) => c.courseCode.toLowerCase() == code.toLowerCase(),
    );
  } catch (e) {
    return null;
  }
}

Enrollment? findEnrollment(Student s, String courseCode) {
  try {
    return s.enrollments.firstWhere(
      (e) => e.course.courseCode.toLowerCase() == courseCode.toLowerCase(),
    );
  } catch (e) {
    return null;
  }
}

String readNonEmpty(String prompt) {
  while (true) {
    stdout.write(prompt);
    final input = stdin.readLineSync();
    if (input == null) return '';
    final t = input.trim();
    if (t.isNotEmpty) return t;
    print('The input cannot be empty. \n Please try again!');
  }
}

int readInt(String prompt, {int? defaultValue}) {
  while (true) {
    stdout.write(prompt);
    final input = stdin.readLineSync();
    if (input == null || input.trim().isEmpty) {
      if (defaultValue != null) return defaultValue;
      print('Enter a valid integer or leave empty for default.');
      continue;
    }
    final v = int.tryParse(input.trim());
    if (v == null) {
      print('Invalid number.');
      continue;
    }
    return v;
  }
}

//? -------------------- CORE OPERATIONS --------------------
void addStudent() {
  try {
    final name = readNonEmpty('Name: ');
    final email = readNonEmpty('Email: ');
    if (students.any((s) => s.email.toLowerCase() == email.toLowerCase())) {
      print('Error: A student with this email already exists.');
      return;
    }
    stdout.write('Phone (optional): ');
    final phoneRaw = stdin.readLineSync();
    final phone = (phoneRaw == null || phoneRaw.trim().isEmpty)
        ? null
        : phoneRaw.trim();

    final student = Student(
      id: _nextStudentId++,
      name: name,
      email: email,
      phoneNumber: phone,
    );
    students.add(student);
    print('🟩 Student has been added successfully');
  } catch (e) {
    print('An error occurred while adding a student: $e');
  }
}

void editStudent() {
  try {
    final id = readInt('Enter student id to edit: ');
    final s = findStudentById(id);
    if (s == null) {
      print('Student not found.');
      return;
    }
    stdout.write('New name (leave empty to keep "${s.name}"): ');
    final nameRaw = stdin.readLineSync();
    if (nameRaw != null && nameRaw.trim().isNotEmpty) s.name = nameRaw.trim();

    stdout.write('New email (leave empty to keep "${s.email}"): ');
    final emailRaw = stdin.readLineSync();
    if (emailRaw != null && emailRaw.trim().isNotEmpty) {
      final email = emailRaw.trim();
      if (students.any(
        (other) =>
            other.email.toLowerCase() == email.toLowerCase() &&
            other.id != s.id,
      )) {
        print('Error: Another student with this email already exists. \n Email not changed.');
      } else {
        s.email = email;
      }
    }

    stdout.write(
      'New phone (leave empty to keep "${s.phoneNumber ?? 'N/A'}"): ',
    );
    final phoneRaw = stdin.readLineSync();
    if (phoneRaw != null)
      s.phoneNumber = phoneRaw.trim().isEmpty ? null : phoneRaw.trim();

    print('Successfully edited student: ${s}');
  } catch (e) {
    print('An error occurred while editing a student: $e');
  }
}

void deleteStudent() {
  try {
    final id = readInt('Enter student id to delete: ');
    final s = findStudentById(id);
    if (s == null) {
      print('Student not found.');
      return;
    }
    // Remove enrollments from courses
    for (var e in List<Enrollment>.from(s.enrollments)) {
      e.course.enrollments.remove(e);
      s.enrollments.remove(e);
    }
    students.remove(s);
    print('Successfully deleted student: ${s}');
  } catch (e) {
    print('An error occurred while deleting a student: $e');
  }
}

void addCourse() {
  try {
    final code = readNonEmpty('Course code: ');
    if (courses.any((c) => c.courseCode.toLowerCase() == code.toLowerCase())) {
      print('Error: A course with this code already exists.');
      return;
    }
    final name = readNonEmpty('Course name: ');
    final credits = readInt('Credit hours (integer): ', defaultValue: 3);
    if (credits <= 0) {
      print('Credit hours must be a positive integer.');
      return;
    }
    final c = Course(courseCode: code, courseName: name, creditHours: credits);
    courses.add(c);
    print('Successfully added course: ${c}');
  } catch (e) {
    print('An error occurred while adding a course: $e');
  }
}

void editCourse() {
  try {
    final code = readNonEmpty('Enter course code to edit: ');
    final c = findCourseByCode(code);
    if (c == null) {
      print('Course not found.');
      return;
    }
    stdout.write('New course name (leave empty to keep "${c.courseName}"): ');
    final nameRaw = stdin.readLineSync();
    if (nameRaw != null && nameRaw.trim().isNotEmpty)
      c.courseName = nameRaw.trim();

    stdout.write('New credit hours (leave empty to keep ${c.creditHours}): ');
    final raw = stdin.readLineSync();
    if (raw != null && raw.trim().isNotEmpty) {
      final credits = int.tryParse(raw.trim());
      if (credits == null || credits <= 0) {
        print('Invalid credit hours. \n Must be a positive integer. \n Credit hours not changed.');
      } else {
        c.creditHours = credits;
      }
    }

    print('Successfully edited course: ${c}');
  } catch (e) {
    print('An error occurred while editing a course: $e');
  }
}

void deleteCourse() {
  try {
    final code = readNonEmpty('Enter course code to delete: ');
    final c = findCourseByCode(code);
    if (c == null) {
      print('Course not found.');
      return;
    }
    for (var e in List<Enrollment>.from(c.enrollments)) {
      e.student.enrollments.remove(e);
      c.enrollments.remove(e);
    }
    courses.remove(c);
    print('Successfully deleted course: ${c}');
  } catch (e) {
    print('An error occurred while deleting a course: $e');
  }
}

void enrollStudentInCourse() {
  try {
    final sid = readInt('Student id: ');
    final s = findStudentById(sid);
    if (s == null) {
      print('Student not found.');
      return;
    }
    final code = readNonEmpty('Course code: ');
    final c = findCourseByCode(code);
    if (c == null) {
      print('Course not found.');
      return;
    }
    if (s.enrollments.any(
      (en) => en.course.courseCode.toLowerCase() == c.courseCode.toLowerCase(),
    )) {
      print('This student is already enrolled in this course.');
      return;
    }
    final en = Enrollment(student: s, course: c);
    s.enrollments.add(en);
    c.enrollments.add(en);
    print('Successfully enrolled ${s.name} in ${c.courseCode}');
  } catch (e) {
    print('An error occurred while enrolling a student in a course: $e');
  }
}

void assignOrUpdateGrade() {
  try {
    final sid = readInt('Student id: ');
    final s = findStudentById(sid);
    if (s == null) {
      print('Student not found.');
      return;
    }
    final code = readNonEmpty('Course code: ');
    final en = findEnrollment(s, code);
    if (en == null) {
      print('The student is not enrolled in this course.');
      return;
    }
    final current = en.grade;
    print(
      'Assign grade (A,B,C,D,F). Current: ${current?.display(colored: true) ?? 'N/A'}',
    );
    final input = readNonEmpty('Grade: ');
    final g = GradeExt.fromString(input) ?? GradeExt.fromString(input);
    if (g == null) {
      print('Invalid grade input.');
      return;
    }
    en.grade = g;
    print('Successfully assigned grade: ${g.display(colored: true)}');
  } catch (e) {
    print('An error occurred while assigning or updating a grade: $e');
  }
}

void viewAllStudentsAndEnrollments() {
  if (students.isEmpty) {
    print('There are no students in the system.');
    return;
  }
  for (var s in students) {
    print('\n${s}');
    if (s.enrollments.isEmpty) {
      print('This student has no enrollments.');
    } else {
      for (var e in s.enrollments) {
        print(
          '  - ${e.course.courseCode} (${e.course.courseName}) | Grade: ${e.grade?.display(colored: true) ?? 'N/A'}',
        );
      }
    }
  }
}

void viewCourseRostersAndStats() {
  if (courses.isEmpty) {
    print('There are no courses in the system.');
    return;
  }
  stdout.write('Enter course code to view (leave empty to view all): ');
  final codeRaw = stdin.readLineSync();
  if (codeRaw == null || codeRaw.trim().isEmpty) {
    for (var c in courses) {
      _printCourseDetails(c);
    }
  } else {
    final c = findCourseByCode(codeRaw.trim());
    if (c == null) {
      print('Course not found.');
      return;
    }
    _printCourseDetails(c);
  }
}

void _printCourseDetails(Course c) {
  print('\nCourse: ${c.courseCode} - ${c.courseName} (${c.creditHours}cr)');
  print('Total students: ${c.enrollments.length}');
  if (c.enrollments.isEmpty) {
    print('No students enrolled.');
    return;
  }
  for (var e in c.enrollments) {
    print(
      '  - ${e.student.id} | ${e.student.name} | Grade: ${e.grade?.display(colored: true) ?? 'N/A'}',
    );
  }
  print(
    '  Average grade points: ${c.averageGradePoints?.toStringAsFixed(2) ?? 'N/A'}',
  );
}

void searchStudentsOrCourses() {
  final qRaw = readNonEmpty('Search by student name or course code: ');
  final q = qRaw.toLowerCase();
  final sres = students.where((s) => s.name.toLowerCase().contains(q)).toList();
  final cres = courses
      .where(
        (c) =>
            c.courseCode.toLowerCase().contains(q) ||
            c.courseName.toLowerCase().contains(q),
      )
      .toList();

  if (sres.isEmpty && cres.isEmpty) {
    print('No matching students or courses found.');
    return;
  }
  if (sres.isNotEmpty) {
    print('\nStudents:');
    for (var s in sres) print('  ${s}');
  }
  if (cres.isNotEmpty) {
    print('\nCourses:');
    for (var c in cres) print('  ${c}');
  }
}

void exportSimpleReport() {
  try {
    final file = File('cems_reports.txt');
    final sb = StringBuffer();
    sb.writeln('CEMS Report - Generated at ${DateTime.now()}');
    sb.writeln('\n--- Students ---');
    for (var s in students) {
      sb.writeln('${s}');
      if (s.enrollments.isEmpty) {
        sb.writeln('No enrollments.');
      } else {
        for (var e in s.enrollments) {
          sb.writeln(
            '  - ${e.course.courseCode} (${e.course.courseName}) | Grade: ${e.grade?.display() ?? 'N/A'}',
          );
        }
      }
    }
    sb.writeln('\n--- Courses ---');
    for (var c in courses) {
      sb.writeln('${c}');
      sb.writeln(
        '  Average grade points: ${c.averageGradePoints?.toStringAsFixed(2) ?? 'N/A'}',
      );
    }
    //^ Top performers
    final performers = students.where((s) => s.gpa != null).toList()
      ..sort((a, b) => b.gpa!.compareTo(a.gpa!));
    sb.writeln('\n--- Top Performers ---');
    for (var s in performers.take(10)) {
      sb.writeln('  ${s.id} | ${s.name} | GPA: ${s.gpa!.toStringAsFixed(2)}');
    }

    file.writeAsStringSync(sb.toString());
    print('🟢 Report exported to cems_reports.txt successfully.');
  } catch (e) {
    print('🔴 An error occurred while exporting a report: $e');
  }
}

void sortStudentsByGPA() {
  final withGpa = students.where((s) => s.gpa != null).toList();
  if (withGpa.isEmpty) {
    print('No students with GPA available to sort.');
    return;
  }
  withGpa.sort((a, b) => b.gpa!.compareTo(a.gpa!));
  print('\nStudents sorted by GPA (highest first):');
  for (var s in withGpa) {
    print('  ${s.id} | ${s.name} | GPA: ${s.gpa!.toStringAsFixed(2)}');
  }
}

//? -------------------- DEMO SEED (optional) --------------------
void seedDemoData() {
  final demoNames = [
    'Abdelrahman Islam',
    'Mohamed Ali Basha',
    'Sara Ahmed',
    'Omar Khaled',
    'Nour Hassan',
    'Ali Mahmoud',
    'Mariam Tarek',
    'Youssef Adel',
    'Huda Mostafa',
    'Khaled Nasser',
    'Farida Gamal',
    'Ahmed Samir',
    'Laila Hany',
    'Karim Magdy',
    'Dina Ehab',
    'Mahmoud Fathy',
    'Salma Yasser',
    'Mostafa Ibrahim',
    'Nadia Saeed',
    'Hassan Reda',
  ];

  //& create 20 demo courses
  final courseTitles = [
    'Intro to Programming',
    'Discrete Mathematics',
    'Physics for Computing',
    'Technical Writing',
    'Data Structures',
    'Computer Networks',
    'Database Systems',
    'Operating Systems',
    'Web Development',
    'Mobile Computing',
    'Artificial Intelligence',
    'Software Engineering',
    'Cyber Security Basics',
    'Machine Learning',
    'Digital Logic Design',
    'Computer Architecture',
    'Human Computer Interaction',
    'Cloud Computing',
    'Big Data Analysis',
    'Ethical Hacking',
  ];

  for (int i = 0; i < courseTitles.length; i++) {
    final c = Course(
      courseCode: 'C${(100 + i)}',
      courseName: courseTitles[i],
      creditHours: 2 + (i % 3), //^ 2-3-4 credit hours
    );
    courses.add(c);
  }

  final allGrades = [Grade.A, Grade.B, Grade.C];

  // & create 20 demo students with random enrollments and grades
  for (var i = 0; i < demoNames.length; i++) {
    final s = Student(
      id: _nextStudentId++,
      name: demoNames[i],
      email: '${demoNames[i].toLowerCase().replaceAll(' ', '.')}@example.com',
      phoneNumber: '010${(10000000 + i * 1234).toString().padLeft(8, '0')}',
    );

    //^ Choose 5 random courses to enroll in
    final selectedCourses = [...courses]..shuffle();
    final enrolledCourses = selectedCourses.take(5).toList();

    // & Enroll and assign random grades
    for (var j = 0; j < enrolledCourses.length; j++) {
      final grade = allGrades[(i + j) % allGrades.length]; //^ simple pattern
      final enrollment = Enrollment(
        student: s,
        course: enrolledCourses[j],
        grade: grade,
      );

      s.enrollments.add(enrollment);
      enrolledCourses[j].enrollments.add(enrollment);
    }

    students.add(s);
  }
}

//! -------------------- MAIN MENU --------------------
void main() {
  //* seed demo data so the app is useful immediately on startup for testing 🤯
  seedDemoData();

  while (true) {
    print('\n=== Course Enrollment Management System (CEMS) ===');
    print('1. Add Student');
    print('2. Edit Student');
    print('3. Delete Student');
    print('4. Add Course');
    print('5. Edit Course');
    print('6. Delete Course');
    print('7. Enroll Student in Course');
    print('8. Assign / Update Grade');
    print('9. View All Students & Enrollments');
    print('10. View Course Rosters / Statistics');
    print('11. Search (student name or course code)');
    print('12. Export Report (cems_reports.txt)');
    print('13. Sort students by GPA (Top performers)');
    print('0. Exit');
    stdout.write('Choose an option: ');
    final choice = stdin.readLineSync()?.trim();

    switch (choice) {
      case '1':
        addStudent();
        break;
      case '2':
        editStudent();
        break;
      case '3':
        deleteStudent();
        break;
      case '4':
        addCourse();
        break;
      case '5':
        editCourse();
        break;
      case '6':
        deleteCourse();
        break;
      case '7':
        enrollStudentInCourse();
        break;
      case '8':
        assignOrUpdateGrade();
        break;
      case '9':
        viewAllStudentsAndEnrollments();

        // & Summary of seeded data
        final totalEnrollments = students.fold(
          0,
          (sum, s) => sum + s.enrollments.length,
        );
        print('\n 👥 Total Students: ${students.length}');
        print('\n 📚 Total Courses: ${courses.length}');
        print('\n 🧾 Total Enrollments: $totalEnrollments');
        print('\n--------------------- 🔻the end🔻 ---------------------\n');

        break;
      case '10':
        viewCourseRostersAndStats();
        break;
      case '11':
        searchStudentsOrCourses();
        break;
      case '12':
        exportSimpleReport();
        break;
      case '13':
        sortStudentsByGPA();
        break;
      case '0':
        print('Goodbye.');
        return;
      default:
        print('Invalid choice. Please try again❗');
    }
  }
}