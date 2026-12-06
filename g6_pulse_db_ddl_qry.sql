SELECT VERSION(); -- mysql version 
SHOW DATABASES; -- show all databases
CREATE DATABASE pulse_it2r3; -- create database name: pulse_it2r3

USE pulse_it2r3; -- points to the pulse database / select database
SELECT DATABASE(); -- current selected database

SHOW TABLES; -- show all tables of the selected database

-- Create tables
-- Table creation order: student, category, official, concern, assignment, response.

-- Create Table Student
CREATE TABLE student (
 student_id INT NOT NULL AUTO_INCREMENT,
 first_name VARCHAR(50) NOT NULL,
 last_name VARCHAR(50) NOT NULL,
 school_email VARCHAR(100) NOT NULL,
 program VARCHAR(100) NOT NULL,
 year_level VARCHAR(20) NOT NULL,
 PRIMARY KEY (student_id),
 UNIQUE KEY uq_student_email (school_email),
 CONSTRAINT chk_student_first_name
    CHECK(CHAR_LENGTH(TRIM(first_name)) > 0),
 CONSTRAINT chk_student_last_name
    CHECK(CHAR_LENGTH(TRIM(last_name)) > 0),
 CONSTRAINT chk_student_program
    CHECK(CHAR_LENGTH(TRIM(program)) > 0),
 CONSTRAINT chk_student_year
    CHECK(CHAR_LENGTH(TRIM(year_level)) > 0)
) ENGINE=INNODB AUTO_INCREMENT=100001;

-- Types of Table Engine in MySQL (InnoDB, MyIsam)
-- Type of constraint: Attribute Level, PK/FK, Unique, Check

DESCRIBE student;  -- show the data dictionary of the table
SHOW CREATE TABLE student; -- show the create table command of the table

SELECT * FROM student; -- DML (Select all records of student)

-- Create Table Category
CREATE TABLE category (
 category_id INT NOT NULL AUTO_INCREMENT,
 category_name VARCHAR(50) NOT NULL,
 PRIMARY KEY (category_id),
 UNIQUE KEY uq_category_name (category_name),
 CONSTRAINT chk_category_name
    CHECK(CHAR_LENGTH(TRIM(category_name)) > 0)
) ENGINE=INNODB AUTO_INCREMENT=200001;

DESCRIBE category;
SHOW CREATE TABLE category;

SHOW TABLES;
SELECT * FROM category;

-- Create Table Official
CREATE TABLE official (
 official_id INT NOT NULL AUTO_INCREMENT,
 title VARCHAR(20) DEFAULT NULL,
 first_name VARCHAR(50) NOT NULL,
 last_name VARCHAR(50) NOT NULL,
 school_email VARCHAR(100) NOT NULL,
 position VARCHAR(100) NOT NULL,
 PRIMARY KEY (official_id),
 UNIQUE KEY uq_official_email (school_email),
 CONSTRAINT chk_official_first_name
    CHECK(CHAR_LENGTH(TRIM(first_name)) > 0),
 CONSTRAINT chk_official_last_name
    CHECK(CHAR_LENGTH(TRIM(last_name)) > 0),
 CONSTRAINT chk_official_position
    CHECK(CHAR_LENGTH(TRIM(position)) > 0)
) ENGINE=INNODB AUTO_INCREMENT=300001;

DESCRIBE official;
SHOW CREATE TABLE official;

SHOW TABLES;
SELECT * FROM official;

-- Create Table Concern (child of student and category)
CREATE TABLE concern (
 concern_id INT NOT NULL AUTO_INCREMENT,
 student_id INT NOT NULL,
 category_id INT NOT NULL,
 description VARCHAR(2000) NOT NULL,
 status VARCHAR(30) NOT NULL DEFAULT 'Pending',
 date_submitted DATE NOT NULL DEFAULT (CURRENT_DATE),
 PRIMARY KEY (concern_id),
 CONSTRAINT chk_concern_description
    CHECK (CHAR_LENGTH(TRIM(description)) > 0),
 CONSTRAINT chk_concern_status
    CHECK (status IN ('Pending','In Progress','Resolved')),
 CONSTRAINT fk_concern_student FOREIGN KEY (student_id)
    REFERENCES student(student_id) ON DELETE RESTRICT,
 CONSTRAINT fk_concern_category FOREIGN KEY (category_id)
    REFERENCES category(category_id) ON DELETE RESTRICT
) ENGINE=INNODB AUTO_INCREMENT=400001;

DESCRIBE concern;
SHOW CREATE TABLE concern;

SHOW TABLES;
SELECT * FROM concern;

