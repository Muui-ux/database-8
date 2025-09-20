-- Question 1: Build a Complete Database Management System
-- 1. Create the database
CREATE DATABASE StudentRecordsDB;
USE StudentRecordsDB;

-- Table: Departments
CREATE TABLE Departments (
    DepartmentID INT AUTO_INCREMENT PRIMARY KEY,
    DepartmentName VARCHAR(50) NOT NULL UNIQUE
);

-- Insert sample Departments
INSERT INTO Departments (DepartmentName) 
VALUES
('Computer Science'),
('Mathematics'),
('Physics');

-- Table: Instructors
CREATE TABLE Instructors (
    InstructorID INT AUTO_INCREMENT PRIMARY KEY,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50) NOT NULL,
    Email VARCHAR(100) NOT NULL UNIQUE,
    DepartmentID INT,
    FOREIGN KEY (DepartmentID) REFERENCES Departments(DepartmentID)
        ON DELETE SET NULL
        ON UPDATE CASCADE
);

-- Insert sample Instructors
INSERT INTO Instructors (FirstName, LastName, Email, DepartmentID)
VALUES
('John', 'Njoroge', 'jnjoroge@uni.edu', 1),
('Mary', 'Otieno', 'motieno@uni.edu', 2),
('Peter', 'Kamau', 'pkamau@uni.edu', 3);

-- Table: Courses
CREATE TABLE Courses (
    CourseID INT AUTO_INCREMENT PRIMARY KEY,
    CourseName VARCHAR(100) NOT NULL,
    CourseCode VARCHAR(20) NOT NULL UNIQUE,
    Credits INT NOT NULL,
    InstructorID INT,
    FOREIGN KEY (InstructorID) REFERENCES Instructors(InstructorID)
        ON DELETE SET NULL
        ON UPDATE CASCADE
);

-- Insert sample Courses
INSERT INTO Courses (CourseName, CourseCode, Credits, InstructorID) 
VALUES
('Intro to Databases', 'DB101', 3, 1),
('Data Structures', 'CS201', 4, 1),
('Calculus I', 'MTH101', 3, 2),
('Physics I', 'PHY101', 4, 3);

-- Table: Students
CREATE TABLE Students (
    StudentID INT AUTO_INCREMENT PRIMARY KEY,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50) NOT NULL,
    DateOfBirth DATE NOT NULL,
    Email VARCHAR(100) NOT NULL UNIQUE,
    PhoneNumber VARCHAR(20)
);

-- Insert sample Students
INSERT INTO Students (FirstName, LastName, DateOfBirth, Email, PhoneNumber) VALUES
('Alice', 'Mwai', '2002-05-10', 'alice.mwai@example.com', '0712345678'),
('Brian', 'Kiptoo', '2001-09-15', 'brian.kiptoo@example.com', '0723456789'),
('Cynthia', 'Wambui', '2003-01-20', 'cynthia.wambui@example.com', '0734567890');

-- Table: Enrollments (junction for Students and Courses)
CREATE TABLE Enrollments (
    EnrollmentID INT AUTO_INCREMENT PRIMARY KEY,
    StudentID INT NOT NULL,
    CourseID INT NOT NULL,
    EnrollmentDate DATE NOT NULL,
    FOREIGN KEY (StudentID) REFERENCES Students(StudentID)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (CourseID) REFERENCES Courses(CourseID)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    UNIQUE(StudentID, CourseID)
);

-- Insert sample Enrollments
INSERT INTO Enrollments (StudentID, CourseID, EnrollmentDate) 
VALUES
(1, 1, '2025-09-01'), -- Alice → Databases
(1, 3, '2025-09-02'), -- Alice → Calculus
(2, 2, '2025-09-01'), -- Brian → Data Structures
(3, 1, '2025-09-03'), -- Cynthia → Databases
(3, 4, '2025-09-03'); -- Cynthia → Physics I

-- Table: Grades (one-to-one with Enrollments)
CREATE TABLE Grades (
    GradeID INT AUTO_INCREMENT PRIMARY KEY,
    EnrollmentID INT NOT NULL UNIQUE,
    Grade ENUM('A','B','C','D','F') NOT NULL,
    FOREIGN KEY (EnrollmentID) REFERENCES Enrollments(EnrollmentID)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

-- Insert sample Grades
INSERT INTO Grades (EnrollmentID, Grade) 
VALUES
(1, 'A'), -- Alice DB
(2, 'B'), -- Alice Calculus
(3, 'A'), -- Brian Data Structures
(4, 'C'); -- Cynthia DB
-- Cynthia Physics I has no grade yet


-- QUERIES 
-- 1. View all students with their enrolled courses and grades
SELECT Students.FirstName, Students.LastName,
       Courses.CourseCode, Courses.CourseName,
       Grades.Grade
FROM Students
JOIN Enrollments ON Students.StudentID = Enrollments.StudentID
JOIN Courses ON Enrollments.CourseID = Courses.CourseID
LEFT JOIN Grades ON Enrollments.EnrollmentID = Grades.EnrollmentID;

-- 2. List all courses with their assigned instructor
SELECT Courses.CourseCode, Courses.CourseName, 
       Instructors.FirstName, Instructors.LastName
FROM Courses
JOIN Instructors ON Courses.InstructorID = Instructors.InstructorID;

-- 3. Show all instructors and the courses they teach
SELECT Instructors.FirstName, Instructors.LastName, Departments.DepartmentName, 
       Courses.CourseCode, Courses.CourseName
FROM Instructors
JOIN Departments ON Instructors.DepartmentID = Departments.DepartmentID
LEFT JOIN Courses ON Instructors.InstructorID = Courses.InstructorID
ORDER BY Instructors.LastName;

-- 4. Count how many students are enrolled in each course
SELECT Courses.CourseCode, Courses.CourseName, COUNT(Enrollments.StudentID) AS TotalStudents
FROM Courses
LEFT JOIN Enrollments ON Courses.CourseID = Enrollments.CourseID
GROUP BY Courses.CourseID, Courses.CourseName;

-- 5. Find students who are not enrolled in any course
SELECT Students.StudentID, Students.FirstName, Students.LastName
FROM Students
LEFT JOIN Enrollments ON Students.StudentID = Enrollments.StudentID
WHERE Enrollments.EnrollmentID IS NULL;

-- 6. View grades of a specific student (e.g., Alice)
SELECT Students.FirstName, Students.LastName, Courses.CourseName, Grades.Grade
FROM Students
JOIN Enrollments ON Students.StudentID = Enrollments.StudentID
JOIN Courses ON Enrollments.CourseID = Courses.CourseID
JOIN Grades ON Enrollments.EnrollmentID = Grades.EnrollmentID
WHERE Students.FirstName = 'Alice';
