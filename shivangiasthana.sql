-- =========================
-- CREATE DATABASE
-- =========================
CREATE DATABASE university;
USE university;

-- =========================
-- TABLE CREATION
-- =========================

CREATE TABLE classroom (
    building VARCHAR(15),
    room_number VARCHAR(7),
    capacity NUMERIC(4,0),
    PRIMARY KEY (building, room_number)
);

CREATE TABLE department (
    dept_name VARCHAR(20),
    building VARCHAR(15),
    budget NUMERIC(12,2) CHECK (budget > 0),
    PRIMARY KEY (dept_name)
);

CREATE TABLE course (
    course_id VARCHAR(8),
    title VARCHAR(50),
    dept_name VARCHAR(20),
    credits NUMERIC(2,0) CHECK (credits > 0),
    PRIMARY KEY (course_id),
    FOREIGN KEY (dept_name) REFERENCES department(dept_name)
        ON DELETE SET NULL
);

CREATE TABLE instructor (
    ID VARCHAR(5),
    name VARCHAR(20) NOT NULL,
    dept_name VARCHAR(20),
    salary NUMERIC(8,2) CHECK (salary > 29000),
    PRIMARY KEY (ID),
    FOREIGN KEY (dept_name) REFERENCES department(dept_name)
        ON DELETE SET NULL
);

CREATE TABLE section (
    course_id VARCHAR(8),
    sec_id VARCHAR(8),
    semester VARCHAR(6) CHECK (semester IN ('Fall','Winter','Spring','Summer')),
    year NUMERIC(4,0) CHECK (year > 1701 AND year < 2100),
    building VARCHAR(15),
    room_number VARCHAR(7),
    time_slot_id VARCHAR(4),
    PRIMARY KEY (course_id, sec_id, semester, year),
    FOREIGN KEY (course_id) REFERENCES course(course_id)
        ON DELETE CASCADE,
    FOREIGN KEY (building, room_number) REFERENCES classroom(building, room_number)
        ON DELETE SET NULL
);

CREATE TABLE teaches (
    ID VARCHAR(5),
    course_id VARCHAR(8),
    sec_id VARCHAR(8),
    semester VARCHAR(6),
    year NUMERIC(4,0),
    PRIMARY KEY (ID, course_id, sec_id, semester, year),
    FOREIGN KEY (course_id, sec_id, semester, year)
        REFERENCES section(course_id, sec_id, semester, year)
        ON DELETE CASCADE,
    FOREIGN KEY (ID)
        REFERENCES instructor(ID)
        ON DELETE CASCADE
);

CREATE TABLE student (
    ID VARCHAR(5),
    name VARCHAR(20) NOT NULL,
    dept_name VARCHAR(20),
    tot_cred NUMERIC(3,0) CHECK (tot_cred >= 0),
    PRIMARY KEY (ID),
    FOREIGN KEY (dept_name) REFERENCES department(dept_name)
        ON DELETE SET NULL
);

CREATE TABLE takes (
    ID VARCHAR(5),
    course_id VARCHAR(8),
    sec_id VARCHAR(8),
    semester VARCHAR(6),
    year NUMERIC(4,0),
    grade VARCHAR(2),
    PRIMARY KEY (ID, course_id, sec_id, semester, year),
    FOREIGN KEY (course_id, sec_id, semester, year)
        REFERENCES section(course_id, sec_id, semester, year)
        ON DELETE CASCADE,
    FOREIGN KEY (ID)
        REFERENCES student(ID)
        ON DELETE CASCADE
);

CREATE TABLE advisor (
    s_ID VARCHAR(5),
    i_ID VARCHAR(5),
    PRIMARY KEY (s_ID),
    FOREIGN KEY (i_ID) REFERENCES instructor(ID)
        ON DELETE SET NULL,
    FOREIGN KEY (s_ID) REFERENCES student(ID)
        ON DELETE CASCADE
);

CREATE TABLE time_slot (
    time_slot_id VARCHAR(4),
    day VARCHAR(1),
    start_hr NUMERIC(2) CHECK (start_hr >= 0 AND start_hr < 24),
    start_min NUMERIC(2) CHECK (start_min >= 0 AND start_min < 60),
    end_hr NUMERIC(2) CHECK (end_hr >= 0 AND end_hr < 24),
    end_min NUMERIC(2) CHECK (end_min >= 0 AND end_min < 60),
    PRIMARY KEY (time_slot_id, day, start_hr, start_min)
);

CREATE TABLE prereq (
    course_id VARCHAR(8),
    prereq_id VARCHAR(8),
    PRIMARY KEY (course_id, prereq_id),
    FOREIGN KEY (course_id) REFERENCES course(course_id)
        ON DELETE CASCADE,
    FOREIGN KEY (prereq_id) REFERENCES course(course_id)
);