-- Create Table Assignment (child of concern and official)
CREATE TABLE assignment (
 assignment_id INT NOT NULL AUTO_INCREMENT,
 concern_id INT NOT NULL,
 official_id INT NOT NULL,
 date_assigned DATE NOT NULL,
 PRIMARY KEY (assignment_id),
 CONSTRAINT fk_assignment_concern FOREIGN KEY (concern_id)
    REFERENCES concern(concern_id) ON DELETE RESTRICT,
 CONSTRAINT fk_assignment_official FOREIGN KEY (official_id)
    REFERENCES official(official_id) ON DELETE RESTRICT
) ENGINE=INNODB AUTO_INCREMENT=500001;

DESCRIBE assignment;
SHOW CREATE TABLE assignment;

SHOW TABLES;
SELECT * FROM assignment;

-- Create Table Response (child of assignment)
CREATE TABLE response (
 response_id INT NOT NULL AUTO_INCREMENT,
 assignment_id INT NOT NULL,
 response_message VARCHAR(2000) NOT NULL,
 response_date DATE NOT NULL,
 PRIMARY KEY (response_id),
 CONSTRAINT chk_response_message
    CHECK (CHAR_LENGTH(TRIM(response_message)) > 0),
 CONSTRAINT fk_response_assignment FOREIGN KEY (assignment_id)
    REFERENCES assignment(assignment_id) ON DELETE RESTRICT
) ENGINE=INNODB AUTO_INCREMENT=600001;

DESCRIBE response;
SHOW CREATE TABLE response;

SHOW TABLES;
SELECT * FROM response;

-- verify six tables and column
SHOW TABLES;
SELECT TABLE_NAME, COLUMN_NAME, data_type, is_nullable,
 column_default, column_key, extra
FROM information_schema.columns
WHERE table_schema = 'pulse_it2r3'
ORDER BY TABLE_NAME, ordinal_position;

-- Insert sample data (run in this order: student, category, official, concern, assignment, response)
-- Insert Student
INSERT INTO student (student_id, first_name, last_name, school_email, program, year_level)
VALUES
(100001,'Maria','Santos','maria.santos@ustp.edu.ph','BS Information Technology','1st Year'),
(100002,'Juan','Dela Cruz','juan.delacruz@ustp.edu.ph','BS Computer Science','2nd Year'),
(100003,'Angela','Reyes','angela.reyes@ustp.edu.ph','BS Data Science','3rd Year'),
(100004,'Mark','Villanueva','mark.villanueva@ustp.edu.ph','BS Civil Engineering','4th Year'),
(100005,'Sofia','Garcia','sofia.garcia@ustp.edu.ph','BS Electronics Engineering','2nd Year'),
(100006,'Carlo','Mendoza','carlo.mendoza@ustp.edu.ph','BS Mechanical Engineering','1st Year'),
(100007,'Bianca','Flores','bianca.flores@ustp.edu.ph','BS Food Technology','3rd Year'),
(100008,'Daniel','Ramos','daniel.ramos@ustp.edu.ph','BS Electrical Engineering','4th Year'),
(100009,'Patricia','Cruz','patricia.cruz@ustp.edu.ph','BS Chemistry','2nd Year'),
(100010,'Joshua','Navarro','joshua.navarro@ustp.edu.ph','BS Computer Engineering','1st Year');

SELECT * FROM student;

-- Insert Category
INSERT INTO category (category_id, category_name)
VALUES
(200001,'Classrooms and Offices'),
(200002,'Restrooms and Sanitation'),
(200003,'Laboratories and ICT'),
(200004,'Library and Learning Spaces'),
(200005,'Gym, Grounds and Safety');

SELECT * FROM category;

-- Insert Official
INSERT INTO official (official_id, title, first_name, last_name, school_email, position)
VALUES
(300001,'Dr.','Ramon','Aguilar','ramon.aguilar@ustp.edu.ph','Dean, College of Information Technology and Computing'),
(300002,'Engr.','Victor','Salazar','victor.salazar@ustp.edu.ph','Dean, College of Engineering and Architecture'),
(300003,'Dr.','Helen','Francisco','helen.francisco@ustp.edu.ph','Director, Student Affairs'),
(300004,'Engr.','Roberto','Villaflor','roberto.villaflor@ustp.edu.ph','Head, Physical Plant and Facilities Office'),
(300005,'Mr.','Kevin','Abella','kevin.abella@ustp.edu.ph','Director, ICT Services'),
(300006,'Mr.','Anton','Lim','anton.lim@ustp.edu.ph','Head Librarian'),
(300007,'Ms.','Imelda','Ocampo','imelda.ocampo@ustp.edu.ph','Supervisor, Janitorial and Grounds Services'),
(300008,'Mr.','Rodel','Pacheco','rodel.pacheco@ustp.edu.ph','Electrician, Maintenance Unit'),
(300009,'Dr.','Noel','Estrada','noel.estrada@ustp.edu.ph','Dean, College of Science and Mathematics'),
(300010,'Ms.','Carmela','Yu','carmela.yu@ustp.edu.ph','Campus Safety and Sanitation Officer');

