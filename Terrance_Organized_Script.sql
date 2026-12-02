/*
	Developer:  Dessaure, Terrance
	Course:     B320
	Assignment: Final Project

	Requires these imported tables to exist before running:
	  [USCB Course Offerings - 11.4.26]
	  [USCB Course Catalog - 11.4.26]
	  STUDENT_MOCK_DATA
*/


/* ==================================================================
		1. DROP TABLES
		Child tables (the ones holding foreign keys) are dropped first,
		otherwise SQL Server refuses to drop a table another table points to.
===================================================================== */

DROP TABLE IF EXISTS Enrollments;
DROP TABLE IF EXISTS EnrollmentStatuses;
DROP TABLE IF EXISTS Grades;
DROP TABLE IF EXISTS Persons;
DROP TABLE IF EXISTS CourseOfferings;
DROP TABLE IF EXISTS DegreeProgramPlans;
DROP TABLE IF EXISTS Professors;
DROP TABLE IF EXISTS Prereqs;           -- removed: prereqs stay inside the course description
DROP TABLE IF EXISTS Classifications;
DROP TABLE IF EXISTS Restrictions;
DROP TABLE IF EXISTS [Degrees];
DROP TABLE IF EXISTS MeetingTypes;
DROP TABLE IF EXISTS Courses;
DROP TABLE IF EXISTS StudentTerms;
DROP TABLE IF EXISTS Locations;
DROP TABLE IF EXISTS Departments;

GO


/* ==================================================================
		2. CREATE LOOKUP TABLES (no foreign keys)
===================================================================== */

-- Terrance
CREATE TABLE Departments (
	DepartmentID INT IDENTITY(1,1) PRIMARY KEY,
	DepartmentDescription VARCHAR(MAX)
);
GO

-- TRIRON
CREATE TABLE Locations (
	LocationID INT IDENTITY(1,1) PRIMARY KEY,
	CollegeDescription VARCHAR(MAX),
	BuildingDescription VARCHAR(MAX),
	RoomNum VARCHAR(50)
);
GO

-- TRIRON
-- Description holds ACADEMIC_PERIOD_DESC (term + year); StartDate puts the terms in order.
CREATE TABLE StudentTerms (
	TermID INT IDENTITY(1,1) PRIMARY KEY,
	Description VARCHAR(MAX),
	StartDate DATE
);
GO

-- TRIRON
CREATE TABLE Courses ( 
	CourseID INT IDENTITY(1,1) PRIMARY KEY,
	CourseTitle VARCHAR(50),
	CourseSubject VARCHAR(20),
	CourseNum VARCHAR(20),
	CourseDescription VARCHAR(MAX),
	CreditMin INT,
	CreditMax INT
);
GO
-- Terrance
CREATE TABLE MeetingTypes (
	MeetingTypeID INT IDENTITY(1,1) PRIMARY KEY,
	MeetingTypeDescription VARCHAR(MAX)
);
GO

-- TRIRON
CREATE TABLE [Degrees] (
	DegreeID INT IDENTITY(1,1) PRIMARY KEY,
	DegreeDescription VARCHAR(MAX)
);
GO

-- Terrance
CREATE TABLE Restrictions (
	RestrictionID INT IDENTITY(1,1) PRIMARY KEY,
	RestrictionDescription VARCHAR(MAX)
);
GO

-- Terrance
CREATE TABLE Classifications (
	ClassificationID INT IDENTITY(1,1) PRIMARY KEY,
	StudentClassificationDescription VARCHAR(MAX)
);
GO

-- TRIRON
-- No DepartmentID: a professor's department can be found through the courses they teach.
CREATE TABLE Professors (
	ProfessorID INT IDENTITY(1,1) PRIMARY KEY,
	FirstName VARCHAR(50),
	LastName VARCHAR(50)
);
GO

-- Terrance
CREATE TABLE EnrollmentStatuses (
    EnrollmentStatusID INT IDENTITY(1,1) PRIMARY KEY,
    StatusDescription  VARCHAR(20) NOT NULL UNIQUE
);
GO

CREATE TABLE Grades (
    GradeID     INT IDENTITY(1,1) PRIMARY KEY,
    LetterGrade VARCHAR(2) NOT NULL UNIQUE,
    GradePoints DECIMAL(3,2) NOT NULL
);
GO

/* ==================================================================
		3. CREATE TABLES WITH FOREIGN KEYS (after their parents)
===================================================================== */

-- Terrance
CREATE TABLE CourseOfferings (
	CourseOfferingID INT IDENTITY(1,1) PRIMARY KEY,
	CourseID         INT NOT NULL,
	TermID           INT,
	Professor        VARCHAR(100),
	CourseNumber     VARCHAR(20),
	Credits          VARCHAR(10),
	MeetingTypeDesc  VARCHAR(50),
	[Days]           VARCHAR(20),
	[Time]           VARCHAR(50),
	LocationID       INT NULL,

	CONSTRAINT FK_CourseOfferings_CourseID
		FOREIGN KEY (CourseID) REFERENCES Courses(CourseID),
	CONSTRAINT FK_CourseOfferings_TermID
		FOREIGN KEY (TermID) REFERENCES StudentTerms(TermID),
	CONSTRAINT FK_CourseOfferings_LocationID
		FOREIGN KEY (LocationID) REFERENCES Locations(LocationID)
);
GO

-- TRIRON
-- EnrollmentID removed: Enrollments already stores PersonalID, so having
-- Persons point back at Enrollments made a circular reference.
CREATE TABLE Persons (
	PersonalID INT IDENTITY(1,1) PRIMARY KEY,
	ProfessorID INT,
	FirstName VARCHAR(50),
	LastName VARCHAR(50),
	RestrictionID INT,
	DegreeID INT,
	ClassificationID INT,
	Major VARCHAR(50),
	Minor VARCHAR(50),
	Concentration VARCHAR(50),

	CONSTRAINT FK_Persons_ProfessorID
		FOREIGN KEY (ProfessorID) REFERENCES Professors(ProfessorID),
	CONSTRAINT FK_Persons_RestrictionID
		FOREIGN KEY (RestrictionID) REFERENCES Restrictions(RestrictionID),
	CONSTRAINT FK_Persons_ClassificationID
		FOREIGN KEY (ClassificationID) REFERENCES Classifications(ClassificationID)

);
GO

-- TRIRON
-- Assumes all students' financial responsibilities to the school are taken care of.
CREATE TABLE Enrollments (
    EnrollmentID       INT IDENTITY(1,1) PRIMARY KEY,
    PersonalID         INT NOT NULL,
    CourseOfferingID   INT NOT NULL,
    EnrollmentStatusID INT NOT NULL,
    GradeID              INT NULL,       

    CONSTRAINT UQ_Enrollments_Person_Course
		UNIQUE (PersonalID, CourseOfferingID),
    CONSTRAINT FK_Enrollments_PersonalID
        FOREIGN KEY (PersonalID) REFERENCES Persons(PersonalID),
    CONSTRAINT FK_Enrollments_CourseOfferingID
        FOREIGN KEY (CourseOfferingID) REFERENCES CourseOfferings(CourseOfferingID),
    CONSTRAINT FK_Enrollments_StatusID
        FOREIGN KEY (EnrollmentStatusID) REFERENCES EnrollmentStatuses(EnrollmentStatusID),
    CONSTRAINT FK_Enrollments_GradeID          
        FOREIGN KEY (GradeID) REFERENCES Grades(GradeID)
);
GO

/* Run this when adding the EnrollmentStatus

ALTER TABLE Enrollments ADD EnrollmentStatusID INT NULL;
GO

ALTER TABLE Enrollments ADD Grade  VARCHAR(2) NULL;
GO

ALTER TABLE Enrollments ALTER COLUMN EnrollmentStatusID INT NOT NULL;

ALTER TABLE Enrollments ADD CONSTRAINT FK_Enrollments_StatusID
    FOREIGN KEY (EnrollmentStatusID) REFERENCES EnrollmentStatuses(EnrollmentStatusID);
GO
*/


/* ==================================================================
		4. DATA CLEANING (imported tables)
===================================================================== */

-- Remove "USCB Dummy course not offered" and "EB Test of Waitlisting".
-- They are the only NULL meeting-type rows that aren't real courses.
DELETE FROM [USCB Course Offerings - 11.4.26]
WHERE MEETING_TYPE_DESC IS NULL
	AND (Title LIKE '%dummy%' OR Title LIKE '%test%');

-- Unused course offering columns
ALTER TABLE [USCB Course Offerings - 11.4.26] DROP COLUMN IF EXISTS Class_Status_TBA;
ALTER TABLE [USCB Course Offerings - 11.4.26] DROP COLUMN IF EXISTS Course_Text_Narrative;

-- Unused course catalog columns
-- (Course_Major_Minor_Concentration_Restrictions and Course_Level_Restrictions
--  are dropped later, after the Restrictions insert reads them.)
ALTER TABLE [USCB Course Catalog - 11.4.26] DROP COLUMN IF EXISTS Prereq_Waiver_Authorization_Type;
ALTER TABLE [USCB Course Catalog - 11.4.26] DROP COLUMN IF EXISTS Prereq_Waiver_Authorization_Type_Description;
ALTER TABLE [USCB Course Catalog - 11.4.26] DROP COLUMN IF EXISTS Tuition_Fee_Exempt;
ALTER TABLE [USCB Course Catalog - 11.4.26] DROP COLUMN IF EXISTS Additional_Fees_Indicator;
ALTER TABLE [USCB Course Catalog - 11.4.26] DROP COLUMN IF EXISTS Prereq_Check_Method;
ALTER TABLE [USCB Course Catalog - 11.4.26] DROP COLUMN IF EXISTS Course_Coreq_Count;
ALTER TABLE [USCB Course Catalog - 11.4.26] DROP COLUMN IF EXISTS Corequisite_Text;
ALTER TABLE [USCB Course Catalog - 11.4.26] DROP COLUMN IF EXISTS Course_Fee;
ALTER TABLE [USCB Course Catalog - 11.4.26] DROP COLUMN IF EXISTS Course_Area_Restrictions;
ALTER TABLE [USCB Course Catalog - 11.4.26] DROP COLUMN IF EXISTS Course_Department_Restrictions;
ALTER TABLE [USCB Course Catalog - 11.4.26] DROP COLUMN IF EXISTS Course_Class_Restrictions;
ALTER TABLE [USCB Course Catalog - 11.4.26] DROP COLUMN IF EXISTS Course_Degree_Restrictions;
ALTER TABLE [USCB Course Catalog - 11.4.26] DROP COLUMN IF EXISTS Course_Program_Restrictions;
ALTER TABLE [USCB Course Catalog - 11.4.26] DROP COLUMN IF EXISTS Course_Campus_Restrictions;
ALTER TABLE [USCB Course Catalog - 11.4.26] DROP COLUMN IF EXISTS Course_College_Restrictions;
ALTER TABLE [USCB Course Catalog - 11.4.26] DROP COLUMN IF EXISTS Course_Std_Attribute_Restrictions;
ALTER TABLE [USCB Course Catalog - 11.4.26] DROP COLUMN IF EXISTS Course_Cohort_Restrictions;
ALTER TABLE [USCB Course Catalog - 11.4.26] DROP COLUMN IF EXISTS Other_Minimum;
ALTER TABLE [USCB Course Catalog - 11.4.26] DROP COLUMN IF EXISTS Other_Maximum;
ALTER TABLE [USCB Course Catalog - 11.4.26] DROP COLUMN IF EXISTS Other_Indicator;
ALTER TABLE [USCB Course Catalog - 11.4.26] DROP COLUMN IF EXISTS Credit_Indicator;
GO

/* ==================================================================
		5. POPULATE LOOKUP TABLES
===================================================================== */


-- Departments
INSERT INTO Departments (DepartmentDescription)
SELECT DISTINCT Department_Description
FROM [USCB Course Catalog - 11.4.26]
WHERE Department_Description IS NOT NULL;

-- MeetingTypes (the data only has two: class and exam)
INSERT INTO MeetingTypes (MeetingTypeDescription)
SELECT DISTINCT MEETING_TYPE_DESC
FROM [USCB Course Offerings - 11.4.26]
WHERE MEETING_TYPE_DESC IS NOT NULL;

-- Restrictions


-- Now that Restrictions is populated, drop the two restriction columns
ALTER TABLE [USCB Course Catalog - 11.4.26] DROP COLUMN IF EXISTS Course_Major_Minor_Concentration_Restrictions;
ALTER TABLE [USCB Course Catalog - 11.4.26] DROP COLUMN IF EXISTS Course_Level_Restrictions;
GO

-- Classifications
INSERT INTO Classifications (StudentClassificationDescription)
VALUES ('Incoming'), ('First Year'), ('Second Year'), ('Third Year'), ('Fourth Year'), ('Alumni');

-- Locations
INSERT INTO Locations (CollegeDescription, BuildingDescription, RoomNum)
SELECT DISTINCT CAMPUS_DESC, Building, Room
FROM [USCB Course Offerings - 11.4.26]
WHERE Building IS NOT NULL;

-- Student Terms
INSERT INTO StudentTerms (Description)
SELECT DISTINCT Academic_Period_Desc
FROM [USCB Course Offerings - 11.4.26];

-- Add start date terms in order
UPDATE t
SET StartDate = d.StartDate
FROM StudentTerms AS t
JOIN (VALUES
    ('Fall 2013',   '2013-08-15'),

    ('Spring 2014', '2014-01-10'),
    ('Summer 2014', '2014-05-20'),
    ('Fall 2014',   '2014-08-15'),

    ('Spring 2015', '2015-01-10'),
    ('Summer 2015', '2015-05-20'),
    ('Fall 2015',   '2015-08-15'),

    ('Spring 2016', '2016-01-10'),
    ('Summer 2016', '2016-05-20'),
    ('Fall 2016',   '2016-08-15'),

    ('Spring 2017', '2017-01-10'),
    ('Summer 2017', '2017-05-20'),
    ('Fall 2017',   '2017-08-15'),

    ('Spring 2018', '2018-01-10'),
    ('Summer 2018', '2018-05-20'),
    ('Fall 2018',   '2018-08-15'),

    ('Spring 2019', '2019-01-10'),
    ('Summer 2019', '2019-05-20'),
    ('Fall 2019',   '2019-08-15'),

    ('Spring 2020', '2020-01-10'),
    ('Summer 2020', '2020-05-20'),
    ('Fall 2020',   '2020-08-15'),

    ('Spring 2021', '2021-01-10'),
    ('Summer 2021', '2021-05-20'),
    ('Fall 2021',   '2021-08-15'),

    ('Spring 2022', '2022-01-10'),
    ('Summer 2022', '2022-05-20'),
    ('Fall 2022',   '2022-08-15'),

    ('Spring 2023', '2023-01-10'),
    ('Summer 2023', '2023-05-20'),
    ('Fall 2023',   '2023-08-15'),

    ('Spring 2024', '2024-01-10'),
    ('Summer 2024', '2024-05-20'),
    ('Fall 2024',   '2024-08-15'),

    ('Spring 2025', '2025-01-10'),
    ('Summer 2025', '2025-05-20'),
    ('Fall 2025',   '2025-08-15'),

    ('Spring 2026', '2026-01-10'),
    ('Summer 2026', '2026-05-20'),
    ('Fall 2026',   '2026-08-15')
) AS d(Description, StartDate)
    ON d.Description = t.Description;
GO

-- Courses
INSERT INTO Courses (CourseTitle, CourseSubject, CourseNum, CourseDescription, CreditMin, CreditMax)
SELECT DISTINCT MAX(Title_Short_Description), Subject, Course_Number, MAX(Course_Description), MIN(Minimum_Credit), MAX(Maximum_Credit)
FROM [USCB Course Catalog - 11.4.26]
GROUP BY Subject, Course_Number;

-- Professors 
INSERT INTO Professors (FirstName, LastName)
SELECT DISTINCT
	LTRIM(RTRIM(SUBSTRING(Professor, CHARINDEX(',', Professor) + 1, LEN(Professor)))),
	LTRIM(RTRIM(LEFT(Professor, CHARINDEX(',', Professor) - 1)))
FROM [USCB Course Offerings - 11.4.26]
WHERE Professor LIKE '%,%';
GO

-- EnrollmentStatuses
INSERT INTO EnrollmentStatuses (StatusDescription)
VALUES ('Enrolled'), ('Completed'), ('Dropped');
GO

-- Grades
INSERT INTO Grades (LetterGrade, GradePoints)
VALUES ('A', 4.00), ('B', 3.00), ('C', 2.00), ('D', 1.00), ('F', 0.00);
GO

/* ==================================================================
		6. POPULATE MAIN TABLES
===================================================================== */

-- Course Offerings
INSERT INTO CourseOfferings
    (CourseID, TermID, CourseNumber, Professor, Credits, [Days], [Time], MeetingTypeDesc, LocationID)
SELECT DISTINCT
    c.CourseID,
    t.TermID,
    col.Course,
    col.Professor,
    col.Credits,
    col.Days,
    col.Time,
    col.MEETING_TYPE_DESC,
    l.LocationID
FROM [USCB Course Offerings - 11.4.26] AS col
INNER JOIN Courses AS c
    ON  c.CourseSubject = col.Subject
    AND c.CourseNum     = col.Course
INNER JOIN StudentTerms AS t 
	ON t.Description = col.ACADEMIC_PERIOD_DESC
LEFT JOIN Locations AS l
    ON  l.CollegeDescription  = col.CAMPUS_DESC
    AND l.BuildingDescription = col.Building
    AND l.RoomNum             = col.Room;

-- Persons (the 400 mock students + 644 professors)
INSERT INTO Persons
	(ProfessorID, FirstName,LastName)
SELECT ProfessorID, FirstName, LastName
FROM Professors
UNION ALL -- Use UNION ALL Here because if a student and a professor has the same first and last name we would lose data
SELECT NULL, first_name, last_name
FROM STUDENT_MOCK_DATA;

WITH Numbered AS (            -- the students, numbered 0, 1, 2, ...
    SELECT PersonalID,
           ROW_NUMBER() OVER (ORDER BY PersonalID) - 1 AS rn
    FROM Persons
    WHERE ProfessorID IS NULL
),
Majors AS (                   -- the 4 majors, numbered 0–3
    SELECT * 
	FROM (VALUES
        (0, 'ISAT'),       
        (1, 'CSCI'),
        (2, 'MATH'),
        (3, 'PSYC')
    ) AS m(idx, MajorName)
),
Classes AS (                  -- the 6 classifications, numbered 0–5
    SELECT * 
	FROM (VALUES
        (0, 'Incoming'),   (1, 'First Year'),  (2, 'Second Year'),
        (3, 'Third Year'), (4, 'Fourth Year'), (5, 'Alumni')
    ) AS c(idx, Descr)
)
UPDATE p
SET Major            = m.MajorName,
    ClassificationID = cl.ClassificationID
FROM Persons p
JOIN Numbered n         ON n.PersonalID = p.PersonalID
JOIN Majors m           ON m.idx = n.rn / 60                  -- every 60 students → next major
JOIN Classes c          ON c.idx = (n.rn % 60) / 10           -- every 10 within a major → next classification
JOIN Classifications cl ON cl.StudentClassificationDescription = c.Descr;

/* ============================================================
	NOTES: Assigning majors and classifications to students
   ============================================================
	Goal: 240 students -> 60 per major (4 majors),
	      and within each major, 10 per classification (6 classifications).
	      The other 160 mock students are extras and stay NULL.

	WITH (CTE):
	  Creates temporary, named results that only exist for the one
	  statement right after it (the UPDATE). Nothing is saved.
	  Run the whole block, from WITH to the final semicolon, together.

	Numbered:
	  Numbers only the students (ProfessorID IS NULL skips professors)
	  0, 1, 2, ... in order of PersonalID.
	  The first student (PersonalID 645) gets rn = 0.

	Majors / Classes:
	  Small lookup lists that map a position number to a value.
	  Majors:  0-3 -> major name
	  Classes: 0-5 -> classification description

	The math:
	  rn / 60         -> which major (integer division drops the decimal)
	                     rn 0-59 = major 0, 60-119 = major 1, ...
	                     rn 240+ = 4 or more -> no match -> student skipped
	  (rn % 60) / 10  -> which classification within that major
	                     % (modulo) = the remainder after dividing
	                     positions 0-9 = Incoming, 10-19 = First Year, ...

	JOIN Classifications
	  Turns the description (e.g. 'First Year') into the real
	  ClassificationID from the Classifications table, so the
	  foreign key always gets a valid ID, even if IDs change.

	SET
	  Saves the major name and the ClassificationID into Persons.

	Example: PersonalID 720 -> rn 75
	  75 / 60 = 1           -> Major 2
	  (75 % 60) / 10 = 1    -> First Year -> ClassificationID looked up

	Note: descriptions in Classes must be spelled exactly like the
	      ones in the Classifications table, or those students get no classification.
   ============================================================ */


/* ==================================================================
   INCOMING STUDENTS (645-654)
   First semester, Fall 2026.
   All classes Enrolled (status 1), no grades yet.
   ================================================================== */

/*
 CORRECT COMMENT OUT INCOMING STUDENTS AND MOVE THE STUDENT ID UP 10  FOR EACH GROUP
*/
-- STUDENT 645 (INCOMING ISAT STUDENT 1)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2026 */
    (645, 3568, 1),           -- ISAT B102 INTRO TO HTML & CSS
    (645, 6008, 1),           -- MATH B115 PRE-CALCULUS
    (645, 1215, 1),           -- ENGL B101 COMPOSITION AND RHETORIC
    (645, 5037, 1),           -- GE ELECTIVE: HIST B111 HISTORY OF AMERICA FROM DISCOVERY TO 1865
    (645, 364, 1);            -- GE ELECTIVE: ARTS B101 STUDIO ARTS FOR NON-MAJORS


-- STUDENT 646 (INCOMING ISAT STUDENT 2)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2026 */
    (646, 3568, 1),           -- ISAT B102 INTRO TO HTML & CSS
    (646, 6008, 1),           -- MATH B115 PRE-CALCULUS
    (646, 1215, 1),           -- ENGL B101 COMPOSITION AND RHETORIC
    (646, 5037, 1),           -- GE ELECTIVE: HIST B111 HISTORY OF AMERICA FROM DISCOVERY TO 1865
    (646, 364, 1);            -- GE ELECTIVE: ARTS B101 STUDIO ARTS FOR NON-MAJORS


-- STUDENT 647 (INCOMING ISAT STUDENT 3)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2026 */
    (647, 3568, 1),           -- ISAT B102 INTRO TO HTML & CSS
    (647, 6008, 1),           -- MATH B115 PRE-CALCULUS
    (647, 1215, 1),           -- ENGL B101 COMPOSITION AND RHETORIC
    (647, 5037, 1),           -- GE ELECTIVE: HIST B111 HISTORY OF AMERICA FROM DISCOVERY TO 1865
    (647, 364, 1);            -- GE ELECTIVE: ARTS B101 STUDIO ARTS FOR NON-MAJORS


-- STUDENT 648 (INCOMING ISAT STUDENT 4)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2026 */
    (648, 3568, 1),           -- ISAT B102 INTRO TO HTML & CSS
    (648, 6008, 1),           -- MATH B115 PRE-CALCULUS
    (648, 1215, 1),           -- ENGL B101 COMPOSITION AND RHETORIC
    (648, 5037, 1),           -- GE ELECTIVE: HIST B111 HISTORY OF AMERICA FROM DISCOVERY TO 1865
    (648, 364, 1);            -- GE ELECTIVE: ARTS B101 STUDIO ARTS FOR NON-MAJORS


-- STUDENT 649 (INCOMING ISAT STUDENT 5)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2026 */
    (649, 3568, 1),           -- ISAT B102 INTRO TO HTML & CSS
    (649, 6008, 1),           -- MATH B115 PRE-CALCULUS
    (649, 1215, 1),           -- ENGL B101 COMPOSITION AND RHETORIC
    (649, 5037, 1),           -- GE ELECTIVE: HIST B111 HISTORY OF AMERICA FROM DISCOVERY TO 1865
    (649, 364, 1);            -- GE ELECTIVE: ARTS B101 STUDIO ARTS FOR NON-MAJORS


-- STUDENT 650 (INCOMING ISAT STUDENT 6)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2026 */
    (650, 3568, 1),           -- ISAT B102 INTRO TO HTML & CSS
    (650, 6008, 1),           -- MATH B115 PRE-CALCULUS
    (650, 1215, 1),           -- ENGL B101 COMPOSITION AND RHETORIC
    (650, 5037, 1),           -- GE ELECTIVE: HIST B111 HISTORY OF AMERICA FROM DISCOVERY TO 1865
    (650, 364, 1);            -- GE ELECTIVE: ARTS B101 STUDIO ARTS FOR NON-MAJORS


-- STUDENT 651 (INCOMING ISAT STUDENT 7)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2026 */
    (651, 3568, 1),           -- ISAT B102 INTRO TO HTML & CSS
    (651, 6008, 1),           -- MATH B115 PRE-CALCULUS
    (651, 1215, 1),           -- ENGL B101 COMPOSITION AND RHETORIC
    (651, 5037, 1),           -- GE ELECTIVE: HIST B111 HISTORY OF AMERICA FROM DISCOVERY TO 1865
    (651, 364, 1);            -- GE ELECTIVE: ARTS B101 STUDIO ARTS FOR NON-MAJORS


-- STUDENT 652 (INCOMING ISAT STUDENT 8)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2026 */
    (652, 3568, 1),           -- ISAT B102 INTRO TO HTML & CSS
    (652, 6008, 1),           -- MATH B115 PRE-CALCULUS
    (652, 1215, 1),           -- ENGL B101 COMPOSITION AND RHETORIC
    (652, 5037, 1),           -- GE ELECTIVE: HIST B111 HISTORY OF AMERICA FROM DISCOVERY TO 1865
    (652, 364, 1);            -- GE ELECTIVE: ARTS B101 STUDIO ARTS FOR NON-MAJORS


-- STUDENT 653 (INCOMING ISAT STUDENT 9)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2026 */
    (653, 3568, 1),           -- ISAT B102 INTRO TO HTML & CSS
    (653, 6008, 1),           -- MATH B115 PRE-CALCULUS
    (653, 1215, 1),           -- ENGL B101 COMPOSITION AND RHETORIC
    (653, 5037, 1),           -- GE ELECTIVE: HIST B111 HISTORY OF AMERICA FROM DISCOVERY TO 1865
    (653, 364, 1);            -- GE ELECTIVE: ARTS B101 STUDIO ARTS FOR NON-MAJORS


-- STUDENT 654 (INCOMING ISAT STUDENT 10)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2026 */
    (654, 3568, 1),           -- ISAT B102 INTRO TO HTML & CSS
    (654, 6008, 1),           -- MATH B115 PRE-CALCULUS
    (654, 1215, 1),           -- ENGL B101 COMPOSITION AND RHETORIC
    (654, 5037, 1),           -- GE ELECTIVE: HIST B111 HISTORY OF AMERICA FROM DISCOVERY TO 1865
    (654, 364, 1);            -- GE ELECTIVE: ARTS B101 STUDIO ARTS FOR NON-MAJORS


/* ==================================================================
   FIRST YEAR STUDENTS (655-664)
   Started Spring 2026: first semester Completed (status 2) with grades.
   Enrolled (status 1) in second-semester classes, Fall 2026.
   ================================================================== */

