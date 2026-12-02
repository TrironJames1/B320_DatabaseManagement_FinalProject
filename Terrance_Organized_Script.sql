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
VALUES ('Incoming'), ('Freshman'), ('Sophomore'), ('Junior'), ('Senior'), ('Alumni');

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
        (0, 'Incoming'), (1, 'Freshman'), (2, 'Sophomore'),
        (3, 'Junior'),   (4, 'Senior'),   (5, 'Alumni')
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
	                     positions 0-9 = Incoming, 10-19 = Freshman, ...

	JOIN Classifications
	  Turns the description (e.g. 'Freshman') into the real
	  ClassificationID from the Classifications table, so the
	  foreign key always gets a valid ID, even if IDs change.

	SET
	  Saves the major name and the ClassificationID into Persons.

	Example: PersonalID 720 -> rn 75
	  75 / 60 = 1           -> Major 2
	  (75 % 60) / 10 = 1    -> Freshman -> ClassificationID looked up

	Note: descriptions in Classes must be spelled exactly like the
	      ones in the Classifications table, or those students get no classification.
   ============================================================ */


/* ==================================================================
   INCOMING STUDENTS (645-654)
   First semester, Fall 2026.
   All classes Enrolled (status 1), no grades yet.
   ================================================================== */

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
   Completed first year (Fall 2025, Spring 2026) with grades.
   Enrolled (status 1) in second-year classes.
   ================================================================== */