SELECT * FROM official;

-- Insert Concern
-- NOTE: concern 400009 and 400010 are not in the group document (assumed rows),
-- replace with the group's actual values
INSERT INTO concern (concern_id, student_id, category_id, description, status, date_submitted)
VALUES
(400001,100001,200002,'The comfort room (CR) on the 2nd floor of the CITC building is dirty and the toilet is clogged.','Resolved','2026-09-01'),
(400002,100002,200001,'Leaking ceiling in a CITC classroom during rain; water drips onto the chairs.','Resolved','2026-09-03'),
(400003,100003,200001,'The air conditioning unit in a classroom is dirty and blows out a foul smell.','Resolved','2026-09-07'),
(400004,100004,200002,'No running water in the restroom of the Civil Engineering building.','Pending','2026-09-10'),
(400005,100005,200001,'Several armchairs are broken and damaged in a College of Engineering and Architecture classroom.','In Progress','2026-09-14'),
(400006,100006,200002,'Broken door lock in a comfort room of the CSM building.','Resolved','2026-09-16'),
(400007,100007,200003,'Very weak Wi-Fi signal in the Food Technology laboratory.','Resolved','2026-09-21'),
(400008,100008,200005,'The roof of the gym leaks during rain, making the court floor wet and slippery.','Pending','2026-09-24'),
(400009,100009,200003,'ASSUMED: The exhaust fan in the Chemistry laboratory is not working.','In Progress','2026-09-28'),
(400010,100010,200004,'ASSUMED: The projector and air conditioning in the library AVR are not working properly.','Resolved','2026-10-02');

SELECT * FROM concern;

-- Insert Assignment
INSERT INTO assignment (assignment_id, concern_id, official_id, date_assigned)
VALUES
(500001,400001,300007,'2026-09-01'),
(500002,400002,300004,'2026-09-03'),
(500003,400003,300007,'2026-09-07'),
(500004,400004,300004,'2026-09-10'),
(500005,400005,300004,'2026-09-14'),
(500006,400006,300004,'2026-09-16'),
(500007,400007,300005,'2026-09-21'),
(500008,400008,300004,'2026-09-24'),
(500009,400009,300009,'2026-09-28'),
(500010,400010,300006,'2026-10-02');

SELECT * FROM assignment;

-- Insert Response
INSERT INTO response (response_id, assignment_id, response_message, response_date)
VALUES
(600001,500001,'Janitorial staff unclogged and cleaned the CR.','2026-09-02'),
(600002,500002,'The roof was inspected and waterproofing repair is scheduled.','2026-09-04'),
(600003,500003,'The AC filters were cleaned and the unit was serviced.','2026-09-08'),
(600004,500002,'Waterproofing is complete. Please report again if the leak returns.','2026-09-12'),
(600005,500005,'The damaged armchairs were inspected and replacement chairs were requested.','2026-09-15'),
(600006,500006,'The door lock was replaced.','2026-09-17'),
(600007,500005,'Replacement chairs are being prepared for delivery.','2026-09-20'),
(600008,500007,'The access point was reset and the signal has improved.','2026-09-22'),
(600009,500009,'Exhaust fan repair was requested. Lab use is limited until it is fixed.','2026-09-29'),
(600010,500010,'The projector was replaced with a spare unit and the AVR air conditioning was checked.','2026-10-03');

SELECT * FROM response;

-- Test constraints (run ONE at a time, each should fail)
-- Duplicate PK (Expected: error 1062)
INSERT INTO category (category_id,category_name)
VALUES (200001,'Other');

-- Duplicate UNIQUE (Expected: error 1062)
INSERT INTO category (category_name) VALUES ('Classrooms and Offices');

-- Duplicate school email (Expected: error 1062)
INSERT INTO student (first_name,last_name,school_email,program,year_level)
VALUES ('Test','Student','maria.santos@ustp.edu.ph','BS Information Technology','1st Year');

-- NULL required field (Expected: error 1048)
INSERT INTO category (category_name) VALUES (NULL);

-- Invalid CHECK: empty description (Expected: error 3819)
INSERT INTO concern (student_id,category_id,description)
VALUES (100001,200001,'   ');