-- =========================
-- INSERT DATA
-- =========================

INSERT INTO classroom VALUES
('Main','101',50),
('Science','202',40),
('Arts','303',60);

INSERT INTO department VALUES
('Computer Science','Main',500000),
('Physics','Science',300000),
('Mathematics','Arts',200000);

INSERT INTO course VALUES
('CS101','Intro to Programming','Computer Science',3),
('PH101','Physics Basics','Physics',4),
('MA101','Calculus I','Mathematics',4);

INSERT INTO instructor VALUES
('I001','Alice','Computer Science',50000),
('I002','Bob','Physics',45000),
('I003','Charlie','Mathematics',40000);

INSERT INTO student VALUES
('S001','John','Computer Science',30),
('S002','Emma','Physics',25),
('S003','Liam','Mathematics',20);

INSERT INTO time_slot VALUES
('T1','M',9,0,10,0),
('T2','T',10,0,11,0),
('T3','W',11,0,12,0);

INSERT INTO section VALUES
('CS101','1','Fall',2023,'Main','101','T1'),
('PH101','1','Spring',2023,'Science','202','T2'),
('MA101','1','Winter',2023,'Arts','303','T3');

INSERT INTO teaches VALUES
('I001','CS101','1','Fall',2023),
('I002','PH101','1','Spring',2023),
('I003','MA101','1','Winter',2023);

INSERT INTO takes VALUES
('S001','CS101','1','Fall',2023,'A'),
('S002','PH101','1','Spring',2023,'B'),
('S003','MA101','1','Winter',2023,'A');

INSERT INTO advisor VALUES
('S001','I001'),
('S002','I002'),
('S003','I003');

INSERT INTO prereq VALUES
('CS101','MA101'),
('PH101','MA101'),
('CS101','PH101');

Select * FROM time_slot;
SELECT title
FROM course
WHERE dept_name = 'Computer Science'
AND credits = 3;

SELECT DISTINCT takes.ID
FROM takes
JOIN teaches ON takes.course_id = teaches.course_id
    AND takes.sec_id = teaches.sec_id
    AND takes.semester = teaches.semester
    AND takes.year = teaches.year
JOIN instructor ON teaches.ID = instructor.ID
WHERE instructor.name = 'Einstein';

SELECT MAX(salary) AS highest_salary
FROM instructor;

SELECT *
FROM instructor
WHERE salary = (
    SELECT MAX(salary)
    FROM instructor
);

SELECT course_id, sec_id, COUNT(ID) AS enrollment
FROM takes
WHERE semester = 'Fall' AND year = 2017
GROUP BY course_id, sec_id;

SELECT MAX(enrollment) AS max_enrollment
FROM (
    SELECT COUNT(ID) AS enrollment
    FROM takes
    WHERE semester = 'Fall' AND year = 2017
    GROUP BY course_id, sec_id
) AS temp;

SELECT course_id, sec_id
FROM takes
WHERE semester = 'Fall' AND year = 2017
GROUP BY course_id, sec_id
HAVING COUNT(ID) = (
    SELECT MAX(enrollment)
    FROM (
        SELECT COUNT(ID) AS enrollment
        FROM takes
        WHERE semester = 'Fall' AND year = 2017
        GROUP BY course_id, sec_id
    ) AS temp
);

SELECT SUM(course.credits * grade_points.points) AS total_grade_points
FROM takes
JOIN course ON takes.course_id = course.course_id
JOIN grade_points ON takes.grade = grade_points.grade
WHERE takes.ID = '12345' AND takes.grade IS NOT NULL;

SELECT 
    SUM(course.credits * grade_points.points) / SUM(course.credits) AS GPA
FROM takes
JOIN course ON takes.course_id = course.course_id
JOIN grade_points ON takes.grade = grade_points.grade
WHERE takes.ID = '12345' AND takes.grade IS NOT NULL;

SELECT 
    takes.ID,
    SUM(course.credits * grade_points.points) / SUM(course.credits) AS GPA
FROM takes
JOIN course ON takes.course_id = course.course_id
JOIN grade_points ON takes.grade = grade_points.grade
WHERE takes.grade IS NOT NULL
GROUP BY takes.ID;

Rows with NULL grades are ignored in GPA calculation by excluding them from both total grade points and total credits.

UPDATE instructor
SET salary = salary * 1.10
WHERE dept_name = 'Computer Science';

DELETE FROM course
WHERE course_id NOT IN (
    SELECT course_id FROM section
);

