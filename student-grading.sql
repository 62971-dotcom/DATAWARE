DROP VIEW IF EXISTS vw_SemesterGPA;
DROP VIEW IF EXISTS vw_CumulativeGPA;

DROP TABLE IF EXISTS Grades;
DROP TABLE IF EXISTS Enrollments;
DROP TABLE IF EXISTS Courses;
DROP TABLE IF EXISTS Students;
DROP TABLE IF EXISTS Departments;
DROP TABLE IF EXISTS GradeScale;

CREATE TABLE Departments (
    dept_id INTEGER PRIMARY KEY,
    dept_name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Students (
    student_id INTEGER PRIMARY KEY,
    reg_no VARCHAR(20) NOT NULL UNIQUE,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    dept_id INTEGER NOT NULL,
    enrollment_year INTEGER NOT NULL,
    FOREIGN KEY (dept_id) REFERENCES Departments(dept_id)
);

CREATE TABLE Courses (
    course_id INTEGER PRIMARY KEY,
    course_code VARCHAR(10) NOT NULL UNIQUE,
    course_name VARCHAR(100) NOT NULL,
    credit_hours DECIMAL(3,1) NOT NULL CHECK (credit_hours > 0),
    dept_id INTEGER NOT NULL,
    FOREIGN KEY (dept_id) REFERENCES Departments(dept_id)
);

CREATE TABLE GradeScale (
    letter_grade VARCHAR(2) PRIMARY KEY,
    grade_point DECIMAL(3,2) NOT NULL
);

CREATE TABLE Enrollments (
    enrollment_id INTEGER PRIMARY KEY,
    student_id INTEGER NOT NULL,
    course_id INTEGER NOT NULL,
    semester VARCHAR(20) NOT NULL,
    FOREIGN KEY (student_id) REFERENCES Students(student_id),
    FOREIGN KEY (course_id) REFERENCES Courses(course_id),
    UNIQUE (student_id, course_id, semester)
);

CREATE TABLE Grades (
    grade_id INTEGER PRIMARY KEY,
    enrollment_id INTEGER NOT NULL UNIQUE,
    letter_grade VARCHAR(2) NOT NULL,
    FOREIGN KEY (enrollment_id) REFERENCES Enrollments(enrollment_id),
    FOREIGN KEY (letter_grade) REFERENCES GradeScale(letter_grade)
);

INSERT INTO Departments VALUES
(1, 'Computer Science'),
(2, 'Business Administration');

INSERT INTO Students VALUES
(1, '2026-CS-01', 'Ayesha', 'Khan', 1, 2026),
(2, '2026-CS-02', 'Bilal', 'Ahmed', 1, 2026),
(3, '2026-BA-01', 'Sara', 'Malik', 2, 2026);

INSERT INTO Courses VALUES
(1, 'CS101', 'Introduction to Programming', 3, 1),
(2, 'CS102', 'Data Warehousing & BI', 3, 1),
(3, 'MA101', 'Statistics for Data Analysis', 4, 1),
(4, 'BA101', 'Principles of Management', 3, 2);

INSERT INTO GradeScale VALUES
('A', 4.00),
('A-', 3.70),
('B+', 3.30),
('B', 3.00),
('B-', 2.70),
('C+', 2.30),
('C', 2.00),
('C-', 1.70),
('D+', 1.30),
('D', 1.00),
('F', 0.00);

INSERT INTO Enrollments VALUES
(1, 1, 1, 'Fall 2026'),
(2, 1, 2, 'Fall 2026'),
(3, 1, 3, 'Fall 2026'),
(4, 2, 1, 'Fall 2026'),
(5, 2, 2, 'Fall 2026'),
(6, 3, 4, 'Fall 2026'),
(7, 3, 2, 'Fall 2026');

INSERT INTO Grades VALUES
(1, 1, 'A'),
(2, 2, 'A-'),
(3, 3, 'B+'),
(4, 4, 'B'),
(5, 5, 'A'),
(6, 6, 'B+'),
(7, 7, 'A-');

EXEC(N'
CREATE VIEW vw_SemesterGPA AS
SELECT
    s.student_id,
    s.reg_no,
    CONCAT(s.first_name, '' '', s.last_name) AS student_name,
    e.semester,
    ROUND(
        SUM(c.credit_hours * gs.grade_point) /
        SUM(c.credit_hours), 2
    ) AS semester_gpa,
    SUM(c.credit_hours) AS semester_credit_hours
FROM Enrollments e
JOIN Students s ON s.student_id = e.student_id
JOIN Courses c ON c.course_id = e.course_id
JOIN Grades g ON g.enrollment_id = e.enrollment_id
JOIN GradeScale gs ON gs.letter_grade = g.letter_grade
GROUP BY
    s.student_id,
    s.reg_no,
    s.first_name,
    s.last_name,
    e.semester;
');

EXEC(N'
CREATE VIEW vw_CumulativeGPA AS
SELECT
    s.student_id,
    s.reg_no,
    CONCAT(s.first_name, '' '', s.last_name) AS student_name,
    ROUND(
        SUM(c.credit_hours * gs.grade_point) /
        SUM(c.credit_hours), 2
    ) AS cumulative_gpa,
    SUM(c.credit_hours) AS total_credit_hours
FROM Enrollments e
JOIN Students s ON s.student_id = e.student_id
JOIN Courses c ON c.course_id = e.course_id
JOIN Grades g ON g.enrollment_id = e.enrollment_id
JOIN GradeScale gs ON gs.letter_grade = g.letter_grade
GROUP BY
    s.student_id,
    s.reg_no,
    s.first_name,
    s.last_name;
');

SELECT *
FROM vw_CumulativeGPA
ORDER BY cumulative_gpa DESC;

SELECT *
FROM vw_SemesterGPA
WHERE reg_no = '2026-CS-01';

SELECT student_name, cumulative_gpa
FROM vw_CumulativeGPA
WHERE cumulative_gpa < 2.0;

SELECT
    d.dept_name,
    ROUND(AVG(v.cumulative_gpa), 2) AS dept_avg_gpa,
    COUNT(DISTINCT v.student_id) AS num_students
FROM vw_CumulativeGPA v
JOIN Students s ON s.student_id = v.student_id
JOIN Departments d ON d.dept_id = s.dept_id
GROUP BY d.dept_name;

SELECT
    c.course_name,
    g.letter_grade,
    COUNT(*) AS num_students
FROM Grades g
JOIN Enrollments e ON e.enrollment_id = g.enrollment_id
JOIN Courses c ON c.course_id = e.course_id
WHERE c.course_code = 'CS102'
GROUP BY c.course_name, g.letter_grade
ORDER BY num_students DESC;

SELECT
    c.course_code,
    c.course_name,
    COUNT(e.enrollment_id) AS enrolled_count
FROM Courses c
LEFT JOIN Enrollments e ON e.course_id = c.course_id
GROUP BY c.course_code, c.course_name
ORDER BY enrolled_count DESC;

SELECT TOP (1) student_name, cumulative_gpa
FROM vw_CumulativeGPA
ORDER BY cumulative_gpa DESC;