-- Invalid CHECK: status is not Pending, In Progress or Resolved (Expected: error 3819)
INSERT INTO concern (student_id,category_id,description,status)
VALUES (100001,200001,'Test concern','Closed');

-- Invalid FK: student does not exist (Expected: error 1452)
INSERT INTO concern (student_id,category_id,description)
VALUES (999999,200001,'Test concern');

-- Invalid FK: assignment does not exist (Expected: error 1452)
INSERT INTO response (assignment_id,response_message,response_date)
VALUES (999999,'Test response','2026-10-10');

-- Test a default (status = Pending and date_submitted = today)
INSERT INTO concern (student_id,category_id,description)
VALUES (100001,200004,'Test default values.');

SELECT * FROM concern;

DELETE FROM concern WHERE description = 'Test default values.';

-- Alter Table
-- Add Column
ALTER TABLE official ADD COLUMN `contact_no` VARCHAR(20) NULL;
DESCRIBE official;
SHOW CREATE TABLE official;
SELECT * FROM official;

-- Increase column size
ALTER TABLE official MODIFY COLUMN contact_no VARCHAR(30) NULL;

-- Rename the column
ALTER TABLE official RENAME COLUMN `contact_no` TO
     phone_no;

SELECT * FROM official;

 -- add and remove check constraint
 ALTER TABLE concern ADD CONSTRAINT chk_description_length
    CHECK (CHAR_LENGTH(description) <= 2000);
 -- remove check constraint
 ALTER TABLE concern DROP CHECK chk_description_length;

-- Drop a column
ALTER TABLE official DROP COLUMN phone_no;
DESCRIBE official;

-- Attempt to delete a referenced parent record (Expected: error 1451)
DELETE FROM student WHERE student_id=100001;

-- Attempt to drop a referenced parent table (Expected: blocked by foreign key)
DROP TABLE student;

-- Create a disposable table
CREATE TABLE ddl_practice (
 id INT AUTO_INCREMENT PRIMARY KEY,
 remarks VARCHAR(100)
);

INSERT INTO ddl_practice (remarks) VALUES ('First'),('Second');

-- Rename the table
RENAME TABLE ddl_practice TO ddl_experiment;
SHOW TABLES;

SELECT * FROM ddl_experiment;

-- Truncate all rows
TRUNCATE TABLE ddl_experiment;
SELECT COUNT(*) FROM ddl_experiment;

INSERT INTO ddl_experiment (remarks) VALUES ('First'),('Second');

-- Drop the table
DROP TABLE ddl_experiment;
SHOW TABLES;

SELECT @@sql_mode;
 -- unique constraint on existing records
CREATE TABLE ddl_unique_test (
 id INT PRIMARY KEY, CODE VARCHAR(20)
);
INSERT INTO ddl_unique_test VALUES (1,'ABC'),(2,'ABC');

SELECT * FROM ddl_unique_test;
 -- Add unique constraint
ALTER TABLE ddl_unique_test
 ADD CONSTRAINT uq_test_code UNIQUE (CODE);

-- Expected: error 1062

DROP TABLE ddl_unique_test;

-- PULSE queries
-- Full trail of each concern: student, category, official and response
SELECT c.concern_id, s.first_name AS student_first_name, s.last_name AS student_last_name,
 cat.category_name, c.status,
 o.first_name AS official_first_name, o.last_name AS official_last_name,
 a.date_assigned, r.response_message, r.response_date
FROM concern c
JOIN student s ON s.student_id = c.student_id
JOIN category cat ON cat.category_id = c.category_id
JOIN assignment a ON a.concern_id = c.concern_id
JOIN official o ON o.official_id = a.official_id
LEFT JOIN response r ON r.assignment_id = a.assignment_id
ORDER BY c.concern_id, r.response_date;

-- Number of concerns per status
SELECT status, COUNT(*) AS total FROM concern GROUP BY status;

-- Number of concerns per category
SELECT cat.category_name, COUNT(*) AS total
FROM concern c
JOIN category cat ON cat.category_id = c.category_id
GROUP BY cat.category_name;

-- Assigned concerns with no response yet
SELECT c.concern_id, c.description, c.status
FROM concern c
JOIN assignment a ON a.concern_id = c.concern_id
LEFT JOIN response r ON r.assignment_id = a.assignment_id
WHERE r.response_id IS NULL;

-- Business rule check: Resolved concerns with no response (Expected: no rows)
SELECT c.concern_id, c.status
FROM concern c
WHERE c.status = 'Resolved'
 AND NOT EXISTS (
  SELECT 1 FROM assignment a
  JOIN response r ON r.assignment_id = a.assignment_id
  WHERE a.concern_id = c.concern_id
 );