-- STUDENT 655
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* SPRING 2026 */
    (655, 7350, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (655, 6064, 2, 2),        -- MATH B115 PRE-CALCULUS
    (655, 1331, 2, 2),        -- ENGL B101 COMPOSITION AND RHETORIC
    (655, 1789, 2, 2),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (655, 6855, 2, 3);        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES

    /* FALL 2026 */
    (655, 3568, 1),           -- ISAT B102 INTRO TO HTML & CSS
    (655, 4052, 1),           -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (655, 6947, 1),           -- MATH B141 CALCULUS I
    (655, 3046, 1),           -- ENGL B102 COMPOSITION AND LITERATURE
    (655, 5037, 1);           -- GE ELECTIVE: HIST B111 HISTORY OF AMERICA FROM DISCOVERY TO 1865

-- STUDENT 656
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* SPRING 2026 */
    (656, 7350, 2, 1),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (656, 6064, 2, 1),        -- MATH B115 PRE-CALCULUS
    (656, 1331, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (656, 1789, 2, 2),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (656, 6855, 2, 2);        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES

    /* FALL 2026 */
    (656, 3568, 1),           -- ISAT B102 INTRO TO HTML & CSS
    (656, 4052, 1),           -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (656, 6947, 1),           -- MATH B141 CALCULUS I
    (656, 3046, 1),           -- ENGL B102 COMPOSITION AND LITERATURE
    (656, 5037, 1);           -- GE ELECTIVE: HIST B111 HISTORY OF AMERICA FROM DISCOVERY TO 1865

-- STUDENT 657
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* SPRING 2026 */
    (657, 7350, 2, 3),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (657, 6064, 2, 1),        -- MATH B115 PRE-CALCULUS
    (657, 1331, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (657, 1789, 2, 1),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (657, 6855, 2, 1);        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES

    /* FALL 2026 */
    (657, 3568, 1),           -- ISAT B102 INTRO TO HTML & CSS
    (657, 4052, 1),           -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (657, 6947, 1),           -- MATH B141 CALCULUS I
    (657, 3046, 1),           -- ENGL B102 COMPOSITION AND LITERATURE
    (657, 5037, 1);           -- GE ELECTIVE: HIST B111 HISTORY OF AMERICA FROM DISCOVERY TO 1865

-- STUDENT 658
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* SPRING 2026 */
    (658, 7350, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (658, 6064, 2, 2),        -- MATH B115 PRE-CALCULUS
    (658, 1331, 2, 2),        -- ENGL B101 COMPOSITION AND RHETORIC
    (658, 1789, 2, 3),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (658, 6855, 2, 1);        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES

    /* FALL 2026 */
    (658, 3568, 1),           -- ISAT B102 INTRO TO HTML & CSS
    (658, 4052, 1),           -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (658, 6947, 1),           -- MATH B141 CALCULUS I
    (658, 3046, 1),           -- ENGL B102 COMPOSITION AND LITERATURE
    (658, 5037, 1);           -- GE ELECTIVE: HIST B111 HISTORY OF AMERICA FROM DISCOVERY TO 1865

-- STUDENT 659
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* SPRING 2026 */
    (659, 7350, 2, 1),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (659, 6064, 2, 1),        -- MATH B115 PRE-CALCULUS
    (659, 1331, 2, 2),        -- ENGL B101 COMPOSITION AND RHETORIC
    (659, 1789, 2, 2),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (659, 6855, 2, 2);        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES

    /* FALL 2026 */
    (659, 3568, 1),           -- ISAT B102 INTRO TO HTML & CSS
    (659, 4052, 1),           -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (659, 6947, 1),           -- MATH B141 CALCULUS I
    (659, 3046, 1),           -- ENGL B102 COMPOSITION AND LITERATURE
    (659, 5037, 1);           -- GE ELECTIVE: HIST B111 HISTORY OF AMERICA FROM DISCOVERY TO 1865

-- STUDENT 660
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* SPRING 2026 */
    (660, 7350, 2, 1),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (660, 6064, 2, 1),        -- MATH B115 PRE-CALCULUS
    (660, 1331, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (660, 1789, 2, 1),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (660, 6855, 2, 1);        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES

    /* FALL 2026 */
    (660, 3568, 1),           -- ISAT B102 INTRO TO HTML & CSS
    (660, 4052, 1),           -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (660, 6947, 1),           -- MATH B141 CALCULUS I
    (660, 3046, 1),           -- ENGL B102 COMPOSITION AND LITERATURE
    (660, 5037, 1);           -- GE ELECTIVE: HIST B111 HISTORY OF AMERICA FROM DISCOVERY TO 1865

-- STUDENT 661
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* SPRING 2026 */
    (661, 7350, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (661, 6064, 2, 2),        -- MATH B115 PRE-CALCULUS
    (661, 1331, 2, 3),        -- ENGL B101 COMPOSITION AND RHETORIC
    (661, 1789, 2, 1),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (661, 6855, 2, 1);        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES

    /* FALL 2026 */
    (661, 3568, 1),           -- ISAT B102 INTRO TO HTML & CSS
    (661, 4052, 1),           -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (661, 6947, 1),           -- MATH B141 CALCULUS I
    (661, 3046, 1),           -- ENGL B102 COMPOSITION AND LITERATURE
    (661, 5037, 1);           -- GE ELECTIVE: HIST B111 HISTORY OF AMERICA FROM DISCOVERY TO 1865

-- STUDENT 662
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* SPRING 2026 */
    (662, 7350, 2, 1),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (662, 6064, 2, 2),        -- MATH B115 PRE-CALCULUS
    (662, 1331, 2, 2),        -- ENGL B101 COMPOSITION AND RHETORIC
    (662, 1789, 2, 2),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (662, 6855, 2, 2);        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES

    /* FALL 2026 */
    (662, 3568, 1),           -- ISAT B102 INTRO TO HTML & CSS
    (662, 4052, 1),           -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (662, 6947, 1),           -- MATH B141 CALCULUS I
    (662, 3046, 1),           -- ENGL B102 COMPOSITION AND LITERATURE
    (662, 5037, 1);           -- GE ELECTIVE: HIST B111 HISTORY OF AMERICA FROM DISCOVERY TO 1865

-- STUDENT 663
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* SPRING 2026 */
    (663, 7350, 2, 1),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (663, 6064, 2, 1),        -- MATH B115 PRE-CALCULUS
    (663, 1331, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (663, 1789, 2, 1),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (663, 6855, 2, 2);        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES

    /* FALL 2026 */
    (663, 3568, 1),           -- ISAT B102 INTRO TO HTML & CSS
    (663, 4052, 1),           -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (663, 6947, 1),           -- MATH B141 CALCULUS I
    (663, 3046, 1),           -- ENGL B102 COMPOSITION AND LITERATURE
    (663, 5037, 1);           -- GE ELECTIVE: HIST B111 HISTORY OF AMERICA FROM DISCOVERY TO 1865

-- STUDENT 664
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* SPRING 2026 */
    (664, 7350, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (664, 6064, 2, 3),        -- MATH B115 PRE-CALCULUS
    (664, 1331, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (664, 1789, 2, 1),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (664, 6855, 2, 1);        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES

    /* FALL 2026 */
    (664, 3568, 1),           -- ISAT B102 INTRO TO HTML & CSS
    (664, 4052, 1),           -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (664, 6947, 1),           -- MATH B141 CALCULUS I
    (664, 3046, 1),           -- ENGL B102 COMPOSITION AND LITERATURE
    (664, 5037, 1);           -- GE ELECTIVE: HIST B111 HISTORY OF AMERICA FROM DISCOVERY TO 1865


/* ==================================================================
   SECOND YEAR STUDENTS (665-674)
   Completed first year (Fall 2025, Spring 2026) with grades.
   Enrolled (status 1) in second-year classes, Fall 2026.
   ================================================================== */

-- STUDENT 665
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FALL 2025 */
    (665, 3566, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (665, 5997, 2, 2),        -- MATH B115 PRE-CALCULUS
    (665, 1215, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (665, 1446, 2, 1),        -- GENERAL EDUCATION ELECTIVE
    (665, 370, 2, 1),         -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2026 */
    (665, 4066, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (665, 7019, 2, 3),        -- MATH B141 CALCULUS I
    (665, 7337, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (665, 3397, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (665, 45, 2, 1);          -- GENERAL EDUCATION ELECTIVE

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES

    /* SECOND YEAR ENROLLMENTS */
    (665, 7179, 1),        -- ISAT B145 OOP I
    (665, 8124, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (665, 9447, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (665, 6221, 1),        -- GE NATURAL SCIENCE ELECTIVE WITH LAB
    (665, 7909, 1);        -- GE ELECTIVE

-- STUDENT 666
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES
    /* FALL 2025 */
    (666, 3566, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (666, 5997, 2, 2),        -- MATH B115 PRE-CALCULUS
    (666, 1215, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (666, 1446, 2, 1),        -- GENERAL EDUCATION ELECTIVE
    (666, 370, 2, 1),         -- GENERAL EDUCATION ELECTIVE
    /* SPRING 2026 */
    (666, 4066, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (666, 7019, 2, 3),        -- MATH B141 CALCULUS I
    (666, 7337, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (666, 3397, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (666, 45, 2, 1);          -- GENERAL EDUCATION ELECTIVE

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES

    /* SECOND YEAR ENROLLMENTS */
    (666, 7179, 1),        -- ISAT B145 OOP I
    (666, 8124, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (666, 9447, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (666, 6221, 1),        -- GE NATURAL SCIENCE ELECTIVE WITH LAB
    (666, 7909, 1);        -- GE ELECTIVE

-- STUDENT 667
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FALL 2025 */
    (667, 3566, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (667, 5997, 2, 2),        -- MATH B115 PRE-CALCULUS
    (667, 1215, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (667, 1446, 2, 1),        -- GENERAL EDUCATION ELECTIVE
    (667, 370, 2, 1),         -- GENERAL EDUCATION ELECTIVE
    
    /* SPRING 2026 */
    (667, 4066, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (667, 7019, 2, 3),        -- MATH B141 CALCULUS I
    (667, 7337, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (667, 3397, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (667, 45, 2, 1);          -- GENERAL EDUCATION ELECTIVE

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    /* SECOND YEAR ENROLLMENTS */
    (667, 7179, 1),        -- ISAT B145 OOP I
    (667, 8124, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (667, 9447, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (667, 6221, 1),        -- GE NATURAL SCIENCE ELECTIVE WITH LAB
    (667, 7909, 1);        -- GE ELECTIVE

-- STUDENT 668
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FALL 2025 */
    (668, 3566, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (668, 5997, 2, 2),        -- MATH B115 PRE-CALCULUS
    (668, 1215, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (668, 1446, 2, 1),        -- GENERAL EDUCATION ELECTIVE
    (668, 370, 2, 1),         -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2026 */
    (668, 4066, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (668, 7019, 2, 3),        -- MATH B141 CALCULUS I
    (668, 7337, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (668, 3397, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (668, 45, 2, 1);          -- GENERAL EDUCATION ELECTIVE

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES

    /* SECOND YEAR ENROLLMENTS */
    (668, 7179, 1),        -- ISAT B145 OOP I
    (668, 8124, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (668, 9447, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (668, 6221, 1),        -- GE NATURAL SCIENCE ELECTIVE WITH LAB
    (668, 7909, 1);        -- GE ELECTIVE

-- STUDENT 669
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FALL 2025 */
    (669, 3566, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (669, 5997, 2, 2),        -- MATH B115 PRE-CALCULUS
    (669, 1215, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (669, 1446, 2, 1),        -- GENERAL EDUCATION ELECTIVE
    (669, 370, 2, 1),         -- GENERAL EDUCATION ELECTIVE
    
    /* SPRING 2026 */
    (669, 4066, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (669, 7019, 2, 3),        -- MATH B141 CALCULUS I
    (669, 7337, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (669, 3397, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (669, 45, 2, 1);          -- GENERAL EDUCATION ELECTIVE

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES

    /* SECOND YEAR ENROLLMENTS */
    (669, 7179, 1),        -- ISAT B145 OOP I
    (669, 8124, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (669, 9447, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (669, 6221, 1),        -- GE NATURAL SCIENCE ELECTIVE WITH LAB
    (669, 7909, 1);        -- GE ELECTIVE

-- STUDENT 670
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FALL 2025 */
    (670, 3566, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (670, 5997, 2, 2),        -- MATH B115 PRE-CALCULUS
    (670, 1215, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (670, 1446, 2, 1),        -- GENERAL EDUCATION ELECTIVE
    (670, 370, 2, 1),         -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2026 */
    (670, 4066, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (670, 7019, 2, 3),        -- MATH B141 CALCULUS I
    (670, 7337, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (670, 3397, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (670, 45, 2, 1);          -- GENERAL EDUCATION ELECTIVE

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES

    /* SECOND YEAR ENROLLMENTS */
    (670, 7179, 1),        -- ISAT B145 OOP I
    (670, 8124, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (670, 9447, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (670, 6221, 1),        -- GE NATURAL SCIENCE ELECTIVE WITH LAB
    (670, 7909, 1);        -- GE ELECTIVE

-- STUDENT 671
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FALL 2025 */
    (671, 3566, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (671, 5997, 2, 2),        -- MATH B115 PRE-CALCULUS
    (671, 1215, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (671, 1446, 2, 1),        -- GENERAL EDUCATION ELECTIVE
    (671, 370, 2, 1),         -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2026 */
    (671, 4066, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (671, 7019, 2, 3),        -- MATH B141 CALCULUS I
    (671, 7337, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (671, 3397, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (671, 45, 2, 1);          -- GENERAL EDUCATION ELECTIVE

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES

    /* SECOND YEAR ENROLLMENTS */
    (671, 7179, 1),        -- ISAT B145 OOP I
    (671, 8124, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (671, 9447, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (671, 6221, 1),        -- GE NATURAL SCIENCE ELECTIVE WITH LAB
    (671, 7909, 1);        -- GE ELECTIVE

-- STUDENT 672
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FALL 2025 */
    (672, 3566, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (672, 5997, 2, 2),        -- MATH B115 PRE-CALCULUS
    (672, 1215, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (672, 1446, 2, 1),        -- GENERAL EDUCATION ELECTIVE
    (672, 370, 2, 1),         -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2026 */
    (672, 4066, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (672, 7019, 2, 3),        -- MATH B141 CALCULUS I
    (672, 7337, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (672, 3397, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (672, 45, 2, 1);          -- GENERAL EDUCATION ELECTIVE

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES

    /* SECOND YEAR ENROLLMENTS */
    (672, 7179, 1),        -- ISAT B145 OOP I
    (672, 8124, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (672, 9447, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (672, 6221, 1),        -- GE NATURAL SCIENCE ELECTIVE WITH LAB
    (672, 7909, 1);        -- GE ELECTIVE

-- STUDENT 673
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FALL 2025 */
    (673, 3566, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (673, 5997, 2, 2),        -- MATH B115 PRE-CALCULUS
    (673, 1215, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (673, 1446, 2, 1),        -- GENERAL EDUCATION ELECTIVE
    (673, 370, 2, 1),         -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2026 */
    (673, 4066, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (673, 7019, 2, 3),        -- MATH B141 CALCULUS I
    (673, 7337, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (673, 3397, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (673, 45, 2, 1);          -- GENERAL EDUCATION ELECTIVE

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES

    /* SECOND YEAR ENROLLMENTS */
    (673, 7179, 1),        -- ISAT B145 OOP I
    (673, 8124, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (673, 9447, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (673, 6221, 1),        -- GE NATURAL SCIENCE ELECTIVE WITH LAB
    (673, 7909, 1);        -- GE ELECTIVE

-- STUDENT 674
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FALL 2025 */
    (674, 3566, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (674, 5997, 2, 2),        -- MATH B115 PRE-CALCULUS
    (674, 1215, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (674, 1446, 2, 1),        -- GENERAL EDUCATION ELECTIVE
    (674, 370, 2, 1),         -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2026 */
    (674, 4066, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (674, 7019, 2, 3),        -- MATH B141 CALCULUS I
    (674, 7337, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (674, 3397, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (674, 45, 2, 1);        -- GENERAL EDUCATION ELECTIVE

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    
    /* SECOND YEAR ENROLLMENTS */
    (674, 7179, 1),        -- ISAT B145 OOP I
    (674, 8124, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (674, 9447, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (674, 6221, 1),        -- GE NATURAL SCIENCE ELECTIVE WITH LAB
    (674, 7909, 1);        -- GE ELECTIVE

/* ==================================================================
   THIRD YEAR STUDENTS (675-684)
   Completed first and second year (Fall 2024 - Spring 2026) with grades.
   Enrolled (status 1) in third-year classes, Fall 2026.
   ================================================================== */

-- STUDENT 675
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2024 */
    (675, 3564, 2, 2),        -- ISAT B102 INTRO TO HTML & CSS
    (675, 5990, 2, 1),        -- MATH B115 PRE-CALCULUS
    (675, 1124, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (675, 1444, 2, 3),        -- GENERAL EDUCATION ELECTIVE
    (675, 13, 2, 1),          -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2025 */
    (675, 4064, 2, 2),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (675, 7016, 2, 1),        -- MATH B141 CALCULUS I
    (675, 7347, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (675, 3359, 2, 2),        -- ENGL B102 COMPOSITION AND LITERATURE
    (675, 7922, 2, 1),        -- GENERAL EDUCATION ELECTIVE

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2025 */
    (675, 7177, 2, 2),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING
    (675, 8122, 2, 3),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (675, 9445, 2, 2),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (675, 4929, 2, 1),        -- GENERAL EDUCATION ELECTIVE (WITH LAB)
    (675, 45, 2, 1),          -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2026 */
    (675, 7226, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (675, 9034, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (675, 9565, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (675, 4913, 2, 1),        -- GE NATURAL SCIENCE ELECTIVE
    (675, 10851, 2, 1);       -- STAT B240 FUNDAMENTAL OF PROBABILITY & STATISTICS

/* UP COMING CLASS */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    /* FALL 2026 */
    (675, 14229, 1),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (675, 17155, 1),       -- MGMT B371 PRINCIPLE OF MANAGEMENT AND LEADERSHIP
    (675, 16233, 1),       -- ISAT B350 INTRODUCTION TO DATA STRUCTURES AND ALGORITHMS
    (675, 2171, 1),        -- GE EDUCATION (GE) ELECTIVE
    (675, 14013, 1);       -- ISAT B317 DIGITAL FORENSICS


-- STUDENT 676
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2024 */
    (676, 3564, 2, 2),        -- ISAT B102 INTRO TO HTML & CSS
    (676, 5990, 2, 1),        -- MATH B115 PRE-CALCULUS
    (676, 1124, 2, 3),        -- ENGL B101 COMPOSITION AND RHETORIC
    (676, 1444, 2, 1),        -- GENERAL EDUCATION ELECTIVE
    (676, 13, 2, 1),          -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2025 */
    (676, 4064, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (676, 7016, 2, 3),        -- MATH B141 CALCULUS I
    (676, 7347, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (676, 3359, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (676, 7922, 2, 1),        -- GENERAL EDUCATION ELECTIVE

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2025 */
    (676, 7177, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING
    (676, 8122, 2, 2),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (676, 9445, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (676, 4929, 2, 2),        -- GENERAL EDUCATION ELECTIVE (WITH LAB)
    (676, 45, 2, 1),          -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2026 */
    (676, 7226, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (676, 9034, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (676, 9565, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (676, 4913, 2, 1),        -- GE NATURAL SCIENCE ELECTIVE
    (676, 10851, 2, 1);       -- STAT B240 FUNDAMENTAL OF PROBABILITY & STATISTICS

/* UP COMING CLASS */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    /* FALL 2026 */
    (676, 14229, 1),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (676, 17155, 1),       -- MGMT B371 PRINCIPLE OF MANAGEMENT AND LEADERSHIP
    (676, 16233, 1),       -- ISAT B350 INTRODUCTION TO DATA STRUCTURES AND ALGORITHMS
    (676, 2171, 1),        -- GE EDUCATION (GE) ELECTIVE
    (676, 14013, 1);       -- ISAT B317 DIGITAL FORENSICS


-- STUDENT 677
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2024 */
    (677, 3564, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (677, 5990, 2, 1),        -- MATH B115 PRE-CALCULUS
    (677, 1124, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (677, 1444, 2, 1),        -- GENERAL EDUCATION ELECTIVE
    (677, 13, 2, 1),          -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2025 */
    (677, 4064, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (677, 7016, 2, 3),        -- MATH B141 CALCULUS I
    (677, 7347, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (677, 3359, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (677, 7922, 2, 1),        -- GENERAL EDUCATION ELECTIVE

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2025 */
    (677, 7177, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING
    (677, 8122, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (677, 9445, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (677, 4929, 2, 1),        -- GENERAL EDUCATION ELECTIVE (WITH LAB)
    (677, 45, 2, 1),          -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2026 */
    (677, 7226, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (677, 9034, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (677, 9565, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (677, 4913, 2, 1),        -- GE NATURAL SCIENCE ELECTIVE
    (677, 10851, 2, 1);       -- STAT B240 FUNDAMENTAL OF PROBABILITY & STATISTICS

/* UP COMING CLASS */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    /* FALL 2026 */
    (677, 14229, 1),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (677, 17155, 1),       -- MGMT B371 PRINCIPLE OF MANAGEMENT AND LEADERSHIP
    (677, 16233, 1),       -- ISAT B350 INTRODUCTION TO DATA STRUCTURES AND ALGORITHMS
    (677, 2171, 1),        -- GE EDUCATION (GE) ELECTIVE
    (677, 14013, 1);       -- ISAT B317 DIGITAL FORENSICS


-- STUDENT 678
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2024 */
    (678, 3564, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (678, 5990, 2, 1),        -- MATH B115 PRE-CALCULUS
    (678, 1124, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (678, 1444, 2, 1),        -- GENERAL EDUCATION ELECTIVE
    (678, 13, 2, 1),          -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2025 */
    (678, 4064, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (678, 7016, 2, 3),        -- MATH B141 CALCULUS I
    (678, 7347, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (678, 3359, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (678, 7922, 2, 1),        -- GENERAL EDUCATION ELECTIVE

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2025 */
    (678, 7177, 2, 2),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING
    (678, 8122, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (678, 9445, 2, 2),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (678, 4929, 2, 1),        -- GENERAL EDUCATION ELECTIVE (WITH LAB)
    (678, 45, 2, 1),          -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2026 */
    (678, 7226, 2, 2),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (678, 9034, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (678, 9565, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (678, 4913, 2, 1),        -- GE NATURAL SCIENCE ELECTIVE
    (678, 10851, 2, 1);       -- STAT B240 FUNDAMENTAL OF PROBABILITY & STATISTICS

/* UP COMING CLASS */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    /* FALL 2026 */
    (678, 14229, 1),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (678, 17155, 1),       -- MGMT B371 PRINCIPLE OF MANAGEMENT AND LEADERSHIP
    (678, 16233, 1),       -- ISAT B350 INTRODUCTION TO DATA STRUCTURES AND ALGORITHMS
    (678, 2171, 1),        -- GE EDUCATION (GE) ELECTIVE
    (678, 14013, 1);       -- ISAT B317 DIGITAL FORENSICS


-- STUDENT 679
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2024 */
    (679, 3564, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (679, 5990, 2, 3),        -- MATH B115 PRE-CALCULUS
    (679, 1124, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (679, 1444, 2, 1),        -- GENERAL EDUCATION ELECTIVE
    (679, 13, 2, 1),          -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2025 */
    (679, 4064, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (679, 7016, 2, 3),        -- MATH B141 CALCULUS I
    (679, 7347, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (679, 3359, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (679, 7922, 2, 1),        -- GENERAL EDUCATION ELECTIVE

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2025 */
    (679, 7177, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING
    (679, 8122, 2, 2),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (679, 9445, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (679, 4929, 2, 2),        -- GENERAL EDUCATION ELECTIVE (WITH LAB)
    (679, 45, 2, 1),          -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2026 */
    (679, 7226, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (679, 9034, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (679, 9565, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (679, 4913, 2, 1),        -- GE NATURAL SCIENCE ELECTIVE
    (679, 10851, 2, 1);       -- STAT B240 FUNDAMENTAL OF PROBABILITY & STATISTICS

/* UP COMING CLASS */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    /* FALL 2026 */
    (679, 14229, 1),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (679, 17155, 1),       -- MGMT B371 PRINCIPLE OF MANAGEMENT AND LEADERSHIP
    (679, 16233, 1),       -- ISAT B350 INTRODUCTION TO DATA STRUCTURES AND ALGORITHMS
    (679, 2171, 1),        -- GE EDUCATION (GE) ELECTIVE
    (679, 14013, 1);       -- ISAT B317 DIGITAL FORENSICS


-- STUDENT 680
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2024 */
    (680, 3564, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (680, 5990, 2, 3),        -- MATH B115 PRE-CALCULUS
    (680, 1124, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (680, 1444, 2, 1),        -- GENERAL EDUCATION ELECTIVE
    (680, 13, 2, 1),          -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2025 */
    (680, 4064, 2, 3),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (680, 7016, 2, 3),        -- MATH B141 CALCULUS I
    (680, 7347, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (680, 3359, 2, 2),        -- ENGL B102 COMPOSITION AND LITERATURE
    (680, 7922, 2, 1),        -- GENERAL EDUCATION ELECTIVE

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2025 */
    (680, 7177, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING
    (680, 8122, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (680, 9445, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (680, 4929, 2, 1),        -- GENERAL EDUCATION ELECTIVE (WITH LAB)
    (680, 45, 2, 2),          -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2026 */
    (680, 7226, 2, 2),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (680, 9034, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (680, 9565, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (680, 4913, 2, 2),        -- GE NATURAL SCIENCE ELECTIVE
    (680, 10851, 2, 1);       -- STAT B240 FUNDAMENTAL OF PROBABILITY & STATISTICS

/* UP COMING CLASS */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    /* FALL 2026 */
    (680, 14229, 1),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (680, 17155, 1),       -- MGMT B371 PRINCIPLE OF MANAGEMENT AND LEADERSHIP
    (680, 16233, 1),       -- ISAT B350 INTRODUCTION TO DATA STRUCTURES AND ALGORITHMS
    (680, 2171, 1),        -- GE EDUCATION (GE) ELECTIVE
    (680, 14013, 1);       -- ISAT B317 DIGITAL FORENSICS


-- STUDENT 681
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2024 */
    (681, 3564, 2, 2),        -- ISAT B102 INTRO TO HTML & CSS
    (681, 5990, 2, 1),        -- MATH B115 PRE-CALCULUS
    (681, 1124, 2, 2),        -- ENGL B101 COMPOSITION AND RHETORIC
    (681, 1444, 2, 1),        -- GENERAL EDUCATION ELECTIVE
    (681, 13, 2, 1),          -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2025 */
    (681, 4064, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (681, 7016, 2, 3),        -- MATH B141 CALCULUS I
    (681, 7347, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (681, 3359, 2, 2),        -- ENGL B102 COMPOSITION AND LITERATURE
    (681, 7922, 2, 1),        -- GENERAL EDUCATION ELECTIVE

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2025 */
    (681, 7177, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING
    (681, 8122, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (681, 9445, 2, 2),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (681, 4929, 2, 2),        -- GENERAL EDUCATION ELECTIVE (WITH LAB)
    (681, 45, 2, 1),          -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2026 */
    (681, 7226, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (681, 9034, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (681, 9565, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (681, 4913, 2, 1),        -- GE NATURAL SCIENCE ELECTIVE
    (681, 10851, 2, 2);       -- STAT B240 FUNDAMENTAL OF PROBABILITY & STATISTICS

/* UP COMING CLASS */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    /* FALL 2026 */
    (681, 14229, 1),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (681, 17155, 1),       -- MGMT B371 PRINCIPLE OF MANAGEMENT AND LEADERSHIP
    (681, 16233, 1),       -- ISAT B350 INTRODUCTION TO DATA STRUCTURES AND ALGORITHMS
    (681, 2171, 1),        -- GE EDUCATION (GE) ELECTIVE
    (681, 14013, 1);       -- ISAT B317 DIGITAL FORENSICS


-- STUDENT 682
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2024 */
    (682, 3564, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (682, 5990, 2, 3),        -- MATH B115 PRE-CALCULUS
    (682, 1124, 2, 2),        -- ENGL B101 COMPOSITION AND RHETORIC
    (682, 1444, 2, 2),        -- GENERAL EDUCATION ELECTIVE
    (682, 13, 2, 1),          -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2025 */
    (682, 4064, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (682, 7016, 2, 3),        -- MATH B141 CALCULUS I
    (682, 7347, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (682, 3359, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (682, 7922, 2, 1),        -- GENERAL EDUCATION ELECTIVE

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2025 */
    (682, 7177, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING
    (682, 8122, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (682, 9445, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (682, 4929, 2, 1),        -- GENERAL EDUCATION ELECTIVE (WITH LAB)
    (682, 45, 2, 1),          -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2026 */
    (682, 7226, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (682, 9034, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (682, 9565, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (682, 4913, 2, 1),        -- GE NATURAL SCIENCE ELECTIVE
    (682, 10851, 2, 1);       -- STAT B240 FUNDAMENTAL OF PROBABILITY & STATISTICS

/* UP COMING CLASS */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    /* FALL 2026 */
    (682, 14229, 1),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (682, 17155, 1),       -- MGMT B371 PRINCIPLE OF MANAGEMENT AND LEADERSHIP
    (682, 16233, 1),       -- ISAT B350 INTRODUCTION TO DATA STRUCTURES AND ALGORITHMS
    (682, 2171, 1),        -- GE EDUCATION (GE) ELECTIVE
    (682, 14013, 1);       -- ISAT B317 DIGITAL FORENSICS


-- STUDENT 683
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2024 */
    (683, 3564, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (683, 5990, 2, 1),        -- MATH B115 PRE-CALCULUS
    (683, 1124, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (683, 1444, 2, 1),        -- GENERAL EDUCATION ELECTIVE
    (683, 13, 2, 1),          -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2025 */
    (683, 4064, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (683, 7016, 2, 3),        -- MATH B141 CALCULUS I
    (683, 7347, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (683, 3359, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (683, 7922, 2, 1),        -- GENERAL EDUCATION ELECTIVE

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2025 */
    (683, 7177, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING
    (683, 8122, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (683, 9445, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (683, 4929, 2, 1),        -- GENERAL EDUCATION ELECTIVE (WITH LAB)
    (683, 45, 2, 1),          -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2026 */
    (683, 7226, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (683, 9034, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (683, 9565, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (683, 4913, 2, 1),        -- GE NATURAL SCIENCE ELECTIVE
    (683, 10851, 2, 1);       -- STAT B240 FUNDAMENTAL OF PROBABILITY & STATISTICS

/* UP COMING CLASS */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    /* FALL 2026 */
    (683, 14229, 1),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (683, 17155, 1),       -- MGMT B371 PRINCIPLE OF MANAGEMENT AND LEADERSHIP
    (683, 16233, 1),       -- ISAT B350 INTRODUCTION TO DATA STRUCTURES AND ALGORITHMS
    (683, 2171, 1),        -- GE EDUCATION (GE) ELECTIVE
    (683, 14013, 1);       -- ISAT B317 DIGITAL FORENSICS


-- STUDENT 684
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2024 */
    (684, 3564, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (684, 5990, 2, 1),        -- MATH B115 PRE-CALCULUS
    (684, 1124, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (684, 1444, 2, 1),        -- GENERAL EDUCATION ELECTIVE
    (684, 13, 2, 1),          -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2025 */
    (684, 4064, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (684, 7016, 2, 3),        -- MATH B141 CALCULUS I
    (684, 7347, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (684, 3359, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (684, 7922, 2, 1),        -- GENERAL EDUCATION ELECTIVE

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2025 */
    (684, 7177, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING
    (684, 8122, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (684, 9445, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (684, 4929, 2, 1),        -- GENERAL EDUCATION ELECTIVE (WITH LAB)
    (684, 45, 2, 1),          -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2026 */
    (684, 7226, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (684, 9034, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (684, 9565, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (684, 4913, 2, 1),        -- GE NATURAL SCIENCE ELECTIVE
    (684, 10851, 2, 1);       -- STAT B240 FUNDAMENTAL OF PROBABILITY & STATISTICS

/* UP COMING CLASS */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    /* FALL 2026 */
    (684, 14229, 1),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (684, 17155, 1),       -- MGMT B371 PRINCIPLE OF MANAGEMENT AND LEADERSHIP
    (684, 16233, 1),       -- ISAT B350 INTRODUCTION TO DATA STRUCTURES AND ALGORITHMS
    (684, 2171, 1),        -- GE EDUCATION (GE) ELECTIVE
    (684, 14013, 1);       -- ISAT B317 DIGITAL FORENSICS


/* ==================================================================
   FOURTH YEAR STUDENTS (685-694)
   Completed three years (Fall 2023 - Spring 2026) with grades.
   Enrolled (status 1) in senior fall, Fall 2026.
   ================================================================== */

-- STUDENT 685
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2023 */
    (685, 3562, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (685, 5976, 2, 1),        -- MATH B115 PRE-CALCULUS
    (685, 1081, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (685, 1440, 2, 1),        -- GE ELECTIVE: HIST B101 EUROPEAN CIVILIZATION TO MID-17TH CENTURY
    (685, 9, 2, 1),           -- GE ELECTIVE: ARTS B100 WORKSHOP FOR NON-MAJORS

    /* SPRING 2024 */
    (685, 4062, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (685, 7009, 2, 3),        -- MATH B141 CALCULUS I
    (685, 7345, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (685, 3328, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (685, 7920, 2, 1),        -- GE ELECTIVE: AFAM B201 INTRO TO AFRICAN-AMERICAN STUDIES I

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2024 */
    (685, 7175, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING I
    (685, 8120, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (685, 9443, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (685, 641, 2, 1),         -- GE NATURAL SCIENCE (WITH LAB): BIOL B101 BIOLOGICAL PRINCIPLES I
    (685, 1895, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

    /* SPRING 2025 */
    (685, 7226, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (685, 9034, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (685, 9564, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (685, 4913, 2, 1),        -- GE NATURAL SCIENCE: CHEM B111 GENERAL CHEMISTRY I
    (685, 10851, 2, 1),       -- STAT B240 FUNDAMENTALS OF PROBABILITY & STATISTICS

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2025 */
    (685, 14225, 2, 1),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (685, 17148, 2, 2),       -- MGMT B371 PRINCIPLES OF MANAGEMENT AND LEADERSHIP
    (685, 16229, 2, 1),       -- ISAT B350 INTRO TO DATA STRUCTURES & ALGORITHMS
    (685, 2151, 2, 1),        -- GE ELECTIVE: SPAN B101 BEGINNING SPANISH I
    (685, 14011, 2, 2),       -- ISAT B317 DIGITAL FORENSICS

    /* SPRING 2026 */
    (685, 14437, 2, 2),       -- ISAT B321 DATABASE-DRIVEN APPLICATIONS DEVELOPMENT
    (685, 19125, 2, 1),       -- ISAT B416 INTRO TO COMPUTER NETWORKS
    (685, 11671, 2, 1),       -- ENGL B262 INTRODUCTION TO TECHNICAL WRITING
    (685, 9082, 2, 2),        -- GE ELECTIVE: ARTS B210 PAINTING I
    (685, 14065, 2, 2);       -- ISAT B318 ETHICAL HACKING

/* UP COMING CLASS - SENIOR YEAR */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (685, 18433, 1),          -- ISAT B401 INFORMATION SECURITY PRINCIPLES
    (685, 20184, 1),          -- ISAT B437 INFORMATION TECHNOLOGY PROJECT MANAGEMENT
    (685, 3667, 1),           -- GE ELECTIVE: SPAN B102 BEGINNING SPANISH II
    (685, 18681, 1);          -- CONCENTRATION ELECTIVE: ISAT B409 SPECIAL TOPICS IN SECURITY (B415/B455 NOT OFFERED)


-- STUDENT 686
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2023 */
    (686, 3562, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (686, 5976, 2, 1),        -- MATH B115 PRE-CALCULUS
    (686, 1081, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (686, 1440, 2, 1),        -- GE ELECTIVE: HIST B101 EUROPEAN CIVILIZATION TO MID-17TH CENTURY
    (686, 9, 2, 1),           -- GE ELECTIVE: ARTS B100 WORKSHOP FOR NON-MAJORS

    /* SPRING 2024 */
    (686, 4062, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (686, 7009, 2, 3),        -- MATH B141 CALCULUS I
    (686, 7345, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (686, 3328, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (686, 7920, 2, 1),        -- GE ELECTIVE: AFAM B201 INTRO TO AFRICAN-AMERICAN STUDIES I

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2024 */
    (686, 7175, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING I
    (686, 8120, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (686, 9443, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (686, 641, 2, 1),         -- GE NATURAL SCIENCE (WITH LAB): BIOL B101 BIOLOGICAL PRINCIPLES I
    (686, 1895, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

    /* SPRING 2025 */
    (686, 7226, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (686, 9034, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (686, 9564, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (686, 4913, 2, 1),        -- GE NATURAL SCIENCE: CHEM B111 GENERAL CHEMISTRY I
    (686, 10851, 2, 1),       -- STAT B240 FUNDAMENTALS OF PROBABILITY & STATISTICS

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2025 */
    (686, 14225, 2, 1),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (686, 17148, 2, 2),       -- MGMT B371 PRINCIPLES OF MANAGEMENT AND LEADERSHIP
    (686, 16229, 2, 1),       -- ISAT B350 INTRO TO DATA STRUCTURES & ALGORITHMS
    (686, 2151, 2, 1),        -- GE ELECTIVE: SPAN B101 BEGINNING SPANISH I
    (686, 14011, 2, 2),       -- ISAT B317 DIGITAL FORENSICS

    /* SPRING 2026 */
    (686, 14437, 2, 1),       -- ISAT B321 DATABASE-DRIVEN APPLICATIONS DEVELOPMENT
    (686, 19125, 2, 1),       -- ISAT B416 INTRO TO COMPUTER NETWORKS
    (686, 11671, 2, 1),       -- ENGL B262 INTRODUCTION TO TECHNICAL WRITING
    (686, 9082, 2, 2),        -- GE ELECTIVE: ARTS B210 PAINTING I
    (686, 14065, 2, 2);       -- ISAT B318 ETHICAL HACKING

/* UP COMING CLASS - SENIOR YEAR */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (686, 18433, 1),          -- ISAT B401 INFORMATION SECURITY PRINCIPLES
    (686, 20184, 1),          -- ISAT B437 INFORMATION TECHNOLOGY PROJECT MANAGEMENT
    (686, 3667, 1),           -- GE ELECTIVE: SPAN B102 BEGINNING SPANISH II
    (686, 18681, 1);          -- CONCENTRATION ELECTIVE: ISAT B409 SPECIAL TOPICS IN SECURITY (B415/B455 NOT OFFERED)


-- STUDENT 687
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2023 */
    (687, 3562, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (687, 5976, 2, 1),        -- MATH B115 PRE-CALCULUS
    (687, 1081, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (687, 1440, 2, 1),        -- GE ELECTIVE: HIST B101 EUROPEAN CIVILIZATION TO MID-17TH CENTURY
    (687, 9, 2, 1),           -- GE ELECTIVE: ARTS B100 WORKSHOP FOR NON-MAJORS

    /* SPRING 2024 */
    (687, 4062, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (687, 7009, 2, 3),        -- MATH B141 CALCULUS I
    (687, 7345, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (687, 3328, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (687, 7920, 2, 1),        -- GE ELECTIVE: AFAM B201 INTRO TO AFRICAN-AMERICAN STUDIES I

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2024 */
    (687, 7175, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING I
    (687, 8120, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (687, 9443, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (687, 641, 2, 1),         -- GE NATURAL SCIENCE (WITH LAB): BIOL B101 BIOLOGICAL PRINCIPLES I
    (687, 1895, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

    /* SPRING 2025 */
    (687, 7226, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (687, 9034, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (687, 9564, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (687, 4913, 2, 1),        -- GE NATURAL SCIENCE: CHEM B111 GENERAL CHEMISTRY I
    (687, 10851, 2, 1),       -- STAT B240 FUNDAMENTALS OF PROBABILITY & STATISTICS

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2025 */
    (687, 14225, 2, 1),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (687, 17148, 2, 2),       -- MGMT B371 PRINCIPLES OF MANAGEMENT AND LEADERSHIP
    (687, 16229, 2, 1),       -- ISAT B350 INTRO TO DATA STRUCTURES & ALGORITHMS
    (687, 2151, 2, 1),        -- GE ELECTIVE: SPAN B101 BEGINNING SPANISH I
    (687, 14011, 2, 2),       -- ISAT B317 DIGITAL FORENSICS

    /* SPRING 2026 */
    (687, 14437, 2, 1),       -- ISAT B321 DATABASE-DRIVEN APPLICATIONS DEVELOPMENT
    (687, 19125, 2, 1),       -- ISAT B416 INTRO TO COMPUTER NETWORKS
    (687, 11671, 2, 1),       -- ENGL B262 INTRODUCTION TO TECHNICAL WRITING
    (687, 9082, 2, 2),        -- GE ELECTIVE: ARTS B210 PAINTING I
    (687, 14065, 2, 2);       -- ISAT B318 ETHICAL HACKING

/* UP COMING CLASS - SENIOR YEAR */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (687, 18433, 1),          -- ISAT B401 INFORMATION SECURITY PRINCIPLES
    (687, 20184, 1),          -- ISAT B437 INFORMATION TECHNOLOGY PROJECT MANAGEMENT
    (687, 3667, 1),           -- GE ELECTIVE: SPAN B102 BEGINNING SPANISH II
    (687, 18681, 1);          -- CONCENTRATION ELECTIVE: ISAT B409 SPECIAL TOPICS IN SECURITY (B415/B455 NOT OFFERED)


-- STUDENT 688
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2023 */
    (688, 3562, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (688, 5976, 2, 1),        -- MATH B115 PRE-CALCULUS
    (688, 1081, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (688, 1440, 2, 1),        -- GE ELECTIVE: HIST B101 EUROPEAN CIVILIZATION TO MID-17TH CENTURY
    (688, 9, 2, 1),           -- GE ELECTIVE: ARTS B100 WORKSHOP FOR NON-MAJORS

    /* SPRING 2024 */
    (688, 4062, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (688, 7009, 2, 3),        -- MATH B141 CALCULUS I
    (688, 7345, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (688, 3328, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (688, 7920, 2, 1),        -- GE ELECTIVE: AFAM B201 INTRO TO AFRICAN-AMERICAN STUDIES I

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2024 */
    (688, 7175, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING I
    (688, 8120, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (688, 9443, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (688, 641, 2, 1),         -- GE NATURAL SCIENCE (WITH LAB): BIOL B101 BIOLOGICAL PRINCIPLES I
    (688, 1895, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

    /* SPRING 2025 */
    (688, 7226, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (688, 9034, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (688, 9564, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (688, 4913, 2, 1),        -- GE NATURAL SCIENCE: CHEM B111 GENERAL CHEMISTRY I
    (688, 10851, 2, 1),       -- STAT B240 FUNDAMENTALS OF PROBABILITY & STATISTICS

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2025 */
    (688, 14225, 2, 1),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (688, 17148, 2, 2),       -- MGMT B371 PRINCIPLES OF MANAGEMENT AND LEADERSHIP
    (688, 16229, 2, 2),       -- ISAT B350 INTRO TO DATA STRUCTURES & ALGORITHMS
    (688, 2151, 2, 2),        -- GE ELECTIVE: SPAN B101 BEGINNING SPANISH I
    (688, 14011, 2, 2),       -- ISAT B317 DIGITAL FORENSICS

    /* SPRING 2026 */
    (688, 14437, 2, 1),       -- ISAT B321 DATABASE-DRIVEN APPLICATIONS DEVELOPMENT
    (688, 19125, 2, 2),       -- ISAT B416 INTRO TO COMPUTER NETWORKS
    (688, 11671, 2, 2),       -- ENGL B262 INTRODUCTION TO TECHNICAL WRITING
    (688, 9082, 2, 1),        -- GE ELECTIVE: ARTS B210 PAINTING I
    (688, 14065, 2, 2);       -- ISAT B318 ETHICAL HACKING

/* UP COMING CLASS - SENIOR YEAR */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (688, 18433, 1),          -- ISAT B401 INFORMATION SECURITY PRINCIPLES
    (688, 20184, 1),          -- ISAT B437 INFORMATION TECHNOLOGY PROJECT MANAGEMENT
    (688, 3667, 1),           -- GE ELECTIVE: SPAN B102 BEGINNING SPANISH II
    (688, 18681, 1);          -- CONCENTRATION ELECTIVE: ISAT B409 SPECIAL TOPICS IN SECURITY (B415/B455 NOT OFFERED)


-- STUDENT 689
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2023 */
    (689, 3562, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (689, 5976, 2, 1),        -- MATH B115 PRE-CALCULUS
    (689, 1081, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (689, 1440, 2, 1),        -- GE ELECTIVE: HIST B101 EUROPEAN CIVILIZATION TO MID-17TH CENTURY
    (689, 9, 2, 1),           -- GE ELECTIVE: ARTS B100 WORKSHOP FOR NON-MAJORS

    /* SPRING 2024 */
    (689, 4062, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (689, 7009, 2, 3),        -- MATH B141 CALCULUS I
    (689, 7345, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (689, 3328, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (689, 7920, 2, 1),        -- GE ELECTIVE: AFAM B201 INTRO TO AFRICAN-AMERICAN STUDIES I

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2024 */
    (689, 7175, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING I
    (689, 8120, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (689, 9443, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (689, 641, 2, 1),         -- GE NATURAL SCIENCE (WITH LAB): BIOL B101 BIOLOGICAL PRINCIPLES I
    (689, 1895, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

    /* SPRING 2025 */
    (689, 7226, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (689, 9034, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (689, 9564, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (689, 4913, 2, 1),        -- GE NATURAL SCIENCE: CHEM B111 GENERAL CHEMISTRY I
    (689, 10851, 2, 1),       -- STAT B240 FUNDAMENTALS OF PROBABILITY & STATISTICS

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2025 */
    (689, 14225, 2, 1),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (689, 17148, 2, 1),       -- MGMT B371 PRINCIPLES OF MANAGEMENT AND LEADERSHIP
    (689, 16229, 2, 2),       -- ISAT B350 INTRO TO DATA STRUCTURES & ALGORITHMS
    (689, 2151, 2, 2),        -- GE ELECTIVE: SPAN B101 BEGINNING SPANISH I
    (689, 14011, 2, 1),       -- ISAT B317 DIGITAL FORENSICS

    /* SPRING 2026 */
    (689, 14437, 2, 3),       -- ISAT B321 DATABASE-DRIVEN APPLICATIONS DEVELOPMENT
    (689, 19125, 2, 3),       -- ISAT B416 INTRO TO COMPUTER NETWORKS
    (689, 11671, 2, 2),       -- ENGL B262 INTRODUCTION TO TECHNICAL WRITING
    (689, 9082, 2, 1),        -- GE ELECTIVE: ARTS B210 PAINTING I
    (689, 14065, 2, 2);       -- ISAT B318 ETHICAL HACKING

/* UP COMING CLASS - SENIOR YEAR */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (689, 18433, 1),          -- ISAT B401 INFORMATION SECURITY PRINCIPLES
    (689, 20184, 1),          -- ISAT B437 INFORMATION TECHNOLOGY PROJECT MANAGEMENT
    (689, 3667, 1),           -- GE ELECTIVE: SPAN B102 BEGINNING SPANISH II
    (689, 18681, 1);          -- CONCENTRATION ELECTIVE: ISAT B409 SPECIAL TOPICS IN SECURITY (B415/B455 NOT OFFERED)


-- STUDENT 690
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2023 */
    (690, 3562, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (690, 5976, 2, 1),        -- MATH B115 PRE-CALCULUS
    (690, 1081, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (690, 1440, 2, 1),        -- GE ELECTIVE: HIST B101 EUROPEAN CIVILIZATION TO MID-17TH CENTURY
    (690, 9, 2, 1),           -- GE ELECTIVE: ARTS B100 WORKSHOP FOR NON-MAJORS

    /* SPRING 2024 */
    (690, 4062, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (690, 7009, 2, 3),        -- MATH B141 CALCULUS I
    (690, 7345, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (690, 3328, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (690, 7920, 2, 1),        -- GE ELECTIVE: AFAM B201 INTRO TO AFRICAN-AMERICAN STUDIES I

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2024 */
    (690, 7175, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING I
    (690, 8120, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (690, 9443, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (690, 641, 2, 1),         -- GE NATURAL SCIENCE (WITH LAB): BIOL B101 BIOLOGICAL PRINCIPLES I
    (690, 1895, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

    /* SPRING 2025 */
    (690, 7226, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (690, 9034, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (690, 9564, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (690, 4913, 2, 1),        -- GE NATURAL SCIENCE: CHEM B111 GENERAL CHEMISTRY I
    (690, 10851, 2, 1),       -- STAT B240 FUNDAMENTALS OF PROBABILITY & STATISTICS

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2025 */
    (690, 14225, 2, 1),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (690, 17148, 2, 1),       -- MGMT B371 PRINCIPLES OF MANAGEMENT AND LEADERSHIP
    (690, 16229, 2, 2),       -- ISAT B350 INTRO TO DATA STRUCTURES & ALGORITHMS
    (690, 2151, 2, 3),        -- GE ELECTIVE: SPAN B101 BEGINNING SPANISH I
    (690, 14011, 2, 1),       -- ISAT B317 DIGITAL FORENSICS

    /* SPRING 2026 */
    (690, 14437, 2, 3),       -- ISAT B321 DATABASE-DRIVEN APPLICATIONS DEVELOPMENT
    (690, 19125, 2, 2),       -- ISAT B416 INTRO TO COMPUTER NETWORKS
    (690, 11671, 2, 2),       -- ENGL B262 INTRODUCTION TO TECHNICAL WRITING
    (690, 9082, 2, 1),        -- GE ELECTIVE: ARTS B210 PAINTING I
    (690, 14065, 2, 2);       -- ISAT B318 ETHICAL HACKING

/* UP COMING CLASS - SENIOR YEAR */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (690, 18433, 1),          -- ISAT B401 INFORMATION SECURITY PRINCIPLES
    (690, 20184, 1),          -- ISAT B437 INFORMATION TECHNOLOGY PROJECT MANAGEMENT
    (690, 3667, 1),           -- GE ELECTIVE: SPAN B102 BEGINNING SPANISH II
    (690, 18681, 1);          -- CONCENTRATION ELECTIVE: ISAT B409 SPECIAL TOPICS IN SECURITY (B415/B455 NOT OFFERED)


-- STUDENT 691
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2023 */
    (691, 3562, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (691, 5976, 2, 1),        -- MATH B115 PRE-CALCULUS
    (691, 1081, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (691, 1440, 2, 1),        -- GE ELECTIVE: HIST B101 EUROPEAN CIVILIZATION TO MID-17TH CENTURY
    (691, 9, 2, 1),           -- GE ELECTIVE: ARTS B100 WORKSHOP FOR NON-MAJORS

    /* SPRING 2024 */
    (691, 4062, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (691, 7009, 2, 3),        -- MATH B141 CALCULUS I
    (691, 7345, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (691, 3328, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (691, 7920, 2, 1),        -- GE ELECTIVE: AFAM B201 INTRO TO AFRICAN-AMERICAN STUDIES I

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2024 */
    (691, 7175, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING I
    (691, 8120, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (691, 9443, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (691, 641, 2, 1),         -- GE NATURAL SCIENCE (WITH LAB): BIOL B101 BIOLOGICAL PRINCIPLES I
    (691, 1895, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

    /* SPRING 2025 */
    (691, 7226, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (691, 9034, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (691, 9564, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (691, 4913, 2, 1),        -- GE NATURAL SCIENCE: CHEM B111 GENERAL CHEMISTRY I
    (691, 10851, 2, 1),       -- STAT B240 FUNDAMENTALS OF PROBABILITY & STATISTICS

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2025 */
    (691, 14225, 2, 1),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (691, 17148, 2, 1),       -- MGMT B371 PRINCIPLES OF MANAGEMENT AND LEADERSHIP
    (691, 16229, 2, 2),       -- ISAT B350 INTRO TO DATA STRUCTURES & ALGORITHMS
    (691, 2151, 2, 3),        -- GE ELECTIVE: SPAN B101 BEGINNING SPANISH I
    (691, 14011, 2, 1),       -- ISAT B317 DIGITAL FORENSICS

    /* SPRING 2026 */
    (691, 14437, 2, 2),       -- ISAT B321 DATABASE-DRIVEN APPLICATIONS DEVELOPMENT
    (691, 19125, 2, 2),       -- ISAT B416 INTRO TO COMPUTER NETWORKS
    (691, 11671, 2, 2),       -- ENGL B262 INTRODUCTION TO TECHNICAL WRITING
    (691, 9082, 2, 1),        -- GE ELECTIVE: ARTS B210 PAINTING I
    (691, 14065, 2, 2);       -- ISAT B318 ETHICAL HACKING

/* UP COMING CLASS - SENIOR YEAR */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (691, 18433, 1),          -- ISAT B401 INFORMATION SECURITY PRINCIPLES
    (691, 20184, 1),          -- ISAT B437 INFORMATION TECHNOLOGY PROJECT MANAGEMENT
    (691, 3667, 1),           -- GE ELECTIVE: SPAN B102 BEGINNING SPANISH II
    (691, 18681, 1);          -- CONCENTRATION ELECTIVE: ISAT B409 SPECIAL TOPICS IN SECURITY (B415/B455 NOT OFFERED)


-- STUDENT 692
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2023 */
    (692, 3562, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (692, 5976, 2, 1),        -- MATH B115 PRE-CALCULUS
    (692, 1081, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (692, 1440, 2, 1),        -- GE ELECTIVE: HIST B101 EUROPEAN CIVILIZATION TO MID-17TH CENTURY
    (692, 9, 2, 1),           -- GE ELECTIVE: ARTS B100 WORKSHOP FOR NON-MAJORS

    /* SPRING 2024 */
    (692, 4062, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (692, 7009, 2, 3),        -- MATH B141 CALCULUS I
    (692, 7345, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (692, 3328, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (692, 7920, 2, 1),        -- GE ELECTIVE: AFAM B201 INTRO TO AFRICAN-AMERICAN STUDIES I

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2024 */
    (692, 7175, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING I
    (692, 8120, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (692, 9443, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (692, 641, 2, 1),         -- GE NATURAL SCIENCE (WITH LAB): BIOL B101 BIOLOGICAL PRINCIPLES I
    (692, 1895, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

    /* SPRING 2025 */
    (692, 7226, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (692, 9034, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (692, 9564, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (692, 4913, 2, 1),        -- GE NATURAL SCIENCE: CHEM B111 GENERAL CHEMISTRY I
    (692, 10851, 2, 1),       -- STAT B240 FUNDAMENTALS OF PROBABILITY & STATISTICS

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2025 */
    (692, 14225, 2, 1),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (692, 17148, 2, 1),       -- MGMT B371 PRINCIPLES OF MANAGEMENT AND LEADERSHIP
    (692, 16229, 2, 3),       -- ISAT B350 INTRO TO DATA STRUCTURES & ALGORITHMS
    (692, 2151, 2, 1),        -- GE ELECTIVE: SPAN B101 BEGINNING SPANISH I
    (692, 14011, 2, 2),       -- ISAT B317 DIGITAL FORENSICS

    /* SPRING 2026 */
    (692, 14437, 2, 2),       -- ISAT B321 DATABASE-DRIVEN APPLICATIONS DEVELOPMENT
    (692, 19125, 2, 2),       -- ISAT B416 INTRO TO COMPUTER NETWORKS
    (692, 11671, 2, 2),       -- ENGL B262 INTRODUCTION TO TECHNICAL WRITING
    (692, 9082, 2, 1),        -- GE ELECTIVE: ARTS B210 PAINTING I
    (692, 14065, 2, 1);       -- ISAT B318 ETHICAL HACKING

/* UP COMING CLASS - SENIOR YEAR */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (692, 18433, 1),          -- ISAT B401 INFORMATION SECURITY PRINCIPLES
    (692, 20184, 1),          -- ISAT B437 INFORMATION TECHNOLOGY PROJECT MANAGEMENT
    (692, 3667, 1),           -- GE ELECTIVE: SPAN B102 BEGINNING SPANISH II
    (692, 18681, 1);          -- CONCENTRATION ELECTIVE: ISAT B409 SPECIAL TOPICS IN SECURITY (B415/B455 NOT OFFERED)


-- STUDENT 693
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2023 */
    (693, 3562, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (693, 5976, 2, 1),        -- MATH B115 PRE-CALCULUS
    (693, 1081, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (693, 1440, 2, 1),        -- GE ELECTIVE: HIST B101 EUROPEAN CIVILIZATION TO MID-17TH CENTURY
    (693, 9, 2, 1),           -- GE ELECTIVE: ARTS B100 WORKSHOP FOR NON-MAJORS

    /* SPRING 2024 */
    (693, 4062, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (693, 7009, 2, 3),        -- MATH B141 CALCULUS I
    (693, 7345, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (693, 3328, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (693, 7920, 2, 1),        -- GE ELECTIVE: AFAM B201 INTRO TO AFRICAN-AMERICAN STUDIES I

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2024 */
    (693, 7175, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING I
    (693, 8120, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (693, 9443, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (693, 641, 2, 1),         -- GE NATURAL SCIENCE (WITH LAB): BIOL B101 BIOLOGICAL PRINCIPLES I
    (693, 1895, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

    /* SPRING 2025 */
    (693, 7226, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (693, 9034, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (693, 9564, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (693, 4913, 2, 1),        -- GE NATURAL SCIENCE: CHEM B111 GENERAL CHEMISTRY I
    (693, 10851, 2, 1),       -- STAT B240 FUNDAMENTALS OF PROBABILITY & STATISTICS

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2025 */
    (693, 14225, 2, 1),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (693, 17148, 2, 3),       -- MGMT B371 PRINCIPLES OF MANAGEMENT AND LEADERSHIP
    (693, 16229, 2, 2),       -- ISAT B350 INTRO TO DATA STRUCTURES & ALGORITHMS
    (693, 2151, 2, 1),        -- GE ELECTIVE: SPAN B101 BEGINNING SPANISH I
    (693, 14011, 2, 2),       -- ISAT B317 DIGITAL FORENSICS

    /* SPRING 2026 */
    (693, 14437, 2, 2),       -- ISAT B321 DATABASE-DRIVEN APPLICATIONS DEVELOPMENT
    (693, 19125, 2, 1),       -- ISAT B416 INTRO TO COMPUTER NETWORKS
    (693, 11671, 2, 2),       -- ENGL B262 INTRODUCTION TO TECHNICAL WRITING
    (693, 9082, 2, 2),        -- GE ELECTIVE: ARTS B210 PAINTING I
    (693, 14065, 2, 2);       -- ISAT B318 ETHICAL HACKING

/* UP COMING CLASS - SENIOR YEAR */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (693, 18433, 1),          -- ISAT B401 INFORMATION SECURITY PRINCIPLES
    (693, 20184, 1),          -- ISAT B437 INFORMATION TECHNOLOGY PROJECT MANAGEMENT
    (693, 3667, 1),           -- GE ELECTIVE: SPAN B102 BEGINNING SPANISH II
    (693, 18681, 1);          -- CONCENTRATION ELECTIVE: ISAT B409 SPECIAL TOPICS IN SECURITY (B415/B455 NOT OFFERED)


-- STUDENT 694
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2023 */
    (694, 3562, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (694, 5976, 2, 1),        -- MATH B115 PRE-CALCULUS
    (694, 1081, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (694, 1440, 2, 1),        -- GE ELECTIVE: HIST B101 EUROPEAN CIVILIZATION TO MID-17TH CENTURY
    (694, 9, 2, 1),           -- GE ELECTIVE: ARTS B100 WORKSHOP FOR NON-MAJORS

    /* SPRING 2024 */
    (694, 4062, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (694, 7009, 2, 3),        -- MATH B141 CALCULUS I
    (694, 7345, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (694, 3328, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (694, 7920, 2, 1),        -- GE ELECTIVE: AFAM B201 INTRO TO AFRICAN-AMERICAN STUDIES I

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2024 */
    (694, 7175, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING I
    (694, 8120, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (694, 9443, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (694, 641, 2, 1),         -- GE NATURAL SCIENCE (WITH LAB): BIOL B101 BIOLOGICAL PRINCIPLES I
    (694, 1895, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

    /* SPRING 2025 */
    (694, 7226, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (694, 9034, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (694, 9564, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (694, 4913, 2, 1),        -- GE NATURAL SCIENCE: CHEM B111 GENERAL CHEMISTRY I
    (694, 10851, 2, 1),       -- STAT B240 FUNDAMENTALS OF PROBABILITY & STATISTICS

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2025 */
    (694, 14225, 2, 1),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (694, 17148, 2, 3),       -- MGMT B371 PRINCIPLES OF MANAGEMENT AND LEADERSHIP
    (694, 16229, 2, 1),       -- ISAT B350 INTRO TO DATA STRUCTURES & ALGORITHMS
    (694, 2151, 2, 1),        -- GE ELECTIVE: SPAN B101 BEGINNING SPANISH I
    (694, 14011, 2, 2),       -- ISAT B317 DIGITAL FORENSICS

    /* SPRING 2026 */
    (694, 14437, 2, 2),       -- ISAT B321 DATABASE-DRIVEN APPLICATIONS DEVELOPMENT
    (694, 19125, 2, 1),       -- ISAT B416 INTRO TO COMPUTER NETWORKS
    (694, 11671, 2, 1),       -- ENGL B262 INTRODUCTION TO TECHNICAL WRITING
    (694, 9082, 2, 2),        -- GE ELECTIVE: ARTS B210 PAINTING I
    (694, 14065, 2, 2);       -- ISAT B318 ETHICAL HACKING

/* UP COMING CLASS - SENIOR YEAR */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (694, 18433, 1),          -- ISAT B401 INFORMATION SECURITY PRINCIPLES
    (694, 20184, 1),          -- ISAT B437 INFORMATION TECHNOLOGY PROJECT MANAGEMENT
    (694, 3667, 1),           -- GE ELECTIVE: SPAN B102 BEGINNING SPANISH II
    (694, 18681, 1);          -- CONCENTRATION ELECTIVE: ISAT B409 SPECIAL TOPICS IN SECURITY (B415/B455 NOT OFFERED)

/* ==================================================================
   ALUMNI (695-704)
   Completed all four years (Fall 2022 - Spring 2026) with grades.
   Graduated: no Enrolled classes.
   ================================================================== */

-- STUDENT 695 (ALUMNI)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2022 */
    (695, 3560, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (695, 5969, 2, 1),        -- MATH B115 PRE-CALCULUS
    (695, 1035, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (695, 1676, 2, 1),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (695, 6631, 2, 1),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2023 */
    (695, 4060, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (695, 7003, 2, 3),        -- MATH B141 CALCULUS I
    (695, 7343, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (695, 3300, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (695, 5824, 2, 1),        -- GE ELECTIVE: HIST B112 HISTORY OF THE US FROM 1865 TO PRESENT

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2023 */
    (695, 7171, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING I
    (695, 8118, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (695, 9441, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (695, 626, 2, 1),         -- GE NATURAL SCIENCE (WITH LAB): BIOL B101 BIOLOGICAL PRINCIPLES I
    (695, 1890, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

    /* SPRING 2024 */
    (695, 7224, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (695, 9032, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (695, 9562, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (695, 2893, 2, 1),        -- GE NATURAL SCIENCE: BIOL B102 BIOLOGICAL PRINCIPLES II
    (695, 10849, 2, 1),       -- STAT B240 FUNDAMENTALS OF PROBABILITY & STATISTICS

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2024 */
    (695, 14223, 2, 2),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (695, 17142, 2, 1),       -- MGMT B371 PRINCIPLES OF MANAGEMENT AND LEADERSHIP
    (695, 16227, 2, 2),       -- ISAT B350 INTRO TO DATA STRUCTURES & ALGORITHMS
    (695, 4145, 2, 1),        -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I
    (695, 14009, 2, 2),       -- ISAT B317 DIGITAL FORENSICS

    /* SPRING 2025 */
    (695, 14435, 2, 1),       -- ISAT B321 DATABASE-DRIVEN APPLICATIONS DEVELOPMENT
    (695, 19119, 2, 1),       -- ISAT B416 INTRO TO COMPUTER NETWORKS
    (695, 11669, 2, 1),       -- ENGL B262 INTRODUCTION TO TECHNICAL WRITING
    (695, 2750, 2, 1),        -- GE ELECTIVE: ANTH B102 UNDERSTANDING OTHER CULTURES
    (695, 14063, 2, 2),       -- ISAT B318 ETHICAL HACKING

    /* FOURTH YEAR ENROLLMENTS */

    /* FALL 2025 */
    (695, 18431, 2, 2),       -- ISAT B401 INFORMATION SECURITY PRINCIPLES
    (695, 20182, 2, 2),       -- ISAT B437 INFORMATION TECHNOLOGY PROJECT MANAGEMENT
    (695, 8216, 2, 2),        -- GE ELECTIVE: POLI B201 AMERICAN NATIONAL GOVERNMENT
    (695, 18679, 2, 3),       -- CONCENTRATION ELECTIVE: ISAT B409 SPECIAL TOPICS IN SECURITY (B415/B455 NOT OFFERED)

    /* SPRING 2026 (FINAL) */
    (695, 21418, 2, 1),       -- ISAT B470 SOFTWARE SYSTEM PROCESS & MANAGEMENT
    (695, 22531, 2, 1),       -- ISAT B499 INTERNSHIP
    (695, 9926, 2, 1),        -- GE ELECTIVE: ECON B221 MICROECONOMICS
    (695, 19408, 2, 1),       -- ISAT/CSCI ELECTIVE: CSCI B422 INTRODUCTION TO DATA MINING
    (695, 21273, 2, 1);       -- ISAT/CSCI ELECTIVE: CSCI B469 HIGH PERFORMANCE COMPUTING


-- STUDENT 696 (ALUMNI)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2022 */
    (696, 3560, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (696, 5969, 2, 1),        -- MATH B115 PRE-CALCULUS
    (696, 1035, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (696, 1676, 2, 1),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (696, 6631, 2, 1),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2023 */
    (696, 4060, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (696, 7003, 2, 3),        -- MATH B141 CALCULUS I
    (696, 7343, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (696, 3300, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (696, 5824, 2, 1),        -- GE ELECTIVE: HIST B112 HISTORY OF THE US FROM 1865 TO PRESENT

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2023 */
    (696, 7171, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING I
    (696, 8118, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (696, 9441, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (696, 626, 2, 1),         -- GE NATURAL SCIENCE (WITH LAB): BIOL B101 BIOLOGICAL PRINCIPLES I
    (696, 1890, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

    /* SPRING 2024 */
    (696, 7224, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (696, 9032, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (696, 9562, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (696, 2893, 2, 1),        -- GE NATURAL SCIENCE: BIOL B102 BIOLOGICAL PRINCIPLES II
    (696, 10849, 2, 1),       -- STAT B240 FUNDAMENTALS OF PROBABILITY & STATISTICS

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2024 */
    (696, 14223, 2, 2),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (696, 17142, 2, 1),       -- MGMT B371 PRINCIPLES OF MANAGEMENT AND LEADERSHIP
    (696, 16227, 2, 2),       -- ISAT B350 INTRO TO DATA STRUCTURES & ALGORITHMS
    (696, 4145, 2, 1),        -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I
    (696, 14009, 2, 2),       -- ISAT B317 DIGITAL FORENSICS

    /* SPRING 2025 */
    (696, 14435, 2, 2),       -- ISAT B321 DATABASE-DRIVEN APPLICATIONS DEVELOPMENT
    (696, 19119, 2, 3),       -- ISAT B416 INTRO TO COMPUTER NETWORKS
    (696, 11669, 2, 1),       -- ENGL B262 INTRODUCTION TO TECHNICAL WRITING
    (696, 2750, 2, 1),        -- GE ELECTIVE: ANTH B102 UNDERSTANDING OTHER CULTURES
    (696, 14063, 2, 1),       -- ISAT B318 ETHICAL HACKING

    /* FOURTH YEAR ENROLLMENTS */

    /* FALL 2025 */
    (696, 18431, 2, 1),       -- ISAT B401 INFORMATION SECURITY PRINCIPLES
    (696, 20182, 2, 1),       -- ISAT B437 INFORMATION TECHNOLOGY PROJECT MANAGEMENT
    (696, 8216, 2, 2),        -- GE ELECTIVE: POLI B201 AMERICAN NATIONAL GOVERNMENT
    (696, 18679, 2, 2),       -- CONCENTRATION ELECTIVE: ISAT B409 SPECIAL TOPICS IN SECURITY (B415/B455 NOT OFFERED)

    /* SPRING 2026 (FINAL) */
    (696, 21418, 2, 2),       -- ISAT B470 SOFTWARE SYSTEM PROCESS & MANAGEMENT
    (696, 22531, 2, 2),       -- ISAT B499 INTERNSHIP
    (696, 9926, 2, 3),        -- GE ELECTIVE: ECON B221 MICROECONOMICS
    (696, 19408, 2, 1),       -- ISAT/CSCI ELECTIVE: CSCI B422 INTRODUCTION TO DATA MINING
    (696, 21273, 2, 1);       -- ISAT/CSCI ELECTIVE: CSCI B469 HIGH PERFORMANCE COMPUTING


-- STUDENT 697 (ALUMNI)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2022 */
    (697, 3560, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (697, 5969, 2, 1),        -- MATH B115 PRE-CALCULUS
    (697, 1035, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (697, 1676, 2, 1),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (697, 6631, 2, 1),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2023 */
    (697, 4060, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (697, 7003, 2, 3),        -- MATH B141 CALCULUS I
    (697, 7343, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (697, 3300, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (697, 5824, 2, 1),        -- GE ELECTIVE: HIST B112 HISTORY OF THE US FROM 1865 TO PRESENT

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2023 */
    (697, 7171, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING I
    (697, 8118, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (697, 9441, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (697, 626, 2, 1),         -- GE NATURAL SCIENCE (WITH LAB): BIOL B101 BIOLOGICAL PRINCIPLES I
    (697, 1890, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

    /* SPRING 2024 */
    (697, 7224, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (697, 9032, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (697, 9562, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (697, 2893, 2, 1),        -- GE NATURAL SCIENCE: BIOL B102 BIOLOGICAL PRINCIPLES II
    (697, 10849, 2, 1),       -- STAT B240 FUNDAMENTALS OF PROBABILITY & STATISTICS

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2024 */
    (697, 14223, 2, 2),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (697, 17142, 2, 1),       -- MGMT B371 PRINCIPLES OF MANAGEMENT AND LEADERSHIP
    (697, 16227, 2, 2),       -- ISAT B350 INTRO TO DATA STRUCTURES & ALGORITHMS
    (697, 4145, 2, 1),        -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I
    (697, 14009, 2, 1),       -- ISAT B317 DIGITAL FORENSICS

    /* SPRING 2025 */
    (697, 14435, 2, 2),       -- ISAT B321 DATABASE-DRIVEN APPLICATIONS DEVELOPMENT
    (697, 19119, 2, 2),       -- ISAT B416 INTRO TO COMPUTER NETWORKS
    (697, 11669, 2, 2),       -- ENGL B262 INTRODUCTION TO TECHNICAL WRITING
    (697, 2750, 2, 2),        -- GE ELECTIVE: ANTH B102 UNDERSTANDING OTHER CULTURES
    (697, 14063, 2, 3),       -- ISAT B318 ETHICAL HACKING

    /* FOURTH YEAR ENROLLMENTS */

    /* FALL 2025 */
    (697, 18431, 2, 1),       -- ISAT B401 INFORMATION SECURITY PRINCIPLES
    (697, 20182, 2, 1),       -- ISAT B437 INFORMATION TECHNOLOGY PROJECT MANAGEMENT
    (697, 8216, 2, 1),        -- GE ELECTIVE: POLI B201 AMERICAN NATIONAL GOVERNMENT
    (697, 18679, 2, 1),       -- CONCENTRATION ELECTIVE: ISAT B409 SPECIAL TOPICS IN SECURITY (B415/B455 NOT OFFERED)

    /* SPRING 2026 (FINAL) */
    (697, 21418, 2, 1),       -- ISAT B470 SOFTWARE SYSTEM PROCESS & MANAGEMENT
    (697, 22531, 2, 2),       -- ISAT B499 INTERNSHIP
    (697, 9926, 2, 2),        -- GE ELECTIVE: ECON B221 MICROECONOMICS
    (697, 19408, 2, 2),       -- ISAT/CSCI ELECTIVE: CSCI B422 INTRODUCTION TO DATA MINING
    (697, 21273, 2, 2);       -- ISAT/CSCI ELECTIVE: CSCI B469 HIGH PERFORMANCE COMPUTING


-- STUDENT 698 (ALUMNI)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2022 */
    (698, 3560, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (698, 5969, 2, 1),        -- MATH B115 PRE-CALCULUS
    (698, 1035, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (698, 1676, 2, 1),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (698, 6631, 2, 1),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2023 */
    (698, 4060, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (698, 7003, 2, 3),        -- MATH B141 CALCULUS I
    (698, 7343, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (698, 3300, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (698, 5824, 2, 1),        -- GE ELECTIVE: HIST B112 HISTORY OF THE US FROM 1865 TO PRESENT

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2023 */
    (698, 7171, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING I
    (698, 8118, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (698, 9441, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (698, 626, 2, 1),         -- GE NATURAL SCIENCE (WITH LAB): BIOL B101 BIOLOGICAL PRINCIPLES I
    (698, 1890, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

    /* SPRING 2024 */
    (698, 7224, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (698, 9032, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (698, 9562, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (698, 2893, 2, 1),        -- GE NATURAL SCIENCE: BIOL B102 BIOLOGICAL PRINCIPLES II
    (698, 10849, 2, 1),       -- STAT B240 FUNDAMENTALS OF PROBABILITY & STATISTICS

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2024 */
    (698, 14223, 2, 3),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (698, 17142, 2, 1),       -- MGMT B371 PRINCIPLES OF MANAGEMENT AND LEADERSHIP
    (698, 16227, 2, 1),       -- ISAT B350 INTRO TO DATA STRUCTURES & ALGORITHMS
    (698, 4145, 2, 1),        -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I
    (698, 14009, 2, 1),       -- ISAT B317 DIGITAL FORENSICS

    /* SPRING 2025 */
    (698, 14435, 2, 1),       -- ISAT B321 DATABASE-DRIVEN APPLICATIONS DEVELOPMENT
    (698, 19119, 2, 1),       -- ISAT B416 INTRO TO COMPUTER NETWORKS
    (698, 11669, 2, 1),       -- ENGL B262 INTRODUCTION TO TECHNICAL WRITING
    (698, 2750, 2, 2),        -- GE ELECTIVE: ANTH B102 UNDERSTANDING OTHER CULTURES
    (698, 14063, 2, 2),       -- ISAT B318 ETHICAL HACKING

    /* FOURTH YEAR ENROLLMENTS */

    /* FALL 2025 */
    (698, 18431, 2, 2),       -- ISAT B401 INFORMATION SECURITY PRINCIPLES
    (698, 20182, 2, 2),       -- ISAT B437 INFORMATION TECHNOLOGY PROJECT MANAGEMENT
    (698, 8216, 2, 3),        -- GE ELECTIVE: POLI B201 AMERICAN NATIONAL GOVERNMENT
    (698, 18679, 2, 1),       -- CONCENTRATION ELECTIVE: ISAT B409 SPECIAL TOPICS IN SECURITY (B415/B455 NOT OFFERED)

    /* SPRING 2026 (FINAL) */
    (698, 21418, 2, 1),       -- ISAT B470 SOFTWARE SYSTEM PROCESS & MANAGEMENT
    (698, 22531, 2, 1),       -- ISAT B499 INTERNSHIP
    (698, 9926, 2, 1),        -- GE ELECTIVE: ECON B221 MICROECONOMICS
    (698, 19408, 2, 1),       -- ISAT/CSCI ELECTIVE: CSCI B422 INTRODUCTION TO DATA MINING
    (698, 21273, 2, 2);       -- ISAT/CSCI ELECTIVE: CSCI B469 HIGH PERFORMANCE COMPUTING


-- STUDENT 699 (ALUMNI)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2022 */
    (699, 3560, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (699, 5969, 2, 1),        -- MATH B115 PRE-CALCULUS
    (699, 1035, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (699, 1676, 2, 1),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (699, 6631, 2, 1),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2023 */
    (699, 4060, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (699, 7003, 2, 3),        -- MATH B141 CALCULUS I
    (699, 7343, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (699, 3300, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (699, 5824, 2, 1),        -- GE ELECTIVE: HIST B112 HISTORY OF THE US FROM 1865 TO PRESENT

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2023 */
    (699, 7171, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING I
    (699, 8118, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (699, 9441, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (699, 626, 2, 1),         -- GE NATURAL SCIENCE (WITH LAB): BIOL B101 BIOLOGICAL PRINCIPLES I
    (699, 1890, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

    /* SPRING 2024 */
    (699, 7224, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (699, 9032, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (699, 9562, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (699, 2893, 2, 1),        -- GE NATURAL SCIENCE: BIOL B102 BIOLOGICAL PRINCIPLES II
    (699, 10849, 2, 1),       -- STAT B240 FUNDAMENTALS OF PROBABILITY & STATISTICS

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2024 */
    (699, 14223, 2, 1),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (699, 17142, 2, 1),       -- MGMT B371 PRINCIPLES OF MANAGEMENT AND LEADERSHIP
    (699, 16227, 2, 1),       -- ISAT B350 INTRO TO DATA STRUCTURES & ALGORITHMS
    (699, 4145, 2, 1),        -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I
    (699, 14009, 2, 1),       -- ISAT B317 DIGITAL FORENSICS

    /* SPRING 2025 */
    (699, 14435, 2, 3),       -- ISAT B321 DATABASE-DRIVEN APPLICATIONS DEVELOPMENT
    (699, 19119, 2, 1),       -- ISAT B416 INTRO TO COMPUTER NETWORKS
    (699, 11669, 2, 1),       -- ENGL B262 INTRODUCTION TO TECHNICAL WRITING
    (699, 2750, 2, 1),        -- GE ELECTIVE: ANTH B102 UNDERSTANDING OTHER CULTURES
    (699, 14063, 2, 1),       -- ISAT B318 ETHICAL HACKING

    /* FOURTH YEAR ENROLLMENTS */

    /* FALL 2025 */
    (699, 18431, 2, 1),       -- ISAT B401 INFORMATION SECURITY PRINCIPLES
    (699, 20182, 2, 2),       -- ISAT B437 INFORMATION TECHNOLOGY PROJECT MANAGEMENT
    (699, 8216, 2, 2),        -- GE ELECTIVE: POLI B201 AMERICAN NATIONAL GOVERNMENT
    (699, 18679, 2, 2),       -- CONCENTRATION ELECTIVE: ISAT B409 SPECIAL TOPICS IN SECURITY (B415/B455 NOT OFFERED)

    /* SPRING 2026 (FINAL) */
    (699, 21418, 2, 2),       -- ISAT B470 SOFTWARE SYSTEM PROCESS & MANAGEMENT
    (699, 22531, 2, 3),       -- ISAT B499 INTERNSHIP
    (699, 9926, 2, 1),        -- GE ELECTIVE: ECON B221 MICROECONOMICS
    (699, 19408, 2, 1),       -- ISAT/CSCI ELECTIVE: CSCI B422 INTRODUCTION TO DATA MINING
    (699, 21273, 2, 1);       -- ISAT/CSCI ELECTIVE: CSCI B469 HIGH PERFORMANCE COMPUTING


-- STUDENT 700 (ALUMNI)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2022 */
    (700, 3560, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (700, 5969, 2, 1),        -- MATH B115 PRE-CALCULUS
    (700, 1035, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (700, 1676, 2, 1),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (700, 6631, 2, 1),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2023 */
    (700, 4060, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (700, 7003, 2, 3),        -- MATH B141 CALCULUS I
    (700, 7343, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (700, 3300, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (700, 5824, 2, 1),        -- GE ELECTIVE: HIST B112 HISTORY OF THE US FROM 1865 TO PRESENT

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2023 */
    (700, 7171, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING I
    (700, 8118, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (700, 9441, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (700, 626, 2, 1),         -- GE NATURAL SCIENCE (WITH LAB): BIOL B101 BIOLOGICAL PRINCIPLES I
    (700, 1890, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

    /* SPRING 2024 */
    (700, 7224, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (700, 9032, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (700, 9562, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (700, 2893, 2, 1),        -- GE NATURAL SCIENCE: BIOL B102 BIOLOGICAL PRINCIPLES II
    (700, 10849, 2, 1),       -- STAT B240 FUNDAMENTALS OF PROBABILITY & STATISTICS

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2024 */
    (700, 14223, 2, 1),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (700, 17142, 2, 1),       -- MGMT B371 PRINCIPLES OF MANAGEMENT AND LEADERSHIP
    (700, 16227, 2, 1),       -- ISAT B350 INTRO TO DATA STRUCTURES & ALGORITHMS
    (700, 4145, 2, 2),        -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I
    (700, 14009, 2, 1),       -- ISAT B317 DIGITAL FORENSICS

    /* SPRING 2025 */
    (700, 14435, 2, 2),       -- ISAT B321 DATABASE-DRIVEN APPLICATIONS DEVELOPMENT
    (700, 19119, 2, 2),       -- ISAT B416 INTRO TO COMPUTER NETWORKS
    (700, 11669, 2, 2),       -- ENGL B262 INTRODUCTION TO TECHNICAL WRITING
    (700, 2750, 2, 3),        -- GE ELECTIVE: ANTH B102 UNDERSTANDING OTHER CULTURES
    (700, 14063, 2, 1),       -- ISAT B318 ETHICAL HACKING

    /* FOURTH YEAR ENROLLMENTS */

    /* FALL 2025 */
    (700, 18431, 2, 1),       -- ISAT B401 INFORMATION SECURITY PRINCIPLES
    (700, 20182, 2, 1),       -- ISAT B437 INFORMATION TECHNOLOGY PROJECT MANAGEMENT
    (700, 8216, 2, 1),        -- GE ELECTIVE: POLI B201 AMERICAN NATIONAL GOVERNMENT
    (700, 18679, 2, 1),       -- CONCENTRATION ELECTIVE: ISAT B409 SPECIAL TOPICS IN SECURITY (B415/B455 NOT OFFERED)

    /* SPRING 2026 (FINAL) */
    (700, 21418, 2, 2),       -- ISAT B470 SOFTWARE SYSTEM PROCESS & MANAGEMENT
    (700, 22531, 2, 2),       -- ISAT B499 INTERNSHIP
    (700, 9926, 2, 2),        -- GE ELECTIVE: ECON B221 MICROECONOMICS
    (700, 19408, 2, 2),       -- ISAT/CSCI ELECTIVE: CSCI B422 INTRODUCTION TO DATA MINING
    (700, 21273, 2, 3);       -- ISAT/CSCI ELECTIVE: CSCI B469 HIGH PERFORMANCE COMPUTING


-- STUDENT 701 (ALUMNI)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2022 */
    (701, 3560, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (701, 5969, 2, 1),        -- MATH B115 PRE-CALCULUS
    (701, 1035, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (701, 1676, 2, 1),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (701, 6631, 2, 1),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2023 */
    (701, 4060, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (701, 7003, 2, 3),        -- MATH B141 CALCULUS I
    (701, 7343, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (701, 3300, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (701, 5824, 2, 1),        -- GE ELECTIVE: HIST B112 HISTORY OF THE US FROM 1865 TO PRESENT

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2023 */
    (701, 7171, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING I
    (701, 8118, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (701, 9441, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (701, 626, 2, 1),         -- GE NATURAL SCIENCE (WITH LAB): BIOL B101 BIOLOGICAL PRINCIPLES I
    (701, 1890, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

    /* SPRING 2024 */
    (701, 7224, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (701, 9032, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (701, 9562, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (701, 2893, 2, 1),        -- GE NATURAL SCIENCE: BIOL B102 BIOLOGICAL PRINCIPLES II
    (701, 10849, 2, 1),       -- STAT B240 FUNDAMENTALS OF PROBABILITY & STATISTICS

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2024 */
    (701, 14223, 2, 2),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (701, 17142, 2, 1),       -- MGMT B371 PRINCIPLES OF MANAGEMENT AND LEADERSHIP
    (701, 16227, 2, 3),       -- ISAT B350 INTRO TO DATA STRUCTURES & ALGORITHMS
    (701, 4145, 2, 2),        -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I
    (701, 14009, 2, 3),       -- ISAT B317 DIGITAL FORENSICS

    /* SPRING 2025 */
    (701, 14435, 2, 1),       -- ISAT B321 DATABASE-DRIVEN APPLICATIONS DEVELOPMENT
    (701, 19119, 2, 1),       -- ISAT B416 INTRO TO COMPUTER NETWORKS
    (701, 11669, 2, 2),       -- ENGL B262 INTRODUCTION TO TECHNICAL WRITING
    (701, 2750, 2, 2),        -- GE ELECTIVE: ANTH B102 UNDERSTANDING OTHER CULTURES
    (701, 14063, 2, 2),       -- ISAT B318 ETHICAL HACKING

    /* FOURTH YEAR ENROLLMENTS */

    /* FALL 2025 */
    (701, 18431, 2, 2),       -- ISAT B401 INFORMATION SECURITY PRINCIPLES
    (701, 20182, 2, 3),       -- ISAT B437 INFORMATION TECHNOLOGY PROJECT MANAGEMENT
    (701, 8216, 2, 1),        -- GE ELECTIVE: POLI B201 AMERICAN NATIONAL GOVERNMENT
    (701, 18679, 2, 1),       -- CONCENTRATION ELECTIVE: ISAT B409 SPECIAL TOPICS IN SECURITY (B415/B455 NOT OFFERED)

    /* SPRING 2026 (FINAL) */
    (701, 21418, 2, 1),       -- ISAT B470 SOFTWARE SYSTEM PROCESS & MANAGEMENT
    (701, 22531, 2, 1),       -- ISAT B499 INTERNSHIP
    (701, 9926, 2, 1),        -- GE ELECTIVE: ECON B221 MICROECONOMICS
    (701, 19408, 2, 2),       -- ISAT/CSCI ELECTIVE: CSCI B422 INTRODUCTION TO DATA MINING
    (701, 21273, 2, 2);       -- ISAT/CSCI ELECTIVE: CSCI B469 HIGH PERFORMANCE COMPUTING


-- STUDENT 702 (ALUMNI)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2022 */
    (702, 3560, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (702, 5969, 2, 1),        -- MATH B115 PRE-CALCULUS
    (702, 1035, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (702, 1676, 2, 1),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (702, 6631, 2, 1),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2023 */
    (702, 4060, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (702, 7003, 2, 3),        -- MATH B141 CALCULUS I
    (702, 7343, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (702, 3300, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (702, 5824, 2, 1),        -- GE ELECTIVE: HIST B112 HISTORY OF THE US FROM 1865 TO PRESENT

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2023 */
    (702, 7171, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING I
    (702, 8118, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (702, 9441, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (702, 626, 2, 1),         -- GE NATURAL SCIENCE (WITH LAB): BIOL B101 BIOLOGICAL PRINCIPLES I
    (702, 1890, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

    /* SPRING 2024 */
    (702, 7224, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (702, 9032, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (702, 9562, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (702, 2893, 2, 1),        -- GE NATURAL SCIENCE: BIOL B102 BIOLOGICAL PRINCIPLES II
    (702, 10849, 2, 1),       -- STAT B240 FUNDAMENTALS OF PROBABILITY & STATISTICS

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2024 */
    (702, 14223, 2, 2),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (702, 17142, 2, 1),       -- MGMT B371 PRINCIPLES OF MANAGEMENT AND LEADERSHIP
    (702, 16227, 2, 3),       -- ISAT B350 INTRO TO DATA STRUCTURES & ALGORITHMS
    (702, 4145, 2, 2),        -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I
    (702, 14009, 2, 2),       -- ISAT B317 DIGITAL FORENSICS

    /* SPRING 2025 */
    (702, 14435, 2, 1),       -- ISAT B321 DATABASE-DRIVEN APPLICATIONS DEVELOPMENT
    (702, 19119, 2, 1),       -- ISAT B416 INTRO TO COMPUTER NETWORKS
    (702, 11669, 2, 1),       -- ENGL B262 INTRODUCTION TO TECHNICAL WRITING
    (702, 2750, 2, 1),        -- GE ELECTIVE: ANTH B102 UNDERSTANDING OTHER CULTURES
    (702, 14063, 2, 1),       -- ISAT B318 ETHICAL HACKING

    /* FOURTH YEAR ENROLLMENTS */

    /* FALL 2025 */
    (702, 18431, 2, 2),       -- ISAT B401 INFORMATION SECURITY PRINCIPLES
    (702, 20182, 2, 2),       -- ISAT B437 INFORMATION TECHNOLOGY PROJECT MANAGEMENT
    (702, 8216, 2, 2),        -- GE ELECTIVE: POLI B201 AMERICAN NATIONAL GOVERNMENT
    (702, 18679, 2, 2),       -- CONCENTRATION ELECTIVE: ISAT B409 SPECIAL TOPICS IN SECURITY (B415/B455 NOT OFFERED)

    /* SPRING 2026 (FINAL) */
    (702, 21418, 2, 3),       -- ISAT B470 SOFTWARE SYSTEM PROCESS & MANAGEMENT
    (702, 22531, 2, 1),       -- ISAT B499 INTERNSHIP
    (702, 9926, 2, 1),        -- GE ELECTIVE: ECON B221 MICROECONOMICS
    (702, 19408, 2, 1),       -- ISAT/CSCI ELECTIVE: CSCI B422 INTRODUCTION TO DATA MINING
    (702, 21273, 2, 1);       -- ISAT/CSCI ELECTIVE: CSCI B469 HIGH PERFORMANCE COMPUTING


-- STUDENT 703 (ALUMNI)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2022 */
    (703, 3560, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (703, 5969, 2, 1),        -- MATH B115 PRE-CALCULUS
    (703, 1035, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (703, 1676, 2, 1),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (703, 6631, 2, 1),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2023 */
    (703, 4060, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (703, 7003, 2, 3),        -- MATH B141 CALCULUS I
    (703, 7343, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (703, 3300, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (703, 5824, 2, 1),        -- GE ELECTIVE: HIST B112 HISTORY OF THE US FROM 1865 TO PRESENT

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2023 */
    (703, 7171, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING I
    (703, 8118, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (703, 9441, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (703, 626, 2, 1),         -- GE NATURAL SCIENCE (WITH LAB): BIOL B101 BIOLOGICAL PRINCIPLES I
    (703, 1890, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

    /* SPRING 2024 */
    (703, 7224, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (703, 9032, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (703, 9562, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (703, 2893, 2, 1),        -- GE NATURAL SCIENCE: BIOL B102 BIOLOGICAL PRINCIPLES II
    (703, 10849, 2, 1),       -- STAT B240 FUNDAMENTALS OF PROBABILITY & STATISTICS

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2024 */
    (703, 14223, 2, 1),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (703, 17142, 2, 1),       -- MGMT B371 PRINCIPLES OF MANAGEMENT AND LEADERSHIP
    (703, 16227, 2, 1),       -- ISAT B350 INTRO TO DATA STRUCTURES & ALGORITHMS
    (703, 4145, 2, 1),        -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I
    (703, 14009, 2, 2),       -- ISAT B317 DIGITAL FORENSICS

    /* SPRING 2025 */
    (703, 14435, 2, 2),       -- ISAT B321 DATABASE-DRIVEN APPLICATIONS DEVELOPMENT
    (703, 19119, 2, 2),       -- ISAT B416 INTRO TO COMPUTER NETWORKS
    (703, 11669, 2, 3),       -- ENGL B262 INTRODUCTION TO TECHNICAL WRITING
    (703, 2750, 2, 1),        -- GE ELECTIVE: ANTH B102 UNDERSTANDING OTHER CULTURES
    (703, 14063, 2, 1),       -- ISAT B318 ETHICAL HACKING

    /* FOURTH YEAR ENROLLMENTS */

    /* FALL 2025 */
    (703, 18431, 2, 1),       -- ISAT B401 INFORMATION SECURITY PRINCIPLES
    (703, 20182, 2, 1),       -- ISAT B437 INFORMATION TECHNOLOGY PROJECT MANAGEMENT
    (703, 8216, 2, 1),        -- GE ELECTIVE: POLI B201 AMERICAN NATIONAL GOVERNMENT
    (703, 18679, 2, 2),       -- CONCENTRATION ELECTIVE: ISAT B409 SPECIAL TOPICS IN SECURITY (B415/B455 NOT OFFERED)

    /* SPRING 2026 (FINAL) */
    (703, 21418, 2, 2),       -- ISAT B470 SOFTWARE SYSTEM PROCESS & MANAGEMENT
    (703, 22531, 2, 2),       -- ISAT B499 INTERNSHIP
    (703, 9926, 2, 2),        -- GE ELECTIVE: ECON B221 MICROECONOMICS
    (703, 19408, 2, 3),       -- ISAT/CSCI ELECTIVE: CSCI B422 INTRODUCTION TO DATA MINING
    (703, 21273, 2, 1);       -- ISAT/CSCI ELECTIVE: CSCI B469 HIGH PERFORMANCE COMPUTING


-- STUDENT 704 (ALUMNI)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2022 */
    (704, 3560, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (704, 5969, 2, 1),        -- MATH B115 PRE-CALCULUS
    (704, 1035, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (704, 1676, 2, 1),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (704, 6631, 2, 1),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2023 */
    (704, 4060, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (704, 7003, 2, 3),        -- MATH B141 CALCULUS I
    (704, 7343, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (704, 3300, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (704, 5824, 2, 1),        -- GE ELECTIVE: HIST B112 HISTORY OF THE US FROM 1865 TO PRESENT

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2023 */
    (704, 7171, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING I
    (704, 8118, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (704, 9441, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (704, 626, 2, 1),         -- GE NATURAL SCIENCE (WITH LAB): BIOL B101 BIOLOGICAL PRINCIPLES I
    (704, 1890, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

    /* SPRING 2024 */
    (704, 7224, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (704, 9032, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (704, 9562, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (704, 2893, 2, 1),        -- GE NATURAL SCIENCE: BIOL B102 BIOLOGICAL PRINCIPLES II
    (704, 10849, 2, 1),       -- STAT B240 FUNDAMENTALS OF PROBABILITY & STATISTICS

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2024 */
    (704, 14223, 2, 1),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (704, 17142, 2, 1),       -- MGMT B371 PRINCIPLES OF MANAGEMENT AND LEADERSHIP
    (704, 16227, 2, 2),       -- ISAT B350 INTRO TO DATA STRUCTURES & ALGORITHMS
    (704, 4145, 2, 1),        -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I
    (704, 14009, 2, 2),       -- ISAT B317 DIGITAL FORENSICS

    /* SPRING 2025 */
    (704, 14435, 2, 1),       -- ISAT B321 DATABASE-DRIVEN APPLICATIONS DEVELOPMENT
    (704, 19119, 2, 2),       -- ISAT B416 INTRO TO COMPUTER NETWORKS
    (704, 11669, 2, 2),       -- ENGL B262 INTRODUCTION TO TECHNICAL WRITING
    (704, 2750, 2, 2),        -- GE ELECTIVE: ANTH B102 UNDERSTANDING OTHER CULTURES
    (704, 14063, 2, 2),       -- ISAT B318 ETHICAL HACKING

    /* FOURTH YEAR ENROLLMENTS */

    /* FALL 2025 */
    (704, 18431, 2, 3),       -- ISAT B401 INFORMATION SECURITY PRINCIPLES
    (704, 20182, 2, 1),       -- ISAT B437 INFORMATION TECHNOLOGY PROJECT MANAGEMENT
    (704, 8216, 2, 1),        -- GE ELECTIVE: POLI B201 AMERICAN NATIONAL GOVERNMENT
    (704, 18679, 2, 1),       -- CONCENTRATION ELECTIVE: ISAT B409 SPECIAL TOPICS IN SECURITY (B415/B455 NOT OFFERED)

    /* SPRING 2026 (FINAL) */
    (704, 21418, 2, 1),       -- ISAT B470 SOFTWARE SYSTEM PROCESS & MANAGEMENT
    (704, 22531, 2, 1),       -- ISAT B499 INTERNSHIP
    (704, 9926, 2, 2),        -- GE ELECTIVE: ECON B221 MICROECONOMICS
    (704, 19408, 2, 2),       -- ISAT/CSCI ELECTIVE: CSCI B422 INTRODUCTION TO DATA MINING
    (704, 21273, 2, 2);       -- ISAT/CSCI ELECTIVE: CSCI B469 HIGH PERFORMANCE COMPUTING

/* ##################################################################
   MATH MAJOR ENROLLMENTS (765-824)
   Follows the B.S. Mathematics (Mathematical Sciences) 4-year plan.
   ################################################################## */

/* ==================================================================
   MATH INCOMING STUDENTS (765-774)
   First semester, Fall 2026.
   All classes Enrolled (status 1), no grades yet.
   ================================================================== */

-- STUDENT 765 (INCOMING MATH STUDENT 1)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2026 */
    (765, 1215, 1),           -- ENGL B101 COMPOSITION & RHETORIC
    (765, 6003, 1),           -- MATH B115 PRECALCULUS MATHEMATICS
    (765, 2949, 1),           -- CSCI B102 INTRODUCTION TO HTML & CSS
    (765, 1707, 1),           -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (765, 6689, 1);           -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION


-- STUDENT 766 (INCOMING MATH STUDENT 2)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2026 */
    (766, 1215, 1),           -- ENGL B101 COMPOSITION & RHETORIC
    (766, 6003, 1),           -- MATH B115 PRECALCULUS MATHEMATICS
    (766, 2949, 1),           -- CSCI B102 INTRODUCTION TO HTML & CSS
    (766, 1707, 1),           -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (766, 6689, 1);           -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION


-- STUDENT 767 (INCOMING MATH STUDENT 3)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2026 */
    (767, 1215, 1),           -- ENGL B101 COMPOSITION & RHETORIC
    (767, 6003, 1),           -- MATH B115 PRECALCULUS MATHEMATICS
    (767, 2949, 1),           -- CSCI B102 INTRODUCTION TO HTML & CSS
    (767, 1707, 1),           -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (767, 6689, 1);           -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION


-- STUDENT 768 (INCOMING MATH STUDENT 4)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2026 */
    (768, 1215, 1),           -- ENGL B101 COMPOSITION & RHETORIC
    (768, 6003, 1),           -- MATH B115 PRECALCULUS MATHEMATICS
    (768, 2949, 1),           -- CSCI B102 INTRODUCTION TO HTML & CSS
    (768, 1707, 1),           -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (768, 6689, 1);           -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION


-- STUDENT 769 (INCOMING MATH STUDENT 5)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2026 */
    (769, 1215, 1),           -- ENGL B101 COMPOSITION & RHETORIC
    (769, 6003, 1),           -- MATH B115 PRECALCULUS MATHEMATICS
    (769, 2949, 1),           -- CSCI B102 INTRODUCTION TO HTML & CSS
    (769, 1707, 1),           -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (769, 6689, 1);           -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION


-- STUDENT 770 (INCOMING MATH STUDENT 6)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2026 */
    (770, 1215, 1),           -- ENGL B101 COMPOSITION & RHETORIC
    (770, 6003, 1),           -- MATH B115 PRECALCULUS MATHEMATICS
    (770, 2949, 1),           -- CSCI B102 INTRODUCTION TO HTML & CSS
    (770, 1707, 1),           -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (770, 6689, 1);           -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION


-- STUDENT 771 (INCOMING MATH STUDENT 7)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2026 */
    (771, 1215, 1),           -- ENGL B101 COMPOSITION & RHETORIC
    (771, 6003, 1),           -- MATH B115 PRECALCULUS MATHEMATICS
    (771, 2949, 1),           -- CSCI B102 INTRODUCTION TO HTML & CSS
    (771, 1707, 1),           -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (771, 6689, 1);           -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION


-- STUDENT 772 (INCOMING MATH STUDENT 8)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2026 */
    (772, 1215, 1),           -- ENGL B101 COMPOSITION & RHETORIC
    (772, 6003, 1),           -- MATH B115 PRECALCULUS MATHEMATICS
    (772, 2949, 1),           -- CSCI B102 INTRODUCTION TO HTML & CSS
    (772, 1707, 1),           -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (772, 6689, 1);           -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION


-- STUDENT 773 (INCOMING MATH STUDENT 9)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2026 */
    (773, 1215, 1),           -- ENGL B101 COMPOSITION & RHETORIC
    (773, 6003, 1),           -- MATH B115 PRECALCULUS MATHEMATICS
    (773, 2949, 1),           -- CSCI B102 INTRODUCTION TO HTML & CSS
    (773, 1707, 1),           -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (773, 6689, 1);           -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION


-- STUDENT 774 (INCOMING MATH STUDENT 10)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2026 */
    (774, 1215, 1),           -- ENGL B101 COMPOSITION & RHETORIC
    (774, 6003, 1),           -- MATH B115 PRECALCULUS MATHEMATICS
    (774, 2949, 1),           -- CSCI B102 INTRODUCTION TO HTML & CSS
    (774, 1707, 1),           -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (774, 6689, 1);           -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION


/* ==================================================================
   MATH FIRST YEAR STUDENTS (775-784)
   Started Spring 2026: first semester Completed (status 2) with grades.
   Enrolled (status 1) in second-semester classes, Fall 2026.
   ================================================================== */

-- STUDENT 775 (MATH FIRST YEAR)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* SPRING 2026 */
    (775, 1331, 2, 2),        -- ENGL B101 COMPOSITION & RHETORIC
    (775, 6064, 2, 2),        -- MATH B115 PRECALCULUS MATHEMATICS
    (775, 4036, 2, 2),        -- CSCI B104 COMPTR PROGRAMMING TECHNIQUES
    (775, 1789, 2, 3),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (775, 6855, 2, 1);        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

/* UP COMING CLASS - FIRST YEAR (SECOND SEMESTER) */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (775, 3046, 1),           -- ENGL B102 COMPOSITION AND LITERATURE
    (775, 6947, 1),           -- MATH B141 CALCULUS I
    (775, 9483, 1),           -- PHYS B211 ESSENTIALS OF PHYSICS I
    (775, 9515, 1),           -- PHYS B211L ESSENTIALS OF PHYSICS I LAB
    (775, 5037, 1),           -- GE ELECTIVE: HIST B111 HIST AM FROM DISCOVERY TO 1865
    (775, 1906, 1);           -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY


-- STUDENT 776 (MATH FIRST YEAR)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* SPRING 2026 */
    (776, 1331, 2, 1),        -- ENGL B101 COMPOSITION & RHETORIC
    (776, 6064, 2, 1),        -- MATH B115 PRECALCULUS MATHEMATICS
    (776, 4036, 2, 2),        -- CSCI B104 COMPTR PROGRAMMING TECHNIQUES
    (776, 1789, 2, 2),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (776, 6855, 2, 2);        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

/* UP COMING CLASS - FIRST YEAR (SECOND SEMESTER) */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (776, 3046, 1),           -- ENGL B102 COMPOSITION AND LITERATURE
    (776, 6947, 1),           -- MATH B141 CALCULUS I
    (776, 9483, 1),           -- PHYS B211 ESSENTIALS OF PHYSICS I
    (776, 9515, 1),           -- PHYS B211L ESSENTIALS OF PHYSICS I LAB
    (776, 5037, 1),           -- GE ELECTIVE: HIST B111 HIST AM FROM DISCOVERY TO 1865
    (776, 1906, 1);           -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY


-- STUDENT 777 (MATH FIRST YEAR)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* SPRING 2026 */
    (777, 1331, 2, 1),        -- ENGL B101 COMPOSITION & RHETORIC
    (777, 6064, 2, 1),        -- MATH B115 PRECALCULUS MATHEMATICS
    (777, 4036, 2, 1),        -- CSCI B104 COMPTR PROGRAMMING TECHNIQUES
    (777, 1789, 2, 1),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (777, 6855, 2, 1);        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

/* UP COMING CLASS - FIRST YEAR (SECOND SEMESTER) */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (777, 3046, 1),           -- ENGL B102 COMPOSITION AND LITERATURE
    (777, 6947, 1),           -- MATH B141 CALCULUS I
    (777, 9483, 1),           -- PHYS B211 ESSENTIALS OF PHYSICS I
    (777, 9515, 1),           -- PHYS B211L ESSENTIALS OF PHYSICS I LAB
    (777, 5037, 1),           -- GE ELECTIVE: HIST B111 HIST AM FROM DISCOVERY TO 1865
    (777, 1906, 1);           -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY


-- STUDENT 778 (MATH FIRST YEAR)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* SPRING 2026 */
    (778, 1331, 2, 2),        -- ENGL B101 COMPOSITION & RHETORIC
    (778, 6064, 2, 2),        -- MATH B115 PRECALCULUS MATHEMATICS
    (778, 4036, 2, 3),        -- CSCI B104 COMPTR PROGRAMMING TECHNIQUES
    (778, 1789, 2, 1),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (778, 6855, 2, 1);        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

/* UP COMING CLASS - FIRST YEAR (SECOND SEMESTER) */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (778, 3046, 1),           -- ENGL B102 COMPOSITION AND LITERATURE
    (778, 6947, 1),           -- MATH B141 CALCULUS I
    (778, 9483, 1),           -- PHYS B211 ESSENTIALS OF PHYSICS I
    (778, 9515, 1),           -- PHYS B211L ESSENTIALS OF PHYSICS I LAB
    (778, 5037, 1),           -- GE ELECTIVE: HIST B111 HIST AM FROM DISCOVERY TO 1865
    (778, 1906, 1);           -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY


-- STUDENT 779 (MATH FIRST YEAR)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* SPRING 2026 */
    (779, 1331, 2, 1),        -- ENGL B101 COMPOSITION & RHETORIC
    (779, 6064, 2, 2),        -- MATH B115 PRECALCULUS MATHEMATICS
    (779, 4036, 2, 2),        -- CSCI B104 COMPTR PROGRAMMING TECHNIQUES
    (779, 1789, 2, 2),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (779, 6855, 2, 2);        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

/* UP COMING CLASS - FIRST YEAR (SECOND SEMESTER) */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (779, 3046, 1),           -- ENGL B102 COMPOSITION AND LITERATURE
    (779, 6947, 1),           -- MATH B141 CALCULUS I
    (779, 9483, 1),           -- PHYS B211 ESSENTIALS OF PHYSICS I
    (779, 9515, 1),           -- PHYS B211L ESSENTIALS OF PHYSICS I LAB
    (779, 5037, 1),           -- GE ELECTIVE: HIST B111 HIST AM FROM DISCOVERY TO 1865
    (779, 1906, 1);           -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY


-- STUDENT 780 (MATH FIRST YEAR)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* SPRING 2026 */
    (780, 1331, 2, 1),        -- ENGL B101 COMPOSITION & RHETORIC
    (780, 6064, 2, 1),        -- MATH B115 PRECALCULUS MATHEMATICS
    (780, 4036, 2, 1),        -- CSCI B104 COMPTR PROGRAMMING TECHNIQUES
    (780, 1789, 2, 1),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (780, 6855, 2, 2);        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

/* UP COMING CLASS - FIRST YEAR (SECOND SEMESTER) */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (780, 3046, 1),           -- ENGL B102 COMPOSITION AND LITERATURE
    (780, 6947, 1),           -- MATH B141 CALCULUS I
    (780, 9483, 1),           -- PHYS B211 ESSENTIALS OF PHYSICS I
    (780, 9515, 1),           -- PHYS B211L ESSENTIALS OF PHYSICS I LAB
    (780, 5037, 1),           -- GE ELECTIVE: HIST B111 HIST AM FROM DISCOVERY TO 1865
    (780, 1906, 1);           -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY


-- STUDENT 781 (MATH FIRST YEAR)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* SPRING 2026 */
    (781, 1331, 2, 2),        -- ENGL B101 COMPOSITION & RHETORIC
    (781, 6064, 2, 3),        -- MATH B115 PRECALCULUS MATHEMATICS
    (781, 4036, 2, 1),        -- CSCI B104 COMPTR PROGRAMMING TECHNIQUES
    (781, 1789, 2, 1),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (781, 6855, 2, 1);        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

/* UP COMING CLASS - FIRST YEAR (SECOND SEMESTER) */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (781, 3046, 1),           -- ENGL B102 COMPOSITION AND LITERATURE
    (781, 6947, 1),           -- MATH B141 CALCULUS I
    (781, 9483, 1),           -- PHYS B211 ESSENTIALS OF PHYSICS I
    (781, 9515, 1),           -- PHYS B211L ESSENTIALS OF PHYSICS I LAB
    (781, 5037, 1),           -- GE ELECTIVE: HIST B111 HIST AM FROM DISCOVERY TO 1865
    (781, 1906, 1);           -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY


-- STUDENT 782 (MATH FIRST YEAR)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* SPRING 2026 */
    (782, 1331, 2, 2),        -- ENGL B101 COMPOSITION & RHETORIC
    (782, 6064, 2, 2),        -- MATH B115 PRECALCULUS MATHEMATICS
    (782, 4036, 2, 2),        -- CSCI B104 COMPTR PROGRAMMING TECHNIQUES
    (782, 1789, 2, 2),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (782, 6855, 2, 3);        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

/* UP COMING CLASS - FIRST YEAR (SECOND SEMESTER) */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (782, 3046, 1),           -- ENGL B102 COMPOSITION AND LITERATURE
    (782, 6947, 1),           -- MATH B141 CALCULUS I
    (782, 9483, 1),           -- PHYS B211 ESSENTIALS OF PHYSICS I
    (782, 9515, 1),           -- PHYS B211L ESSENTIALS OF PHYSICS I LAB
    (782, 5037, 1),           -- GE ELECTIVE: HIST B111 HIST AM FROM DISCOVERY TO 1865
    (782, 1906, 1);           -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY


-- STUDENT 783 (MATH FIRST YEAR)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* SPRING 2026 */
    (783, 1331, 2, 1),        -- ENGL B101 COMPOSITION & RHETORIC
    (783, 6064, 2, 1),        -- MATH B115 PRECALCULUS MATHEMATICS
    (783, 4036, 2, 1),        -- CSCI B104 COMPTR PROGRAMMING TECHNIQUES
    (783, 1789, 2, 2),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (783, 6855, 2, 2);        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

/* UP COMING CLASS - FIRST YEAR (SECOND SEMESTER) */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (783, 3046, 1),           -- ENGL B102 COMPOSITION AND LITERATURE
    (783, 6947, 1),           -- MATH B141 CALCULUS I
    (783, 9483, 1),           -- PHYS B211 ESSENTIALS OF PHYSICS I
    (783, 9515, 1),           -- PHYS B211L ESSENTIALS OF PHYSICS I LAB
    (783, 5037, 1),           -- GE ELECTIVE: HIST B111 HIST AM FROM DISCOVERY TO 1865
    (783, 1906, 1);           -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY


-- STUDENT 784 (MATH FIRST YEAR)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* SPRING 2026 */
    (784, 1331, 2, 3),        -- ENGL B101 COMPOSITION & RHETORIC
    (784, 6064, 2, 1),        -- MATH B115 PRECALCULUS MATHEMATICS
    (784, 4036, 2, 1),        -- CSCI B104 COMPTR PROGRAMMING TECHNIQUES
    (784, 1789, 2, 1),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (784, 6855, 2, 1);        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

/* UP COMING CLASS - FIRST YEAR (SECOND SEMESTER) */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (784, 3046, 1),           -- ENGL B102 COMPOSITION AND LITERATURE
    (784, 6947, 1),           -- MATH B141 CALCULUS I
    (784, 9483, 1),           -- PHYS B211 ESSENTIALS OF PHYSICS I
    (784, 9515, 1),           -- PHYS B211L ESSENTIALS OF PHYSICS I LAB
    (784, 5037, 1),           -- GE ELECTIVE: HIST B111 HIST AM FROM DISCOVERY TO 1865
    (784, 1906, 1);           -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY


/* ==================================================================
   MATH SECOND YEAR STUDENTS (785-794)
   Completed Fall 2025 - Spring 2026 with grades.
   Enrolled (status 1) in second-year classes, Fall 2026.
   ================================================================== */

-- STUDENT 785 (MATH SECOND YEAR)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2025 */
    (785, 1172, 2, 2),        -- ENGL B101 COMPOSITION & RHETORIC
    (785, 5992, 2, 2),        -- MATH B115 PRECALCULUS MATHEMATICS
    (785, 2947, 2, 2),        -- CSCI B102 INTRODUCTION TO HTML & CSS
    (785, 1700, 2, 3),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (785, 6674, 2, 1),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2026 */
    (785, 3397, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (785, 7017, 2, 1),        -- MATH B141 CALCULUS I
    (785, 5069, 2, 1),        -- GE ELECTIVE: HIST B111 HIST AM FROM DISCOVERY TO 1865
    (785, 5836, 2, 1),        -- GE ELECTIVE: HIST B112 HIST US FROM 1865 TO PRESENT
    (785, 1954, 2, 2);        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

/* UP COMING CLASS - SECOND YEAR */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (785, 7084, 1),           -- MATH B142 CALCULUS II
    (785, 9483, 1),           -- PHYS B211 ESSENTIALS OF PHYSICS I
    (785, 9515, 1),           -- PHYS B211L ESSENTIALS OF PHYSICS I LAB
    (785, 2710, 1),           -- GE ELECTIVE: ANTH B102 UNDERSTAND OTHER CULTURES
    (785, 4153, 1);           -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I


-- STUDENT 786 (MATH SECOND YEAR)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2025 */
    (786, 1172, 2, 1),        -- ENGL B101 COMPOSITION & RHETORIC
    (786, 5992, 2, 1),        -- MATH B115 PRECALCULUS MATHEMATICS
    (786, 2947, 2, 2),        -- CSCI B102 INTRODUCTION TO HTML & CSS
    (786, 1700, 2, 2),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (786, 6674, 2, 2),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2026 */
    (786, 3397, 2, 2),        -- ENGL B102 COMPOSITION AND LITERATURE
    (786, 7017, 2, 3),        -- MATH B141 CALCULUS I
    (786, 5069, 2, 1),        -- GE ELECTIVE: HIST B111 HIST AM FROM DISCOVERY TO 1865
    (786, 5836, 2, 1),        -- GE ELECTIVE: HIST B112 HIST US FROM 1865 TO PRESENT
    (786, 1954, 2, 1);        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

/* UP COMING CLASS - SECOND YEAR */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (786, 7084, 1),           -- MATH B142 CALCULUS II
    (786, 9483, 1),           -- PHYS B211 ESSENTIALS OF PHYSICS I
    (786, 9515, 1),           -- PHYS B211L ESSENTIALS OF PHYSICS I LAB
    (786, 2710, 1),           -- GE ELECTIVE: ANTH B102 UNDERSTAND OTHER CULTURES
    (786, 4153, 1);           -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I


-- STUDENT 787 (MATH SECOND YEAR)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2025 */
    (787, 1172, 2, 1),        -- ENGL B101 COMPOSITION & RHETORIC
    (787, 5992, 2, 1),        -- MATH B115 PRECALCULUS MATHEMATICS
    (787, 2947, 2, 1),        -- CSCI B102 INTRODUCTION TO HTML & CSS
    (787, 1700, 2, 1),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (787, 6674, 2, 1),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2026 */
    (787, 3397, 2, 2),        -- ENGL B102 COMPOSITION AND LITERATURE
    (787, 7017, 2, 2),        -- MATH B141 CALCULUS I
    (787, 5069, 2, 2),        -- GE ELECTIVE: HIST B111 HIST AM FROM DISCOVERY TO 1865
    (787, 5836, 2, 2),        -- GE ELECTIVE: HIST B112 HIST US FROM 1865 TO PRESENT
    (787, 1954, 2, 3);        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

/* UP COMING CLASS - SECOND YEAR */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (787, 7084, 1),           -- MATH B142 CALCULUS II
    (787, 9483, 1),           -- PHYS B211 ESSENTIALS OF PHYSICS I
    (787, 9515, 1),           -- PHYS B211L ESSENTIALS OF PHYSICS I LAB
    (787, 2710, 1),           -- GE ELECTIVE: ANTH B102 UNDERSTAND OTHER CULTURES
    (787, 4153, 1);           -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I


-- STUDENT 788 (MATH SECOND YEAR)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2025 */
    (788, 1172, 2, 2),        -- ENGL B101 COMPOSITION & RHETORIC
    (788, 5992, 2, 2),        -- MATH B115 PRECALCULUS MATHEMATICS
    (788, 2947, 2, 3),        -- CSCI B102 INTRODUCTION TO HTML & CSS
    (788, 1700, 2, 1),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (788, 6674, 2, 1),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2026 */
    (788, 3397, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (788, 7017, 2, 1),        -- MATH B141 CALCULUS I
    (788, 5069, 2, 1),        -- GE ELECTIVE: HIST B111 HIST AM FROM DISCOVERY TO 1865
    (788, 5836, 2, 2),        -- GE ELECTIVE: HIST B112 HIST US FROM 1865 TO PRESENT
    (788, 1954, 2, 2);        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

/* UP COMING CLASS - SECOND YEAR */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (788, 7084, 1),           -- MATH B142 CALCULUS II
    (788, 9483, 1),           -- PHYS B211 ESSENTIALS OF PHYSICS I
    (788, 9515, 1),           -- PHYS B211L ESSENTIALS OF PHYSICS I LAB
    (788, 2710, 1),           -- GE ELECTIVE: ANTH B102 UNDERSTAND OTHER CULTURES
    (788, 4153, 1);           -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I


-- STUDENT 789 (MATH SECOND YEAR)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2025 */
    (789, 1172, 2, 1),        -- ENGL B101 COMPOSITION & RHETORIC
    (789, 5992, 2, 2),        -- MATH B115 PRECALCULUS MATHEMATICS
    (789, 2947, 2, 2),        -- CSCI B102 INTRODUCTION TO HTML & CSS
    (789, 1700, 2, 2),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (789, 6674, 2, 2),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2026 */
    (789, 3397, 2, 3),        -- ENGL B102 COMPOSITION AND LITERATURE
    (789, 7017, 2, 1),        -- MATH B141 CALCULUS I
    (789, 5069, 2, 1),        -- GE ELECTIVE: HIST B111 HIST AM FROM DISCOVERY TO 1865
    (789, 5836, 2, 1),        -- GE ELECTIVE: HIST B112 HIST US FROM 1865 TO PRESENT
    (789, 1954, 2, 1);        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

/* UP COMING CLASS - SECOND YEAR */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (789, 7084, 1),           -- MATH B142 CALCULUS II
    (789, 9483, 1),           -- PHYS B211 ESSENTIALS OF PHYSICS I
    (789, 9515, 1),           -- PHYS B211L ESSENTIALS OF PHYSICS I LAB
    (789, 2710, 1),           -- GE ELECTIVE: ANTH B102 UNDERSTAND OTHER CULTURES
    (789, 4153, 1);           -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I


-- STUDENT 790 (MATH SECOND YEAR)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2025 */
    (790, 1172, 2, 1),        -- ENGL B101 COMPOSITION & RHETORIC
    (790, 5992, 2, 1),        -- MATH B115 PRECALCULUS MATHEMATICS
    (790, 2947, 2, 1),        -- CSCI B102 INTRODUCTION TO HTML & CSS
    (790, 1700, 2, 1),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (790, 6674, 2, 2),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2026 */
    (790, 3397, 2, 2),        -- ENGL B102 COMPOSITION AND LITERATURE
    (790, 7017, 2, 2),        -- MATH B141 CALCULUS I
    (790, 5069, 2, 2),        -- GE ELECTIVE: HIST B111 HIST AM FROM DISCOVERY TO 1865
    (790, 5836, 2, 3),        -- GE ELECTIVE: HIST B112 HIST US FROM 1865 TO PRESENT
    (790, 1954, 2, 1);        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

/* UP COMING CLASS - SECOND YEAR */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (790, 7084, 1),           -- MATH B142 CALCULUS II
    (790, 9483, 1),           -- PHYS B211 ESSENTIALS OF PHYSICS I
    (790, 9515, 1),           -- PHYS B211L ESSENTIALS OF PHYSICS I LAB
    (790, 2710, 1),           -- GE ELECTIVE: ANTH B102 UNDERSTAND OTHER CULTURES
    (790, 4153, 1);           -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I


-- STUDENT 791 (MATH SECOND YEAR)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2025 */
    (791, 1172, 2, 2),        -- ENGL B101 COMPOSITION & RHETORIC
    (791, 5992, 2, 3),        -- MATH B115 PRECALCULUS MATHEMATICS
    (791, 2947, 2, 1),        -- CSCI B102 INTRODUCTION TO HTML & CSS
    (791, 1700, 2, 1),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (791, 6674, 2, 1),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2026 */
    (791, 3397, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (791, 7017, 2, 1),        -- MATH B141 CALCULUS I
    (791, 5069, 2, 2),        -- GE ELECTIVE: HIST B111 HIST AM FROM DISCOVERY TO 1865
    (791, 5836, 2, 2),        -- GE ELECTIVE: HIST B112 HIST US FROM 1865 TO PRESENT
    (791, 1954, 2, 2);        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

/* UP COMING CLASS - SECOND YEAR */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (791, 7084, 1),           -- MATH B142 CALCULUS II
    (791, 9483, 1),           -- PHYS B211 ESSENTIALS OF PHYSICS I
    (791, 9515, 1),           -- PHYS B211L ESSENTIALS OF PHYSICS I LAB
    (791, 2710, 1),           -- GE ELECTIVE: ANTH B102 UNDERSTAND OTHER CULTURES
    (791, 4153, 1);           -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I


-- STUDENT 792 (MATH SECOND YEAR)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2025 */
    (792, 1172, 2, 2),        -- ENGL B101 COMPOSITION & RHETORIC
    (792, 5992, 2, 2),        -- MATH B115 PRECALCULUS MATHEMATICS
    (792, 2947, 2, 2),        -- CSCI B102 INTRODUCTION TO HTML & CSS
    (792, 1700, 2, 2),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (792, 6674, 2, 3),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2026 */
    (792, 3397, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (792, 7017, 2, 1),        -- MATH B141 CALCULUS I
    (792, 5069, 2, 1),        -- GE ELECTIVE: HIST B111 HIST AM FROM DISCOVERY TO 1865
    (792, 5836, 2, 1),        -- GE ELECTIVE: HIST B112 HIST US FROM 1865 TO PRESENT
    (792, 1954, 2, 1);        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

/* UP COMING CLASS - SECOND YEAR */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (792, 7084, 1),           -- MATH B142 CALCULUS II
    (792, 9483, 1),           -- PHYS B211 ESSENTIALS OF PHYSICS I
    (792, 9515, 1),           -- PHYS B211L ESSENTIALS OF PHYSICS I LAB
    (792, 2710, 1),           -- GE ELECTIVE: ANTH B102 UNDERSTAND OTHER CULTURES
    (792, 4153, 1);           -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I


-- STUDENT 793 (MATH SECOND YEAR)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2025 */
    (793, 1172, 2, 1),        -- ENGL B101 COMPOSITION & RHETORIC
    (793, 5992, 2, 1),        -- MATH B115 PRECALCULUS MATHEMATICS
    (793, 2947, 2, 1),        -- CSCI B102 INTRODUCTION TO HTML & CSS
    (793, 1700, 2, 2),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (793, 6674, 2, 2),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2026 */
    (793, 3397, 2, 2),        -- ENGL B102 COMPOSITION AND LITERATURE
    (793, 7017, 2, 2),        -- MATH B141 CALCULUS I
    (793, 5069, 2, 3),        -- GE ELECTIVE: HIST B111 HIST AM FROM DISCOVERY TO 1865
    (793, 5836, 2, 1),        -- GE ELECTIVE: HIST B112 HIST US FROM 1865 TO PRESENT
    (793, 1954, 2, 1);        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

/* UP COMING CLASS - SECOND YEAR */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (793, 7084, 1),           -- MATH B142 CALCULUS II
    (793, 9483, 1),           -- PHYS B211 ESSENTIALS OF PHYSICS I
    (793, 9515, 1),           -- PHYS B211L ESSENTIALS OF PHYSICS I LAB
    (793, 2710, 1),           -- GE ELECTIVE: ANTH B102 UNDERSTAND OTHER CULTURES
    (793, 4153, 1);           -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I


-- STUDENT 794 (MATH SECOND YEAR)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2025 */
    (794, 1172, 2, 3),        -- ENGL B101 COMPOSITION & RHETORIC
    (794, 5992, 2, 1),        -- MATH B115 PRECALCULUS MATHEMATICS
    (794, 2947, 2, 1),        -- CSCI B102 INTRODUCTION TO HTML & CSS
    (794, 1700, 2, 1),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (794, 6674, 2, 1),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2026 */
    (794, 3397, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (794, 7017, 2, 2),        -- MATH B141 CALCULUS I
    (794, 5069, 2, 2),        -- GE ELECTIVE: HIST B111 HIST AM FROM DISCOVERY TO 1865
    (794, 5836, 2, 2),        -- GE ELECTIVE: HIST B112 HIST US FROM 1865 TO PRESENT
    (794, 1954, 2, 2);        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

/* UP COMING CLASS - SECOND YEAR */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (794, 7084, 1),           -- MATH B142 CALCULUS II
    (794, 9483, 1),           -- PHYS B211 ESSENTIALS OF PHYSICS I
    (794, 9515, 1),           -- PHYS B211L ESSENTIALS OF PHYSICS I LAB
    (794, 2710, 1),           -- GE ELECTIVE: ANTH B102 UNDERSTAND OTHER CULTURES
    (794, 4153, 1);           -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I


/* ==================================================================
   MATH THIRD YEAR STUDENTS (795-804)
   Completed Fall 2024 - Spring 2026 with grades.
   Enrolled (status 1) in third-year classes, Fall 2026.
   ================================================================== */

-- STUDENT 795 (MATH THIRD YEAR)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2024 */
    (795, 1124, 2, 2),        -- ENGL B101 COMPOSITION & RHETORIC
    (795, 5983, 2, 2),        -- MATH B115 PRECALCULUS MATHEMATICS
    (795, 2945, 2, 2),        -- CSCI B102 INTRODUCTION TO HTML & CSS
    (795, 1693, 2, 3),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (795, 6659, 2, 1),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2025 */
    (795, 3359, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (795, 7013, 2, 1),        -- MATH B141 CALCULUS I
    (795, 7496, 2, 1),        -- MATH B174 DISCRETE MATH FOR COMPUTER SCI
    (795, 5068, 2, 1),        -- GE ELECTIVE: HIST B111 HIST AM FROM DISCOVERY TO 1865
    (795, 5832, 2, 2),        -- GE ELECTIVE: HIST B112 HIST US FROM 1865 TO PRESENT

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2025 */
    (795, 7080, 2, 2),        -- MATH B142 CALCULUS II
    (795, 9481, 2, 2),        -- PHYS B211 ESSENTIALS OF PHYSICS I
    (795, 9513, 2, 2),        -- PHYS B211L ESSENTIALS OF PHYSICS I LAB
    (795, 12591, 2, 3),       -- MATH B300 INTRODUCTION TO PROOF
    (795, 1901, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

    /* SPRING 2026 */
    (795, 10841, 2, 1),       -- MATH B240 CALCULUS III
    (795, 10922, 2, 1),       -- MATH B242 ELEMENTARY DIFFERENTIAL EQUATN
    (795, 15312, 2, 1),       -- MATH B331 FOUNDATIONS OF GEOMETRY
    (795, 2753, 2, 1),        -- GE ELECTIVE: ANTH B102 UNDERSTAND OTHER CULTURES
    (795, 4178, 2, 2);        -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I

/* UP COMING CLASS - THIRD YEAR */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (795, 15794, 1),          -- STAT B340 INTRO TO PROBABILITY AND STATS
    (795, 18439, 1),          -- MATH B401 HISTORY OF MATHEMATICS
    (795, 18783, 1),          -- MATH B410 ABSTRACT ALGEBRA I
    (795, 2171, 1),           -- GE ELECTIVE: SPAN B101 BEGINNING SPANISH I
    (795, 3666, 1);           -- GE ELECTIVE: SPAN B102 BEGINNING SPANISH II


-- STUDENT 796 (MATH THIRD YEAR)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2024 */
    (796, 1124, 2, 1),        -- ENGL B101 COMPOSITION & RHETORIC
    (796, 5983, 2, 1),        -- MATH B115 PRECALCULUS MATHEMATICS
    (796, 2945, 2, 2),        -- CSCI B102 INTRODUCTION TO HTML & CSS
    (796, 1693, 2, 2),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (796, 6659, 2, 2),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2025 */
    (796, 3359, 2, 2),        -- ENGL B102 COMPOSITION AND LITERATURE
    (796, 7013, 2, 3),        -- MATH B141 CALCULUS I
    (796, 7496, 2, 1),        -- MATH B174 DISCRETE MATH FOR COMPUTER SCI
    (796, 5068, 2, 1),        -- GE ELECTIVE: HIST B111 HIST AM FROM DISCOVERY TO 1865
    (796, 5832, 2, 1),        -- GE ELECTIVE: HIST B112 HIST US FROM 1865 TO PRESENT

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2025 */
    (796, 7080, 2, 1),        -- MATH B142 CALCULUS II
    (796, 9481, 2, 1),        -- PHYS B211 ESSENTIALS OF PHYSICS I
    (796, 9513, 2, 2),        -- PHYS B211L ESSENTIALS OF PHYSICS I LAB
    (796, 12591, 2, 2),       -- MATH B300 INTRODUCTION TO PROOF
    (796, 1901, 2, 2),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

    /* SPRING 2026 */
    (796, 10841, 2, 2),       -- MATH B240 CALCULUS III
    (796, 10922, 2, 3),       -- MATH B242 ELEMENTARY DIFFERENTIAL EQUATN
    (796, 15312, 2, 1),       -- MATH B331 FOUNDATIONS OF GEOMETRY
    (796, 2753, 2, 1),        -- GE ELECTIVE: ANTH B102 UNDERSTAND OTHER CULTURES
    (796, 4178, 2, 1);        -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I

/* UP COMING CLASS - THIRD YEAR */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (796, 15794, 1),          -- STAT B340 INTRO TO PROBABILITY AND STATS
    (796, 18439, 1),          -- MATH B401 HISTORY OF MATHEMATICS
    (796, 18783, 1),          -- MATH B410 ABSTRACT ALGEBRA I
    (796, 2171, 1),           -- GE ELECTIVE: SPAN B101 BEGINNING SPANISH I
    (796, 3666, 1);           -- GE ELECTIVE: SPAN B102 BEGINNING SPANISH II


-- STUDENT 797 (MATH THIRD YEAR)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2024 */
    (797, 1124, 2, 1),        -- ENGL B101 COMPOSITION & RHETORIC
    (797, 5983, 2, 1),        -- MATH B115 PRECALCULUS MATHEMATICS
    (797, 2945, 2, 1),        -- CSCI B102 INTRODUCTION TO HTML & CSS
    (797, 1693, 2, 1),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (797, 6659, 2, 1),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2025 */
    (797, 3359, 2, 2),        -- ENGL B102 COMPOSITION AND LITERATURE
    (797, 7013, 2, 2),        -- MATH B141 CALCULUS I
    (797, 7496, 2, 2),        -- MATH B174 DISCRETE MATH FOR COMPUTER SCI
    (797, 5068, 2, 2),        -- GE ELECTIVE: HIST B111 HIST AM FROM DISCOVERY TO 1865
    (797, 5832, 2, 3),        -- GE ELECTIVE: HIST B112 HIST US FROM 1865 TO PRESENT

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2025 */
    (797, 7080, 2, 1),        -- MATH B142 CALCULUS II
    (797, 9481, 2, 1),        -- PHYS B211 ESSENTIALS OF PHYSICS I
    (797, 9513, 2, 1),        -- PHYS B211L ESSENTIALS OF PHYSICS I LAB
    (797, 12591, 2, 1),       -- MATH B300 INTRODUCTION TO PROOF
    (797, 1901, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

    /* SPRING 2026 */
    (797, 10841, 2, 2),       -- MATH B240 CALCULUS III
    (797, 10922, 2, 2),       -- MATH B242 ELEMENTARY DIFFERENTIAL EQUATN
    (797, 15312, 2, 2),       -- MATH B331 FOUNDATIONS OF GEOMETRY
    (797, 2753, 2, 2),        -- GE ELECTIVE: ANTH B102 UNDERSTAND OTHER CULTURES
    (797, 4178, 2, 3);        -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I

/* UP COMING CLASS - THIRD YEAR */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (797, 15794, 1),          -- STAT B340 INTRO TO PROBABILITY AND STATS
    (797, 18439, 1),          -- MATH B401 HISTORY OF MATHEMATICS
    (797, 18783, 1),          -- MATH B410 ABSTRACT ALGEBRA I
    (797, 2171, 1),           -- GE ELECTIVE: SPAN B101 BEGINNING SPANISH I
    (797, 3666, 1);           -- GE ELECTIVE: SPAN B102 BEGINNING SPANISH II


-- STUDENT 798 (MATH THIRD YEAR)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2024 */
    (798, 1124, 2, 2),        -- ENGL B101 COMPOSITION & RHETORIC
    (798, 5983, 2, 2),        -- MATH B115 PRECALCULUS MATHEMATICS
    (798, 2945, 2, 3),        -- CSCI B102 INTRODUCTION TO HTML & CSS
    (798, 1693, 2, 1),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (798, 6659, 2, 1),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2025 */
    (798, 3359, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (798, 7013, 2, 1),        -- MATH B141 CALCULUS I
    (798, 7496, 2, 1),        -- MATH B174 DISCRETE MATH FOR COMPUTER SCI
    (798, 5068, 2, 2),        -- GE ELECTIVE: HIST B111 HIST AM FROM DISCOVERY TO 1865
    (798, 5832, 2, 2),        -- GE ELECTIVE: HIST B112 HIST US FROM 1865 TO PRESENT

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2025 */
    (798, 7080, 2, 2),        -- MATH B142 CALCULUS II
    (798, 9481, 2, 2),        -- PHYS B211 ESSENTIALS OF PHYSICS I
    (798, 9513, 2, 3),        -- PHYS B211L ESSENTIALS OF PHYSICS I LAB
    (798, 12591, 2, 1),       -- MATH B300 INTRODUCTION TO PROOF
    (798, 1901, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

    /* SPRING 2026 */
    (798, 10841, 2, 1),       -- MATH B240 CALCULUS III
    (798, 10922, 2, 1),       -- MATH B242 ELEMENTARY DIFFERENTIAL EQUATN
    (798, 15312, 2, 1),       -- MATH B331 FOUNDATIONS OF GEOMETRY
    (798, 2753, 2, 2),        -- GE ELECTIVE: ANTH B102 UNDERSTAND OTHER CULTURES
    (798, 4178, 2, 2);        -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I

/* UP COMING CLASS - THIRD YEAR */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (798, 15794, 1),          -- STAT B340 INTRO TO PROBABILITY AND STATS
    (798, 18439, 1),          -- MATH B401 HISTORY OF MATHEMATICS
    (798, 18783, 1),          -- MATH B410 ABSTRACT ALGEBRA I
    (798, 2171, 1),           -- GE ELECTIVE: SPAN B101 BEGINNING SPANISH I
    (798, 3666, 1);           -- GE ELECTIVE: SPAN B102 BEGINNING SPANISH II


-- STUDENT 799 (MATH THIRD YEAR)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2024 */
    (799, 1124, 2, 1),        -- ENGL B101 COMPOSITION & RHETORIC
    (799, 5983, 2, 2),        -- MATH B115 PRECALCULUS MATHEMATICS
    (799, 2945, 2, 2),        -- CSCI B102 INTRODUCTION TO HTML & CSS
    (799, 1693, 2, 2),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (799, 6659, 2, 2),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2025 */
    (799, 3359, 2, 3),        -- ENGL B102 COMPOSITION AND LITERATURE
    (799, 7013, 2, 1),        -- MATH B141 CALCULUS I
    (799, 7496, 2, 1),        -- MATH B174 DISCRETE MATH FOR COMPUTER SCI
    (799, 5068, 2, 1),        -- GE ELECTIVE: HIST B111 HIST AM FROM DISCOVERY TO 1865
    (799, 5832, 2, 1),        -- GE ELECTIVE: HIST B112 HIST US FROM 1865 TO PRESENT

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2025 */
    (799, 7080, 2, 1),        -- MATH B142 CALCULUS II
    (799, 9481, 2, 2),        -- PHYS B211 ESSENTIALS OF PHYSICS I
    (799, 9513, 2, 2),        -- PHYS B211L ESSENTIALS OF PHYSICS I LAB
    (799, 12591, 2, 2),       -- MATH B300 INTRODUCTION TO PROOF
    (799, 1901, 2, 2),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

    /* SPRING 2026 */
    (799, 10841, 2, 3),       -- MATH B240 CALCULUS III
    (799, 10922, 2, 1),       -- MATH B242 ELEMENTARY DIFFERENTIAL EQUATN
    (799, 15312, 2, 1),       -- MATH B331 FOUNDATIONS OF GEOMETRY
    (799, 2753, 2, 1),        -- GE ELECTIVE: ANTH B102 UNDERSTAND OTHER CULTURES
    (799, 4178, 2, 1);        -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I

/* UP COMING CLASS - THIRD YEAR */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (799, 15794, 1),          -- STAT B340 INTRO TO PROBABILITY AND STATS
    (799, 18439, 1),          -- MATH B401 HISTORY OF MATHEMATICS
    (799, 18783, 1),          -- MATH B410 ABSTRACT ALGEBRA I
    (799, 2171, 1),           -- GE ELECTIVE: SPAN B101 BEGINNING SPANISH I
    (799, 3666, 1);           -- GE ELECTIVE: SPAN B102 BEGINNING SPANISH II


-- STUDENT 800 (MATH THIRD YEAR)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2024 */
    (800, 1124, 2, 1),        -- ENGL B101 COMPOSITION & RHETORIC
    (800, 5983, 2, 1),        -- MATH B115 PRECALCULUS MATHEMATICS
    (800, 2945, 2, 1),        -- CSCI B102 INTRODUCTION TO HTML & CSS
    (800, 1693, 2, 1),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (800, 6659, 2, 2),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2025 */
    (800, 3359, 2, 2),        -- ENGL B102 COMPOSITION AND LITERATURE
    (800, 7013, 2, 2),        -- MATH B141 CALCULUS I
    (800, 7496, 2, 2),        -- MATH B174 DISCRETE MATH FOR COMPUTER SCI
    (800, 5068, 2, 3),        -- GE ELECTIVE: HIST B111 HIST AM FROM DISCOVERY TO 1865
    (800, 5832, 2, 1),        -- GE ELECTIVE: HIST B112 HIST US FROM 1865 TO PRESENT

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2025 */
    (800, 7080, 2, 1),        -- MATH B142 CALCULUS II
    (800, 9481, 2, 1),        -- PHYS B211 ESSENTIALS OF PHYSICS I
    (800, 9513, 2, 1),        -- PHYS B211L ESSENTIALS OF PHYSICS I LAB
    (800, 12591, 2, 1),       -- MATH B300 INTRODUCTION TO PROOF
    (800, 1901, 2, 2),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

    /* SPRING 2026 */
    (800, 10841, 2, 2),       -- MATH B240 CALCULUS III
    (800, 10922, 2, 2),       -- MATH B242 ELEMENTARY DIFFERENTIAL EQUATN
    (800, 15312, 2, 2),       -- MATH B331 FOUNDATIONS OF GEOMETRY
    (800, 2753, 2, 3),        -- GE ELECTIVE: ANTH B102 UNDERSTAND OTHER CULTURES
    (800, 4178, 2, 1);        -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I

/* UP COMING CLASS - THIRD YEAR */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (800, 15794, 1),          -- STAT B340 INTRO TO PROBABILITY AND STATS
    (800, 18439, 1),          -- MATH B401 HISTORY OF MATHEMATICS
    (800, 18783, 1),          -- MATH B410 ABSTRACT ALGEBRA I
    (800, 2171, 1),           -- GE ELECTIVE: SPAN B101 BEGINNING SPANISH I
    (800, 3666, 1);           -- GE ELECTIVE: SPAN B102 BEGINNING SPANISH II


-- STUDENT 801 (MATH THIRD YEAR)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2024 */
    (801, 1124, 2, 2),        -- ENGL B101 COMPOSITION & RHETORIC
    (801, 5983, 2, 3),        -- MATH B115 PRECALCULUS MATHEMATICS
    (801, 2945, 2, 1),        -- CSCI B102 INTRODUCTION TO HTML & CSS
    (801, 1693, 2, 1),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (801, 6659, 2, 1),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2025 */
    (801, 3359, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (801, 7013, 2, 1),        -- MATH B141 CALCULUS I
    (801, 7496, 2, 2),        -- MATH B174 DISCRETE MATH FOR COMPUTER SCI
    (801, 5068, 2, 2),        -- GE ELECTIVE: HIST B111 HIST AM FROM DISCOVERY TO 1865
    (801, 5832, 2, 2),        -- GE ELECTIVE: HIST B112 HIST US FROM 1865 TO PRESENT

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2025 */
    (801, 7080, 2, 2),        -- MATH B142 CALCULUS II
    (801, 9481, 2, 3),        -- PHYS B211 ESSENTIALS OF PHYSICS I
    (801, 9513, 2, 1),        -- PHYS B211L ESSENTIALS OF PHYSICS I LAB
    (801, 12591, 2, 1),       -- MATH B300 INTRODUCTION TO PROOF
    (801, 1901, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

    /* SPRING 2026 */
    (801, 10841, 2, 1),       -- MATH B240 CALCULUS III
    (801, 10922, 2, 1),       -- MATH B242 ELEMENTARY DIFFERENTIAL EQUATN
    (801, 15312, 2, 2),       -- MATH B331 FOUNDATIONS OF GEOMETRY
    (801, 2753, 2, 2),        -- GE ELECTIVE: ANTH B102 UNDERSTAND OTHER CULTURES
    (801, 4178, 2, 2);        -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I

/* UP COMING CLASS - THIRD YEAR */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (801, 15794, 1),          -- STAT B340 INTRO TO PROBABILITY AND STATS
    (801, 18439, 1),          -- MATH B401 HISTORY OF MATHEMATICS
    (801, 18783, 1),          -- MATH B410 ABSTRACT ALGEBRA I
    (801, 2171, 1),           -- GE ELECTIVE: SPAN B101 BEGINNING SPANISH I
    (801, 3666, 1);           -- GE ELECTIVE: SPAN B102 BEGINNING SPANISH II


-- STUDENT 802 (MATH THIRD YEAR)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2024 */
    (802, 1124, 2, 2),        -- ENGL B101 COMPOSITION & RHETORIC
    (802, 5983, 2, 2),        -- MATH B115 PRECALCULUS MATHEMATICS
    (802, 2945, 2, 2),        -- CSCI B102 INTRODUCTION TO HTML & CSS
    (802, 1693, 2, 2),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (802, 6659, 2, 3),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2025 */
    (802, 3359, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (802, 7013, 2, 1),        -- MATH B141 CALCULUS I
    (802, 7496, 2, 1),        -- MATH B174 DISCRETE MATH FOR COMPUTER SCI
    (802, 5068, 2, 1),        -- GE ELECTIVE: HIST B111 HIST AM FROM DISCOVERY TO 1865
    (802, 5832, 2, 1),        -- GE ELECTIVE: HIST B112 HIST US FROM 1865 TO PRESENT

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2025 */
    (802, 7080, 2, 2),        -- MATH B142 CALCULUS II
    (802, 9481, 2, 2),        -- PHYS B211 ESSENTIALS OF PHYSICS I
    (802, 9513, 2, 2),        -- PHYS B211L ESSENTIALS OF PHYSICS I LAB
    (802, 12591, 2, 2),       -- MATH B300 INTRODUCTION TO PROOF
    (802, 1901, 2, 3),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

    /* SPRING 2026 */
    (802, 10841, 2, 1),       -- MATH B240 CALCULUS III
    (802, 10922, 2, 1),       -- MATH B242 ELEMENTARY DIFFERENTIAL EQUATN
    (802, 15312, 2, 1),       -- MATH B331 FOUNDATIONS OF GEOMETRY
    (802, 2753, 2, 1),        -- GE ELECTIVE: ANTH B102 UNDERSTAND OTHER CULTURES
    (802, 4178, 2, 1);        -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I

/* UP COMING CLASS - THIRD YEAR */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (802, 15794, 1),          -- STAT B340 INTRO TO PROBABILITY AND STATS
    (802, 18439, 1),          -- MATH B401 HISTORY OF MATHEMATICS
    (802, 18783, 1),          -- MATH B410 ABSTRACT ALGEBRA I
    (802, 2171, 1),           -- GE ELECTIVE: SPAN B101 BEGINNING SPANISH I
    (802, 3666, 1);           -- GE ELECTIVE: SPAN B102 BEGINNING SPANISH II


-- STUDENT 803 (MATH THIRD YEAR)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2024 */
    (803, 1124, 2, 1),        -- ENGL B101 COMPOSITION & RHETORIC
    (803, 5983, 2, 1),        -- MATH B115 PRECALCULUS MATHEMATICS
    (803, 2945, 2, 1),        -- CSCI B102 INTRODUCTION TO HTML & CSS
    (803, 1693, 2, 2),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (803, 6659, 2, 2),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2025 */
    (803, 3359, 2, 2),        -- ENGL B102 COMPOSITION AND LITERATURE
    (803, 7013, 2, 2),        -- MATH B141 CALCULUS I
    (803, 7496, 2, 3),        -- MATH B174 DISCRETE MATH FOR COMPUTER SCI
    (803, 5068, 2, 1),        -- GE ELECTIVE: HIST B111 HIST AM FROM DISCOVERY TO 1865
    (803, 5832, 2, 1),        -- GE ELECTIVE: HIST B112 HIST US FROM 1865 TO PRESENT

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2025 */
    (803, 7080, 2, 1),        -- MATH B142 CALCULUS II
    (803, 9481, 2, 1),        -- PHYS B211 ESSENTIALS OF PHYSICS I
    (803, 9513, 2, 1),        -- PHYS B211L ESSENTIALS OF PHYSICS I LAB
    (803, 12591, 2, 2),       -- MATH B300 INTRODUCTION TO PROOF
    (803, 1901, 2, 2),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

    /* SPRING 2026 */
    (803, 10841, 2, 2),       -- MATH B240 CALCULUS III
    (803, 10922, 2, 2),       -- MATH B242 ELEMENTARY DIFFERENTIAL EQUATN
    (803, 15312, 2, 3),       -- MATH B331 FOUNDATIONS OF GEOMETRY
    (803, 2753, 2, 1),        -- GE ELECTIVE: ANTH B102 UNDERSTAND OTHER CULTURES
    (803, 4178, 2, 1);        -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I

/* UP COMING CLASS - THIRD YEAR */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (803, 15794, 1),          -- STAT B340 INTRO TO PROBABILITY AND STATS
    (803, 18439, 1),          -- MATH B401 HISTORY OF MATHEMATICS
    (803, 18783, 1),          -- MATH B410 ABSTRACT ALGEBRA I
    (803, 2171, 1),           -- GE ELECTIVE: SPAN B101 BEGINNING SPANISH I
    (803, 3666, 1);           -- GE ELECTIVE: SPAN B102 BEGINNING SPANISH II


-- STUDENT 804 (MATH THIRD YEAR)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2024 */
    (804, 1124, 2, 3),        -- ENGL B101 COMPOSITION & RHETORIC
    (804, 5983, 2, 1),        -- MATH B115 PRECALCULUS MATHEMATICS
    (804, 2945, 2, 1),        -- CSCI B102 INTRODUCTION TO HTML & CSS
    (804, 1693, 2, 1),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (804, 6659, 2, 1),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2025 */
    (804, 3359, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (804, 7013, 2, 2),        -- MATH B141 CALCULUS I
    (804, 7496, 2, 2),        -- MATH B174 DISCRETE MATH FOR COMPUTER SCI
    (804, 5068, 2, 2),        -- GE ELECTIVE: HIST B111 HIST AM FROM DISCOVERY TO 1865
    (804, 5832, 2, 2),        -- GE ELECTIVE: HIST B112 HIST US FROM 1865 TO PRESENT

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2025 */
    (804, 7080, 2, 3),        -- MATH B142 CALCULUS II
    (804, 9481, 2, 1),        -- PHYS B211 ESSENTIALS OF PHYSICS I
    (804, 9513, 2, 1),        -- PHYS B211L ESSENTIALS OF PHYSICS I LAB
    (804, 12591, 2, 1),       -- MATH B300 INTRODUCTION TO PROOF
    (804, 1901, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

    /* SPRING 2026 */
    (804, 10841, 2, 1),       -- MATH B240 CALCULUS III
    (804, 10922, 2, 2),       -- MATH B242 ELEMENTARY DIFFERENTIAL EQUATN
    (804, 15312, 2, 2),       -- MATH B331 FOUNDATIONS OF GEOMETRY
    (804, 2753, 2, 2),        -- GE ELECTIVE: ANTH B102 UNDERSTAND OTHER CULTURES
    (804, 4178, 2, 2);        -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I

/* UP COMING CLASS - THIRD YEAR */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (804, 15794, 1),          -- STAT B340 INTRO TO PROBABILITY AND STATS
    (804, 18439, 1),          -- MATH B401 HISTORY OF MATHEMATICS
    (804, 18783, 1),          -- MATH B410 ABSTRACT ALGEBRA I
    (804, 2171, 1),           -- GE ELECTIVE: SPAN B101 BEGINNING SPANISH I
    (804, 3666, 1);           -- GE ELECTIVE: SPAN B102 BEGINNING SPANISH II


/* ==================================================================
   MATH FOURTH YEAR STUDENTS (805-814)
   Completed Fall 2023 - Spring 2026 with grades.
   Enrolled (status 1) in senior classes, Fall 2026.
   ================================================================== */

-- STUDENT 805 (MATH FOURTH YEAR)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2023 */
    (805, 1081, 2, 2),        -- ENGL B101 COMPOSITION & RHETORIC
    (805, 5976, 2, 2),        -- MATH B115 PRECALCULUS MATHEMATICS
    (805, 2943, 2, 2),        -- CSCI B102 INTRODUCTION TO HTML & CSS
    (805, 1685, 2, 3),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (805, 6645, 2, 1),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2024 */
    (805, 3328, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (805, 7009, 2, 1),        -- MATH B141 CALCULUS I
    (805, 5828, 2, 1),        -- GE ELECTIVE: HIST B112 HIST US FROM 1865 TO PRESENT
    (805, 1948, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY
    (805, 2747, 2, 2),        -- GE ELECTIVE: ANTH B102 UNDERSTAND OTHER CULTURES

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2024 */
    (805, 7076, 2, 2),        -- MATH B142 CALCULUS II
    (805, 9479, 2, 2),        -- PHYS B211 ESSENTIALS OF PHYSICS I
    (805, 9511, 2, 2),        -- PHYS B211L ESSENTIALS OF PHYSICS I LAB
    (805, 5020, 2, 3),        -- GE ELECTIVE: HIST B111 HIST AM FROM DISCOVERY TO 1865
    (805, 4145, 2, 1),        -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I

    /* SPRING 2025 */
    (805, 7496, 2, 1),        -- MATH B174 DISCRETE MATH FOR COMPUTER SCI (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (805, 10839, 2, 1),       -- MATH B240 CALCULUS III
    (805, 2256, 2, 1),        -- GE ELECTIVE: SPAN B101 BEGINNING SPANISH I
    (805, 3856, 2, 1),        -- GE ELECTIVE: SPAN B102 BEGINNING SPANISH II
    (805, 8255, 2, 2),        -- GE ELECTIVE: POLI B201 AMERICAN NATIONAL GOVERNMENT

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2025 */
    (805, 12591, 2, 2),       -- MATH B300 INTRODUCTION TO PROOF (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (805, 15793, 2, 2),       -- STAT B340 INTRO TO PROBABILITY AND STATS
    (805, 9897, 2, 2),        -- GE ELECTIVE: ECON B221 MICROECONOMICS
    (805, 10049, 2, 3),       -- GE ELECTIVE: ECON B222 MACROECONOMICS
    (805, 7907, 2, 1),        -- GE ELECTIVE: AFAM B201 INTRO AFRICAN-AMER STUDIES I

    /* SPRING 2026 */
    (805, 10922, 2, 1),       -- MATH B242 ELEMENTARY DIFFERENTIAL EQUATN (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (805, 15312, 2, 1),       -- MATH B331 FOUNDATIONS OF GEOMETRY (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (805, 7216, 2, 1),        -- FREE ELECTIVE: CSCI B146 OBJECT-ORIENTED PROGRAMMING II
    (805, 4681, 2, 1),        -- GE ELECTIVE: MUSC B110 INTRODUCTION TO MUSIC
    (805, 11671, 2, 2);       -- FREE ELECTIVE: ENGL B262 INTRO TO TECHNICAL WRITING

/* UP COMING CLASS - SENIOR YEAR */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (805, 18439, 1),          -- MATH B401 HISTORY OF MATHEMATICS (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (805, 18783, 1),          -- MATH B410 ABSTRACT ALGEBRA I (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (805, 22440, 1),          -- MATH 300/400 ELECTIVE: MATH B498 SELECTED TOPICS IN MATHEMATICS
    (805, 7164, 1),           -- FREE ELECTIVE: CSCI B145 OBJECT-ORIENTED PROGRAMMING I
    (805, 6258, 1);           -- FREE ELECTIVE: GEOG B121 WORLD REGIONAL GEOGRAPHY


-- STUDENT 806 (MATH FOURTH YEAR)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2023 */
    (806, 1081, 2, 1),        -- ENGL B101 COMPOSITION & RHETORIC
    (806, 5976, 2, 1),        -- MATH B115 PRECALCULUS MATHEMATICS
    (806, 2943, 2, 2),        -- CSCI B102 INTRODUCTION TO HTML & CSS
    (806, 1685, 2, 2),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (806, 6645, 2, 2),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2024 */
    (806, 3328, 2, 2),        -- ENGL B102 COMPOSITION AND LITERATURE
    (806, 7009, 2, 3),        -- MATH B141 CALCULUS I
    (806, 5828, 2, 1),        -- GE ELECTIVE: HIST B112 HIST US FROM 1865 TO PRESENT
    (806, 1948, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY
    (806, 2747, 2, 1),        -- GE ELECTIVE: ANTH B102 UNDERSTAND OTHER CULTURES

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2024 */
    (806, 7076, 2, 1),        -- MATH B142 CALCULUS II
    (806, 9479, 2, 1),        -- PHYS B211 ESSENTIALS OF PHYSICS I
    (806, 9511, 2, 2),        -- PHYS B211L ESSENTIALS OF PHYSICS I LAB
    (806, 5020, 2, 2),        -- GE ELECTIVE: HIST B111 HIST AM FROM DISCOVERY TO 1865
    (806, 4145, 2, 2),        -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I

    /* SPRING 2025 */
    (806, 7496, 2, 2),        -- MATH B174 DISCRETE MATH FOR COMPUTER SCI (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (806, 10839, 2, 3),       -- MATH B240 CALCULUS III
    (806, 2256, 2, 1),        -- GE ELECTIVE: SPAN B101 BEGINNING SPANISH I
    (806, 3856, 2, 1),        -- GE ELECTIVE: SPAN B102 BEGINNING SPANISH II
    (806, 8255, 2, 1),        -- GE ELECTIVE: POLI B201 AMERICAN NATIONAL GOVERNMENT

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2025 */
    (806, 12591, 2, 1),       -- MATH B300 INTRODUCTION TO PROOF (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (806, 15793, 2, 1),       -- STAT B340 INTRO TO PROBABILITY AND STATS
    (806, 9897, 2, 2),        -- GE ELECTIVE: ECON B221 MICROECONOMICS
    (806, 10049, 2, 2),       -- GE ELECTIVE: ECON B222 MACROECONOMICS
    (806, 7907, 2, 2),        -- GE ELECTIVE: AFAM B201 INTRO AFRICAN-AMER STUDIES I

    /* SPRING 2026 */
    (806, 10922, 2, 2),       -- MATH B242 ELEMENTARY DIFFERENTIAL EQUATN (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (806, 15312, 2, 3),       -- MATH B331 FOUNDATIONS OF GEOMETRY (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (806, 7216, 2, 1),        -- FREE ELECTIVE: CSCI B146 OBJECT-ORIENTED PROGRAMMING II
    (806, 4681, 2, 1),        -- GE ELECTIVE: MUSC B110 INTRODUCTION TO MUSIC
    (806, 11671, 2, 1);       -- FREE ELECTIVE: ENGL B262 INTRO TO TECHNICAL WRITING

/* UP COMING CLASS - SENIOR YEAR */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (806, 18439, 1),          -- MATH B401 HISTORY OF MATHEMATICS (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (806, 18783, 1),          -- MATH B410 ABSTRACT ALGEBRA I (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (806, 22440, 1),          -- MATH 300/400 ELECTIVE: MATH B498 SELECTED TOPICS IN MATHEMATICS
    (806, 7164, 1),           -- FREE ELECTIVE: CSCI B145 OBJECT-ORIENTED PROGRAMMING I
    (806, 6258, 1);           -- FREE ELECTIVE: GEOG B121 WORLD REGIONAL GEOGRAPHY


-- STUDENT 807 (MATH FOURTH YEAR)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2023 */
    (807, 1081, 2, 1),        -- ENGL B101 COMPOSITION & RHETORIC
    (807, 5976, 2, 1),        -- MATH B115 PRECALCULUS MATHEMATICS
    (807, 2943, 2, 1),        -- CSCI B102 INTRODUCTION TO HTML & CSS
    (807, 1685, 2, 1),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (807, 6645, 2, 1),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2024 */
    (807, 3328, 2, 2),        -- ENGL B102 COMPOSITION AND LITERATURE
    (807, 7009, 2, 2),        -- MATH B141 CALCULUS I
    (807, 5828, 2, 2),        -- GE ELECTIVE: HIST B112 HIST US FROM 1865 TO PRESENT
    (807, 1948, 2, 2),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY
    (807, 2747, 2, 3),        -- GE ELECTIVE: ANTH B102 UNDERSTAND OTHER CULTURES

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2024 */
    (807, 7076, 2, 1),        -- MATH B142 CALCULUS II
    (807, 9479, 2, 1),        -- PHYS B211 ESSENTIALS OF PHYSICS I
    (807, 9511, 2, 1),        -- PHYS B211L ESSENTIALS OF PHYSICS I LAB
    (807, 5020, 2, 1),        -- GE ELECTIVE: HIST B111 HIST AM FROM DISCOVERY TO 1865
    (807, 4145, 2, 1),        -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I

    /* SPRING 2025 */
    (807, 7496, 2, 2),        -- MATH B174 DISCRETE MATH FOR COMPUTER SCI (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (807, 10839, 2, 2),       -- MATH B240 CALCULUS III
    (807, 2256, 2, 2),        -- GE ELECTIVE: SPAN B101 BEGINNING SPANISH I
    (807, 3856, 2, 2),        -- GE ELECTIVE: SPAN B102 BEGINNING SPANISH II
    (807, 8255, 2, 3),        -- GE ELECTIVE: POLI B201 AMERICAN NATIONAL GOVERNMENT

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2025 */
    (807, 12591, 2, 1),       -- MATH B300 INTRODUCTION TO PROOF (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (807, 15793, 2, 1),       -- STAT B340 INTRO TO PROBABILITY AND STATS
    (807, 9897, 2, 1),        -- GE ELECTIVE: ECON B221 MICROECONOMICS
    (807, 10049, 2, 1),       -- GE ELECTIVE: ECON B222 MACROECONOMICS
    (807, 7907, 2, 1),        -- GE ELECTIVE: AFAM B201 INTRO AFRICAN-AMER STUDIES I

    /* SPRING 2026 */
    (807, 10922, 2, 2),       -- MATH B242 ELEMENTARY DIFFERENTIAL EQUATN (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (807, 15312, 2, 2),       -- MATH B331 FOUNDATIONS OF GEOMETRY (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (807, 7216, 2, 2),        -- FREE ELECTIVE: CSCI B146 OBJECT-ORIENTED PROGRAMMING II
    (807, 4681, 2, 2),        -- GE ELECTIVE: MUSC B110 INTRODUCTION TO MUSIC
    (807, 11671, 2, 3);       -- FREE ELECTIVE: ENGL B262 INTRO TO TECHNICAL WRITING

/* UP COMING CLASS - SENIOR YEAR */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (807, 18439, 1),          -- MATH B401 HISTORY OF MATHEMATICS (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (807, 18783, 1),          -- MATH B410 ABSTRACT ALGEBRA I (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (807, 22440, 1),          -- MATH 300/400 ELECTIVE: MATH B498 SELECTED TOPICS IN MATHEMATICS
    (807, 7164, 1),           -- FREE ELECTIVE: CSCI B145 OBJECT-ORIENTED PROGRAMMING I
    (807, 6258, 1);           -- FREE ELECTIVE: GEOG B121 WORLD REGIONAL GEOGRAPHY


-- STUDENT 808 (MATH FOURTH YEAR)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2023 */
    (808, 1081, 2, 2),        -- ENGL B101 COMPOSITION & RHETORIC
    (808, 5976, 2, 2),        -- MATH B115 PRECALCULUS MATHEMATICS
    (808, 2943, 2, 3),        -- CSCI B102 INTRODUCTION TO HTML & CSS
    (808, 1685, 2, 1),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (808, 6645, 2, 1),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2024 */
    (808, 3328, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (808, 7009, 2, 1),        -- MATH B141 CALCULUS I
    (808, 5828, 2, 1),        -- GE ELECTIVE: HIST B112 HIST US FROM 1865 TO PRESENT
    (808, 1948, 2, 2),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY
    (808, 2747, 2, 2),        -- GE ELECTIVE: ANTH B102 UNDERSTAND OTHER CULTURES

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2024 */
    (808, 7076, 2, 2),        -- MATH B142 CALCULUS II
    (808, 9479, 2, 2),        -- PHYS B211 ESSENTIALS OF PHYSICS I
    (808, 9511, 2, 3),        -- PHYS B211L ESSENTIALS OF PHYSICS I LAB
    (808, 5020, 2, 1),        -- GE ELECTIVE: HIST B111 HIST AM FROM DISCOVERY TO 1865
    (808, 4145, 2, 1),        -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I

    /* SPRING 2025 */
    (808, 7496, 2, 1),        -- MATH B174 DISCRETE MATH FOR COMPUTER SCI (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (808, 10839, 2, 1),       -- MATH B240 CALCULUS III
    (808, 2256, 2, 1),        -- GE ELECTIVE: SPAN B101 BEGINNING SPANISH I
    (808, 3856, 2, 2),        -- GE ELECTIVE: SPAN B102 BEGINNING SPANISH II
    (808, 8255, 2, 2),        -- GE ELECTIVE: POLI B201 AMERICAN NATIONAL GOVERNMENT

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2025 */
    (808, 12591, 2, 2),       -- MATH B300 INTRODUCTION TO PROOF (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (808, 15793, 2, 2),       -- STAT B340 INTRO TO PROBABILITY AND STATS
    (808, 9897, 2, 3),        -- GE ELECTIVE: ECON B221 MICROECONOMICS
    (808, 10049, 2, 1),       -- GE ELECTIVE: ECON B222 MACROECONOMICS
    (808, 7907, 2, 1),        -- GE ELECTIVE: AFAM B201 INTRO AFRICAN-AMER STUDIES I

    /* SPRING 2026 */
    (808, 10922, 2, 1),       -- MATH B242 ELEMENTARY DIFFERENTIAL EQUATN (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (808, 15312, 2, 1),       -- MATH B331 FOUNDATIONS OF GEOMETRY (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (808, 7216, 2, 1),        -- FREE ELECTIVE: CSCI B146 OBJECT-ORIENTED PROGRAMMING II
    (808, 4681, 2, 2),        -- GE ELECTIVE: MUSC B110 INTRODUCTION TO MUSIC
    (808, 11671, 2, 2);       -- FREE ELECTIVE: ENGL B262 INTRO TO TECHNICAL WRITING

/* UP COMING CLASS - SENIOR YEAR */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (808, 18439, 1),          -- MATH B401 HISTORY OF MATHEMATICS (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (808, 18783, 1),          -- MATH B410 ABSTRACT ALGEBRA I (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (808, 22440, 1),          -- MATH 300/400 ELECTIVE: MATH B498 SELECTED TOPICS IN MATHEMATICS
    (808, 7164, 1),           -- FREE ELECTIVE: CSCI B145 OBJECT-ORIENTED PROGRAMMING I
    (808, 6258, 1);           -- FREE ELECTIVE: GEOG B121 WORLD REGIONAL GEOGRAPHY


-- STUDENT 809 (MATH FOURTH YEAR)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2023 */
    (809, 1081, 2, 1),        -- ENGL B101 COMPOSITION & RHETORIC
    (809, 5976, 2, 2),        -- MATH B115 PRECALCULUS MATHEMATICS
    (809, 2943, 2, 2),        -- CSCI B102 INTRODUCTION TO HTML & CSS
    (809, 1685, 2, 2),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (809, 6645, 2, 2),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2024 */
    (809, 3328, 2, 3),        -- ENGL B102 COMPOSITION AND LITERATURE
    (809, 7009, 2, 1),        -- MATH B141 CALCULUS I
    (809, 5828, 2, 1),        -- GE ELECTIVE: HIST B112 HIST US FROM 1865 TO PRESENT
    (809, 1948, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY
    (809, 2747, 2, 1),        -- GE ELECTIVE: ANTH B102 UNDERSTAND OTHER CULTURES

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2024 */
    (809, 7076, 2, 1),        -- MATH B142 CALCULUS II
    (809, 9479, 2, 2),        -- PHYS B211 ESSENTIALS OF PHYSICS I
    (809, 9511, 2, 2),        -- PHYS B211L ESSENTIALS OF PHYSICS I LAB
    (809, 5020, 2, 2),        -- GE ELECTIVE: HIST B111 HIST AM FROM DISCOVERY TO 1865
    (809, 4145, 2, 2),        -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I

    /* SPRING 2025 */
    (809, 7496, 2, 3),        -- MATH B174 DISCRETE MATH FOR COMPUTER SCI (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (809, 10839, 2, 1),       -- MATH B240 CALCULUS III
    (809, 2256, 2, 1),        -- GE ELECTIVE: SPAN B101 BEGINNING SPANISH I
    (809, 3856, 2, 1),        -- GE ELECTIVE: SPAN B102 BEGINNING SPANISH II
    (809, 8255, 2, 1),        -- GE ELECTIVE: POLI B201 AMERICAN NATIONAL GOVERNMENT

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2025 */
    (809, 12591, 2, 1),       -- MATH B300 INTRODUCTION TO PROOF (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (809, 15793, 2, 2),       -- STAT B340 INTRO TO PROBABILITY AND STATS
    (809, 9897, 2, 2),        -- GE ELECTIVE: ECON B221 MICROECONOMICS
    (809, 10049, 2, 2),       -- GE ELECTIVE: ECON B222 MACROECONOMICS
    (809, 7907, 2, 2),        -- GE ELECTIVE: AFAM B201 INTRO AFRICAN-AMER STUDIES I

    /* SPRING 2026 */
    (809, 10922, 2, 3),       -- MATH B242 ELEMENTARY DIFFERENTIAL EQUATN (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (809, 15312, 2, 1),       -- MATH B331 FOUNDATIONS OF GEOMETRY (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (809, 7216, 2, 1),        -- FREE ELECTIVE: CSCI B146 OBJECT-ORIENTED PROGRAMMING II
    (809, 4681, 2, 1),        -- GE ELECTIVE: MUSC B110 INTRODUCTION TO MUSIC
    (809, 11671, 2, 1);       -- FREE ELECTIVE: ENGL B262 INTRO TO TECHNICAL WRITING

/* UP COMING CLASS - SENIOR YEAR */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (809, 18439, 1),          -- MATH B401 HISTORY OF MATHEMATICS (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (809, 18783, 1),          -- MATH B410 ABSTRACT ALGEBRA I (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (809, 22440, 1),          -- MATH 300/400 ELECTIVE: MATH B498 SELECTED TOPICS IN MATHEMATICS
    (809, 7164, 1),           -- FREE ELECTIVE: CSCI B145 OBJECT-ORIENTED PROGRAMMING I
    (809, 6258, 1);           -- FREE ELECTIVE: GEOG B121 WORLD REGIONAL GEOGRAPHY


-- STUDENT 810 (MATH FOURTH YEAR)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2023 */
    (810, 1081, 2, 1),        -- ENGL B101 COMPOSITION & RHETORIC
    (810, 5976, 2, 1),        -- MATH B115 PRECALCULUS MATHEMATICS
    (810, 2943, 2, 1),        -- CSCI B102 INTRODUCTION TO HTML & CSS
    (810, 1685, 2, 1),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (810, 6645, 2, 2),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2024 */
    (810, 3328, 2, 2),        -- ENGL B102 COMPOSITION AND LITERATURE
    (810, 7009, 2, 2),        -- MATH B141 CALCULUS I
    (810, 5828, 2, 2),        -- GE ELECTIVE: HIST B112 HIST US FROM 1865 TO PRESENT
    (810, 1948, 2, 3),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY
    (810, 2747, 2, 1),        -- GE ELECTIVE: ANTH B102 UNDERSTAND OTHER CULTURES

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2024 */
    (810, 7076, 2, 1),        -- MATH B142 CALCULUS II
    (810, 9479, 2, 1),        -- PHYS B211 ESSENTIALS OF PHYSICS I
    (810, 9511, 2, 1),        -- PHYS B211L ESSENTIALS OF PHYSICS I LAB
    (810, 5020, 2, 1),        -- GE ELECTIVE: HIST B111 HIST AM FROM DISCOVERY TO 1865
    (810, 4145, 2, 2),        -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I

    /* SPRING 2025 */
    (810, 7496, 2, 2),        -- MATH B174 DISCRETE MATH FOR COMPUTER SCI (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (810, 10839, 2, 2),       -- MATH B240 CALCULUS III
    (810, 2256, 2, 2),        -- GE ELECTIVE: SPAN B101 BEGINNING SPANISH I
    (810, 3856, 2, 3),        -- GE ELECTIVE: SPAN B102 BEGINNING SPANISH II
    (810, 8255, 2, 1),        -- GE ELECTIVE: POLI B201 AMERICAN NATIONAL GOVERNMENT

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2025 */
    (810, 12591, 2, 1),       -- MATH B300 INTRODUCTION TO PROOF (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (810, 15793, 2, 1),       -- STAT B340 INTRO TO PROBABILITY AND STATS
    (810, 9897, 2, 1),        -- GE ELECTIVE: ECON B221 MICROECONOMICS
    (810, 10049, 2, 1),       -- GE ELECTIVE: ECON B222 MACROECONOMICS
    (810, 7907, 2, 2),        -- GE ELECTIVE: AFAM B201 INTRO AFRICAN-AMER STUDIES I

    /* SPRING 2026 */
    (810, 10922, 2, 2),       -- MATH B242 ELEMENTARY DIFFERENTIAL EQUATN (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (810, 15312, 2, 2),       -- MATH B331 FOUNDATIONS OF GEOMETRY (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (810, 7216, 2, 2),        -- FREE ELECTIVE: CSCI B146 OBJECT-ORIENTED PROGRAMMING II
    (810, 4681, 2, 3),        -- GE ELECTIVE: MUSC B110 INTRODUCTION TO MUSIC
    (810, 11671, 2, 1);       -- FREE ELECTIVE: ENGL B262 INTRO TO TECHNICAL WRITING

/* UP COMING CLASS - SENIOR YEAR */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (810, 18439, 1),          -- MATH B401 HISTORY OF MATHEMATICS (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (810, 18783, 1),          -- MATH B410 ABSTRACT ALGEBRA I (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (810, 22440, 1),          -- MATH 300/400 ELECTIVE: MATH B498 SELECTED TOPICS IN MATHEMATICS
    (810, 7164, 1),           -- FREE ELECTIVE: CSCI B145 OBJECT-ORIENTED PROGRAMMING I
    (810, 6258, 1);           -- FREE ELECTIVE: GEOG B121 WORLD REGIONAL GEOGRAPHY


-- STUDENT 811 (MATH FOURTH YEAR)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2023 */
    (811, 1081, 2, 2),        -- ENGL B101 COMPOSITION & RHETORIC
    (811, 5976, 2, 3),        -- MATH B115 PRECALCULUS MATHEMATICS
    (811, 2943, 2, 1),        -- CSCI B102 INTRODUCTION TO HTML & CSS
    (811, 1685, 2, 1),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (811, 6645, 2, 1),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2024 */
    (811, 3328, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (811, 7009, 2, 1),        -- MATH B141 CALCULUS I
    (811, 5828, 2, 2),        -- GE ELECTIVE: HIST B112 HIST US FROM 1865 TO PRESENT
    (811, 1948, 2, 2),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY
    (811, 2747, 2, 2),        -- GE ELECTIVE: ANTH B102 UNDERSTAND OTHER CULTURES

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2024 */
    (811, 7076, 2, 2),        -- MATH B142 CALCULUS II
    (811, 9479, 2, 3),        -- PHYS B211 ESSENTIALS OF PHYSICS I
    (811, 9511, 2, 1),        -- PHYS B211L ESSENTIALS OF PHYSICS I LAB
    (811, 5020, 2, 1),        -- GE ELECTIVE: HIST B111 HIST AM FROM DISCOVERY TO 1865
    (811, 4145, 2, 1),        -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I

    /* SPRING 2025 */
    (811, 7496, 2, 1),        -- MATH B174 DISCRETE MATH FOR COMPUTER SCI (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (811, 10839, 2, 1),       -- MATH B240 CALCULUS III
    (811, 2256, 2, 2),        -- GE ELECTIVE: SPAN B101 BEGINNING SPANISH I
    (811, 3856, 2, 2),        -- GE ELECTIVE: SPAN B102 BEGINNING SPANISH II
    (811, 8255, 2, 2),        -- GE ELECTIVE: POLI B201 AMERICAN NATIONAL GOVERNMENT

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2025 */
    (811, 12591, 2, 2),       -- MATH B300 INTRODUCTION TO PROOF (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (811, 15793, 2, 3),       -- STAT B340 INTRO TO PROBABILITY AND STATS
    (811, 9897, 2, 1),        -- GE ELECTIVE: ECON B221 MICROECONOMICS
    (811, 10049, 2, 1),       -- GE ELECTIVE: ECON B222 MACROECONOMICS
    (811, 7907, 2, 1),        -- GE ELECTIVE: AFAM B201 INTRO AFRICAN-AMER STUDIES I

    /* SPRING 2026 */
    (811, 10922, 2, 1),       -- MATH B242 ELEMENTARY DIFFERENTIAL EQUATN (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (811, 15312, 2, 1),       -- MATH B331 FOUNDATIONS OF GEOMETRY (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (811, 7216, 2, 2),        -- FREE ELECTIVE: CSCI B146 OBJECT-ORIENTED PROGRAMMING II
    (811, 4681, 2, 2),        -- GE ELECTIVE: MUSC B110 INTRODUCTION TO MUSIC
    (811, 11671, 2, 2);       -- FREE ELECTIVE: ENGL B262 INTRO TO TECHNICAL WRITING

/* UP COMING CLASS - SENIOR YEAR */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (811, 18439, 1),          -- MATH B401 HISTORY OF MATHEMATICS (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (811, 18783, 1),          -- MATH B410 ABSTRACT ALGEBRA I (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (811, 22440, 1),          -- MATH 300/400 ELECTIVE: MATH B498 SELECTED TOPICS IN MATHEMATICS
    (811, 7164, 1),           -- FREE ELECTIVE: CSCI B145 OBJECT-ORIENTED PROGRAMMING I
    (811, 6258, 1);           -- FREE ELECTIVE: GEOG B121 WORLD REGIONAL GEOGRAPHY


-- STUDENT 812 (MATH FOURTH YEAR)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2023 */
    (812, 1081, 2, 2),        -- ENGL B101 COMPOSITION & RHETORIC
    (812, 5976, 2, 2),        -- MATH B115 PRECALCULUS MATHEMATICS
    (812, 2943, 2, 2),        -- CSCI B102 INTRODUCTION TO HTML & CSS
    (812, 1685, 2, 2),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (812, 6645, 2, 3),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2024 */
    (812, 3328, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (812, 7009, 2, 1),        -- MATH B141 CALCULUS I
    (812, 5828, 2, 1),        -- GE ELECTIVE: HIST B112 HIST US FROM 1865 TO PRESENT
    (812, 1948, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY
    (812, 2747, 2, 1),        -- GE ELECTIVE: ANTH B102 UNDERSTAND OTHER CULTURES

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2024 */
    (812, 7076, 2, 2),        -- MATH B142 CALCULUS II
    (812, 9479, 2, 2),        -- PHYS B211 ESSENTIALS OF PHYSICS I
    (812, 9511, 2, 2),        -- PHYS B211L ESSENTIALS OF PHYSICS I LAB
    (812, 5020, 2, 2),        -- GE ELECTIVE: HIST B111 HIST AM FROM DISCOVERY TO 1865
    (812, 4145, 2, 3),        -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I

    /* SPRING 2025 */
    (812, 7496, 2, 1),        -- MATH B174 DISCRETE MATH FOR COMPUTER SCI (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (812, 10839, 2, 1),       -- MATH B240 CALCULUS III
    (812, 2256, 2, 1),        -- GE ELECTIVE: SPAN B101 BEGINNING SPANISH I
    (812, 3856, 2, 1),        -- GE ELECTIVE: SPAN B102 BEGINNING SPANISH II
    (812, 8255, 2, 1),        -- GE ELECTIVE: POLI B201 AMERICAN NATIONAL GOVERNMENT

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2025 */
    (812, 12591, 2, 2),       -- MATH B300 INTRODUCTION TO PROOF (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (812, 15793, 2, 2),       -- STAT B340 INTRO TO PROBABILITY AND STATS
    (812, 9897, 2, 2),        -- GE ELECTIVE: ECON B221 MICROECONOMICS
    (812, 10049, 2, 2),       -- GE ELECTIVE: ECON B222 MACROECONOMICS
    (812, 7907, 2, 3),        -- GE ELECTIVE: AFAM B201 INTRO AFRICAN-AMER STUDIES I

    /* SPRING 2026 */
    (812, 10922, 2, 1),       -- MATH B242 ELEMENTARY DIFFERENTIAL EQUATN (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (812, 15312, 2, 1),       -- MATH B331 FOUNDATIONS OF GEOMETRY (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (812, 7216, 2, 1),        -- FREE ELECTIVE: CSCI B146 OBJECT-ORIENTED PROGRAMMING II
    (812, 4681, 2, 1),        -- GE ELECTIVE: MUSC B110 INTRODUCTION TO MUSIC
    (812, 11671, 2, 1);       -- FREE ELECTIVE: ENGL B262 INTRO TO TECHNICAL WRITING

/* UP COMING CLASS - SENIOR YEAR */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (812, 18439, 1),          -- MATH B401 HISTORY OF MATHEMATICS (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (812, 18783, 1),          -- MATH B410 ABSTRACT ALGEBRA I (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (812, 22440, 1),          -- MATH 300/400 ELECTIVE: MATH B498 SELECTED TOPICS IN MATHEMATICS
    (812, 7164, 1),           -- FREE ELECTIVE: CSCI B145 OBJECT-ORIENTED PROGRAMMING I
    (812, 6258, 1);           -- FREE ELECTIVE: GEOG B121 WORLD REGIONAL GEOGRAPHY


-- STUDENT 813 (MATH FOURTH YEAR)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2023 */
    (813, 1081, 2, 1),        -- ENGL B101 COMPOSITION & RHETORIC
    (813, 5976, 2, 1),        -- MATH B115 PRECALCULUS MATHEMATICS
    (813, 2943, 2, 1),        -- CSCI B102 INTRODUCTION TO HTML & CSS
    (813, 1685, 2, 2),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (813, 6645, 2, 2),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2024 */
    (813, 3328, 2, 2),        -- ENGL B102 COMPOSITION AND LITERATURE
    (813, 7009, 2, 2),        -- MATH B141 CALCULUS I
    (813, 5828, 2, 3),        -- GE ELECTIVE: HIST B112 HIST US FROM 1865 TO PRESENT
    (813, 1948, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY
    (813, 2747, 2, 1),        -- GE ELECTIVE: ANTH B102 UNDERSTAND OTHER CULTURES

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2024 */
    (813, 7076, 2, 1),        -- MATH B142 CALCULUS II
    (813, 9479, 2, 1),        -- PHYS B211 ESSENTIALS OF PHYSICS I
    (813, 9511, 2, 1),        -- PHYS B211L ESSENTIALS OF PHYSICS I LAB
    (813, 5020, 2, 2),        -- GE ELECTIVE: HIST B111 HIST AM FROM DISCOVERY TO 1865
    (813, 4145, 2, 2),        -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I

    /* SPRING 2025 */
    (813, 7496, 2, 2),        -- MATH B174 DISCRETE MATH FOR COMPUTER SCI (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (813, 10839, 2, 2),       -- MATH B240 CALCULUS III
    (813, 2256, 2, 3),        -- GE ELECTIVE: SPAN B101 BEGINNING SPANISH I
    (813, 3856, 2, 1),        -- GE ELECTIVE: SPAN B102 BEGINNING SPANISH II
    (813, 8255, 2, 1),        -- GE ELECTIVE: POLI B201 AMERICAN NATIONAL GOVERNMENT

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2025 */
    (813, 12591, 2, 1),       -- MATH B300 INTRODUCTION TO PROOF (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (813, 15793, 2, 1),       -- STAT B340 INTRO TO PROBABILITY AND STATS
    (813, 9897, 2, 1),        -- GE ELECTIVE: ECON B221 MICROECONOMICS
    (813, 10049, 2, 2),       -- GE ELECTIVE: ECON B222 MACROECONOMICS
    (813, 7907, 2, 2),        -- GE ELECTIVE: AFAM B201 INTRO AFRICAN-AMER STUDIES I

    /* SPRING 2026 */
    (813, 10922, 2, 2),       -- MATH B242 ELEMENTARY DIFFERENTIAL EQUATN (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (813, 15312, 2, 2),       -- MATH B331 FOUNDATIONS OF GEOMETRY (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (813, 7216, 2, 3),        -- FREE ELECTIVE: CSCI B146 OBJECT-ORIENTED PROGRAMMING II
    (813, 4681, 2, 1),        -- GE ELECTIVE: MUSC B110 INTRODUCTION TO MUSIC
    (813, 11671, 2, 1);       -- FREE ELECTIVE: ENGL B262 INTRO TO TECHNICAL WRITING

/* UP COMING CLASS - SENIOR YEAR */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (813, 18439, 1),          -- MATH B401 HISTORY OF MATHEMATICS (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (813, 18783, 1),          -- MATH B410 ABSTRACT ALGEBRA I (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (813, 22440, 1),          -- MATH 300/400 ELECTIVE: MATH B498 SELECTED TOPICS IN MATHEMATICS
    (813, 7164, 1),           -- FREE ELECTIVE: CSCI B145 OBJECT-ORIENTED PROGRAMMING I
    (813, 6258, 1);           -- FREE ELECTIVE: GEOG B121 WORLD REGIONAL GEOGRAPHY


-- STUDENT 814 (MATH FOURTH YEAR)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2023 */
    (814, 1081, 2, 3),        -- ENGL B101 COMPOSITION & RHETORIC
    (814, 5976, 2, 1),        -- MATH B115 PRECALCULUS MATHEMATICS
    (814, 2943, 2, 1),        -- CSCI B102 INTRODUCTION TO HTML & CSS
    (814, 1685, 2, 1),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (814, 6645, 2, 1),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2024 */
    (814, 3328, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (814, 7009, 2, 2),        -- MATH B141 CALCULUS I
    (814, 5828, 2, 2),        -- GE ELECTIVE: HIST B112 HIST US FROM 1865 TO PRESENT
    (814, 1948, 2, 2),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY
    (814, 2747, 2, 2),        -- GE ELECTIVE: ANTH B102 UNDERSTAND OTHER CULTURES

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2024 */
    (814, 7076, 2, 3),        -- MATH B142 CALCULUS II
    (814, 9479, 2, 1),        -- PHYS B211 ESSENTIALS OF PHYSICS I
    (814, 9511, 2, 1),        -- PHYS B211L ESSENTIALS OF PHYSICS I LAB
    (814, 5020, 2, 1),        -- GE ELECTIVE: HIST B111 HIST AM FROM DISCOVERY TO 1865
    (814, 4145, 2, 1),        -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I

    /* SPRING 2025 */
    (814, 7496, 2, 1),        -- MATH B174 DISCRETE MATH FOR COMPUTER SCI (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (814, 10839, 2, 2),       -- MATH B240 CALCULUS III
    (814, 2256, 2, 2),        -- GE ELECTIVE: SPAN B101 BEGINNING SPANISH I
    (814, 3856, 2, 2),        -- GE ELECTIVE: SPAN B102 BEGINNING SPANISH II
    (814, 8255, 2, 2),        -- GE ELECTIVE: POLI B201 AMERICAN NATIONAL GOVERNMENT

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2025 */
    (814, 12591, 2, 3),       -- MATH B300 INTRODUCTION TO PROOF (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (814, 15793, 2, 1),       -- STAT B340 INTRO TO PROBABILITY AND STATS
    (814, 9897, 2, 1),        -- GE ELECTIVE: ECON B221 MICROECONOMICS
    (814, 10049, 2, 1),       -- GE ELECTIVE: ECON B222 MACROECONOMICS
    (814, 7907, 2, 1),        -- GE ELECTIVE: AFAM B201 INTRO AFRICAN-AMER STUDIES I

    /* SPRING 2026 */
    (814, 10922, 2, 1),       -- MATH B242 ELEMENTARY DIFFERENTIAL EQUATN (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (814, 15312, 2, 2),       -- MATH B331 FOUNDATIONS OF GEOMETRY (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (814, 7216, 2, 2),        -- FREE ELECTIVE: CSCI B146 OBJECT-ORIENTED PROGRAMMING II
    (814, 4681, 2, 2),        -- GE ELECTIVE: MUSC B110 INTRODUCTION TO MUSIC
    (814, 11671, 2, 2);       -- FREE ELECTIVE: ENGL B262 INTRO TO TECHNICAL WRITING

/* UP COMING CLASS - SENIOR YEAR */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (814, 18439, 1),          -- MATH B401 HISTORY OF MATHEMATICS (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (814, 18783, 1),          -- MATH B410 ABSTRACT ALGEBRA I (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (814, 22440, 1),          -- MATH 300/400 ELECTIVE: MATH B498 SELECTED TOPICS IN MATHEMATICS
    (814, 7164, 1),           -- FREE ELECTIVE: CSCI B145 OBJECT-ORIENTED PROGRAMMING I
    (814, 6258, 1);           -- FREE ELECTIVE: GEOG B121 WORLD REGIONAL GEOGRAPHY


/* ==================================================================
   MATH ALUMNI (815-824)
   Completed all four years (Fall 2022 - Spring 2026) with grades.
   Graduated: no Enrolled classes.
   Required courses never offered when they could take them: MATH B230, MATH B410, MATH B480
   ================================================================== */

-- STUDENT 815 (MATH ALUMNI)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2022 */
    (815, 1035, 2, 2),        -- ENGL B101 COMPOSITION & RHETORIC
    (815, 5969, 2, 2),        -- MATH B115 PRECALCULUS MATHEMATICS
    (815, 2941, 2, 2),        -- CSCI B102 INTRODUCTION TO HTML & CSS
    (815, 1676, 2, 3),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (815, 6631, 2, 1),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2023 */
    (815, 3300, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (815, 7003, 2, 1),        -- MATH B141 CALCULUS I
    (815, 5824, 2, 1),        -- GE ELECTIVE: HIST B112 HIST US FROM 1865 TO PRESENT
    (815, 1945, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY
    (815, 2744, 2, 2),        -- GE ELECTIVE: ANTH B102 UNDERSTAND OTHER CULTURES

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2023 */
    (815, 7489, 2, 2),        -- MATH B174 DISCRETE MATH FOR COMPUTER SCI (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (815, 7072, 2, 2),        -- MATH B142 CALCULUS II
    (815, 9477, 2, 2),        -- PHYS B211 ESSENTIALS OF PHYSICS I
    (815, 9510, 2, 3),        -- PHYS B211L ESSENTIALS OF PHYSICS I LAB
    (815, 12589, 2, 1),       -- MATH B300 INTRODUCTION TO PROOF

    /* SPRING 2024 */
    (815, 10837, 2, 1),       -- MATH B240 CALCULUS III
    (815, 10920, 2, 1),       -- MATH B242 ELEMENTARY DIFFERENTIAL EQUATN
    (815, 18443, 2, 1),       -- MATH B401 HISTORY OF MATHEMATICS
    (815, 4174, 2, 1),        -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I
    (815, 2252, 2, 2),        -- GE ELECTIVE: SPAN B101 BEGINNING SPANISH I

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2024 */
    (815, 15792, 2, 2),       -- STAT B340 INTRO TO PROBABILITY AND STATS
    (815, 15306, 2, 2),       -- MATH B331 FOUNDATIONS OF GEOMETRY
    (815, 20642, 2, 2),       -- MATH B450 ANALYSIS I
    (815, 5020, 2, 3),        -- GE ELECTIVE: HIST B111 HIST AM FROM DISCOVERY TO 1865
    (815, 3657, 2, 1),        -- GE ELECTIVE: SPAN B102 BEGINNING SPANISH II

    /* SPRING 2025 */
    (815, 20756, 2, 1),       -- MATH B451 ANALYSIS II
    (815, 7214, 2, 1),        -- FREE ELECTIVE: CSCI B146 OBJECT-ORIENTED PROGRAMMING II
    (815, 8255, 2, 1),        -- GE ELECTIVE: POLI B201 AMERICAN NATIONAL GOVERNMENT
    (815, 11669, 2, 1),       -- FREE ELECTIVE: ENGL B262 INTRO TO TECHNICAL WRITING
    (815, 9924, 2, 2),        -- GE ELECTIVE: ECON B221 MICROECONOMICS

    /* FOURTH YEAR ENROLLMENTS */

    /* FALL 2025 */
    (815, 18259, 2, 2),       -- MATH 300/400 ELECTIVE: MATH B399 INDEPENDENT STUDY
    (815, 7162, 2, 2),        -- FREE ELECTIVE: CSCI B145 OBJECT-ORIENTED PROGRAMMING I
    (815, 10049, 2, 2),       -- FREE ELECTIVE: ECON B222 MACROECONOMICS
    (815, 7907, 2, 3),        -- FREE ELECTIVE: AFAM B201 INTRO AFRICAN-AMER STUDIES I
    (815, 4661, 2, 1),        -- GE ELECTIVE: MUSC B110 INTRODUCTION TO MUSIC

    /* SPRING 2026 */
    (815, 9575, 2, 1),        -- FREE ELECTIVE: PHYS B212 ESSENTIALS OF PHYSICS II
    (815, 6282, 2, 1),        -- FREE ELECTIVE: GEOG B121 WORLD REGIONAL GEOGRAPHY
    (815, 4375, 2, 1),        -- FREE ELECTIVE: ARTH B106 HISTORY OF WESTERN ART II
    (815, 3551, 2, 1),        -- FREE ELECTIVE: HIST B102 EURO CIV FROM THE MID-17TH CEN
    (815, 45, 2, 2);          -- GE ELECTIVE: ARTS B100 WORKSHOP FOR NON-MAJORS


-- STUDENT 816 (MATH ALUMNI)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2022 */
    (816, 1035, 2, 1),        -- ENGL B101 COMPOSITION & RHETORIC
    (816, 5969, 2, 1),        -- MATH B115 PRECALCULUS MATHEMATICS
    (816, 2941, 2, 2),        -- CSCI B102 INTRODUCTION TO HTML & CSS
    (816, 1676, 2, 2),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (816, 6631, 2, 2),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2023 */
    (816, 3300, 2, 2),        -- ENGL B102 COMPOSITION AND LITERATURE
    (816, 7003, 2, 3),        -- MATH B141 CALCULUS I
    (816, 5824, 2, 1),        -- GE ELECTIVE: HIST B112 HIST US FROM 1865 TO PRESENT
    (816, 1945, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY
    (816, 2744, 2, 1),        -- GE ELECTIVE: ANTH B102 UNDERSTAND OTHER CULTURES

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2023 */
    (816, 7489, 2, 1),        -- MATH B174 DISCRETE MATH FOR COMPUTER SCI (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (816, 7072, 2, 1),        -- MATH B142 CALCULUS II
    (816, 9477, 2, 2),        -- PHYS B211 ESSENTIALS OF PHYSICS I
    (816, 9510, 2, 2),        -- PHYS B211L ESSENTIALS OF PHYSICS I LAB
    (816, 12589, 2, 2),       -- MATH B300 INTRODUCTION TO PROOF

    /* SPRING 2024 */
    (816, 10837, 2, 2),       -- MATH B240 CALCULUS III
    (816, 10920, 2, 3),       -- MATH B242 ELEMENTARY DIFFERENTIAL EQUATN
    (816, 18443, 2, 1),       -- MATH B401 HISTORY OF MATHEMATICS
    (816, 4174, 2, 1),        -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I
    (816, 2252, 2, 1),        -- GE ELECTIVE: SPAN B101 BEGINNING SPANISH I

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2024 */
    (816, 15792, 2, 1),       -- STAT B340 INTRO TO PROBABILITY AND STATS
    (816, 15306, 2, 1),       -- MATH B331 FOUNDATIONS OF GEOMETRY
    (816, 20642, 2, 2),       -- MATH B450 ANALYSIS I
    (816, 5020, 2, 2),        -- GE ELECTIVE: HIST B111 HIST AM FROM DISCOVERY TO 1865
    (816, 3657, 2, 2),        -- GE ELECTIVE: SPAN B102 BEGINNING SPANISH II

    /* SPRING 2025 */
    (816, 20756, 2, 2),       -- MATH B451 ANALYSIS II
    (816, 7214, 2, 3),        -- FREE ELECTIVE: CSCI B146 OBJECT-ORIENTED PROGRAMMING II
    (816, 8255, 2, 1),        -- GE ELECTIVE: POLI B201 AMERICAN NATIONAL GOVERNMENT
    (816, 11669, 2, 1),       -- FREE ELECTIVE: ENGL B262 INTRO TO TECHNICAL WRITING
    (816, 9924, 2, 1),        -- GE ELECTIVE: ECON B221 MICROECONOMICS

    /* FOURTH YEAR ENROLLMENTS */

    /* FALL 2025 */
    (816, 18259, 2, 1),       -- MATH 300/400 ELECTIVE: MATH B399 INDEPENDENT STUDY
    (816, 7162, 2, 1),        -- FREE ELECTIVE: CSCI B145 OBJECT-ORIENTED PROGRAMMING I
    (816, 10049, 2, 2),       -- FREE ELECTIVE: ECON B222 MACROECONOMICS
    (816, 7907, 2, 2),        -- FREE ELECTIVE: AFAM B201 INTRO AFRICAN-AMER STUDIES I
    (816, 4661, 2, 2),        -- GE ELECTIVE: MUSC B110 INTRODUCTION TO MUSIC

    /* SPRING 2026 */
    (816, 9575, 2, 2),        -- FREE ELECTIVE: PHYS B212 ESSENTIALS OF PHYSICS II
    (816, 6282, 2, 3),        -- FREE ELECTIVE: GEOG B121 WORLD REGIONAL GEOGRAPHY
    (816, 4375, 2, 1),        -- FREE ELECTIVE: ARTH B106 HISTORY OF WESTERN ART II
    (816, 3551, 2, 1),        -- FREE ELECTIVE: HIST B102 EURO CIV FROM THE MID-17TH CEN
    (816, 45, 2, 1);          -- GE ELECTIVE: ARTS B100 WORKSHOP FOR NON-MAJORS


-- STUDENT 817 (MATH ALUMNI)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2022 */
    (817, 1035, 2, 1),        -- ENGL B101 COMPOSITION & RHETORIC
    (817, 5969, 2, 1),        -- MATH B115 PRECALCULUS MATHEMATICS
    (817, 2941, 2, 1),        -- CSCI B102 INTRODUCTION TO HTML & CSS
    (817, 1676, 2, 1),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (817, 6631, 2, 1),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2023 */
    (817, 3300, 2, 2),        -- ENGL B102 COMPOSITION AND LITERATURE
    (817, 7003, 2, 2),        -- MATH B141 CALCULUS I
    (817, 5824, 2, 2),        -- GE ELECTIVE: HIST B112 HIST US FROM 1865 TO PRESENT
    (817, 1945, 2, 2),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY
    (817, 2744, 2, 3),        -- GE ELECTIVE: ANTH B102 UNDERSTAND OTHER CULTURES

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2023 */
    (817, 7489, 2, 1),        -- MATH B174 DISCRETE MATH FOR COMPUTER SCI (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (817, 7072, 2, 1),        -- MATH B142 CALCULUS II
    (817, 9477, 2, 1),        -- PHYS B211 ESSENTIALS OF PHYSICS I
    (817, 9510, 2, 1),        -- PHYS B211L ESSENTIALS OF PHYSICS I LAB
    (817, 12589, 2, 1),       -- MATH B300 INTRODUCTION TO PROOF

    /* SPRING 2024 */
    (817, 10837, 2, 2),       -- MATH B240 CALCULUS III
    (817, 10920, 2, 2),       -- MATH B242 ELEMENTARY DIFFERENTIAL EQUATN
    (817, 18443, 2, 2),       -- MATH B401 HISTORY OF MATHEMATICS
    (817, 4174, 2, 2),        -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I
    (817, 2252, 2, 3),        -- GE ELECTIVE: SPAN B101 BEGINNING SPANISH I

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2024 */
    (817, 15792, 2, 1),       -- STAT B340 INTRO TO PROBABILITY AND STATS
    (817, 15306, 2, 1),       -- MATH B331 FOUNDATIONS OF GEOMETRY
    (817, 20642, 2, 1),       -- MATH B450 ANALYSIS I
    (817, 5020, 2, 1),        -- GE ELECTIVE: HIST B111 HIST AM FROM DISCOVERY TO 1865
    (817, 3657, 2, 1),        -- GE ELECTIVE: SPAN B102 BEGINNING SPANISH II

    /* SPRING 2025 */
    (817, 20756, 2, 2),       -- MATH B451 ANALYSIS II
    (817, 7214, 2, 2),        -- FREE ELECTIVE: CSCI B146 OBJECT-ORIENTED PROGRAMMING II
    (817, 8255, 2, 2),        -- GE ELECTIVE: POLI B201 AMERICAN NATIONAL GOVERNMENT
    (817, 11669, 2, 2),       -- FREE ELECTIVE: ENGL B262 INTRO TO TECHNICAL WRITING
    (817, 9924, 2, 3),        -- GE ELECTIVE: ECON B221 MICROECONOMICS

    /* FOURTH YEAR ENROLLMENTS */

    /* FALL 2025 */
    (817, 18259, 2, 1),       -- MATH 300/400 ELECTIVE: MATH B399 INDEPENDENT STUDY
    (817, 7162, 2, 1),        -- FREE ELECTIVE: CSCI B145 OBJECT-ORIENTED PROGRAMMING I
    (817, 10049, 2, 1),       -- FREE ELECTIVE: ECON B222 MACROECONOMICS
    (817, 7907, 2, 1),        -- FREE ELECTIVE: AFAM B201 INTRO AFRICAN-AMER STUDIES I
    (817, 4661, 2, 1),        -- GE ELECTIVE: MUSC B110 INTRODUCTION TO MUSIC

    /* SPRING 2026 */
    (817, 9575, 2, 2),        -- FREE ELECTIVE: PHYS B212 ESSENTIALS OF PHYSICS II
    (817, 6282, 2, 2),        -- FREE ELECTIVE: GEOG B121 WORLD REGIONAL GEOGRAPHY
    (817, 4375, 2, 2),        -- FREE ELECTIVE: ARTH B106 HISTORY OF WESTERN ART II
    (817, 3551, 2, 2),        -- FREE ELECTIVE: HIST B102 EURO CIV FROM THE MID-17TH CEN
    (817, 45, 2, 3);          -- GE ELECTIVE: ARTS B100 WORKSHOP FOR NON-MAJORS


-- STUDENT 818 (MATH ALUMNI)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2022 */
    (818, 1035, 2, 2),        -- ENGL B101 COMPOSITION & RHETORIC
    (818, 5969, 2, 2),        -- MATH B115 PRECALCULUS MATHEMATICS
    (818, 2941, 2, 3),        -- CSCI B102 INTRODUCTION TO HTML & CSS
    (818, 1676, 2, 1),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (818, 6631, 2, 1),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2023 */
    (818, 3300, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (818, 7003, 2, 1),        -- MATH B141 CALCULUS I
    (818, 5824, 2, 1),        -- GE ELECTIVE: HIST B112 HIST US FROM 1865 TO PRESENT
    (818, 1945, 2, 2),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY
    (818, 2744, 2, 2),        -- GE ELECTIVE: ANTH B102 UNDERSTAND OTHER CULTURES

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2023 */
    (818, 7489, 2, 2),        -- MATH B174 DISCRETE MATH FOR COMPUTER SCI (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (818, 7072, 2, 2),        -- MATH B142 CALCULUS II
    (818, 9477, 2, 3),        -- PHYS B211 ESSENTIALS OF PHYSICS I
    (818, 9510, 2, 1),        -- PHYS B211L ESSENTIALS OF PHYSICS I LAB
    (818, 12589, 2, 1),       -- MATH B300 INTRODUCTION TO PROOF

    /* SPRING 2024 */
    (818, 10837, 2, 1),       -- MATH B240 CALCULUS III
    (818, 10920, 2, 1),       -- MATH B242 ELEMENTARY DIFFERENTIAL EQUATN
    (818, 18443, 2, 1),       -- MATH B401 HISTORY OF MATHEMATICS
    (818, 4174, 2, 2),        -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I
    (818, 2252, 2, 2),        -- GE ELECTIVE: SPAN B101 BEGINNING SPANISH I

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2024 */
    (818, 15792, 2, 2),       -- STAT B340 INTRO TO PROBABILITY AND STATS
    (818, 15306, 2, 2),       -- MATH B331 FOUNDATIONS OF GEOMETRY
    (818, 20642, 2, 3),       -- MATH B450 ANALYSIS I
    (818, 5020, 2, 1),        -- GE ELECTIVE: HIST B111 HIST AM FROM DISCOVERY TO 1865
    (818, 3657, 2, 1),        -- GE ELECTIVE: SPAN B102 BEGINNING SPANISH II

    /* SPRING 2025 */
    (818, 20756, 2, 1),       -- MATH B451 ANALYSIS II
    (818, 7214, 2, 1),        -- FREE ELECTIVE: CSCI B146 OBJECT-ORIENTED PROGRAMMING II
    (818, 8255, 2, 1),        -- GE ELECTIVE: POLI B201 AMERICAN NATIONAL GOVERNMENT
    (818, 11669, 2, 2),       -- FREE ELECTIVE: ENGL B262 INTRO TO TECHNICAL WRITING
    (818, 9924, 2, 2),        -- GE ELECTIVE: ECON B221 MICROECONOMICS

    /* FOURTH YEAR ENROLLMENTS */

    /* FALL 2025 */
    (818, 18259, 2, 2),       -- MATH 300/400 ELECTIVE: MATH B399 INDEPENDENT STUDY
    (818, 7162, 2, 2),        -- FREE ELECTIVE: CSCI B145 OBJECT-ORIENTED PROGRAMMING I
    (818, 10049, 2, 3),       -- FREE ELECTIVE: ECON B222 MACROECONOMICS
    (818, 7907, 2, 1),        -- FREE ELECTIVE: AFAM B201 INTRO AFRICAN-AMER STUDIES I
    (818, 4661, 2, 1),        -- GE ELECTIVE: MUSC B110 INTRODUCTION TO MUSIC

    /* SPRING 2026 */
    (818, 9575, 2, 1),        -- FREE ELECTIVE: PHYS B212 ESSENTIALS OF PHYSICS II
    (818, 6282, 2, 1),        -- FREE ELECTIVE: GEOG B121 WORLD REGIONAL GEOGRAPHY
    (818, 4375, 2, 1),        -- FREE ELECTIVE: ARTH B106 HISTORY OF WESTERN ART II
    (818, 3551, 2, 2),        -- FREE ELECTIVE: HIST B102 EURO CIV FROM THE MID-17TH CEN
    (818, 45, 2, 2);          -- GE ELECTIVE: ARTS B100 WORKSHOP FOR NON-MAJORS


-- STUDENT 819 (MATH ALUMNI)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2022 */
    (819, 1035, 2, 1),        -- ENGL B101 COMPOSITION & RHETORIC
    (819, 5969, 2, 2),        -- MATH B115 PRECALCULUS MATHEMATICS
    (819, 2941, 2, 2),        -- CSCI B102 INTRODUCTION TO HTML & CSS
    (819, 1676, 2, 2),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (819, 6631, 2, 2),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2023 */
    (819, 3300, 2, 3),        -- ENGL B102 COMPOSITION AND LITERATURE
    (819, 7003, 2, 1),        -- MATH B141 CALCULUS I
    (819, 5824, 2, 1),        -- GE ELECTIVE: HIST B112 HIST US FROM 1865 TO PRESENT
    (819, 1945, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY
    (819, 2744, 2, 1),        -- GE ELECTIVE: ANTH B102 UNDERSTAND OTHER CULTURES

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2023 */
    (819, 7489, 2, 1),        -- MATH B174 DISCRETE MATH FOR COMPUTER SCI (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (819, 7072, 2, 2),        -- MATH B142 CALCULUS II
    (819, 9477, 2, 2),        -- PHYS B211 ESSENTIALS OF PHYSICS I
    (819, 9510, 2, 2),        -- PHYS B211L ESSENTIALS OF PHYSICS I LAB
    (819, 12589, 2, 2),       -- MATH B300 INTRODUCTION TO PROOF

    /* SPRING 2024 */
    (819, 10837, 2, 3),       -- MATH B240 CALCULUS III
    (819, 10920, 2, 1),       -- MATH B242 ELEMENTARY DIFFERENTIAL EQUATN
    (819, 18443, 2, 1),       -- MATH B401 HISTORY OF MATHEMATICS
    (819, 4174, 2, 1),        -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I
    (819, 2252, 2, 1),        -- GE ELECTIVE: SPAN B101 BEGINNING SPANISH I

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2024 */
    (819, 15792, 2, 1),       -- STAT B340 INTRO TO PROBABILITY AND STATS
    (819, 15306, 2, 2),       -- MATH B331 FOUNDATIONS OF GEOMETRY
    (819, 20642, 2, 2),       -- MATH B450 ANALYSIS I
    (819, 5020, 2, 2),        -- GE ELECTIVE: HIST B111 HIST AM FROM DISCOVERY TO 1865
    (819, 3657, 2, 2),        -- GE ELECTIVE: SPAN B102 BEGINNING SPANISH II

    /* SPRING 2025 */
    (819, 20756, 2, 3),       -- MATH B451 ANALYSIS II
    (819, 7214, 2, 1),        -- FREE ELECTIVE: CSCI B146 OBJECT-ORIENTED PROGRAMMING II
    (819, 8255, 2, 1),        -- GE ELECTIVE: POLI B201 AMERICAN NATIONAL GOVERNMENT
    (819, 11669, 2, 1),       -- FREE ELECTIVE: ENGL B262 INTRO TO TECHNICAL WRITING
    (819, 9924, 2, 1),        -- GE ELECTIVE: ECON B221 MICROECONOMICS

    /* FOURTH YEAR ENROLLMENTS */

    /* FALL 2025 */
    (819, 18259, 2, 1),       -- MATH 300/400 ELECTIVE: MATH B399 INDEPENDENT STUDY
    (819, 7162, 2, 2),        -- FREE ELECTIVE: CSCI B145 OBJECT-ORIENTED PROGRAMMING I
    (819, 10049, 2, 2),       -- FREE ELECTIVE: ECON B222 MACROECONOMICS
    (819, 7907, 2, 2),        -- FREE ELECTIVE: AFAM B201 INTRO AFRICAN-AMER STUDIES I
    (819, 4661, 2, 2),        -- GE ELECTIVE: MUSC B110 INTRODUCTION TO MUSIC

    /* SPRING 2026 */
    (819, 9575, 2, 3),        -- FREE ELECTIVE: PHYS B212 ESSENTIALS OF PHYSICS II
    (819, 6282, 2, 1),        -- FREE ELECTIVE: GEOG B121 WORLD REGIONAL GEOGRAPHY
    (819, 4375, 2, 1),        -- FREE ELECTIVE: ARTH B106 HISTORY OF WESTERN ART II
    (819, 3551, 2, 1),        -- FREE ELECTIVE: HIST B102 EURO CIV FROM THE MID-17TH CEN
    (819, 45, 2, 1);          -- GE ELECTIVE: ARTS B100 WORKSHOP FOR NON-MAJORS


-- STUDENT 820 (MATH ALUMNI)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2022 */
    (820, 1035, 2, 1),        -- ENGL B101 COMPOSITION & RHETORIC
    (820, 5969, 2, 1),        -- MATH B115 PRECALCULUS MATHEMATICS
    (820, 2941, 2, 1),        -- CSCI B102 INTRODUCTION TO HTML & CSS
    (820, 1676, 2, 1),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (820, 6631, 2, 2),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2023 */
    (820, 3300, 2, 2),        -- ENGL B102 COMPOSITION AND LITERATURE
    (820, 7003, 2, 2),        -- MATH B141 CALCULUS I
    (820, 5824, 2, 2),        -- GE ELECTIVE: HIST B112 HIST US FROM 1865 TO PRESENT
    (820, 1945, 2, 3),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY
    (820, 2744, 2, 1),        -- GE ELECTIVE: ANTH B102 UNDERSTAND OTHER CULTURES

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2023 */
    (820, 7489, 2, 1),        -- MATH B174 DISCRETE MATH FOR COMPUTER SCI (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (820, 7072, 2, 1),        -- MATH B142 CALCULUS II
    (820, 9477, 2, 1),        -- PHYS B211 ESSENTIALS OF PHYSICS I
    (820, 9510, 2, 1),        -- PHYS B211L ESSENTIALS OF PHYSICS I LAB
    (820, 12589, 2, 2),       -- MATH B300 INTRODUCTION TO PROOF

    /* SPRING 2024 */
    (820, 10837, 2, 2),       -- MATH B240 CALCULUS III
    (820, 10920, 2, 2),       -- MATH B242 ELEMENTARY DIFFERENTIAL EQUATN
    (820, 18443, 2, 2),       -- MATH B401 HISTORY OF MATHEMATICS
    (820, 4174, 2, 3),        -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I
    (820, 2252, 2, 1),        -- GE ELECTIVE: SPAN B101 BEGINNING SPANISH I

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2024 */
    (820, 15792, 2, 1),       -- STAT B340 INTRO TO PROBABILITY AND STATS
    (820, 15306, 2, 1),       -- MATH B331 FOUNDATIONS OF GEOMETRY
    (820, 20642, 2, 1),       -- MATH B450 ANALYSIS I
    (820, 5020, 2, 1),        -- GE ELECTIVE: HIST B111 HIST AM FROM DISCOVERY TO 1865
    (820, 3657, 2, 2),        -- GE ELECTIVE: SPAN B102 BEGINNING SPANISH II

    /* SPRING 2025 */
    (820, 20756, 2, 2),       -- MATH B451 ANALYSIS II
    (820, 7214, 2, 2),        -- FREE ELECTIVE: CSCI B146 OBJECT-ORIENTED PROGRAMMING II
    (820, 8255, 2, 2),        -- GE ELECTIVE: POLI B201 AMERICAN NATIONAL GOVERNMENT
    (820, 11669, 2, 3),       -- FREE ELECTIVE: ENGL B262 INTRO TO TECHNICAL WRITING
    (820, 9924, 2, 1),        -- GE ELECTIVE: ECON B221 MICROECONOMICS

    /* FOURTH YEAR ENROLLMENTS */

    /* FALL 2025 */
    (820, 18259, 2, 1),       -- MATH 300/400 ELECTIVE: MATH B399 INDEPENDENT STUDY
    (820, 7162, 2, 1),        -- FREE ELECTIVE: CSCI B145 OBJECT-ORIENTED PROGRAMMING I
    (820, 10049, 2, 1),       -- FREE ELECTIVE: ECON B222 MACROECONOMICS
    (820, 7907, 2, 1),        -- FREE ELECTIVE: AFAM B201 INTRO AFRICAN-AMER STUDIES I
    (820, 4661, 2, 2),        -- GE ELECTIVE: MUSC B110 INTRODUCTION TO MUSIC

    /* SPRING 2026 */
    (820, 9575, 2, 2),        -- FREE ELECTIVE: PHYS B212 ESSENTIALS OF PHYSICS II
    (820, 6282, 2, 2),        -- FREE ELECTIVE: GEOG B121 WORLD REGIONAL GEOGRAPHY
    (820, 4375, 2, 2),        -- FREE ELECTIVE: ARTH B106 HISTORY OF WESTERN ART II
    (820, 3551, 2, 3),        -- FREE ELECTIVE: HIST B102 EURO CIV FROM THE MID-17TH CEN
    (820, 45, 2, 1);          -- GE ELECTIVE: ARTS B100 WORKSHOP FOR NON-MAJORS


-- STUDENT 821 (MATH ALUMNI)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2022 */
    (821, 1035, 2, 2),        -- ENGL B101 COMPOSITION & RHETORIC
    (821, 5969, 2, 3),        -- MATH B115 PRECALCULUS MATHEMATICS
    (821, 2941, 2, 1),        -- CSCI B102 INTRODUCTION TO HTML & CSS
    (821, 1676, 2, 1),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (821, 6631, 2, 1),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2023 */
    (821, 3300, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (821, 7003, 2, 1),        -- MATH B141 CALCULUS I
    (821, 5824, 2, 2),        -- GE ELECTIVE: HIST B112 HIST US FROM 1865 TO PRESENT
    (821, 1945, 2, 2),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY
    (821, 2744, 2, 2),        -- GE ELECTIVE: ANTH B102 UNDERSTAND OTHER CULTURES

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2023 */
    (821, 7489, 2, 2),        -- MATH B174 DISCRETE MATH FOR COMPUTER SCI (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (821, 7072, 2, 3),        -- MATH B142 CALCULUS II
    (821, 9477, 2, 1),        -- PHYS B211 ESSENTIALS OF PHYSICS I
    (821, 9510, 2, 1),        -- PHYS B211L ESSENTIALS OF PHYSICS I LAB
    (821, 12589, 2, 1),       -- MATH B300 INTRODUCTION TO PROOF

    /* SPRING 2024 */
    (821, 10837, 2, 1),       -- MATH B240 CALCULUS III
    (821, 10920, 2, 1),       -- MATH B242 ELEMENTARY DIFFERENTIAL EQUATN
    (821, 18443, 2, 2),       -- MATH B401 HISTORY OF MATHEMATICS
    (821, 4174, 2, 2),        -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I
    (821, 2252, 2, 2),        -- GE ELECTIVE: SPAN B101 BEGINNING SPANISH I

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2024 */
    (821, 15792, 2, 2),       -- STAT B340 INTRO TO PROBABILITY AND STATS
    (821, 15306, 2, 3),       -- MATH B331 FOUNDATIONS OF GEOMETRY
    (821, 20642, 2, 1),       -- MATH B450 ANALYSIS I
    (821, 5020, 2, 1),        -- GE ELECTIVE: HIST B111 HIST AM FROM DISCOVERY TO 1865
    (821, 3657, 2, 1),        -- GE ELECTIVE: SPAN B102 BEGINNING SPANISH II

    /* SPRING 2025 */
    (821, 20756, 2, 1),       -- MATH B451 ANALYSIS II
    (821, 7214, 2, 1),        -- FREE ELECTIVE: CSCI B146 OBJECT-ORIENTED PROGRAMMING II
    (821, 8255, 2, 2),        -- GE ELECTIVE: POLI B201 AMERICAN NATIONAL GOVERNMENT
    (821, 11669, 2, 2),       -- FREE ELECTIVE: ENGL B262 INTRO TO TECHNICAL WRITING
    (821, 9924, 2, 2),        -- GE ELECTIVE: ECON B221 MICROECONOMICS

    /* FOURTH YEAR ENROLLMENTS */

    /* FALL 2025 */
    (821, 18259, 2, 2),       -- MATH 300/400 ELECTIVE: MATH B399 INDEPENDENT STUDY
    (821, 7162, 2, 3),        -- FREE ELECTIVE: CSCI B145 OBJECT-ORIENTED PROGRAMMING I
    (821, 10049, 2, 1),       -- FREE ELECTIVE: ECON B222 MACROECONOMICS
    (821, 7907, 2, 1),        -- FREE ELECTIVE: AFAM B201 INTRO AFRICAN-AMER STUDIES I
    (821, 4661, 2, 1),        -- GE ELECTIVE: MUSC B110 INTRODUCTION TO MUSIC

    /* SPRING 2026 */
    (821, 9575, 2, 1),        -- FREE ELECTIVE: PHYS B212 ESSENTIALS OF PHYSICS II
    (821, 6282, 2, 1),        -- FREE ELECTIVE: GEOG B121 WORLD REGIONAL GEOGRAPHY
    (821, 4375, 2, 2),        -- FREE ELECTIVE: ARTH B106 HISTORY OF WESTERN ART II
    (821, 3551, 2, 2),        -- FREE ELECTIVE: HIST B102 EURO CIV FROM THE MID-17TH CEN
    (821, 45, 2, 2);          -- GE ELECTIVE: ARTS B100 WORKSHOP FOR NON-MAJORS


-- STUDENT 822 (MATH ALUMNI)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2022 */
    (822, 1035, 2, 2),        -- ENGL B101 COMPOSITION & RHETORIC
    (822, 5969, 2, 2),        -- MATH B115 PRECALCULUS MATHEMATICS
    (822, 2941, 2, 2),        -- CSCI B102 INTRODUCTION TO HTML & CSS
    (822, 1676, 2, 2),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (822, 6631, 2, 3),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2023 */
    (822, 3300, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (822, 7003, 2, 1),        -- MATH B141 CALCULUS I
    (822, 5824, 2, 1),        -- GE ELECTIVE: HIST B112 HIST US FROM 1865 TO PRESENT
    (822, 1945, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY
    (822, 2744, 2, 1),        -- GE ELECTIVE: ANTH B102 UNDERSTAND OTHER CULTURES

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2023 */
    (822, 7489, 2, 2),        -- MATH B174 DISCRETE MATH FOR COMPUTER SCI (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (822, 7072, 2, 2),        -- MATH B142 CALCULUS II
    (822, 9477, 2, 2),        -- PHYS B211 ESSENTIALS OF PHYSICS I
    (822, 9510, 2, 2),        -- PHYS B211L ESSENTIALS OF PHYSICS I LAB
    (822, 12589, 2, 3),       -- MATH B300 INTRODUCTION TO PROOF

    /* SPRING 2024 */
    (822, 10837, 2, 1),       -- MATH B240 CALCULUS III
    (822, 10920, 2, 1),       -- MATH B242 ELEMENTARY DIFFERENTIAL EQUATN
    (822, 18443, 2, 1),       -- MATH B401 HISTORY OF MATHEMATICS
    (822, 4174, 2, 1),        -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I
    (822, 2252, 2, 1),        -- GE ELECTIVE: SPAN B101 BEGINNING SPANISH I

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2024 */
    (822, 15792, 2, 2),       -- STAT B340 INTRO TO PROBABILITY AND STATS
    (822, 15306, 2, 2),       -- MATH B331 FOUNDATIONS OF GEOMETRY
    (822, 20642, 2, 2),       -- MATH B450 ANALYSIS I
    (822, 5020, 2, 2),        -- GE ELECTIVE: HIST B111 HIST AM FROM DISCOVERY TO 1865
    (822, 3657, 2, 3),        -- GE ELECTIVE: SPAN B102 BEGINNING SPANISH II

    /* SPRING 2025 */
    (822, 20756, 2, 1),       -- MATH B451 ANALYSIS II
    (822, 7214, 2, 1),        -- FREE ELECTIVE: CSCI B146 OBJECT-ORIENTED PROGRAMMING II
    (822, 8255, 2, 1),        -- GE ELECTIVE: POLI B201 AMERICAN NATIONAL GOVERNMENT
    (822, 11669, 2, 1),       -- FREE ELECTIVE: ENGL B262 INTRO TO TECHNICAL WRITING
    (822, 9924, 2, 1),        -- GE ELECTIVE: ECON B221 MICROECONOMICS

    /* FOURTH YEAR ENROLLMENTS */

    /* FALL 2025 */
    (822, 18259, 2, 2),       -- MATH 300/400 ELECTIVE: MATH B399 INDEPENDENT STUDY
    (822, 7162, 2, 2),        -- FREE ELECTIVE: CSCI B145 OBJECT-ORIENTED PROGRAMMING I
    (822, 10049, 2, 2),       -- FREE ELECTIVE: ECON B222 MACROECONOMICS
    (822, 7907, 2, 2),        -- FREE ELECTIVE: AFAM B201 INTRO AFRICAN-AMER STUDIES I
    (822, 4661, 2, 3),        -- GE ELECTIVE: MUSC B110 INTRODUCTION TO MUSIC

    /* SPRING 2026 */
    (822, 9575, 2, 1),        -- FREE ELECTIVE: PHYS B212 ESSENTIALS OF PHYSICS II
    (822, 6282, 2, 1),        -- FREE ELECTIVE: GEOG B121 WORLD REGIONAL GEOGRAPHY
    (822, 4375, 2, 1),        -- FREE ELECTIVE: ARTH B106 HISTORY OF WESTERN ART II
    (822, 3551, 2, 1),        -- FREE ELECTIVE: HIST B102 EURO CIV FROM THE MID-17TH CEN
    (822, 45, 2, 1);          -- GE ELECTIVE: ARTS B100 WORKSHOP FOR NON-MAJORS


-- STUDENT 823 (MATH ALUMNI)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2022 */
    (823, 1035, 2, 1),        -- ENGL B101 COMPOSITION & RHETORIC
    (823, 5969, 2, 1),        -- MATH B115 PRECALCULUS MATHEMATICS
    (823, 2941, 2, 1),        -- CSCI B102 INTRODUCTION TO HTML & CSS
    (823, 1676, 2, 2),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (823, 6631, 2, 2),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2023 */
    (823, 3300, 2, 2),        -- ENGL B102 COMPOSITION AND LITERATURE
    (823, 7003, 2, 2),        -- MATH B141 CALCULUS I
    (823, 5824, 2, 3),        -- GE ELECTIVE: HIST B112 HIST US FROM 1865 TO PRESENT
    (823, 1945, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY
    (823, 2744, 2, 1),        -- GE ELECTIVE: ANTH B102 UNDERSTAND OTHER CULTURES

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2023 */
    (823, 7489, 2, 1),        -- MATH B174 DISCRETE MATH FOR COMPUTER SCI (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (823, 7072, 2, 1),        -- MATH B142 CALCULUS II
    (823, 9477, 2, 1),        -- PHYS B211 ESSENTIALS OF PHYSICS I
    (823, 9510, 2, 2),        -- PHYS B211L ESSENTIALS OF PHYSICS I LAB
    (823, 12589, 2, 2),       -- MATH B300 INTRODUCTION TO PROOF

    /* SPRING 2024 */
    (823, 10837, 2, 2),       -- MATH B240 CALCULUS III
    (823, 10920, 2, 2),       -- MATH B242 ELEMENTARY DIFFERENTIAL EQUATN
    (823, 18443, 2, 3),       -- MATH B401 HISTORY OF MATHEMATICS
    (823, 4174, 2, 1),        -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I
    (823, 2252, 2, 1),        -- GE ELECTIVE: SPAN B101 BEGINNING SPANISH I

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2024 */
    (823, 15792, 2, 1),       -- STAT B340 INTRO TO PROBABILITY AND STATS
    (823, 15306, 2, 1),       -- MATH B331 FOUNDATIONS OF GEOMETRY
    (823, 20642, 2, 1),       -- MATH B450 ANALYSIS I
    (823, 5020, 2, 2),        -- GE ELECTIVE: HIST B111 HIST AM FROM DISCOVERY TO 1865
    (823, 3657, 2, 2),        -- GE ELECTIVE: SPAN B102 BEGINNING SPANISH II

    /* SPRING 2025 */
    (823, 20756, 2, 2),       -- MATH B451 ANALYSIS II
    (823, 7214, 2, 2),        -- FREE ELECTIVE: CSCI B146 OBJECT-ORIENTED PROGRAMMING II
    (823, 8255, 2, 3),        -- GE ELECTIVE: POLI B201 AMERICAN NATIONAL GOVERNMENT
    (823, 11669, 2, 1),       -- FREE ELECTIVE: ENGL B262 INTRO TO TECHNICAL WRITING
    (823, 9924, 2, 1),        -- GE ELECTIVE: ECON B221 MICROECONOMICS

    /* FOURTH YEAR ENROLLMENTS */

    /* FALL 2025 */
    (823, 18259, 2, 1),       -- MATH 300/400 ELECTIVE: MATH B399 INDEPENDENT STUDY
    (823, 7162, 2, 1),        -- FREE ELECTIVE: CSCI B145 OBJECT-ORIENTED PROGRAMMING I
    (823, 10049, 2, 1),       -- FREE ELECTIVE: ECON B222 MACROECONOMICS
    (823, 7907, 2, 2),        -- FREE ELECTIVE: AFAM B201 INTRO AFRICAN-AMER STUDIES I
    (823, 4661, 2, 2),        -- GE ELECTIVE: MUSC B110 INTRODUCTION TO MUSIC

    /* SPRING 2026 */
    (823, 9575, 2, 2),        -- FREE ELECTIVE: PHYS B212 ESSENTIALS OF PHYSICS II
    (823, 6282, 2, 2),        -- FREE ELECTIVE: GEOG B121 WORLD REGIONAL GEOGRAPHY
    (823, 4375, 2, 3),        -- FREE ELECTIVE: ARTH B106 HISTORY OF WESTERN ART II
    (823, 3551, 2, 1),        -- FREE ELECTIVE: HIST B102 EURO CIV FROM THE MID-17TH CEN
    (823, 45, 2, 1);          -- GE ELECTIVE: ARTS B100 WORKSHOP FOR NON-MAJORS


-- STUDENT 824 (MATH ALUMNI)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2022 */
    (824, 1035, 2, 3),        -- ENGL B101 COMPOSITION & RHETORIC
    (824, 5969, 2, 1),        -- MATH B115 PRECALCULUS MATHEMATICS
    (824, 2941, 2, 1),        -- CSCI B102 INTRODUCTION TO HTML & CSS
    (824, 1676, 2, 1),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (824, 6631, 2, 1),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2023 */
    (824, 3300, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (824, 7003, 2, 2),        -- MATH B141 CALCULUS I
    (824, 5824, 2, 2),        -- GE ELECTIVE: HIST B112 HIST US FROM 1865 TO PRESENT
    (824, 1945, 2, 2),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY
    (824, 2744, 2, 2),        -- GE ELECTIVE: ANTH B102 UNDERSTAND OTHER CULTURES

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2023 */
    (824, 7489, 2, 3),        -- MATH B174 DISCRETE MATH FOR COMPUTER SCI (TAKEN LATER THAN PLAN - NOT AVAILABLE EARLIER)
    (824, 7072, 2, 1),        -- MATH B142 CALCULUS II
    (824, 9477, 2, 1),        -- PHYS B211 ESSENTIALS OF PHYSICS I
    (824, 9510, 2, 1),        -- PHYS B211L ESSENTIALS OF PHYSICS I LAB
    (824, 12589, 2, 1),       -- MATH B300 INTRODUCTION TO PROOF

    /* SPRING 2024 */
    (824, 10837, 2, 1),       -- MATH B240 CALCULUS III
    (824, 10920, 2, 2),       -- MATH B242 ELEMENTARY DIFFERENTIAL EQUATN
    (824, 18443, 2, 2),       -- MATH B401 HISTORY OF MATHEMATICS
    (824, 4174, 2, 2),        -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I
    (824, 2252, 2, 2),        -- GE ELECTIVE: SPAN B101 BEGINNING SPANISH I

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2024 */
    (824, 15792, 2, 3),       -- STAT B340 INTRO TO PROBABILITY AND STATS
    (824, 15306, 2, 1),       -- MATH B331 FOUNDATIONS OF GEOMETRY
    (824, 20642, 2, 1),       -- MATH B450 ANALYSIS I
    (824, 5020, 2, 1),        -- GE ELECTIVE: HIST B111 HIST AM FROM DISCOVERY TO 1865
    (824, 3657, 2, 1),        -- GE ELECTIVE: SPAN B102 BEGINNING SPANISH II

    /* SPRING 2025 */
    (824, 20756, 2, 1),       -- MATH B451 ANALYSIS II
    (824, 7214, 2, 2),        -- FREE ELECTIVE: CSCI B146 OBJECT-ORIENTED PROGRAMMING II
    (824, 8255, 2, 2),        -- GE ELECTIVE: POLI B201 AMERICAN NATIONAL GOVERNMENT
    (824, 11669, 2, 2),       -- FREE ELECTIVE: ENGL B262 INTRO TO TECHNICAL WRITING
    (824, 9924, 2, 2),        -- GE ELECTIVE: ECON B221 MICROECONOMICS

    /* FOURTH YEAR ENROLLMENTS */

    /* FALL 2025 */
    (824, 18259, 2, 3),       -- MATH 300/400 ELECTIVE: MATH B399 INDEPENDENT STUDY
    (824, 7162, 2, 1),        -- FREE ELECTIVE: CSCI B145 OBJECT-ORIENTED PROGRAMMING I
    (824, 10049, 2, 1),       -- FREE ELECTIVE: ECON B222 MACROECONOMICS
    (824, 7907, 2, 1),        -- FREE ELECTIVE: AFAM B201 INTRO AFRICAN-AMER STUDIES I
    (824, 4661, 2, 1),        -- GE ELECTIVE: MUSC B110 INTRODUCTION TO MUSIC

    /* SPRING 2026 */
    (824, 9575, 2, 1),        -- FREE ELECTIVE: PHYS B212 ESSENTIALS OF PHYSICS II
    (824, 6282, 2, 2),        -- FREE ELECTIVE: GEOG B121 WORLD REGIONAL GEOGRAPHY
    (824, 4375, 2, 2),        -- FREE ELECTIVE: ARTH B106 HISTORY OF WESTERN ART II
    (824, 3551, 2, 2),        -- FREE ELECTIVE: HIST B102 EURO CIV FROM THE MID-17TH CEN
    (824, 45, 2, 2);          -- GE ELECTIVE: ARTS B100 WORKSHOP FOR NON-MAJORS


-- 2 Professors are taking couuses
    -- Dr. Erdei took Spanish I last semester and is taking Spanish I this semester
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    (236, 2042, 2, 3),      -- SPANISH I: SPRING 2026
    (236, 2058, 2, 2)       -- SPANISH II: FALL 2026
 
    -- Dr. Pawelek  took ISAT B104 2 years ago, ISAT B320 and ISAT B145
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    (236, 2042, 2, 3),      -- ISAT  B104 2 YEARS AGO
    (236, 2042, 2, 3),      -- ISAT B320: LAST YEAR
    (236, 2058, 2, 2)       -- ISAT B145: LAST YEAR
    

/* ==================================================================
		NOTES
===================================================================== */
-- SUBSTRING pulls out part of a piece of text, given where to start and how many characters to take.
--   text:   the column or string to cut from
--   start:  the position of the first character to take (counting starts at 1)
--   length: how many characters to take
-- CHARINDEX finds the position of a character, so you can start or stop at that
-- character instead of at a fixed number.
-- UNOIN ALL: does not merge duplicats
-- LTRIM and RTRIM: remove an spaces from the left and right of a selected text

/* ==================================================================
   NOTES: MATH ENROLLMENT GAPS (765-824)
   - Based on the USCB B.S. Mathematics 4-year sample plan.
   - Classes only assigned in terms they appear in CourseOfferings
     (Fall 2022 - Fall 2026, no summers).
   - Many upper-level MATH classes are rarely offered, so some are
     taken later/earlier than planned ("TAKEN LATER THAN PLAN").
   - Alumni missing MATH B230, B410, B480 (not offered when eligible).
   - Current students still missing MATH B230, B450, B411/B451, B480
     (not offered in any term reached yet).
   - Missing slots filled with GE/free electives offered that term.
   - Same classes per classification; grades are mock data.
   ================================================================== */