-- STUDENT 655
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FALL 2025 */
    (655, 3566, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (655, 5997, 2, 2),        -- MATH B115 PRE-CALCULUS
    (655, 1215, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (655, 1446, 2, 1),        -- GENERAL EDUCATION ELECTIVE
    (655, 370, 2, 1),         -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2026 */
    (655, 4066, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (655, 7019, 2, 3),        -- MATH B141 CALCULUS I
    (655, 7337, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (655, 3397, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (655, 45, 2, 1);          -- GENERAL EDUCATION ELECTIVE

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES

    /* SECOND YEAR ENROLLMENTS */
    (655, 7179, 1),        -- ISAT B145 OOP I
    (655, 8124, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (655, 9447, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (655, 6221, 1),        -- GE NATURAL SCIENCE ELECTIVE WITH LAB
    (655, 7909, 1);        -- GE ELECTIVE

-- STUDENT 656
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES
    /* FALL 2025 */
    (656, 3566, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (656, 5997, 2, 2),        -- MATH B115 PRE-CALCULUS
    (656, 1215, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (656, 1446, 2, 1),        -- GENERAL EDUCATION ELECTIVE
    (656, 370, 2, 1),         -- GENERAL EDUCATION ELECTIVE
    /* SPRING 2026 */
    (656, 4066, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (656, 7019, 2, 3),        -- MATH B141 CALCULUS I
    (656, 7337, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (656, 3397, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (656, 45, 2, 1);          -- GENERAL EDUCATION ELECTIVE

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES

    /* SECOND YEAR ENROLLMENTS */
    (656, 7179, 1),        -- ISAT B145 OOP I
    (656, 8124, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (656, 9447, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (656, 6221, 1),        -- GE NATURAL SCIENCE ELECTIVE WITH LAB
    (656, 7909, 1);        -- GE ELECTIVE

-- STUDENT 657
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FALL 2025 */
    (657, 3566, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (657, 5997, 2, 2),        -- MATH B115 PRE-CALCULUS
    (657, 1215, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (657, 1446, 2, 1),        -- GENERAL EDUCATION ELECTIVE
    (657, 370, 2, 1),         -- GENERAL EDUCATION ELECTIVE
    
    /* SPRING 2026 */
    (657, 4066, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (657, 7019, 2, 3),        -- MATH B141 CALCULUS I
    (657, 7337, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (657, 3397, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (657, 45, 2, 1);          -- GENERAL EDUCATION ELECTIVE

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    /* SECOND YEAR ENROLLMENTS */
    (657, 7179, 1),        -- ISAT B145 OOP I
    (657, 8124, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (657, 9447, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (657, 6221, 1),        -- GE NATURAL SCIENCE ELECTIVE WITH LAB
    (657, 7909, 1);        -- GE ELECTIVE

-- STUDENT 658
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FALL 2025 */
    (658, 3566, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (658, 5997, 2, 2),        -- MATH B115 PRE-CALCULUS
    (658, 1215, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (658, 1446, 2, 1),        -- GENERAL EDUCATION ELECTIVE
    (658, 370, 2, 1),         -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2026 */
    (658, 4066, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (658, 7019, 2, 3),        -- MATH B141 CALCULUS I
    (658, 7337, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (658, 3397, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (658, 45, 2, 1);          -- GENERAL EDUCATION ELECTIVE

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES

    /* SECOND YEAR ENROLLMENTS */
    (658, 7179, 1),        -- ISAT B145 OOP I
    (658, 8124, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (658, 9447, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (658, 6221, 1),        -- GE NATURAL SCIENCE ELECTIVE WITH LAB
    (658, 7909, 1);        -- GE ELECTIVE

-- STUDENT 659
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FALL 2025 */
    (659, 3566, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (659, 5997, 2, 2),        -- MATH B115 PRE-CALCULUS
    (659, 1215, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (659, 1446, 2, 1),        -- GENERAL EDUCATION ELECTIVE
    (659, 370, 2, 1),         -- GENERAL EDUCATION ELECTIVE
    
    /* SPRING 2026 */
    (659, 4066, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (659, 7019, 2, 3),        -- MATH B141 CALCULUS I
    (659, 7337, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (659, 3397, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (659, 45, 2, 1);          -- GENERAL EDUCATION ELECTIVE

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES

    /* SECOND YEAR ENROLLMENTS */
    (659, 7179, 1),        -- ISAT B145 OOP I
    (659, 8124, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (659, 9447, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (659, 6221, 1),        -- GE NATURAL SCIENCE ELECTIVE WITH LAB
    (659, 7909, 1);        -- GE ELECTIVE

-- STUDENT 660
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FALL 2025 */
    (660, 3566, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (660, 5997, 2, 2),        -- MATH B115 PRE-CALCULUS
    (660, 1215, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (660, 1446, 2, 1),        -- GENERAL EDUCATION ELECTIVE
    (660, 370, 2, 1),         -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2026 */
    (660, 4066, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (660, 7019, 2, 3),        -- MATH B141 CALCULUS I
    (660, 7337, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (660, 3397, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (660, 45, 2, 1);          -- GENERAL EDUCATION ELECTIVE

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES

    /* SECOND YEAR ENROLLMENTS */
    (660, 7179, 1),        -- ISAT B145 OOP I
    (660, 8124, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (660, 9447, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (660, 6221, 1),        -- GE NATURAL SCIENCE ELECTIVE WITH LAB
    (660, 7909, 1);        -- GE ELECTIVE

-- STUDENT 661
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FALL 2025 */
    (661, 3566, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (661, 5997, 2, 2),        -- MATH B115 PRE-CALCULUS
    (661, 1215, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (661, 1446, 2, 1),        -- GENERAL EDUCATION ELECTIVE
    (661, 370, 2, 1),         -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2026 */
    (661, 4066, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (661, 7019, 2, 3),        -- MATH B141 CALCULUS I
    (661, 7337, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (661, 3397, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (661, 45, 2, 1);          -- GENERAL EDUCATION ELECTIVE

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES

    /* SECOND YEAR ENROLLMENTS */
    (661, 7179, 1),        -- ISAT B145 OOP I
    (661, 8124, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (661, 9447, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (661, 6221, 1),        -- GE NATURAL SCIENCE ELECTIVE WITH LAB
    (661, 7909, 1);        -- GE ELECTIVE

-- STUDENT 662
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FALL 2025 */
    (662, 3566, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (662, 5997, 2, 2),        -- MATH B115 PRE-CALCULUS
    (662, 1215, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (662, 1446, 2, 1),        -- GENERAL EDUCATION ELECTIVE
    (662, 370, 2, 1),         -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2026 */
    (662, 4066, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (662, 7019, 2, 3),        -- MATH B141 CALCULUS I
    (662, 7337, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (662, 3397, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (662, 45, 2, 1);          -- GENERAL EDUCATION ELECTIVE

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES

    /* SECOND YEAR ENROLLMENTS */
    (662, 7179, 1),        -- ISAT B145 OOP I
    (662, 8124, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (662, 9447, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (662, 6221, 1),        -- GE NATURAL SCIENCE ELECTIVE WITH LAB
    (662, 7909, 1);        -- GE ELECTIVE

-- STUDENT 663
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FALL 2025 */
    (663, 3566, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (663, 5997, 2, 2),        -- MATH B115 PRE-CALCULUS
    (663, 1215, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (663, 1446, 2, 1),        -- GENERAL EDUCATION ELECTIVE
    (663, 370, 2, 1),         -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2026 */
    (663, 4066, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (663, 7019, 2, 3),        -- MATH B141 CALCULUS I
    (663, 7337, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (663, 3397, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (663, 45, 2, 1);          -- GENERAL EDUCATION ELECTIVE

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES

    /* SECOND YEAR ENROLLMENTS */
    (663, 7179, 1),        -- ISAT B145 OOP I
    (663, 8124, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (663, 9447, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (663, 6221, 1),        -- GE NATURAL SCIENCE ELECTIVE WITH LAB
    (663, 7909, 1);        -- GE ELECTIVE

-- STUDENT 664
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FALL 2025 */
    (664, 3566, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (664, 5997, 2, 2),        -- MATH B115 PRE-CALCULUS
    (664, 1215, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (664, 1446, 2, 1),        -- GENERAL EDUCATION ELECTIVE
    (664, 370, 2, 1),         -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2026 */
    (664, 4066, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (664, 7019, 2, 3),        -- MATH B141 CALCULUS I
    (664, 7337, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (664, 3397, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (664, 45, 2, 1);        -- GENERAL EDUCATION ELECTIVE

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    
    /* SECOND YEAR ENROLLMENTS */
    (664, 7179, 1),        -- ISAT B145 OOP I
    (664, 8124, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (664, 9447, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (664, 6221, 1),        -- GE NATURAL SCIENCE ELECTIVE WITH LAB
    (664, 7909, 1);        -- GE ELECTIVE

/* ==================================================================
   THIRD YEAR STUDENTS (665-674)
   Completed first and second year (Fall 2024 - Spring 2026) with grades.
   Enrolled (status 1) in third-year classes, Fall 2026.
   ================================================================== */

-- STUDENT 665
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2024 */
    (665, 3564, 2, 2),        -- ISAT B102 INTRO TO HTML & CSS
    (665, 5990, 2, 1),        -- MATH B115 PRE-CALCULUS
    (665, 1124, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (665, 1444, 2, 3),        -- GENERAL EDUCATION ELECTIVE
    (665, 13, 2, 1),          -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2025 */
    (665, 4064, 2, 2),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (665, 7016, 2, 1),        -- MATH B141 CALCULUS I
    (665, 7347, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (665, 3359, 2, 2),        -- ENGL B102 COMPOSITION AND LITERATURE
    (665, 7922, 2, 1),        -- GENERAL EDUCATION ELECTIVE

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2025 */
    (665, 7177, 2, 2),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING
    (665, 8122, 2, 3),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (665, 9445, 2, 2),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (665, 4929, 2, 1),        -- GENERAL EDUCATION ELECTIVE (WITH LAB)
    (665, 45, 2, 1),          -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2026 */
    (665, 7226, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (665, 9034, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (665, 9565, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (665, 4913, 2, 1),        -- GE NATURAL SCIENCE ELECTIVE
    (665, 10851, 2, 1);       -- STAT B240 FUNDAMENTAL OF PROBABILITY & STATISTICS

/* UP COMING CLASS */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    /* FALL 2026 */
    (665, 14229, 1),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (665, 17155, 1),       -- MGMT B371 PRINCIPLE OF MANAGEMENT AND LEADERSHIP
    (665, 16233, 1),       -- ISAT B350 INTRODUCTION TO DATA STRUCTURES AND ALGORITHMS
    (665, 2171, 1),        -- GE EDUCATION (GE) ELECTIVE
    (665, 14013, 1);       -- ISAT B317 DIGITAL FORENSICS


-- STUDENT 666
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2024 */
    (666, 3564, 2, 2),        -- ISAT B102 INTRO TO HTML & CSS
    (666, 5990, 2, 1),        -- MATH B115 PRE-CALCULUS
    (666, 1124, 2, 3),        -- ENGL B101 COMPOSITION AND RHETORIC
    (666, 1444, 2, 1),        -- GENERAL EDUCATION ELECTIVE
    (666, 13, 2, 1),          -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2025 */
    (666, 4064, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (666, 7016, 2, 3),        -- MATH B141 CALCULUS I
    (666, 7347, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (666, 3359, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (666, 7922, 2, 1),        -- GENERAL EDUCATION ELECTIVE

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2025 */
    (666, 7177, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING
    (666, 8122, 2, 2),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (666, 9445, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (666, 4929, 2, 2),        -- GENERAL EDUCATION ELECTIVE (WITH LAB)
    (666, 45, 2, 1),          -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2026 */
    (666, 7226, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (666, 9034, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (666, 9565, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (666, 4913, 2, 1),        -- GE NATURAL SCIENCE ELECTIVE
    (666, 10851, 2, 1);       -- STAT B240 FUNDAMENTAL OF PROBABILITY & STATISTICS

/* UP COMING CLASS */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    /* FALL 2026 */
    (666, 14229, 1),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (666, 17155, 1),       -- MGMT B371 PRINCIPLE OF MANAGEMENT AND LEADERSHIP
    (666, 16233, 1),       -- ISAT B350 INTRODUCTION TO DATA STRUCTURES AND ALGORITHMS
    (666, 2171, 1),        -- GE EDUCATION (GE) ELECTIVE
    (666, 14013, 1);       -- ISAT B317 DIGITAL FORENSICS


-- STUDENT 667
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2024 */
    (667, 3564, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (667, 5990, 2, 1),        -- MATH B115 PRE-CALCULUS
    (667, 1124, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (667, 1444, 2, 1),        -- GENERAL EDUCATION ELECTIVE
    (667, 13, 2, 1),          -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2025 */
    (667, 4064, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (667, 7016, 2, 3),        -- MATH B141 CALCULUS I
    (667, 7347, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (667, 3359, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (667, 7922, 2, 1),        -- GENERAL EDUCATION ELECTIVE

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2025 */
    (667, 7177, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING
    (667, 8122, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (667, 9445, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (667, 4929, 2, 1),        -- GENERAL EDUCATION ELECTIVE (WITH LAB)
    (667, 45, 2, 1),          -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2026 */
    (667, 7226, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (667, 9034, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (667, 9565, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (667, 4913, 2, 1),        -- GE NATURAL SCIENCE ELECTIVE
    (667, 10851, 2, 1);       -- STAT B240 FUNDAMENTAL OF PROBABILITY & STATISTICS

/* UP COMING CLASS */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    /* FALL 2026 */
    (667, 14229, 1),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (667, 17155, 1),       -- MGMT B371 PRINCIPLE OF MANAGEMENT AND LEADERSHIP
    (667, 16233, 1),       -- ISAT B350 INTRODUCTION TO DATA STRUCTURES AND ALGORITHMS
    (667, 2171, 1),        -- GE EDUCATION (GE) ELECTIVE
    (667, 14013, 1);       -- ISAT B317 DIGITAL FORENSICS


-- STUDENT 668
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2024 */
    (668, 3564, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (668, 5990, 2, 1),        -- MATH B115 PRE-CALCULUS
    (668, 1124, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (668, 1444, 2, 1),        -- GENERAL EDUCATION ELECTIVE
    (668, 13, 2, 1),          -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2025 */
    (668, 4064, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (668, 7016, 2, 3),        -- MATH B141 CALCULUS I
    (668, 7347, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (668, 3359, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (668, 7922, 2, 1),        -- GENERAL EDUCATION ELECTIVE

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2025 */
    (668, 7177, 2, 2),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING
    (668, 8122, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (668, 9445, 2, 2),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (668, 4929, 2, 1),        -- GENERAL EDUCATION ELECTIVE (WITH LAB)
    (668, 45, 2, 1),          -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2026 */
    (668, 7226, 2, 2),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (668, 9034, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (668, 9565, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (668, 4913, 2, 1),        -- GE NATURAL SCIENCE ELECTIVE
    (668, 10851, 2, 1);       -- STAT B240 FUNDAMENTAL OF PROBABILITY & STATISTICS

/* UP COMING CLASS */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    /* FALL 2026 */
    (668, 14229, 1),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (668, 17155, 1),       -- MGMT B371 PRINCIPLE OF MANAGEMENT AND LEADERSHIP
    (668, 16233, 1),       -- ISAT B350 INTRODUCTION TO DATA STRUCTURES AND ALGORITHMS
    (668, 2171, 1),        -- GE EDUCATION (GE) ELECTIVE
    (668, 14013, 1);       -- ISAT B317 DIGITAL FORENSICS


-- STUDENT 669
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2024 */
    (669, 3564, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (669, 5990, 2, 3),        -- MATH B115 PRE-CALCULUS
    (669, 1124, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (669, 1444, 2, 1),        -- GENERAL EDUCATION ELECTIVE
    (669, 13, 2, 1),          -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2025 */
    (669, 4064, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (669, 7016, 2, 3),        -- MATH B141 CALCULUS I
    (669, 7347, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (669, 3359, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (669, 7922, 2, 1),        -- GENERAL EDUCATION ELECTIVE

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2025 */
    (669, 7177, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING
    (669, 8122, 2, 2),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (669, 9445, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (669, 4929, 2, 2),        -- GENERAL EDUCATION ELECTIVE (WITH LAB)
    (669, 45, 2, 1),          -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2026 */
    (669, 7226, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (669, 9034, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (669, 9565, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (669, 4913, 2, 1),        -- GE NATURAL SCIENCE ELECTIVE
    (669, 10851, 2, 1);       -- STAT B240 FUNDAMENTAL OF PROBABILITY & STATISTICS

/* UP COMING CLASS */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    /* FALL 2026 */
    (669, 14229, 1),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (669, 17155, 1),       -- MGMT B371 PRINCIPLE OF MANAGEMENT AND LEADERSHIP
    (669, 16233, 1),       -- ISAT B350 INTRODUCTION TO DATA STRUCTURES AND ALGORITHMS
    (669, 2171, 1),        -- GE EDUCATION (GE) ELECTIVE
    (669, 14013, 1);       -- ISAT B317 DIGITAL FORENSICS


-- STUDENT 670
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2024 */
    (670, 3564, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (670, 5990, 2, 3),        -- MATH B115 PRE-CALCULUS
    (670, 1124, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (670, 1444, 2, 1),        -- GENERAL EDUCATION ELECTIVE
    (670, 13, 2, 1),          -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2025 */
    (670, 4064, 2, 3),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (670, 7016, 2, 3),        -- MATH B141 CALCULUS I
    (670, 7347, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (670, 3359, 2, 2),        -- ENGL B102 COMPOSITION AND LITERATURE
    (670, 7922, 2, 1),        -- GENERAL EDUCATION ELECTIVE

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2025 */
    (670, 7177, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING
    (670, 8122, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (670, 9445, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (670, 4929, 2, 1),        -- GENERAL EDUCATION ELECTIVE (WITH LAB)
    (670, 45, 2, 2),          -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2026 */
    (670, 7226, 2, 2),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (670, 9034, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (670, 9565, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (670, 4913, 2, 2),        -- GE NATURAL SCIENCE ELECTIVE
    (670, 10851, 2, 1);       -- STAT B240 FUNDAMENTAL OF PROBABILITY & STATISTICS

/* UP COMING CLASS */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    /* FALL 2026 */
    (670, 14229, 1),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (670, 17155, 1),       -- MGMT B371 PRINCIPLE OF MANAGEMENT AND LEADERSHIP
    (670, 16233, 1),       -- ISAT B350 INTRODUCTION TO DATA STRUCTURES AND ALGORITHMS
    (670, 2171, 1),        -- GE EDUCATION (GE) ELECTIVE
    (670, 14013, 1);       -- ISAT B317 DIGITAL FORENSICS


-- STUDENT 671
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2024 */
    (671, 3564, 2, 2),        -- ISAT B102 INTRO TO HTML & CSS
    (671, 5990, 2, 1),        -- MATH B115 PRE-CALCULUS
    (671, 1124, 2, 2),        -- ENGL B101 COMPOSITION AND RHETORIC
    (671, 1444, 2, 1),        -- GENERAL EDUCATION ELECTIVE
    (671, 13, 2, 1),          -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2025 */
    (671, 4064, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (671, 7016, 2, 3),        -- MATH B141 CALCULUS I
    (671, 7347, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (671, 3359, 2, 2),        -- ENGL B102 COMPOSITION AND LITERATURE
    (671, 7922, 2, 1),        -- GENERAL EDUCATION ELECTIVE

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2025 */
    (671, 7177, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING
    (671, 8122, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (671, 9445, 2, 2),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (671, 4929, 2, 2),        -- GENERAL EDUCATION ELECTIVE (WITH LAB)
    (671, 45, 2, 1),          -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2026 */
    (671, 7226, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (671, 9034, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (671, 9565, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (671, 4913, 2, 1),        -- GE NATURAL SCIENCE ELECTIVE
    (671, 10851, 2, 2);       -- STAT B240 FUNDAMENTAL OF PROBABILITY & STATISTICS

/* UP COMING CLASS */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    /* FALL 2026 */
    (671, 14229, 1),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (671, 17155, 1),       -- MGMT B371 PRINCIPLE OF MANAGEMENT AND LEADERSHIP
    (671, 16233, 1),       -- ISAT B350 INTRODUCTION TO DATA STRUCTURES AND ALGORITHMS
    (671, 2171, 1),        -- GE EDUCATION (GE) ELECTIVE
    (671, 14013, 1);       -- ISAT B317 DIGITAL FORENSICS


-- STUDENT 672
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2024 */
    (672, 3564, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (672, 5990, 2, 3),        -- MATH B115 PRE-CALCULUS
    (672, 1124, 2, 2),        -- ENGL B101 COMPOSITION AND RHETORIC
    (672, 1444, 2, 2),        -- GENERAL EDUCATION ELECTIVE
    (672, 13, 2, 1),          -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2025 */
    (672, 4064, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (672, 7016, 2, 3),        -- MATH B141 CALCULUS I
    (672, 7347, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (672, 3359, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (672, 7922, 2, 1),        -- GENERAL EDUCATION ELECTIVE

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2025 */
    (672, 7177, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING
    (672, 8122, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (672, 9445, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (672, 4929, 2, 1),        -- GENERAL EDUCATION ELECTIVE (WITH LAB)
    (672, 45, 2, 1),          -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2026 */
    (672, 7226, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (672, 9034, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (672, 9565, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (672, 4913, 2, 1),        -- GE NATURAL SCIENCE ELECTIVE
    (672, 10851, 2, 1);       -- STAT B240 FUNDAMENTAL OF PROBABILITY & STATISTICS

/* UP COMING CLASS */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    /* FALL 2026 */
    (672, 14229, 1),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (672, 17155, 1),       -- MGMT B371 PRINCIPLE OF MANAGEMENT AND LEADERSHIP
    (672, 16233, 1),       -- ISAT B350 INTRODUCTION TO DATA STRUCTURES AND ALGORITHMS
    (672, 2171, 1),        -- GE EDUCATION (GE) ELECTIVE
    (672, 14013, 1);       -- ISAT B317 DIGITAL FORENSICS


-- STUDENT 673
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2024 */
    (673, 3564, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (673, 5990, 2, 1),        -- MATH B115 PRE-CALCULUS
    (673, 1124, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (673, 1444, 2, 1),        -- GENERAL EDUCATION ELECTIVE
    (673, 13, 2, 1),          -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2025 */
    (673, 4064, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (673, 7016, 2, 3),        -- MATH B141 CALCULUS I
    (673, 7347, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (673, 3359, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (673, 7922, 2, 1),        -- GENERAL EDUCATION ELECTIVE

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2025 */
    (673, 7177, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING
    (673, 8122, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (673, 9445, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (673, 4929, 2, 1),        -- GENERAL EDUCATION ELECTIVE (WITH LAB)
    (673, 45, 2, 1),          -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2026 */
    (673, 7226, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (673, 9034, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (673, 9565, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (673, 4913, 2, 1),        -- GE NATURAL SCIENCE ELECTIVE
    (673, 10851, 2, 1);       -- STAT B240 FUNDAMENTAL OF PROBABILITY & STATISTICS

/* UP COMING CLASS */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    /* FALL 2026 */
    (673, 14229, 1),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (673, 17155, 1),       -- MGMT B371 PRINCIPLE OF MANAGEMENT AND LEADERSHIP
    (673, 16233, 1),       -- ISAT B350 INTRODUCTION TO DATA STRUCTURES AND ALGORITHMS
    (673, 2171, 1),        -- GE EDUCATION (GE) ELECTIVE
    (673, 14013, 1);       -- ISAT B317 DIGITAL FORENSICS


-- STUDENT 674
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2024 */
    (674, 3564, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (674, 5990, 2, 1),        -- MATH B115 PRE-CALCULUS
    (674, 1124, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (674, 1444, 2, 1),        -- GENERAL EDUCATION ELECTIVE
    (674, 13, 2, 1),          -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2025 */
    (674, 4064, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (674, 7016, 2, 3),        -- MATH B141 CALCULUS I
    (674, 7347, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (674, 3359, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (674, 7922, 2, 1),        -- GENERAL EDUCATION ELECTIVE

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2025 */
    (674, 7177, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING
    (674, 8122, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (674, 9445, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (674, 4929, 2, 1),        -- GENERAL EDUCATION ELECTIVE (WITH LAB)
    (674, 45, 2, 1),          -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2026 */
    (674, 7226, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (674, 9034, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (674, 9565, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (674, 4913, 2, 1),        -- GE NATURAL SCIENCE ELECTIVE
    (674, 10851, 2, 1);       -- STAT B240 FUNDAMENTAL OF PROBABILITY & STATISTICS

/* UP COMING CLASS */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    /* FALL 2026 */
    (674, 14229, 1),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (674, 17155, 1),       -- MGMT B371 PRINCIPLE OF MANAGEMENT AND LEADERSHIP
    (674, 16233, 1),       -- ISAT B350 INTRODUCTION TO DATA STRUCTURES AND ALGORITHMS
    (674, 2171, 1),        -- GE EDUCATION (GE) ELECTIVE
    (674, 14013, 1);       -- ISAT B317 DIGITAL FORENSICS


/* ==================================================================
   FOURTH YEAR STUDENTS (675-684)
   Completed three years (Fall 2023 - Spring 2026) with grades.
   Enrolled (status 1) in senior fall, Fall 2026.
   ================================================================== */

-- STUDENT 675
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2023 */
    (675, 3562, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (675, 5976, 2, 1),        -- MATH B115 PRE-CALCULUS
    (675, 1081, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (675, 1440, 2, 1),        -- GE ELECTIVE: HIST B101 EUROPEAN CIVILIZATION TO MID-17TH CENTURY
    (675, 9, 2, 1),           -- GE ELECTIVE: ARTS B100 WORKSHOP FOR NON-MAJORS

    /* SPRING 2024 */
    (675, 4062, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (675, 7009, 2, 3),        -- MATH B141 CALCULUS I
    (675, 7345, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (675, 3328, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (675, 7920, 2, 1),        -- GE ELECTIVE: AFAM B201 INTRO TO AFRICAN-AMERICAN STUDIES I

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2024 */
    (675, 7175, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING I
    (675, 8120, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (675, 9443, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (675, 641, 2, 1),         -- GE NATURAL SCIENCE (WITH LAB): BIOL B101 BIOLOGICAL PRINCIPLES I
    (675, 1895, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

    /* SPRING 2025 */
    (675, 7226, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (675, 9034, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (675, 9564, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (675, 4913, 2, 1),        -- GE NATURAL SCIENCE: CHEM B111 GENERAL CHEMISTRY I
    (675, 10851, 2, 1),       -- STAT B240 FUNDAMENTALS OF PROBABILITY & STATISTICS

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2025 */
    (675, 14225, 2, 1),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (675, 17148, 2, 2),       -- MGMT B371 PRINCIPLES OF MANAGEMENT AND LEADERSHIP
    (675, 16229, 2, 1),       -- ISAT B350 INTRO TO DATA STRUCTURES & ALGORITHMS
    (675, 2151, 2, 1),        -- GE ELECTIVE: SPAN B101 BEGINNING SPANISH I
    (675, 14011, 2, 2),       -- ISAT B317 DIGITAL FORENSICS

    /* SPRING 2026 */
    (675, 14437, 2, 2),       -- ISAT B321 DATABASE-DRIVEN APPLICATIONS DEVELOPMENT
    (675, 19125, 2, 1),       -- ISAT B416 INTRO TO COMPUTER NETWORKS
    (675, 11671, 2, 1),       -- ENGL B262 INTRODUCTION TO TECHNICAL WRITING
    (675, 9082, 2, 2),        -- GE ELECTIVE: ARTS B210 PAINTING I
    (675, 14065, 2, 2);       -- ISAT B318 ETHICAL HACKING

/* UP COMING CLASS - SENIOR YEAR */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (675, 18433, 1),          -- ISAT B401 INFORMATION SECURITY PRINCIPLES
    (675, 20184, 1),          -- ISAT B437 INFORMATION TECHNOLOGY PROJECT MANAGEMENT
    (675, 3667, 1),           -- GE ELECTIVE: SPAN B102 BEGINNING SPANISH II
    (675, 18681, 1);          -- CONCENTRATION ELECTIVE: ISAT B409 SPECIAL TOPICS IN SECURITY (B415/B455 NOT OFFERED)


-- STUDENT 676
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2023 */
    (676, 3562, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (676, 5976, 2, 1),        -- MATH B115 PRE-CALCULUS
    (676, 1081, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (676, 1440, 2, 1),        -- GE ELECTIVE: HIST B101 EUROPEAN CIVILIZATION TO MID-17TH CENTURY
    (676, 9, 2, 1),           -- GE ELECTIVE: ARTS B100 WORKSHOP FOR NON-MAJORS

    /* SPRING 2024 */
    (676, 4062, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (676, 7009, 2, 3),        -- MATH B141 CALCULUS I
    (676, 7345, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (676, 3328, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (676, 7920, 2, 1),        -- GE ELECTIVE: AFAM B201 INTRO TO AFRICAN-AMERICAN STUDIES I

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2024 */
    (676, 7175, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING I
    (676, 8120, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (676, 9443, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (676, 641, 2, 1),         -- GE NATURAL SCIENCE (WITH LAB): BIOL B101 BIOLOGICAL PRINCIPLES I
    (676, 1895, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

    /* SPRING 2025 */
    (676, 7226, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (676, 9034, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (676, 9564, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (676, 4913, 2, 1),        -- GE NATURAL SCIENCE: CHEM B111 GENERAL CHEMISTRY I
    (676, 10851, 2, 1),       -- STAT B240 FUNDAMENTALS OF PROBABILITY & STATISTICS

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2025 */
    (676, 14225, 2, 1),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (676, 17148, 2, 2),       -- MGMT B371 PRINCIPLES OF MANAGEMENT AND LEADERSHIP
    (676, 16229, 2, 1),       -- ISAT B350 INTRO TO DATA STRUCTURES & ALGORITHMS
    (676, 2151, 2, 1),        -- GE ELECTIVE: SPAN B101 BEGINNING SPANISH I
    (676, 14011, 2, 2),       -- ISAT B317 DIGITAL FORENSICS

    /* SPRING 2026 */
    (676, 14437, 2, 1),       -- ISAT B321 DATABASE-DRIVEN APPLICATIONS DEVELOPMENT
    (676, 19125, 2, 1),       -- ISAT B416 INTRO TO COMPUTER NETWORKS
    (676, 11671, 2, 1),       -- ENGL B262 INTRODUCTION TO TECHNICAL WRITING
    (676, 9082, 2, 2),        -- GE ELECTIVE: ARTS B210 PAINTING I
    (676, 14065, 2, 2);       -- ISAT B318 ETHICAL HACKING

/* UP COMING CLASS - SENIOR YEAR */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (676, 18433, 1),          -- ISAT B401 INFORMATION SECURITY PRINCIPLES
    (676, 20184, 1),          -- ISAT B437 INFORMATION TECHNOLOGY PROJECT MANAGEMENT
    (676, 3667, 1),           -- GE ELECTIVE: SPAN B102 BEGINNING SPANISH II
    (676, 18681, 1);          -- CONCENTRATION ELECTIVE: ISAT B409 SPECIAL TOPICS IN SECURITY (B415/B455 NOT OFFERED)


-- STUDENT 677
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2023 */
    (677, 3562, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (677, 5976, 2, 1),        -- MATH B115 PRE-CALCULUS
    (677, 1081, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (677, 1440, 2, 1),        -- GE ELECTIVE: HIST B101 EUROPEAN CIVILIZATION TO MID-17TH CENTURY
    (677, 9, 2, 1),           -- GE ELECTIVE: ARTS B100 WORKSHOP FOR NON-MAJORS

    /* SPRING 2024 */
    (677, 4062, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (677, 7009, 2, 3),        -- MATH B141 CALCULUS I
    (677, 7345, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (677, 3328, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (677, 7920, 2, 1),        -- GE ELECTIVE: AFAM B201 INTRO TO AFRICAN-AMERICAN STUDIES I

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2024 */
    (677, 7175, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING I
    (677, 8120, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (677, 9443, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (677, 641, 2, 1),         -- GE NATURAL SCIENCE (WITH LAB): BIOL B101 BIOLOGICAL PRINCIPLES I
    (677, 1895, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

    /* SPRING 2025 */
    (677, 7226, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (677, 9034, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (677, 9564, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (677, 4913, 2, 1),        -- GE NATURAL SCIENCE: CHEM B111 GENERAL CHEMISTRY I
    (677, 10851, 2, 1),       -- STAT B240 FUNDAMENTALS OF PROBABILITY & STATISTICS

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2025 */
    (677, 14225, 2, 1),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (677, 17148, 2, 2),       -- MGMT B371 PRINCIPLES OF MANAGEMENT AND LEADERSHIP
    (677, 16229, 2, 1),       -- ISAT B350 INTRO TO DATA STRUCTURES & ALGORITHMS
    (677, 2151, 2, 1),        -- GE ELECTIVE: SPAN B101 BEGINNING SPANISH I
    (677, 14011, 2, 2),       -- ISAT B317 DIGITAL FORENSICS

    /* SPRING 2026 */
    (677, 14437, 2, 1),       -- ISAT B321 DATABASE-DRIVEN APPLICATIONS DEVELOPMENT
    (677, 19125, 2, 1),       -- ISAT B416 INTRO TO COMPUTER NETWORKS
    (677, 11671, 2, 1),       -- ENGL B262 INTRODUCTION TO TECHNICAL WRITING
    (677, 9082, 2, 2),        -- GE ELECTIVE: ARTS B210 PAINTING I
    (677, 14065, 2, 2);       -- ISAT B318 ETHICAL HACKING

/* UP COMING CLASS - SENIOR YEAR */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (677, 18433, 1),          -- ISAT B401 INFORMATION SECURITY PRINCIPLES
    (677, 20184, 1),          -- ISAT B437 INFORMATION TECHNOLOGY PROJECT MANAGEMENT
    (677, 3667, 1),           -- GE ELECTIVE: SPAN B102 BEGINNING SPANISH II
    (677, 18681, 1);          -- CONCENTRATION ELECTIVE: ISAT B409 SPECIAL TOPICS IN SECURITY (B415/B455 NOT OFFERED)


-- STUDENT 678
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2023 */
    (678, 3562, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (678, 5976, 2, 1),        -- MATH B115 PRE-CALCULUS
    (678, 1081, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (678, 1440, 2, 1),        -- GE ELECTIVE: HIST B101 EUROPEAN CIVILIZATION TO MID-17TH CENTURY
    (678, 9, 2, 1),           -- GE ELECTIVE: ARTS B100 WORKSHOP FOR NON-MAJORS

    /* SPRING 2024 */
    (678, 4062, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (678, 7009, 2, 3),        -- MATH B141 CALCULUS I
    (678, 7345, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (678, 3328, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (678, 7920, 2, 1),        -- GE ELECTIVE: AFAM B201 INTRO TO AFRICAN-AMERICAN STUDIES I

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2024 */
    (678, 7175, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING I
    (678, 8120, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (678, 9443, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (678, 641, 2, 1),         -- GE NATURAL SCIENCE (WITH LAB): BIOL B101 BIOLOGICAL PRINCIPLES I
    (678, 1895, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

    /* SPRING 2025 */
    (678, 7226, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (678, 9034, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (678, 9564, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (678, 4913, 2, 1),        -- GE NATURAL SCIENCE: CHEM B111 GENERAL CHEMISTRY I
    (678, 10851, 2, 1),       -- STAT B240 FUNDAMENTALS OF PROBABILITY & STATISTICS

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2025 */
    (678, 14225, 2, 1),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (678, 17148, 2, 2),       -- MGMT B371 PRINCIPLES OF MANAGEMENT AND LEADERSHIP
    (678, 16229, 2, 2),       -- ISAT B350 INTRO TO DATA STRUCTURES & ALGORITHMS
    (678, 2151, 2, 2),        -- GE ELECTIVE: SPAN B101 BEGINNING SPANISH I
    (678, 14011, 2, 2),       -- ISAT B317 DIGITAL FORENSICS

    /* SPRING 2026 */
    (678, 14437, 2, 1),       -- ISAT B321 DATABASE-DRIVEN APPLICATIONS DEVELOPMENT
    (678, 19125, 2, 2),       -- ISAT B416 INTRO TO COMPUTER NETWORKS
    (678, 11671, 2, 2),       -- ENGL B262 INTRODUCTION TO TECHNICAL WRITING
    (678, 9082, 2, 1),        -- GE ELECTIVE: ARTS B210 PAINTING I
    (678, 14065, 2, 2);       -- ISAT B318 ETHICAL HACKING

/* UP COMING CLASS - SENIOR YEAR */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (678, 18433, 1),          -- ISAT B401 INFORMATION SECURITY PRINCIPLES
    (678, 20184, 1),          -- ISAT B437 INFORMATION TECHNOLOGY PROJECT MANAGEMENT
    (678, 3667, 1),           -- GE ELECTIVE: SPAN B102 BEGINNING SPANISH II
    (678, 18681, 1);          -- CONCENTRATION ELECTIVE: ISAT B409 SPECIAL TOPICS IN SECURITY (B415/B455 NOT OFFERED)


-- STUDENT 679
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2023 */
    (679, 3562, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (679, 5976, 2, 1),        -- MATH B115 PRE-CALCULUS
    (679, 1081, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (679, 1440, 2, 1),        -- GE ELECTIVE: HIST B101 EUROPEAN CIVILIZATION TO MID-17TH CENTURY
    (679, 9, 2, 1),           -- GE ELECTIVE: ARTS B100 WORKSHOP FOR NON-MAJORS

    /* SPRING 2024 */
    (679, 4062, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (679, 7009, 2, 3),        -- MATH B141 CALCULUS I
    (679, 7345, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (679, 3328, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (679, 7920, 2, 1),        -- GE ELECTIVE: AFAM B201 INTRO TO AFRICAN-AMERICAN STUDIES I

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2024 */
    (679, 7175, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING I
    (679, 8120, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (679, 9443, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (679, 641, 2, 1),         -- GE NATURAL SCIENCE (WITH LAB): BIOL B101 BIOLOGICAL PRINCIPLES I
    (679, 1895, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

    /* SPRING 2025 */
    (679, 7226, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (679, 9034, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (679, 9564, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (679, 4913, 2, 1),        -- GE NATURAL SCIENCE: CHEM B111 GENERAL CHEMISTRY I
    (679, 10851, 2, 1),       -- STAT B240 FUNDAMENTALS OF PROBABILITY & STATISTICS

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2025 */
    (679, 14225, 2, 1),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (679, 17148, 2, 1),       -- MGMT B371 PRINCIPLES OF MANAGEMENT AND LEADERSHIP
    (679, 16229, 2, 2),       -- ISAT B350 INTRO TO DATA STRUCTURES & ALGORITHMS
    (679, 2151, 2, 2),        -- GE ELECTIVE: SPAN B101 BEGINNING SPANISH I
    (679, 14011, 2, 1),       -- ISAT B317 DIGITAL FORENSICS

    /* SPRING 2026 */
    (679, 14437, 2, 3),       -- ISAT B321 DATABASE-DRIVEN APPLICATIONS DEVELOPMENT
    (679, 19125, 2, 3),       -- ISAT B416 INTRO TO COMPUTER NETWORKS
    (679, 11671, 2, 2),       -- ENGL B262 INTRODUCTION TO TECHNICAL WRITING
    (679, 9082, 2, 1),        -- GE ELECTIVE: ARTS B210 PAINTING I
    (679, 14065, 2, 2);       -- ISAT B318 ETHICAL HACKING

/* UP COMING CLASS - SENIOR YEAR */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (679, 18433, 1),          -- ISAT B401 INFORMATION SECURITY PRINCIPLES
    (679, 20184, 1),          -- ISAT B437 INFORMATION TECHNOLOGY PROJECT MANAGEMENT
    (679, 3667, 1),           -- GE ELECTIVE: SPAN B102 BEGINNING SPANISH II
    (679, 18681, 1);          -- CONCENTRATION ELECTIVE: ISAT B409 SPECIAL TOPICS IN SECURITY (B415/B455 NOT OFFERED)


-- STUDENT 680
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2023 */
    (680, 3562, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (680, 5976, 2, 1),        -- MATH B115 PRE-CALCULUS
    (680, 1081, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (680, 1440, 2, 1),        -- GE ELECTIVE: HIST B101 EUROPEAN CIVILIZATION TO MID-17TH CENTURY
    (680, 9, 2, 1),           -- GE ELECTIVE: ARTS B100 WORKSHOP FOR NON-MAJORS

    /* SPRING 2024 */
    (680, 4062, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (680, 7009, 2, 3),        -- MATH B141 CALCULUS I
    (680, 7345, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (680, 3328, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (680, 7920, 2, 1),        -- GE ELECTIVE: AFAM B201 INTRO TO AFRICAN-AMERICAN STUDIES I

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2024 */
    (680, 7175, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING I
    (680, 8120, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (680, 9443, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (680, 641, 2, 1),         -- GE NATURAL SCIENCE (WITH LAB): BIOL B101 BIOLOGICAL PRINCIPLES I
    (680, 1895, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

    /* SPRING 2025 */
    (680, 7226, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (680, 9034, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (680, 9564, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (680, 4913, 2, 1),        -- GE NATURAL SCIENCE: CHEM B111 GENERAL CHEMISTRY I
    (680, 10851, 2, 1),       -- STAT B240 FUNDAMENTALS OF PROBABILITY & STATISTICS

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2025 */
    (680, 14225, 2, 1),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (680, 17148, 2, 1),       -- MGMT B371 PRINCIPLES OF MANAGEMENT AND LEADERSHIP
    (680, 16229, 2, 2),       -- ISAT B350 INTRO TO DATA STRUCTURES & ALGORITHMS
    (680, 2151, 2, 3),        -- GE ELECTIVE: SPAN B101 BEGINNING SPANISH I
    (680, 14011, 2, 1),       -- ISAT B317 DIGITAL FORENSICS

    /* SPRING 2026 */
    (680, 14437, 2, 3),       -- ISAT B321 DATABASE-DRIVEN APPLICATIONS DEVELOPMENT
    (680, 19125, 2, 2),       -- ISAT B416 INTRO TO COMPUTER NETWORKS
    (680, 11671, 2, 2),       -- ENGL B262 INTRODUCTION TO TECHNICAL WRITING
    (680, 9082, 2, 1),        -- GE ELECTIVE: ARTS B210 PAINTING I
    (680, 14065, 2, 2);       -- ISAT B318 ETHICAL HACKING

/* UP COMING CLASS - SENIOR YEAR */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (680, 18433, 1),          -- ISAT B401 INFORMATION SECURITY PRINCIPLES
    (680, 20184, 1),          -- ISAT B437 INFORMATION TECHNOLOGY PROJECT MANAGEMENT
    (680, 3667, 1),           -- GE ELECTIVE: SPAN B102 BEGINNING SPANISH II
    (680, 18681, 1);          -- CONCENTRATION ELECTIVE: ISAT B409 SPECIAL TOPICS IN SECURITY (B415/B455 NOT OFFERED)


-- STUDENT 681
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2023 */
    (681, 3562, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (681, 5976, 2, 1),        -- MATH B115 PRE-CALCULUS
    (681, 1081, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (681, 1440, 2, 1),        -- GE ELECTIVE: HIST B101 EUROPEAN CIVILIZATION TO MID-17TH CENTURY
    (681, 9, 2, 1),           -- GE ELECTIVE: ARTS B100 WORKSHOP FOR NON-MAJORS

    /* SPRING 2024 */
    (681, 4062, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (681, 7009, 2, 3),        -- MATH B141 CALCULUS I
    (681, 7345, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (681, 3328, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (681, 7920, 2, 1),        -- GE ELECTIVE: AFAM B201 INTRO TO AFRICAN-AMERICAN STUDIES I

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2024 */
    (681, 7175, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING I
    (681, 8120, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (681, 9443, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (681, 641, 2, 1),         -- GE NATURAL SCIENCE (WITH LAB): BIOL B101 BIOLOGICAL PRINCIPLES I
    (681, 1895, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

    /* SPRING 2025 */
    (681, 7226, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (681, 9034, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (681, 9564, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (681, 4913, 2, 1),        -- GE NATURAL SCIENCE: CHEM B111 GENERAL CHEMISTRY I
    (681, 10851, 2, 1),       -- STAT B240 FUNDAMENTALS OF PROBABILITY & STATISTICS

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2025 */
    (681, 14225, 2, 1),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (681, 17148, 2, 1),       -- MGMT B371 PRINCIPLES OF MANAGEMENT AND LEADERSHIP
    (681, 16229, 2, 2),       -- ISAT B350 INTRO TO DATA STRUCTURES & ALGORITHMS
    (681, 2151, 2, 3),        -- GE ELECTIVE: SPAN B101 BEGINNING SPANISH I
    (681, 14011, 2, 1),       -- ISAT B317 DIGITAL FORENSICS

    /* SPRING 2026 */
    (681, 14437, 2, 2),       -- ISAT B321 DATABASE-DRIVEN APPLICATIONS DEVELOPMENT
    (681, 19125, 2, 2),       -- ISAT B416 INTRO TO COMPUTER NETWORKS
    (681, 11671, 2, 2),       -- ENGL B262 INTRODUCTION TO TECHNICAL WRITING
    (681, 9082, 2, 1),        -- GE ELECTIVE: ARTS B210 PAINTING I
    (681, 14065, 2, 2);       -- ISAT B318 ETHICAL HACKING

/* UP COMING CLASS - SENIOR YEAR */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (681, 18433, 1),          -- ISAT B401 INFORMATION SECURITY PRINCIPLES
    (681, 20184, 1),          -- ISAT B437 INFORMATION TECHNOLOGY PROJECT MANAGEMENT
    (681, 3667, 1),           -- GE ELECTIVE: SPAN B102 BEGINNING SPANISH II
    (681, 18681, 1);          -- CONCENTRATION ELECTIVE: ISAT B409 SPECIAL TOPICS IN SECURITY (B415/B455 NOT OFFERED)


-- STUDENT 682
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2023 */
    (682, 3562, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (682, 5976, 2, 1),        -- MATH B115 PRE-CALCULUS
    (682, 1081, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (682, 1440, 2, 1),        -- GE ELECTIVE: HIST B101 EUROPEAN CIVILIZATION TO MID-17TH CENTURY
    (682, 9, 2, 1),           -- GE ELECTIVE: ARTS B100 WORKSHOP FOR NON-MAJORS

    /* SPRING 2024 */
    (682, 4062, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (682, 7009, 2, 3),        -- MATH B141 CALCULUS I
    (682, 7345, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (682, 3328, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (682, 7920, 2, 1),        -- GE ELECTIVE: AFAM B201 INTRO TO AFRICAN-AMERICAN STUDIES I

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2024 */
    (682, 7175, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING I
    (682, 8120, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (682, 9443, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (682, 641, 2, 1),         -- GE NATURAL SCIENCE (WITH LAB): BIOL B101 BIOLOGICAL PRINCIPLES I
    (682, 1895, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

    /* SPRING 2025 */
    (682, 7226, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (682, 9034, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (682, 9564, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (682, 4913, 2, 1),        -- GE NATURAL SCIENCE: CHEM B111 GENERAL CHEMISTRY I
    (682, 10851, 2, 1),       -- STAT B240 FUNDAMENTALS OF PROBABILITY & STATISTICS

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2025 */
    (682, 14225, 2, 1),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (682, 17148, 2, 1),       -- MGMT B371 PRINCIPLES OF MANAGEMENT AND LEADERSHIP
    (682, 16229, 2, 3),       -- ISAT B350 INTRO TO DATA STRUCTURES & ALGORITHMS
    (682, 2151, 2, 1),        -- GE ELECTIVE: SPAN B101 BEGINNING SPANISH I
    (682, 14011, 2, 2),       -- ISAT B317 DIGITAL FORENSICS

    /* SPRING 2026 */
    (682, 14437, 2, 2),       -- ISAT B321 DATABASE-DRIVEN APPLICATIONS DEVELOPMENT
    (682, 19125, 2, 2),       -- ISAT B416 INTRO TO COMPUTER NETWORKS
    (682, 11671, 2, 2),       -- ENGL B262 INTRODUCTION TO TECHNICAL WRITING
    (682, 9082, 2, 1),        -- GE ELECTIVE: ARTS B210 PAINTING I
    (682, 14065, 2, 1);       -- ISAT B318 ETHICAL HACKING

/* UP COMING CLASS - SENIOR YEAR */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (682, 18433, 1),          -- ISAT B401 INFORMATION SECURITY PRINCIPLES
    (682, 20184, 1),          -- ISAT B437 INFORMATION TECHNOLOGY PROJECT MANAGEMENT
    (682, 3667, 1),           -- GE ELECTIVE: SPAN B102 BEGINNING SPANISH II
    (682, 18681, 1);          -- CONCENTRATION ELECTIVE: ISAT B409 SPECIAL TOPICS IN SECURITY (B415/B455 NOT OFFERED)


-- STUDENT 683
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2023 */
    (683, 3562, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (683, 5976, 2, 1),        -- MATH B115 PRE-CALCULUS
    (683, 1081, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (683, 1440, 2, 1),        -- GE ELECTIVE: HIST B101 EUROPEAN CIVILIZATION TO MID-17TH CENTURY
    (683, 9, 2, 1),           -- GE ELECTIVE: ARTS B100 WORKSHOP FOR NON-MAJORS

    /* SPRING 2024 */
    (683, 4062, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (683, 7009, 2, 3),        -- MATH B141 CALCULUS I
    (683, 7345, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (683, 3328, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (683, 7920, 2, 1),        -- GE ELECTIVE: AFAM B201 INTRO TO AFRICAN-AMERICAN STUDIES I

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2024 */
    (683, 7175, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING I
    (683, 8120, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (683, 9443, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (683, 641, 2, 1),         -- GE NATURAL SCIENCE (WITH LAB): BIOL B101 BIOLOGICAL PRINCIPLES I
    (683, 1895, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

    /* SPRING 2025 */
    (683, 7226, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (683, 9034, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (683, 9564, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (683, 4913, 2, 1),        -- GE NATURAL SCIENCE: CHEM B111 GENERAL CHEMISTRY I
    (683, 10851, 2, 1),       -- STAT B240 FUNDAMENTALS OF PROBABILITY & STATISTICS

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2025 */
    (683, 14225, 2, 1),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (683, 17148, 2, 3),       -- MGMT B371 PRINCIPLES OF MANAGEMENT AND LEADERSHIP
    (683, 16229, 2, 2),       -- ISAT B350 INTRO TO DATA STRUCTURES & ALGORITHMS
    (683, 2151, 2, 1),        -- GE ELECTIVE: SPAN B101 BEGINNING SPANISH I
    (683, 14011, 2, 2),       -- ISAT B317 DIGITAL FORENSICS

    /* SPRING 2026 */
    (683, 14437, 2, 2),       -- ISAT B321 DATABASE-DRIVEN APPLICATIONS DEVELOPMENT
    (683, 19125, 2, 1),       -- ISAT B416 INTRO TO COMPUTER NETWORKS
    (683, 11671, 2, 2),       -- ENGL B262 INTRODUCTION TO TECHNICAL WRITING
    (683, 9082, 2, 2),        -- GE ELECTIVE: ARTS B210 PAINTING I
    (683, 14065, 2, 2);       -- ISAT B318 ETHICAL HACKING

/* UP COMING CLASS - SENIOR YEAR */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (683, 18433, 1),          -- ISAT B401 INFORMATION SECURITY PRINCIPLES
    (683, 20184, 1),          -- ISAT B437 INFORMATION TECHNOLOGY PROJECT MANAGEMENT
    (683, 3667, 1),           -- GE ELECTIVE: SPAN B102 BEGINNING SPANISH II
    (683, 18681, 1);          -- CONCENTRATION ELECTIVE: ISAT B409 SPECIAL TOPICS IN SECURITY (B415/B455 NOT OFFERED)


-- STUDENT 684
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2023 */
    (684, 3562, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (684, 5976, 2, 1),        -- MATH B115 PRE-CALCULUS
    (684, 1081, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (684, 1440, 2, 1),        -- GE ELECTIVE: HIST B101 EUROPEAN CIVILIZATION TO MID-17TH CENTURY
    (684, 9, 2, 1),           -- GE ELECTIVE: ARTS B100 WORKSHOP FOR NON-MAJORS

    /* SPRING 2024 */
    (684, 4062, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (684, 7009, 2, 3),        -- MATH B141 CALCULUS I
    (684, 7345, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (684, 3328, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (684, 7920, 2, 1),        -- GE ELECTIVE: AFAM B201 INTRO TO AFRICAN-AMERICAN STUDIES I

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2024 */
    (684, 7175, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING I
    (684, 8120, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (684, 9443, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (684, 641, 2, 1),         -- GE NATURAL SCIENCE (WITH LAB): BIOL B101 BIOLOGICAL PRINCIPLES I
    (684, 1895, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

    /* SPRING 2025 */
    (684, 7226, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (684, 9034, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (684, 9564, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (684, 4913, 2, 1),        -- GE NATURAL SCIENCE: CHEM B111 GENERAL CHEMISTRY I
    (684, 10851, 2, 1),       -- STAT B240 FUNDAMENTALS OF PROBABILITY & STATISTICS

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2025 */
    (684, 14225, 2, 1),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (684, 17148, 2, 3),       -- MGMT B371 PRINCIPLES OF MANAGEMENT AND LEADERSHIP
    (684, 16229, 2, 1),       -- ISAT B350 INTRO TO DATA STRUCTURES & ALGORITHMS
    (684, 2151, 2, 1),        -- GE ELECTIVE: SPAN B101 BEGINNING SPANISH I
    (684, 14011, 2, 2),       -- ISAT B317 DIGITAL FORENSICS

    /* SPRING 2026 */
    (684, 14437, 2, 2),       -- ISAT B321 DATABASE-DRIVEN APPLICATIONS DEVELOPMENT
    (684, 19125, 2, 1),       -- ISAT B416 INTRO TO COMPUTER NETWORKS
    (684, 11671, 2, 1),       -- ENGL B262 INTRODUCTION TO TECHNICAL WRITING
    (684, 9082, 2, 2),        -- GE ELECTIVE: ARTS B210 PAINTING I
    (684, 14065, 2, 2);       -- ISAT B318 ETHICAL HACKING

/* UP COMING CLASS - SENIOR YEAR */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (684, 18433, 1),          -- ISAT B401 INFORMATION SECURITY PRINCIPLES
    (684, 20184, 1),          -- ISAT B437 INFORMATION TECHNOLOGY PROJECT MANAGEMENT
    (684, 3667, 1),           -- GE ELECTIVE: SPAN B102 BEGINNING SPANISH II
    (684, 18681, 1);          -- CONCENTRATION ELECTIVE: ISAT B409 SPECIAL TOPICS IN SECURITY (B415/B455 NOT OFFERED)

/* ==================================================================
   ALUMNI (685-695)
   Completed all four years (Fall 2022 - Spring 2026) with grades.
   Graduated: no Enrolled classes.
   ================================================================== */

-- STUDENT 685 (ALUMNI)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2022 */
    (685, 3560, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (685, 5969, 2, 1),        -- MATH B115 PRE-CALCULUS
    (685, 1035, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (685, 1676, 2, 1),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (685, 6631, 2, 1),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2023 */
    (685, 4060, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (685, 7003, 2, 3),        -- MATH B141 CALCULUS I
    (685, 7343, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (685, 3300, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (685, 5824, 2, 1),        -- GE ELECTIVE: HIST B112 HISTORY OF THE US FROM 1865 TO PRESENT

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2023 */
    (685, 7171, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING I
    (685, 8118, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (685, 9441, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (685, 626, 2, 1),         -- GE NATURAL SCIENCE (WITH LAB): BIOL B101 BIOLOGICAL PRINCIPLES I
    (685, 1890, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

    /* SPRING 2024 */
    (685, 7224, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (685, 9032, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (685, 9562, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (685, 2893, 2, 1),        -- GE NATURAL SCIENCE: BIOL B102 BIOLOGICAL PRINCIPLES II
    (685, 10849, 2, 1),       -- STAT B240 FUNDAMENTALS OF PROBABILITY & STATISTICS

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2024 */
    (685, 14223, 2, 2),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (685, 17142, 2, 1),       -- MGMT B371 PRINCIPLES OF MANAGEMENT AND LEADERSHIP
    (685, 16227, 2, 2),       -- ISAT B350 INTRO TO DATA STRUCTURES & ALGORITHMS
    (685, 4145, 2, 1),        -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I
    (685, 14009, 2, 2),       -- ISAT B317 DIGITAL FORENSICS

    /* SPRING 2025 */
    (685, 14435, 2, 1),       -- ISAT B321 DATABASE-DRIVEN APPLICATIONS DEVELOPMENT
    (685, 19119, 2, 1),       -- ISAT B416 INTRO TO COMPUTER NETWORKS
    (685, 11669, 2, 1),       -- ENGL B262 INTRODUCTION TO TECHNICAL WRITING
    (685, 2750, 2, 1),        -- GE ELECTIVE: ANTH B102 UNDERSTANDING OTHER CULTURES
    (685, 14063, 2, 2),       -- ISAT B318 ETHICAL HACKING

    /* FOURTH YEAR ENROLLMENTS */

    /* FALL 2025 */
    (685, 18431, 2, 2),       -- ISAT B401 INFORMATION SECURITY PRINCIPLES
    (685, 20182, 2, 2),       -- ISAT B437 INFORMATION TECHNOLOGY PROJECT MANAGEMENT
    (685, 8216, 2, 2),        -- GE ELECTIVE: POLI B201 AMERICAN NATIONAL GOVERNMENT
    (685, 18679, 2, 3),       -- CONCENTRATION ELECTIVE: ISAT B409 SPECIAL TOPICS IN SECURITY (B415/B455 NOT OFFERED)

    /* SPRING 2026 (FINAL) */
    (685, 21418, 2, 1),       -- ISAT B470 SOFTWARE SYSTEM PROCESS & MANAGEMENT
    (685, 22531, 2, 1),       -- ISAT B499 INTERNSHIP
    (685, 9926, 2, 1),        -- GE ELECTIVE: ECON B221 MICROECONOMICS
    (685, 19408, 2, 1),       -- ISAT/CSCI ELECTIVE: CSCI B422 INTRODUCTION TO DATA MINING
    (685, 21273, 2, 1);       -- ISAT/CSCI ELECTIVE: CSCI B469 HIGH PERFORMANCE COMPUTING


-- STUDENT 686 (ALUMNI)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2022 */
    (686, 3560, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (686, 5969, 2, 1),        -- MATH B115 PRE-CALCULUS
    (686, 1035, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (686, 1676, 2, 1),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (686, 6631, 2, 1),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2023 */
    (686, 4060, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (686, 7003, 2, 3),        -- MATH B141 CALCULUS I
    (686, 7343, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (686, 3300, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (686, 5824, 2, 1),        -- GE ELECTIVE: HIST B112 HISTORY OF THE US FROM 1865 TO PRESENT

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2023 */
    (686, 7171, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING I
    (686, 8118, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (686, 9441, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (686, 626, 2, 1),         -- GE NATURAL SCIENCE (WITH LAB): BIOL B101 BIOLOGICAL PRINCIPLES I
    (686, 1890, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

    /* SPRING 2024 */
    (686, 7224, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (686, 9032, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (686, 9562, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (686, 2893, 2, 1),        -- GE NATURAL SCIENCE: BIOL B102 BIOLOGICAL PRINCIPLES II
    (686, 10849, 2, 1),       -- STAT B240 FUNDAMENTALS OF PROBABILITY & STATISTICS

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2024 */
    (686, 14223, 2, 2),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (686, 17142, 2, 1),       -- MGMT B371 PRINCIPLES OF MANAGEMENT AND LEADERSHIP
    (686, 16227, 2, 2),       -- ISAT B350 INTRO TO DATA STRUCTURES & ALGORITHMS
    (686, 4145, 2, 1),        -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I
    (686, 14009, 2, 2),       -- ISAT B317 DIGITAL FORENSICS

    /* SPRING 2025 */
    (686, 14435, 2, 2),       -- ISAT B321 DATABASE-DRIVEN APPLICATIONS DEVELOPMENT
    (686, 19119, 2, 3),       -- ISAT B416 INTRO TO COMPUTER NETWORKS
    (686, 11669, 2, 1),       -- ENGL B262 INTRODUCTION TO TECHNICAL WRITING
    (686, 2750, 2, 1),        -- GE ELECTIVE: ANTH B102 UNDERSTANDING OTHER CULTURES
    (686, 14063, 2, 1),       -- ISAT B318 ETHICAL HACKING

    /* FOURTH YEAR ENROLLMENTS */

    /* FALL 2025 */
    (686, 18431, 2, 1),       -- ISAT B401 INFORMATION SECURITY PRINCIPLES
    (686, 20182, 2, 1),       -- ISAT B437 INFORMATION TECHNOLOGY PROJECT MANAGEMENT
    (686, 8216, 2, 2),        -- GE ELECTIVE: POLI B201 AMERICAN NATIONAL GOVERNMENT
    (686, 18679, 2, 2),       -- CONCENTRATION ELECTIVE: ISAT B409 SPECIAL TOPICS IN SECURITY (B415/B455 NOT OFFERED)

    /* SPRING 2026 (FINAL) */
    (686, 21418, 2, 2),       -- ISAT B470 SOFTWARE SYSTEM PROCESS & MANAGEMENT
    (686, 22531, 2, 2),       -- ISAT B499 INTERNSHIP
    (686, 9926, 2, 3),        -- GE ELECTIVE: ECON B221 MICROECONOMICS
    (686, 19408, 2, 1),       -- ISAT/CSCI ELECTIVE: CSCI B422 INTRODUCTION TO DATA MINING
    (686, 21273, 2, 1);       -- ISAT/CSCI ELECTIVE: CSCI B469 HIGH PERFORMANCE COMPUTING


-- STUDENT 687 (ALUMNI)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2022 */
    (687, 3560, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (687, 5969, 2, 1),        -- MATH B115 PRE-CALCULUS
    (687, 1035, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (687, 1676, 2, 1),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (687, 6631, 2, 1),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2023 */
    (687, 4060, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (687, 7003, 2, 3),        -- MATH B141 CALCULUS I
    (687, 7343, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (687, 3300, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (687, 5824, 2, 1),        -- GE ELECTIVE: HIST B112 HISTORY OF THE US FROM 1865 TO PRESENT

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2023 */
    (687, 7171, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING I
    (687, 8118, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (687, 9441, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (687, 626, 2, 1),         -- GE NATURAL SCIENCE (WITH LAB): BIOL B101 BIOLOGICAL PRINCIPLES I
    (687, 1890, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

    /* SPRING 2024 */
    (687, 7224, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (687, 9032, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (687, 9562, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (687, 2893, 2, 1),        -- GE NATURAL SCIENCE: BIOL B102 BIOLOGICAL PRINCIPLES II
    (687, 10849, 2, 1),       -- STAT B240 FUNDAMENTALS OF PROBABILITY & STATISTICS

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2024 */
    (687, 14223, 2, 2),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (687, 17142, 2, 1),       -- MGMT B371 PRINCIPLES OF MANAGEMENT AND LEADERSHIP
    (687, 16227, 2, 2),       -- ISAT B350 INTRO TO DATA STRUCTURES & ALGORITHMS
    (687, 4145, 2, 1),        -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I
    (687, 14009, 2, 1),       -- ISAT B317 DIGITAL FORENSICS

    /* SPRING 2025 */
    (687, 14435, 2, 2),       -- ISAT B321 DATABASE-DRIVEN APPLICATIONS DEVELOPMENT
    (687, 19119, 2, 2),       -- ISAT B416 INTRO TO COMPUTER NETWORKS
    (687, 11669, 2, 2),       -- ENGL B262 INTRODUCTION TO TECHNICAL WRITING
    (687, 2750, 2, 2),        -- GE ELECTIVE: ANTH B102 UNDERSTANDING OTHER CULTURES
    (687, 14063, 2, 3),       -- ISAT B318 ETHICAL HACKING

    /* FOURTH YEAR ENROLLMENTS */

    /* FALL 2025 */
    (687, 18431, 2, 1),       -- ISAT B401 INFORMATION SECURITY PRINCIPLES
    (687, 20182, 2, 1),       -- ISAT B437 INFORMATION TECHNOLOGY PROJECT MANAGEMENT
    (687, 8216, 2, 1),        -- GE ELECTIVE: POLI B201 AMERICAN NATIONAL GOVERNMENT
    (687, 18679, 2, 1),       -- CONCENTRATION ELECTIVE: ISAT B409 SPECIAL TOPICS IN SECURITY (B415/B455 NOT OFFERED)

    /* SPRING 2026 (FINAL) */
    (687, 21418, 2, 1),       -- ISAT B470 SOFTWARE SYSTEM PROCESS & MANAGEMENT
    (687, 22531, 2, 2),       -- ISAT B499 INTERNSHIP
    (687, 9926, 2, 2),        -- GE ELECTIVE: ECON B221 MICROECONOMICS
    (687, 19408, 2, 2),       -- ISAT/CSCI ELECTIVE: CSCI B422 INTRODUCTION TO DATA MINING
    (687, 21273, 2, 2);       -- ISAT/CSCI ELECTIVE: CSCI B469 HIGH PERFORMANCE COMPUTING


-- STUDENT 688 (ALUMNI)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2022 */
    (688, 3560, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (688, 5969, 2, 1),        -- MATH B115 PRE-CALCULUS
    (688, 1035, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (688, 1676, 2, 1),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (688, 6631, 2, 1),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2023 */
    (688, 4060, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (688, 7003, 2, 3),        -- MATH B141 CALCULUS I
    (688, 7343, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (688, 3300, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (688, 5824, 2, 1),        -- GE ELECTIVE: HIST B112 HISTORY OF THE US FROM 1865 TO PRESENT

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2023 */
    (688, 7171, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING I
    (688, 8118, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (688, 9441, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (688, 626, 2, 1),         -- GE NATURAL SCIENCE (WITH LAB): BIOL B101 BIOLOGICAL PRINCIPLES I
    (688, 1890, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

    /* SPRING 2024 */
    (688, 7224, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (688, 9032, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (688, 9562, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (688, 2893, 2, 1),        -- GE NATURAL SCIENCE: BIOL B102 BIOLOGICAL PRINCIPLES II
    (688, 10849, 2, 1),       -- STAT B240 FUNDAMENTALS OF PROBABILITY & STATISTICS

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2024 */
    (688, 14223, 2, 3),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (688, 17142, 2, 1),       -- MGMT B371 PRINCIPLES OF MANAGEMENT AND LEADERSHIP
    (688, 16227, 2, 1),       -- ISAT B350 INTRO TO DATA STRUCTURES & ALGORITHMS
    (688, 4145, 2, 1),        -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I
    (688, 14009, 2, 1),       -- ISAT B317 DIGITAL FORENSICS

    /* SPRING 2025 */
    (688, 14435, 2, 1),       -- ISAT B321 DATABASE-DRIVEN APPLICATIONS DEVELOPMENT
    (688, 19119, 2, 1),       -- ISAT B416 INTRO TO COMPUTER NETWORKS
    (688, 11669, 2, 1),       -- ENGL B262 INTRODUCTION TO TECHNICAL WRITING
    (688, 2750, 2, 2),        -- GE ELECTIVE: ANTH B102 UNDERSTANDING OTHER CULTURES
    (688, 14063, 2, 2),       -- ISAT B318 ETHICAL HACKING

    /* FOURTH YEAR ENROLLMENTS */

    /* FALL 2025 */
    (688, 18431, 2, 2),       -- ISAT B401 INFORMATION SECURITY PRINCIPLES
    (688, 20182, 2, 2),       -- ISAT B437 INFORMATION TECHNOLOGY PROJECT MANAGEMENT
    (688, 8216, 2, 3),        -- GE ELECTIVE: POLI B201 AMERICAN NATIONAL GOVERNMENT
    (688, 18679, 2, 1),       -- CONCENTRATION ELECTIVE: ISAT B409 SPECIAL TOPICS IN SECURITY (B415/B455 NOT OFFERED)

    /* SPRING 2026 (FINAL) */
    (688, 21418, 2, 1),       -- ISAT B470 SOFTWARE SYSTEM PROCESS & MANAGEMENT
    (688, 22531, 2, 1),       -- ISAT B499 INTERNSHIP
    (688, 9926, 2, 1),        -- GE ELECTIVE: ECON B221 MICROECONOMICS
    (688, 19408, 2, 1),       -- ISAT/CSCI ELECTIVE: CSCI B422 INTRODUCTION TO DATA MINING
    (688, 21273, 2, 2);       -- ISAT/CSCI ELECTIVE: CSCI B469 HIGH PERFORMANCE COMPUTING


-- STUDENT 689 (ALUMNI)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2022 */
    (689, 3560, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (689, 5969, 2, 1),        -- MATH B115 PRE-CALCULUS
    (689, 1035, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (689, 1676, 2, 1),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (689, 6631, 2, 1),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2023 */
    (689, 4060, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (689, 7003, 2, 3),        -- MATH B141 CALCULUS I
    (689, 7343, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (689, 3300, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (689, 5824, 2, 1),        -- GE ELECTIVE: HIST B112 HISTORY OF THE US FROM 1865 TO PRESENT

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2023 */
    (689, 7171, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING I
    (689, 8118, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (689, 9441, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (689, 626, 2, 1),         -- GE NATURAL SCIENCE (WITH LAB): BIOL B101 BIOLOGICAL PRINCIPLES I
    (689, 1890, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

    /* SPRING 2024 */
    (689, 7224, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (689, 9032, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (689, 9562, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (689, 2893, 2, 1),        -- GE NATURAL SCIENCE: BIOL B102 BIOLOGICAL PRINCIPLES II
    (689, 10849, 2, 1),       -- STAT B240 FUNDAMENTALS OF PROBABILITY & STATISTICS

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2024 */
    (689, 14223, 2, 1),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (689, 17142, 2, 1),       -- MGMT B371 PRINCIPLES OF MANAGEMENT AND LEADERSHIP
    (689, 16227, 2, 1),       -- ISAT B350 INTRO TO DATA STRUCTURES & ALGORITHMS
    (689, 4145, 2, 1),        -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I
    (689, 14009, 2, 1),       -- ISAT B317 DIGITAL FORENSICS

    /* SPRING 2025 */
    (689, 14435, 2, 3),       -- ISAT B321 DATABASE-DRIVEN APPLICATIONS DEVELOPMENT
    (689, 19119, 2, 1),       -- ISAT B416 INTRO TO COMPUTER NETWORKS
    (689, 11669, 2, 1),       -- ENGL B262 INTRODUCTION TO TECHNICAL WRITING
    (689, 2750, 2, 1),        -- GE ELECTIVE: ANTH B102 UNDERSTANDING OTHER CULTURES
    (689, 14063, 2, 1),       -- ISAT B318 ETHICAL HACKING

    /* FOURTH YEAR ENROLLMENTS */

    /* FALL 2025 */
    (689, 18431, 2, 1),       -- ISAT B401 INFORMATION SECURITY PRINCIPLES
    (689, 20182, 2, 2),       -- ISAT B437 INFORMATION TECHNOLOGY PROJECT MANAGEMENT
    (689, 8216, 2, 2),        -- GE ELECTIVE: POLI B201 AMERICAN NATIONAL GOVERNMENT
    (689, 18679, 2, 2),       -- CONCENTRATION ELECTIVE: ISAT B409 SPECIAL TOPICS IN SECURITY (B415/B455 NOT OFFERED)

    /* SPRING 2026 (FINAL) */
    (689, 21418, 2, 2),       -- ISAT B470 SOFTWARE SYSTEM PROCESS & MANAGEMENT
    (689, 22531, 2, 3),       -- ISAT B499 INTERNSHIP
    (689, 9926, 2, 1),        -- GE ELECTIVE: ECON B221 MICROECONOMICS
    (689, 19408, 2, 1),       -- ISAT/CSCI ELECTIVE: CSCI B422 INTRODUCTION TO DATA MINING
    (689, 21273, 2, 1);       -- ISAT/CSCI ELECTIVE: CSCI B469 HIGH PERFORMANCE COMPUTING


-- STUDENT 690 (ALUMNI)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2022 */
    (690, 3560, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (690, 5969, 2, 1),        -- MATH B115 PRE-CALCULUS
    (690, 1035, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (690, 1676, 2, 1),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (690, 6631, 2, 1),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2023 */
    (690, 4060, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (690, 7003, 2, 3),        -- MATH B141 CALCULUS I
    (690, 7343, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (690, 3300, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (690, 5824, 2, 1),        -- GE ELECTIVE: HIST B112 HISTORY OF THE US FROM 1865 TO PRESENT

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2023 */
    (690, 7171, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING I
    (690, 8118, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (690, 9441, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (690, 626, 2, 1),         -- GE NATURAL SCIENCE (WITH LAB): BIOL B101 BIOLOGICAL PRINCIPLES I
    (690, 1890, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

    /* SPRING 2024 */
    (690, 7224, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (690, 9032, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (690, 9562, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (690, 2893, 2, 1),        -- GE NATURAL SCIENCE: BIOL B102 BIOLOGICAL PRINCIPLES II
    (690, 10849, 2, 1),       -- STAT B240 FUNDAMENTALS OF PROBABILITY & STATISTICS

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2024 */
    (690, 14223, 2, 1),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (690, 17142, 2, 1),       -- MGMT B371 PRINCIPLES OF MANAGEMENT AND LEADERSHIP
    (690, 16227, 2, 1),       -- ISAT B350 INTRO TO DATA STRUCTURES & ALGORITHMS
    (690, 4145, 2, 2),        -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I
    (690, 14009, 2, 1),       -- ISAT B317 DIGITAL FORENSICS

    /* SPRING 2025 */
    (690, 14435, 2, 2),       -- ISAT B321 DATABASE-DRIVEN APPLICATIONS DEVELOPMENT
    (690, 19119, 2, 2),       -- ISAT B416 INTRO TO COMPUTER NETWORKS
    (690, 11669, 2, 2),       -- ENGL B262 INTRODUCTION TO TECHNICAL WRITING
    (690, 2750, 2, 3),        -- GE ELECTIVE: ANTH B102 UNDERSTANDING OTHER CULTURES
    (690, 14063, 2, 1),       -- ISAT B318 ETHICAL HACKING

    /* FOURTH YEAR ENROLLMENTS */

    /* FALL 2025 */
    (690, 18431, 2, 1),       -- ISAT B401 INFORMATION SECURITY PRINCIPLES
    (690, 20182, 2, 1),       -- ISAT B437 INFORMATION TECHNOLOGY PROJECT MANAGEMENT
    (690, 8216, 2, 1),        -- GE ELECTIVE: POLI B201 AMERICAN NATIONAL GOVERNMENT
    (690, 18679, 2, 1),       -- CONCENTRATION ELECTIVE: ISAT B409 SPECIAL TOPICS IN SECURITY (B415/B455 NOT OFFERED)

    /* SPRING 2026 (FINAL) */
    (690, 21418, 2, 2),       -- ISAT B470 SOFTWARE SYSTEM PROCESS & MANAGEMENT
    (690, 22531, 2, 2),       -- ISAT B499 INTERNSHIP
    (690, 9926, 2, 2),        -- GE ELECTIVE: ECON B221 MICROECONOMICS
    (690, 19408, 2, 2),       -- ISAT/CSCI ELECTIVE: CSCI B422 INTRODUCTION TO DATA MINING
    (690, 21273, 2, 3);       -- ISAT/CSCI ELECTIVE: CSCI B469 HIGH PERFORMANCE COMPUTING


-- STUDENT 691 (ALUMNI)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2022 */
    (691, 3560, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (691, 5969, 2, 1),        -- MATH B115 PRE-CALCULUS
    (691, 1035, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (691, 1676, 2, 1),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (691, 6631, 2, 1),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2023 */
    (691, 4060, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (691, 7003, 2, 3),        -- MATH B141 CALCULUS I
    (691, 7343, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (691, 3300, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (691, 5824, 2, 1),        -- GE ELECTIVE: HIST B112 HISTORY OF THE US FROM 1865 TO PRESENT

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2023 */
    (691, 7171, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING I
    (691, 8118, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (691, 9441, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (691, 626, 2, 1),         -- GE NATURAL SCIENCE (WITH LAB): BIOL B101 BIOLOGICAL PRINCIPLES I
    (691, 1890, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

    /* SPRING 2024 */
    (691, 7224, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (691, 9032, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (691, 9562, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (691, 2893, 2, 1),        -- GE NATURAL SCIENCE: BIOL B102 BIOLOGICAL PRINCIPLES II
    (691, 10849, 2, 1),       -- STAT B240 FUNDAMENTALS OF PROBABILITY & STATISTICS

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2024 */
    (691, 14223, 2, 2),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (691, 17142, 2, 1),       -- MGMT B371 PRINCIPLES OF MANAGEMENT AND LEADERSHIP
    (691, 16227, 2, 3),       -- ISAT B350 INTRO TO DATA STRUCTURES & ALGORITHMS
    (691, 4145, 2, 2),        -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I
    (691, 14009, 2, 3),       -- ISAT B317 DIGITAL FORENSICS

    /* SPRING 2025 */
    (691, 14435, 2, 1),       -- ISAT B321 DATABASE-DRIVEN APPLICATIONS DEVELOPMENT
    (691, 19119, 2, 1),       -- ISAT B416 INTRO TO COMPUTER NETWORKS
    (691, 11669, 2, 2),       -- ENGL B262 INTRODUCTION TO TECHNICAL WRITING
    (691, 2750, 2, 2),        -- GE ELECTIVE: ANTH B102 UNDERSTANDING OTHER CULTURES
    (691, 14063, 2, 2),       -- ISAT B318 ETHICAL HACKING

    /* FOURTH YEAR ENROLLMENTS */

    /* FALL 2025 */
    (691, 18431, 2, 2),       -- ISAT B401 INFORMATION SECURITY PRINCIPLES
    (691, 20182, 2, 3),       -- ISAT B437 INFORMATION TECHNOLOGY PROJECT MANAGEMENT
    (691, 8216, 2, 1),        -- GE ELECTIVE: POLI B201 AMERICAN NATIONAL GOVERNMENT
    (691, 18679, 2, 1),       -- CONCENTRATION ELECTIVE: ISAT B409 SPECIAL TOPICS IN SECURITY (B415/B455 NOT OFFERED)

    /* SPRING 2026 (FINAL) */
    (691, 21418, 2, 1),       -- ISAT B470 SOFTWARE SYSTEM PROCESS & MANAGEMENT
    (691, 22531, 2, 1),       -- ISAT B499 INTERNSHIP
    (691, 9926, 2, 1),        -- GE ELECTIVE: ECON B221 MICROECONOMICS
    (691, 19408, 2, 2),       -- ISAT/CSCI ELECTIVE: CSCI B422 INTRODUCTION TO DATA MINING
    (691, 21273, 2, 2);       -- ISAT/CSCI ELECTIVE: CSCI B469 HIGH PERFORMANCE COMPUTING


-- STUDENT 692 (ALUMNI)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2022 */
    (692, 3560, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (692, 5969, 2, 1),        -- MATH B115 PRE-CALCULUS
    (692, 1035, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (692, 1676, 2, 1),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (692, 6631, 2, 1),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2023 */
    (692, 4060, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (692, 7003, 2, 3),        -- MATH B141 CALCULUS I
    (692, 7343, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (692, 3300, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (692, 5824, 2, 1),        -- GE ELECTIVE: HIST B112 HISTORY OF THE US FROM 1865 TO PRESENT

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2023 */
    (692, 7171, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING I
    (692, 8118, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (692, 9441, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (692, 626, 2, 1),         -- GE NATURAL SCIENCE (WITH LAB): BIOL B101 BIOLOGICAL PRINCIPLES I
    (692, 1890, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

    /* SPRING 2024 */
    (692, 7224, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (692, 9032, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (692, 9562, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (692, 2893, 2, 1),        -- GE NATURAL SCIENCE: BIOL B102 BIOLOGICAL PRINCIPLES II
    (692, 10849, 2, 1),       -- STAT B240 FUNDAMENTALS OF PROBABILITY & STATISTICS

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2024 */
    (692, 14223, 2, 2),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (692, 17142, 2, 1),       -- MGMT B371 PRINCIPLES OF MANAGEMENT AND LEADERSHIP
    (692, 16227, 2, 3),       -- ISAT B350 INTRO TO DATA STRUCTURES & ALGORITHMS
    (692, 4145, 2, 2),        -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I
    (692, 14009, 2, 2),       -- ISAT B317 DIGITAL FORENSICS

    /* SPRING 2025 */
    (692, 14435, 2, 1),       -- ISAT B321 DATABASE-DRIVEN APPLICATIONS DEVELOPMENT
    (692, 19119, 2, 1),       -- ISAT B416 INTRO TO COMPUTER NETWORKS
    (692, 11669, 2, 1),       -- ENGL B262 INTRODUCTION TO TECHNICAL WRITING
    (692, 2750, 2, 1),        -- GE ELECTIVE: ANTH B102 UNDERSTANDING OTHER CULTURES
    (692, 14063, 2, 1),       -- ISAT B318 ETHICAL HACKING

    /* FOURTH YEAR ENROLLMENTS */

    /* FALL 2025 */
    (692, 18431, 2, 2),       -- ISAT B401 INFORMATION SECURITY PRINCIPLES
    (692, 20182, 2, 2),       -- ISAT B437 INFORMATION TECHNOLOGY PROJECT MANAGEMENT
    (692, 8216, 2, 2),        -- GE ELECTIVE: POLI B201 AMERICAN NATIONAL GOVERNMENT
    (692, 18679, 2, 2),       -- CONCENTRATION ELECTIVE: ISAT B409 SPECIAL TOPICS IN SECURITY (B415/B455 NOT OFFERED)

    /* SPRING 2026 (FINAL) */
    (692, 21418, 2, 3),       -- ISAT B470 SOFTWARE SYSTEM PROCESS & MANAGEMENT
    (692, 22531, 2, 1),       -- ISAT B499 INTERNSHIP
    (692, 9926, 2, 1),        -- GE ELECTIVE: ECON B221 MICROECONOMICS
    (692, 19408, 2, 1),       -- ISAT/CSCI ELECTIVE: CSCI B422 INTRODUCTION TO DATA MINING
    (692, 21273, 2, 1);       -- ISAT/CSCI ELECTIVE: CSCI B469 HIGH PERFORMANCE COMPUTING


-- STUDENT 693 (ALUMNI)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2022 */
    (693, 3560, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (693, 5969, 2, 1),        -- MATH B115 PRE-CALCULUS
    (693, 1035, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (693, 1676, 2, 1),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (693, 6631, 2, 1),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2023 */
    (693, 4060, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (693, 7003, 2, 3),        -- MATH B141 CALCULUS I
    (693, 7343, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (693, 3300, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (693, 5824, 2, 1),        -- GE ELECTIVE: HIST B112 HISTORY OF THE US FROM 1865 TO PRESENT

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2023 */
    (693, 7171, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING I
    (693, 8118, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (693, 9441, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (693, 626, 2, 1),         -- GE NATURAL SCIENCE (WITH LAB): BIOL B101 BIOLOGICAL PRINCIPLES I
    (693, 1890, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

    /* SPRING 2024 */
    (693, 7224, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (693, 9032, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (693, 9562, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (693, 2893, 2, 1),        -- GE NATURAL SCIENCE: BIOL B102 BIOLOGICAL PRINCIPLES II
    (693, 10849, 2, 1),       -- STAT B240 FUNDAMENTALS OF PROBABILITY & STATISTICS

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2024 */
    (693, 14223, 2, 1),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (693, 17142, 2, 1),       -- MGMT B371 PRINCIPLES OF MANAGEMENT AND LEADERSHIP
    (693, 16227, 2, 1),       -- ISAT B350 INTRO TO DATA STRUCTURES & ALGORITHMS
    (693, 4145, 2, 1),        -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I
    (693, 14009, 2, 2),       -- ISAT B317 DIGITAL FORENSICS

    /* SPRING 2025 */
    (693, 14435, 2, 2),       -- ISAT B321 DATABASE-DRIVEN APPLICATIONS DEVELOPMENT
    (693, 19119, 2, 2),       -- ISAT B416 INTRO TO COMPUTER NETWORKS
    (693, 11669, 2, 3),       -- ENGL B262 INTRODUCTION TO TECHNICAL WRITING
    (693, 2750, 2, 1),        -- GE ELECTIVE: ANTH B102 UNDERSTANDING OTHER CULTURES
    (693, 14063, 2, 1),       -- ISAT B318 ETHICAL HACKING

    /* FOURTH YEAR ENROLLMENTS */

    /* FALL 2025 */
    (693, 18431, 2, 1),       -- ISAT B401 INFORMATION SECURITY PRINCIPLES
    (693, 20182, 2, 1),       -- ISAT B437 INFORMATION TECHNOLOGY PROJECT MANAGEMENT
    (693, 8216, 2, 1),        -- GE ELECTIVE: POLI B201 AMERICAN NATIONAL GOVERNMENT
    (693, 18679, 2, 2),       -- CONCENTRATION ELECTIVE: ISAT B409 SPECIAL TOPICS IN SECURITY (B415/B455 NOT OFFERED)

    /* SPRING 2026 (FINAL) */
    (693, 21418, 2, 2),       -- ISAT B470 SOFTWARE SYSTEM PROCESS & MANAGEMENT
    (693, 22531, 2, 2),       -- ISAT B499 INTERNSHIP
    (693, 9926, 2, 2),        -- GE ELECTIVE: ECON B221 MICROECONOMICS
    (693, 19408, 2, 3),       -- ISAT/CSCI ELECTIVE: CSCI B422 INTRODUCTION TO DATA MINING
    (693, 21273, 2, 1);       -- ISAT/CSCI ELECTIVE: CSCI B469 HIGH PERFORMANCE COMPUTING


-- STUDENT 694 (ALUMNI)
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2022 */
    (694, 3560, 2, 1),        -- ISAT B102 INTRO TO HTML & CSS
    (694, 5969, 2, 1),        -- MATH B115 PRE-CALCULUS
    (694, 1035, 2, 1),        -- ENGL B101 COMPOSITION AND RHETORIC
    (694, 1676, 2, 1),        -- GE ELECTIVE: PSYC B101 INTRODUCTION TO PSYCHOLOGY
    (694, 6631, 2, 1),        -- GE ELECTIVE: COMM B140 PUBLIC COMMUNICATION

    /* SPRING 2023 */
    (694, 4060, 2, 1),        -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (694, 7003, 2, 3),        -- MATH B141 CALCULUS I
    (694, 7343, 2, 2),        -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (694, 3300, 2, 1),        -- ENGL B102 COMPOSITION AND LITERATURE
    (694, 5824, 2, 1),        -- GE ELECTIVE: HIST B112 HISTORY OF THE US FROM 1865 TO PRESENT

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2023 */
    (694, 7171, 2, 1),        -- ISAT B145 OBJECT-ORIENTED PROGRAMMING I
    (694, 8118, 2, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (694, 9441, 2, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (694, 626, 2, 1),         -- GE NATURAL SCIENCE (WITH LAB): BIOL B101 BIOLOGICAL PRINCIPLES I
    (694, 1890, 2, 1),        -- GE ELECTIVE: SOCY B101 INTRODUCTORY SOCIOLOGY

    /* SPRING 2024 */
    (694, 7224, 2, 1),        -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (694, 9032, 2, 3),        -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (694, 9562, 2, 2),        -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (694, 2893, 2, 1),        -- GE NATURAL SCIENCE: BIOL B102 BIOLOGICAL PRINCIPLES II
    (694, 10849, 2, 1),       -- STAT B240 FUNDAMENTALS OF PROBABILITY & STATISTICS

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2024 */
    (694, 14223, 2, 1),       -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (694, 17142, 2, 1),       -- MGMT B371 PRINCIPLES OF MANAGEMENT AND LEADERSHIP
    (694, 16227, 2, 2),       -- ISAT B350 INTRO TO DATA STRUCTURES & ALGORITHMS
    (694, 4145, 2, 1),        -- GE ELECTIVE: ARTH B105 HISTORY OF WESTERN ART I
    (694, 14009, 2, 2),       -- ISAT B317 DIGITAL FORENSICS

    /* SPRING 2025 */
    (694, 14435, 2, 1),       -- ISAT B321 DATABASE-DRIVEN APPLICATIONS DEVELOPMENT
    (694, 19119, 2, 2),       -- ISAT B416 INTRO TO COMPUTER NETWORKS
    (694, 11669, 2, 2),       -- ENGL B262 INTRODUCTION TO TECHNICAL WRITING
    (694, 2750, 2, 2),        -- GE ELECTIVE: ANTH B102 UNDERSTANDING OTHER CULTURES
    (694, 14063, 2, 2),       -- ISAT B318 ETHICAL HACKING

    /* FOURTH YEAR ENROLLMENTS */

    /* FALL 2025 */
    (694, 18431, 2, 3),       -- ISAT B401 INFORMATION SECURITY PRINCIPLES
    (694, 20182, 2, 1),       -- ISAT B437 INFORMATION TECHNOLOGY PROJECT MANAGEMENT
    (694, 8216, 2, 1),        -- GE ELECTIVE: POLI B201 AMERICAN NATIONAL GOVERNMENT
    (694, 18679, 2, 1),       -- CONCENTRATION ELECTIVE: ISAT B409 SPECIAL TOPICS IN SECURITY (B415/B455 NOT OFFERED)

    /* SPRING 2026 (FINAL) */
    (694, 21418, 2, 1),       -- ISAT B470 SOFTWARE SYSTEM PROCESS & MANAGEMENT
    (694, 22531, 2, 1),       -- ISAT B499 INTERNSHIP
    (694, 9926, 2, 2),        -- GE ELECTIVE: ECON B221 MICROECONOMICS
    (694, 19408, 2, 2),       -- ISAT/CSCI ELECTIVE: CSCI B422 INTRODUCTION TO DATA MINING
    (694, 21273, 2, 2);       -- ISAT/CSCI ELECTIVE: CSCI B469 HIGH PERFORMANCE COMPUTING


-- STUDENT 695 (ALUMNI)  -- same schedule and grades as 685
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

SELECT *
FROM Enrollments