-- Final verification
USE pulse_it2r3;
SHOW TABLES;
SHOW CREATE TABLE student;
SHOW CREATE TABLE category;
SHOW CREATE TABLE official;
SHOW CREATE TABLE concern;
SHOW CREATE TABLE assignment;
SHOW CREATE TABLE response;

SELECT TABLE_NAME,COLUMN_NAME,referenced_table_name,
 referenced_column_name
FROM information_schema.key_column_usage
WHERE table_schema='pulse_it2r3'
 AND referenced_table_name IS NOT NULL
ORDER BY TABLE_NAME,COLUMN_NAME;

SELECT tc.table_name,tc.constraint_name,cc.check_clause
FROM information_schema.table_constraints AS tc
JOIN information_schema.check_constraints AS cc
 ON tc.constraint_schema=cc.constraint_schema
 AND tc.constraint_name=cc.constraint_name
WHERE tc.table_schema='pulse_it2r3'
 AND tc.constraint_type='CHECK'
ORDER BY tc.table_name,tc.constraint_name;

SELECT * FROM student;
SELECT * FROM category;
SELECT * FROM official;
SELECT * FROM concern;
SELECT * FROM assignment;
SELECT * FROM response;


USE pulse_it2r3;
SELECT DATABASE();
SHOW TABLES;

-- =====================================================================
-- 1. INSERT SCENARIOS  (manual section 3)
-- =====================================================================

-- 1.1 Single record
START TRANSACTION;
INSERT INTO category (category_name) VALUES ('Canteen and Food Services');
SELECT * FROM category;
ROLLBACK;

-- 1.2 Multiple records
START TRANSACTION;
INSERT INTO category (category_name)
VALUES ('Parking and Transport'), ('Dormitory'), ('Clinic and Health Services');
SELECT * FROM category;
ROLLBACK;

-- 1.3 Selected columns (student_id is generated)
START TRANSACTION;
INSERT INTO student (first_name, last_name, school_email, program, year_level)
VALUES ('Demo', 'Student', 'demo.student@ustp.edu.ph', 'BS Information Technology', '1st Year');
SELECT * FROM student;
ROLLBACK;

-- 1.4 Default values (status = Pending, date_submitted = today)
START TRANSACTION;
INSERT INTO concern (student_id, category_id, description)
VALUES (100001, 200004, 'Demo: default values test.');
SELECT * FROM concern WHERE description = 'Demo: default values test.';
ROLLBACK;

-- 1.5 INSERT ... SET
START TRANSACTION;
INSERT INTO category SET category_name = 'Demo Category';
SELECT * FROM category;
ROLLBACK;

-- 1.6 Copy records (DDL commits implicitly, so no transaction here)
CREATE TABLE student_backup LIKE student;
-- If MySQL complains about duplicate constraint names, use this instead:
-- CREATE TABLE student_backup AS SELECT * FROM student WHERE 1 = 0;
INSERT INTO student_backup SELECT * FROM student WHERE year_level = '1st Year';
SELECT * FROM student_backup;      -- expected: 3 rows
DROP TABLE student_backup;

-- 1.7 Errors (run ONE at a time, each should fail)
-- Duplicate key, expected 1062
INSERT INTO category VALUES (200001, 'Other');
-- Invalid foreign key, expected 1452
INSERT INTO concern (student_id, category_id, description)
VALUES (999999, 200001, 'Test concern');
-- Required column, expected 1048
INSERT INTO category (category_name) VALUES (NULL);
-- CHECK constraint, expected 3819
INSERT INTO concern (student_id, category_id, description, status)
VALUES (100001, 200001, 'Test concern', 'Closed');

-- 1.8 INSERT IGNORE (0 rows inserted, duplicate becomes a warning)
INSERT IGNORE INTO category VALUES (200001, 'Other');
SHOW WARNINGS;

-- 1.9 Upsert (ON DUPLICATE KEY UPDATE)
START TRANSACTION;
INSERT INTO category VALUES (200001, 'Classrooms and Offices')
ON DUPLICATE KEY UPDATE category_name = 'Classrooms and Offices (Updated)';
SELECT * FROM category;
ROLLBACK;

-- 1.10 Generated ID
START TRANSACTION;
INSERT INTO category (category_name) VALUES ('Demo ID Category');
SELECT LAST_INSERT_ID();
ROLLBACK;

-- =====================================================================
-- 2. SELECT BASICS AND OPERATORS  (manual section 4)
-- =====================================================================

