# Course Enrollment Management System (CEMS)

**Author:** Abdelrahman Islam
**ID:** 2305152
**GitHub:** [https://github.com/AbdelrhmanIslam](https://github.com/AbdelrhmanIslam)

---

![Dart](https://img.shields.io/badge/Dart-3.9.4-blue?logo=dart&logoColor=white)
![Console App](https://img.shields.io/badge/Console-App-brightgreen)
![CEMS Project](https://img.shields.io/badge/CEMS-Project-orange)
![GitHub Student](https://img.shields.io/badge/GitHub-Student-blue?logo=github&logoColor=white)
![Educational](https://img.shields.io/badge/Educational-Learning-yellow)
![GPA Tracker](https://img.shields.io/badge/GPA-Tracker-purple)
![Data Structures](https://img.shields.io/badge/Data-Structures-red)
![Demo Ready](https://img.shields.io/badge/Demo-Ready-success)
![Student Pack](https://img.shields.io/badge/StudentPack-Yes-brightgreen)

## 📌 Project Overview

CEMS is a **console-based application** developed in **Dart** for managing students, courses, enrollments, grades, GPA, and reports. The system allows:

* Adding, editing, and deleting **students**.
* Adding, editing, and deleting **courses**.
* Enrolling students in courses.
* Assigning and updating **grades** (A, B, C, D, F).
* Calculating **GPA** for each student.
* Viewing course rosters and statistics.
* Searching students or courses.
* Exporting reports to a text file.
* Sorting students by GPA.

**Planned enhancements:** ANSI colors, input validation, null-safety.

---

## Features

* **Students Management**
* **Courses Management**
* **Enrollments & Grades**
* **GPA Calculation**
* **Reports**
* **Sorting**
* **Demo Seed Data** for testing

---

## 📁 Project Structure

```
cems.dart
├─ Student class
├─ Course class
├─ Enrollment class
├─ Grade enum & extension
├─ Storage (students & courses lists)
├─ Core Operations
│  ├─ add/edit/delete students
│  ├─ add/edit/delete courses
│  ├─ enroll students
│  ├─ assign/update grades
│  ├─ view students & courses
│  ├─ search
│  ├─ export reports
│  └─ sort by GPA
├─ Demo seed data
└─ Main menu
```

---

## Enum: Grade

```dart
enum Grade { A, B, C, D, F }

extension GradeExt on Grade {
  double get points { ... }           // Returns numeric grade points
  String display({bool colored=false}) {...}  // Display grade (with color option)
  static Grade? fromString(String s) {...}   // Parse string to Grade
}
```

* `Grade.A` → 4.0 points
* `Grade.B` → 3.0 points
* `Grade.C` → 2.0 points
* `Grade.D` → 1.0 point
* `Grade.F` → 0.0 points

Supports **colored output in terminal** using ANSI codes.

---

## Data Classes

### Student

```dart
class Student {
  final int id;
  String name;
  String email;
  String? phoneNumber;
  final List<Enrollment> enrollments = [];

  double? get gpa {...}  
}
```

* Stores student information and list of enrollments.
* Calculates GPA using `grade.points * creditHours`.

### Course

```dart
class Course {
  String courseCode;
  String courseName;
  int creditHours;
  final List<Enrollment> enrollments = [];
  double? get averageGradePoints {...}
}
```

* Stores course info and enrolled students.
* Calculates **average grade points** for the course.

### Enrollment

```dart
class Enrollment {
  final Student student;
  final Course course;
  Grade? grade;
}
```

* Links a student to a course with an optional grade.

---

## Core Operations

### Students

* `addStudent()` → Adds a new student
* `editStudent()` → Edit name, email, phone
* `deleteStudent()` → Remove student and associated enrollments

### Courses

* `addCourse()` → Add a new course
* `editCourse()` → Edit course name or credit hours
* `deleteCourse()` → Delete course and remove enrollments

### Enrollment & Grades

* `enrollStudentInCourse()` → Enroll student in a course
* `assignOrUpdateGrade()` → Assign or update student's grade in a course

### Viewing & Reporting

* `viewAllStudentsAndEnrollments()` → Lists students and their courses
* `viewCourseRostersAndStats()` → Shows students in a course + average grade
* `searchStudentsOrCourses()` → Search by student name or course code
* `exportSimpleReport()` → Export report to `cems_reports.txt`
* `sortStudentsByGPA()` → Sort students by GPA (top performers)

---

## Demo Seed Data

* **20 students**
* **20 courses**
* Each student enrolled in **5 random courses** with grades A, B, or C.

---

## Running the App

1. Install Dart SDK.
2. Save code as `cems.dart`.
3. Run in terminal:

```bash
dart run cems.dart
```

4. Use menu options to manage students, courses, and enrollments.

---

## Screenshots

### 1. Main Menu

![Main Menu](./01.PNG)

### 2. Adding a Student

![Add Student](./02.PNG)

### 3. Viewing Students & Courses

![View Students](./03.PNG)

---

## Notes

* GPA and average grade points are dynamically calculated.
* Enrollment automatically updates both student and course objects.
* ANSI colors are used for better grade visualization in console.
* Input validation prevents empty or invalid entries.
* Demo data allows testing all functionalities immediately.