-- 2.1 All records / selected columns / aliases
SELECT * FROM student;
SELECT first_name, last_name, program FROM student;
SELECT first_name AS 'First Name', last_name AS 'Last Name'
FROM student WHERE student_id = 100001;

-- 2.2 DISTINCT, ORDER BY, LIMIT
SELECT DISTINCT year_level FROM student ORDER BY year_level;
SELECT concern_id, status, date_submitted FROM concern ORDER BY date_submitted;
SELECT concern_id, status, date_submitted FROM concern ORDER BY date_submitted DESC LIMIT 3;

-- 2.3 Comparison operators
SELECT * FROM concern WHERE status = 'Pending';
SELECT * FROM concern WHERE status <> 'Resolved';
SELECT * FROM concern WHERE date_submitted >= '2026-09-15';

-- 2.4 AND, OR, NOT, parentheses
SELECT * FROM concern WHERE status = 'Resolved' AND category_id = 200002;
SELECT * FROM concern WHERE status = 'Pending' OR status = 'In Progress';
SELECT * FROM concern WHERE NOT status = 'Resolved';
SELECT * FROM concern
WHERE (status = 'Pending' OR status = 'In Progress') AND category_id = 200001;

-- 2.5 BETWEEN, IN, NOT IN
SELECT * FROM concern WHERE date_submitted BETWEEN '2026-09-01' AND '2026-09-15';
SELECT * FROM concern WHERE category_id IN (200001, 200002);
SELECT * FROM concern WHERE category_id NOT IN (200001, 200002);

-- 2.6 LIKE (prefix, suffix, contains, NOT LIKE)
SELECT * FROM student WHERE first_name LIKE 'M%';
SELECT * FROM student WHERE school_email LIKE '%@ustp.edu.ph';
SELECT * FROM concern WHERE description LIKE '%leak%';
SELECT * FROM student WHERE program NOT LIKE '%Engineering%';

-- 2.7 IS NULL / IS NOT NULL (official.title is nullable)
SELECT * FROM official WHERE title IS NOT NULL;
SELECT * FROM official WHERE title IS NULL;

-- =====================================================================
-- 3. AGGREGATES AND GROUP BY  (manual section 5)
-- =====================================================================

SELECT COUNT(*) AS total_concerns FROM concern;
SELECT COUNT(DISTINCT student_id) AS students_with_concerns FROM concern;
SELECT MIN(date_submitted) AS earliest, MAX(date_submitted) AS latest FROM concern;

SELECT status, COUNT(*) AS total FROM concern GROUP BY status;

SELECT cat.category_name, COUNT(*) AS total
FROM concern c
JOIN category cat ON cat.category_id = c.category_id
GROUP BY cat.category_name
ORDER BY total DESC

 -- HAVING: categories with more than 2 concerns
SELECT category_id, COUNT(*) AS total
FROM concern
GROUP BY category_id
HAVING COUNT(*) > 2;

-- =====================================================================
-- 4. JOINS  (manual section 6)
-- =====================================================================

-- 4.1 INNER JOIN: concern + student
SELECT c.concern_id, s.first_name, s.last_name, c.status
FROM concern c
INNER JOIN student s ON s.student_id = c.student_id;
-- 4.2 LEFT JOIN: officials with NO assigned concern
SELECT o.official_id, o.first_name, o.last_name, o.position
FROM official o
LEFT JOIN assignment a ON a.official_id = o.official_id
WHERE a.assignment_id IS NULL;
-- 4.3 Three tables: concern + student + category
SELECT c.concern_id, s.first_name, s.last_name, cat.category_name, c.status
FROM concern c
JOIN student s ON s.student_id = c.student_id
JOIN category cat ON cat.category_id = c.category_id
ORDER BY c.concern_id;
-- 4.4 Full trail: concern, student, category, official, response
SELECT c.concern_id, s.last_name AS student, cat.category_name,
       o.last_name AS official, a.date_assigned,
       r.response_message, r.response_date
FROM concern c
JOIN student s ON s.student_id = c.student_id
JOIN category cat ON cat.category_id = c.category_id
JOIN assignment a ON a.concern_id = c.concern_id
JOIN official o ON o.official_id = a.official_id
LEFT JOIN response r ON r.assignment_id = a.assignment_id
ORDER BY c.concern_id, r.response_date;

-- =====================================================================
-- 5. SUBQUERIES AND FUNCTIONS  (manual section 7)
-- =====================================================================

-- 5.1 IN subquery: students who have a Pending concern
SELECT first_name, last_name FROM student
WHERE student_id IN (SELECT student_id FROM concern WHERE status = 'Pending');
-- 5.2 EXISTS / NOT EXISTS: assignments with no response yet
SELECT a.assignment_id, a.concern_id FROM assignment a
WHERE NOT EXISTS (SELECT 1 FROM response r WHERE r.assignment_id = a.assignment_id);
-- 5.3 Subquery with aggregate: concerns submitted after the average date
SELECT concern_id, date_submitted FROM concern
WHERE date_submitted > (SELECT FROM_DAYS(AVG(TO_DAYS(date_submitted))) FROM concern);
-- 5.4 String functions
SELECT UPPER(last_name) AS last_name_upper,
       CONCAT(first_name, ' ', last_name) AS full_name
FROM student;
SELECT CONCAT(IFNULL(title, ''), ' ', first_name, ' ', last_name) AS official_name,
       position
FROM official;
-- 5.5 CASE
SELECT concern_id, status,
  CASE status
    WHEN 'Pending' THEN 'Not yet handled'
    WHEN 'In Progress' THEN 'Being handled'
    ELSE 'Done'
  END AS remark
FROM concern;
-- 5.6 Date functions: days from submission to assignment
SELECT c.concern_id, c.date_submitted, a.date_assigned,
       DATEDIFF(a.date_assigned, c.date_submitted) AS days_to_assign
FROM concern c JOIN assignment a ON a.concern_id = c.concern_id;
-- 5.7 UNION
SELECT first_name, last_name, school_email FROM student
UNION
SELECT first_name, last_name, school_email FROM official;


-- =====================================================================
-- 6. UPDATE SCENARIOS  (manual section 8)  - each one rolled back
-- =====================================================================

-- 6.1 Single column
START TRANSACTION;
UPDATE concern SET status = 'In Progress' WHERE concern_id = 400004;
SELECT concern_id, status FROM concern WHERE concern_id = 400004;
ROLLBACK;
SELECT concern_id, status FROM concern WHERE concern_id = 400004;   -- back to Pending

-- 6.2 Multiple columns
START TRANSACTION;
UPDATE student SET program = 'BS Computer Science', year_level = '2nd Year'
WHERE student_id = 100001;
SELECT * FROM student WHERE student_id = 100001;
ROLLBACK;

-- 6.3 Multiple rows
START TRANSACTION;
UPDATE concern SET status = 'In Progress' WHERE status = 'Pending';
SELECT concern_id, status FROM concern;
ROLLBACK;

-- 6.4 IN and BETWEEN
START TRANSACTION;
UPDATE concern SET status = 'Resolved' WHERE concern_id IN (400004, 400005);
UPDATE concern SET status = 'Resolved'
WHERE date_submitted BETWEEN '2026-09-20' AND '2026-09-30';
SELECT concern_id, status FROM concern;
ROLLBACK;

-- 6.5 UPDATE with JOIN: resolve every concern that has a response
START TRANSACTION;
UPDATE concern c
JOIN assignment a ON a.concern_id = c.concern_id
JOIN response r ON r.assignment_id = a.assignment_id
SET c.status = 'Resolved';
SELECT concern_id, status FROM concern;
ROLLBACK;

-- 6.6 UPDATE errors (run ONE at a time)
-- Invalid CHECK, expected 3819
UPDATE concern SET status = 'Closed' WHERE concern_id = 400001;
-- Invalid foreign key, expected 1452
UPDATE concern SET student_id = 999999 WHERE concern_id = 400001;
-- Missing record: 0 rows affected, no error
UPDATE concern SET status = 'Resolved' WHERE concern_id = 999999;

-- =====================================================================
-- 7. DELETE SCENARIOS  (manual section 9)  - each one rolled back
-- =====================================================================

-- 7.1 Single row (a new category with no concerns)
START TRANSACTION;
INSERT INTO category (category_name) VALUES ('Delete Me');
DELETE FROM category WHERE category_name = 'Delete Me';
SELECT * FROM category;
ROLLBACK;

-- 7.2 Multiple rows with a condition (response rows are the last child)
    START TRANSACTION;
    DELETE FROM response WHERE response_date < '2026-09-10';
    SELECT * FROM response;
    ROLLBACK;
    SELECT * FROM response;            -- all 10 rows restored

-- 7.3 DELETE errors: referenced parent rows (run ONE at a time)
-- Expected 1451: a concern still references this student
DELETE FROM student WHERE student_id = 100001;
-- Expected 1451: assignments still reference this concern
DELETE FROM concern WHERE concern_id = 400001;

-- 7.4 Child before parent: the correct deletion order
START TRANSACTION;
DELETE FROM response   WHERE assignment_id = 500001;
DELETE FROM assignment WHERE concern_id    = 400001;
DELETE FROM concern    WHERE concern_id    = 400001;
SELECT * FROM concern;
ROLLBACK;




-- =====================================================================
-- 8. TRANSACTIONS  (manual section 10)
-- =====================================================================

-- 8.1 COMMIT: permanent change (we undo it afterwards)
START TRANSACTION;
UPDATE concern SET status = 'In Progress' WHERE concern_id = 400004;
COMMIT;
SELECT concern_id, status FROM concern WHERE concern_id = 400004;
-- restore the baseline
UPDATE concern SET status = 'Pending' WHERE concern_id = 400004;

-- 8.2 ROLLBACK
START TRANSACTION;
UPDATE concern SET status = 'Resolved' WHERE concern_id = 400004;
ROLLBACK;
SELECT concern_id, status FROM concern WHERE concern_id = 400004;

-- 8.3 SAVEPOINT
START TRANSACTION;
UPDATE concern SET status = 'In Progress' WHERE concern_id = 400004;
SAVEPOINT status_updated;
UPDATE concern SET status = 'Resolved' WHERE concern_id = 400004;
ROLLBACK TO SAVEPOINT status_updated;
SELECT concern_id, status FROM concern WHERE concern_id = 400004;   -- In Progress
ROLLBACK;

-- 8.4 Safe update mode
SELECT @@SQL_SAFE_UPDATES;

-- 8.5 PULSE operation: student submits a concern, official is assigned,
--     official responds (all-or-nothing)
START TRANSACTION;
INSERT INTO concern (student_id, category_id, description)
VALUES (100001, 200003, 'Demo: projector in the computer laboratory is not working.');
SET @new_concern_id = LAST_INSERT_ID();
INSERT INTO assignment (concern_id, official_id, date_assigned)
VALUES (@new_concern_id, 300005, CURDATE());
SET @new_assignment_id = LAST_INSERT_ID();
INSERT INTO response (assignment_id, response_message, response_date)
VALUES (@new_assignment_id, 'ICT Services will check the projector today.', CURDATE());
UPDATE concern SET status = 'In Progress' WHERE concern_id = @new_concern_id;
SELECT @new_concern_id, @new_assignment_id;
SELECT * FROM concern WHERE concern_id = @new_concern_id;
-- Use ROLLBACK to keep the data clean, or COMMIT to keep the new records.
ROLLBACK;

-- =====================================================================
-- 9. BUSINESS REPORTS  (manual section 11)
-- =====================================================================

-- 9.1 Concerns per status
SELECT status, COUNT(*) AS total FROM concern GROUP BY status;

-- 9.2 Official workload
SELECT o.first_name, o.last_name, o.position, COUNT(a.assignment_id) AS assigned_concerns
FROM official o
LEFT JOIN assignment a ON a.official_id = o.official_id
GROUP BY o.official_id, o.first_name, o.last_name, o.position
ORDER BY assigned_concerns DESC;

-- 9.3 Student history
SELECT s.first_name, s.last_name, c.concern_id, cat.category_name, c.status, c.date_submitted
FROM student s
JOIN concern c ON c.student_id = s.student_id
JOIN category cat ON cat.category_id = c.category_id
WHERE s.student_id = 100001;

-- 9.4 Response time per concern (days from submission to first response)
SELECT c.concern_id, c.date_submitted,
       MIN(r.response_date) AS first_response,
       DATEDIFF(MIN(r.response_date), c.date_submitted) AS days_to_first_response
FROM concern c
JOIN assignment a ON a.concern_id = c.concern_id
JOIN response r ON r.assignment_id = a.assignment_id
GROUP BY c.concern_id, c.date_submitted
ORDER BY days_to_first_response DESC;

-- 9.5 Unresolved concerns still waiting for a response
SELECT c.concern_id, c.description, c.status
FROM concern c
JOIN assignment a ON a.concern_id = c.concern_id
LEFT JOIN response r ON r.assignment_id = a.assignment_id
WHERE r.response_id IS NULL;

-- 9.6 CTE
WITH concern_totals AS (
SELECT category_id, COUNT(*) AS total FROM concern GROUP BY category_id
)
SELECT cat.category_name, ct.total
FROM concern_totals ct
JOIN category cat ON cat.category_id = ct.category_id
ORDER BY ct.total DESC;

-- 9.7 Window function RANK: categories ranked by number of concerns
SELECT cat.category_name, COUNT(*) AS total,
       RANK() OVER (ORDER BY COUNT(*) DESC) AS rank_no
FROM concern c
JOIN category cat ON cat.category_id = c.category_id
GROUP BY cat.category_name;
