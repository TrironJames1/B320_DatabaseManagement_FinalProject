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
-- No Date column: ACADEMIC_PERIOD_DESC already holds both the term and the year,
-- so it goes into Description instead.
CREATE TABLE StudentTerms (
	TermID INT IDENTITY(1,1) PRIMARY KEY,
	Description VARCHAR(MAX)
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
	TermID          VARCHAR(50),
	Professor        VARCHAR(100),
	CourseNumber     VARCHAR(20),
	Credits          VARCHAR(10),
	MeetingTypeDesc  VARCHAR(50),
	[Days]           VARCHAR(20),
	[Time]           VARCHAR(50),
	LocationID       INT NULL,

	CONSTRAINT FK_CourseOfferings_CourseID
		FOREIGN KEY (CourseID) REFERENCES Courses(CourseID),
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

select *
from Enrollments

/* ==================================================================
		4. DATA CLEANING (imported tables)
===================================================================== */

-- Remove "USCB Dummy course not offered" and "EB Test of Waitlisting".
-- They are the only NULL meeting-type rows that aren't real courses.
DELETE FROM [USCB Course Offerings - 11.4.26]
WHERE MEETING_TYPE_DESC IS NULL
	AND (Title LIKE '%dummy%' OR Title LIKE '%test%');

-- Unused course offering columns
ALTER TABLE [USCB Course Offerings - 11.4.26]
DROP COLUMN IF EXISTS Class_Status_TBA,
     COLUMN IF EXISTS Course_Text_Narrative;

-- Unused course catalog columns
-- (Course_Major_Minor_Concentration_Restrictions and Course_Level_Restrictions
--  are dropped later, after the Restrictions insert reads them.)
ALTER TABLE [USCB Course Catalog - 11.4.26]
DROP COLUMN IF EXISTS
	Prereq_Waiver_Authorization_Type,
	Prereq_Waiver_Authorization_Type_Description,
	Tuition_Fee_Exempt,
	Additional_Fees_Indicator,
	Prereq_Check_Method,
	Course_Coreq_Count,
	Corequisite_Text,
	Course_Fee,
	Course_Area_Restrictions,
	Course_Department_Restrictions,     -- every value is NULL
	Course_Class_Restrictions,
	Course_Degree_Restrictions,
	Course_Program_Restrictions,
	Course_Campus_Restrictions,
	Course_College_Restrictions,
	Course_Std_Attribute_Restrictions,
	Course_Cohort_Restrictions,
	Other_Minimum,
	Other_Maximum,
	Other_Indicator,
	Credit_Indicator;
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
INSERT INTO Restrictions (RestrictionDescription)
SELECT Course_Major_Minor_Concentration_Restrictions
FROM [USCB Course Catalog - 11.4.26]
WHERE Course_Major_Minor_Concentration_Restrictions IS NOT NULL
UNION
SELECT Course_Level_Restrictions
FROM [USCB Course Catalog - 11.4.26]
WHERE Course_Level_Restrictions IS NOT NULL;
GO

-- Now that Restrictions is populated, drop the two restriction columns
ALTER TABLE [USCB Course Catalog - 11.4.26]
DROP COLUMN IF EXISTS
	Course_Major_Minor_Concentration_Restrictions,
	Course_Level_Restrictions;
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
INSERT INTO StudentTerms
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
    col.ACADEMIC_PERIOD_DESC,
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


-- TODO: Enrollments insert

-- INCOMING ISAT STUDENT 1
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES (645, 3568, 1);

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES (645, 6008, 1);

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES (645, 1215, 1);

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES (645, 5037, 1);

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES (645, 364, 1);

-- INCOMING ISAT STUDENT 2
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES (646, 3568, 1);

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES (646, 6008, 1);

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES (646, 1215, 1);

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES (646, 5037, 1);

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES (646, 364, 1);

-- INCOMING ISAT STUDENT 3
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES (647, 3568, 1);

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES (647, 6008, 1);

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES (647, 1215, 1);

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES (647, 5037, 1);

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES (647, 364, 1);

-- INCOMING ISAT STUDENT 4
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES (648, 3568, 1);

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES (648, 6008, 1);

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES (648, 1215, 1);

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES (648, 5037, 1);

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES (648, 364, 1);

-- INCOMING ISAT STUDENT 5
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES (649, 3568, 1);

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES (649, 6008, 1);

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES (649, 1215, 1);

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES (649, 5037, 1);

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES (649, 364, 1);

-- INCOMING ISAT STUDENT 6
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES (650, 3568, 1);

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES (650, 6008, 1);

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES (650, 1215, 1);

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES (650, 5037, 1);

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES (650, 364, 1);

-- INCOMING ISAT STUDENT 7
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES (651, 3568, 1);

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES (651, 6008, 1);

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES (651, 1215, 1);

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES (651, 5037, 1);

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES (651, 364, 1);

-- INCOMING ISAT STUDENT 8
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES (652, 3568, 1);

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES (652, 6008, 1);

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES (652, 1215, 1);

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES (652, 5037, 1);

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES (652, 364, 1);

-- INCOMING ISAT STUDENT 9
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES (653, 3568, 1);

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES (653, 6008, 1);

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES (653, 1215, 1);

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES (653, 5037, 1);

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES (653, 364, 1);

-- INCOMING ISAT STUDENT 10
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES (654, 3568, 1);

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES (654, 6008, 1);

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES (654, 1215, 1);

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES (654, 5037, 1);

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES (654, 364, 1);



/* ===========================
		FRESHMAN ISAT
================================ */

-- ===== Student 655 =====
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

-- Student 656 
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

-- Student 657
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

-- Student 658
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

-- Student 659 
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

-- Student 660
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

-- Student 661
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

-- Student 662 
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

-- Student 663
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

-- Student 664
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
    (664, 45, 2, 1)         -- GENERAL EDUCATION ELECTIVE

INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    
    /* SECOND YEAR ENROLLMENTS */
    (664, 7179, 1),        -- ISAT B145 OOP I
    (664, 8124, 1),        -- ISAT B201 INTRO TO COMPUTER SECURITY
    (664, 9447, 1),        -- ISAT B211 DIGITAL LOGIC DESIGN
    (664, 6221, 1),        -- GE NATURAL SCIENCE ELECTIVE WITH LAB
    (664, 7909, 1);        -- GE ELECTIVE

/* ===========================
		SOPHMORE ISAT
================================ */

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

/* FOURTH YEAR */

-- STUDENT 675
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2023 */
    (675, 3564, 2, 1),                -- ISAT B102 INTRO TO HTML & CSS
    (675, 5990, 2, 1),                -- MATH B115 PRE-CALCULUS
    (675, 1124, 2, 1),                -- ENGL B101 COMPOSITION AND RHETORIC
    (675, 1444, 2, 1),                -- GENERAL EDUCATION ELECTIVE
    (675, 13, 2, 1),                  -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2024 */
    (675, 4064, 2, 1),                -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (675, 7016, 2, 3),                -- MATH B141 CALCULUS I
    (675, 7347, 2, 2),                -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (675, 3359, 2, 1),                -- ENGL B102 COMPOSITION AND LITERATURE
    (675, 7922, 2, 1),                -- GENERAL EDUCATION ELECTIVE

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2024 */
    (675, 7177, 2, 1),                -- ISAT B145 OBJECT-ORIENTED PROGRAMMING
    (675, 8122, 2, 1),                -- ISAT B201 INTRO TO COMPUTER SECURITY
    (675, 9445, 2, 1),                -- ISAT B211 DIGITAL LOGIC DESIGN
    (675, 4929, 2, 1),                -- GENERAL EDUCATION ELECTIVE (WITH LAB)
    (675, 45, 2, 1),                  -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2025 */
    (675, 7226, 2, 1),                -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (675, 9034, 2, 3),                -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (675, 9565, 2, 2),                -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (675, 4913, 2, 1),                -- GE NATURAL SCIENCE ELECTIVE
    (675, 10851, 2, 1),               -- STAT B240 FUNDAMENTAL OF PROBABILITY & STATISTICS

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2025 */
    (675, 14229, 2, 1),      -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (675, 17155, 2, 2),      -- MGMT B371 PRINCIPLE OF MANAGEMENT AND LEADERSHIP
    (675, 16233, 2, 1),      -- ISAT B350 INTRODUCTION TO DATA STRUCTURES AND ALGORITHMS
    (675, 2171, 2, 1),       -- GE EDUCATION (GE) ELECTIVE
    (675, 14013, 2, 2),      -- ISAT B317 DIGITAL FORENSICS

    /* SPRING 2026 */
    (675, 14437, 2, 2),      -- ISAT B321 DATABASE-DRIVEN APPLICATIONS DEVELOPMENT
    (675, 19125, 2, 1),      -- ISAT B416 INTRO TO COMPUTER NETWORK
    (675, 11671, 2, 1),      -- ENGL B262 INTRODUCTION TO TECHNICAL WRITING
    (675, 9082, 2, 2),      -- GENERAL EDUCATION ELECTIVE
    (675, 14065, 2, 2);      -- ISAT B318 ETHICAL HACKING

/* UP COMING CLASS - SENIOR YEAR */

    /* FALL 2026 */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (675, 20184, 1),      -- ISAT B401 INFORMATION SECURITY PRINCIPLES
    (675, 18433, 1),      -- ISAT B437 INFORMATION TECHNOLOG PROJECT MANAGEMENT
    (675, 3667, 1),      -- GENERAL EDUCATION ELECTIVE
    (675, 18681, 1)      -- ISAT B415 NETWORK SECURITY



-- STUDENT 676
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2024 */
    (676, 3564, 2, 1),                -- ISAT B102 INTRO TO HTML & CSS
    (676, 5990, 2, 1),                -- MATH B115 PRE-CALCULUS
    (676, 1124, 2, 1),                -- ENGL B101 COMPOSITION AND RHETORIC
    (676, 1444, 2, 1),                -- GENERAL EDUCATION ELECTIVE
    (676, 13, 2, 1),                  -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2025 */
    (676, 4064, 2, 1),                -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (676, 7016, 2, 3),                -- MATH B141 CALCULUS I
    (676, 7347, 2, 2),                -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (676, 3359, 2, 1),                -- ENGL B102 COMPOSITION AND LITERATURE
    (676, 7922, 2, 1),                -- GENERAL EDUCATION ELECTIVE

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2025 */
    (676, 7177, 2, 1),                -- ISAT B145 OBJECT-ORIENTED PROGRAMMING
    (676, 8122, 2, 1),                -- ISAT B201 INTRO TO COMPUTER SECURITY
    (676, 9445, 2, 1),                -- ISAT B211 DIGITAL LOGIC DESIGN
    (676, 4929, 2, 1),                -- GENERAL EDUCATION ELECTIVE (WITH LAB)
    (676, 45, 2, 1),                  -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2026 */
    (676, 7226, 2, 1),                -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (676, 9034, 2, 3),                -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (676, 9565, 2, 2),                -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (676, 4913, 2, 1),                -- GE NATURAL SCIENCE ELECTIVE
    (676, 10851, 2, 1),               -- STAT B240 FUNDAMENTAL OF PROBABILITY & STATISTICS

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2026 */
    (676, 14229, 2, 1),      -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (676, 17155, 2, 2),      -- MGMT B371 PRINCIPLE OF MANAGEMENT AND LEADERSHIP
    (676, 16233, 2, 1),      -- ISAT B350 INTRODUCTION TO DATA STRUCTURES AND ALGORITHMS
    (676, 2171, 2, 1),       -- GE EDUCATION (GE) ELECTIVE
    (676, 14013, 2, 2),      -- ISAT B317 DIGITAL FORENSICS

    /* THIRD YEAR - SECOND SEMESTER */
    (676, 14437, 2, 1),      -- ISAT B321 DATABASE-DRIVEN APPLICATIONS DEVELOPMENT
    (676, 19125, 2, 1),      -- ISAT B416 INTRO TO COMPUTER NETWORK
    (676, 11671, 2, 1),      -- ENGL B262 INTRODUCTION TO TECHNICAL WRITING
    (676, 9082, 2, 2),      -- GENERAL EDUCATION ELECTIVE
    (676, 14065, 2, 2);      -- ISAT B318 ETHICAL HACKING

/* UP COMING CLASS - SENIOR YEAR */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (676, 20184, 1),      -- ISAT B401 INFORMATION SECURITY PRINCIPLES
    (676, 18433, 1),      -- ISAT B437 INFORMATION TECHNOLOG PROJECT MANAGEMENT
    (676, 3667, 1),      -- GENERAL EDUCATION ELECTIVE
    (676, 18681, 1)      -- ISAT B415 NETWORK SECURITY
 


-- STUDENT 677
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2024 */
    (677, 3564, 2, 1),                -- ISAT B102 INTRO TO HTML & CSS
    (677, 5990, 2, 1),                -- MATH B115 PRE-CALCULUS
    (677, 1124, 2, 1),                -- ENGL B101 COMPOSITION AND RHETORIC
    (677, 1444, 2, 1),                -- GENERAL EDUCATION ELECTIVE
    (677, 13, 2, 1),                  -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2025 */
    (677, 4064, 2, 1),                -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (677, 7016, 2, 3),                -- MATH B141 CALCULUS I
    (677, 7347, 2, 2),                -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (677, 3359, 2, 1),                -- ENGL B102 COMPOSITION AND LITERATURE
    (677, 7922, 2, 1),                -- GENERAL EDUCATION ELECTIVE

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2025 */
    (677, 7177, 2, 1),                -- ISAT B145 OBJECT-ORIENTED PROGRAMMING
    (677, 8122, 2, 1),                -- ISAT B201 INTRO TO COMPUTER SECURITY
    (677, 9445, 2, 1),                -- ISAT B211 DIGITAL LOGIC DESIGN
    (677, 4929, 2, 1),                -- GENERAL EDUCATION ELECTIVE (WITH LAB)
    (677, 45, 2, 1),                  -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2026 */
    (677, 7226, 2, 1),                -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (677, 9034, 2, 3),                -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (677, 9565, 2, 2),                -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (677, 4913, 2, 1),                -- GE NATURAL SCIENCE ELECTIVE
    (677, 10851, 2, 1),               -- STAT B240 FUNDAMENTAL OF PROBABILITY & STATISTICS

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2026 */
    (677, 14229, 2, 1),      -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (677, 17155, 2, 2),      -- MGMT B371 PRINCIPLE OF MANAGEMENT AND LEADERSHIP
    (677, 16233, 2, 1),      -- ISAT B350 INTRODUCTION TO DATA STRUCTURES AND ALGORITHMS
    (677, 2171, 2, 1),       -- GE EDUCATION (GE) ELECTIVE
    (677, 14013, 2, 2),      -- ISAT B317 DIGITAL FORENSICS

    /* THIRD YEAR - SECOND SEMESTER */
    (677, 14437, 2, 1),      -- ISAT B321 DATABASE-DRIVEN APPLICATIONS DEVELOPMENT
    (677, 19125, 2, 1),      -- ISAT B416 INTRO TO COMPUTER NETWORK
    (677, 11671, 2, 1),      -- ENGL B262 INTRODUCTION TO TECHNICAL WRITING
    (677, 9082, 2, 2),      -- GENERAL EDUCATION ELECTIVE
    (677, 14065, 2, 2);      -- ISAT B318 ETHICAL HACKING

/* UP COMING CLASS - SENIOR YEAR */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (677, 20184, 1),      -- ISAT B401 INFORMATION SECURITY PRINCIPLES
    (677, 18433, 1),      -- ISAT B437 INFORMATION TECHNOLOG PROJECT MANAGEMENT
    (677, 3667, 1),      -- GENERAL EDUCATION ELECTIVE
    (677, 18681, 1)      -- ISAT B415 NETWORK SECURITY



-- STUDENT 678
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2024 */
    (678, 3564, 2, 1),                -- ISAT B102 INTRO TO HTML & CSS
    (678, 5990, 2, 1),                -- MATH B115 PRE-CALCULUS
    (678, 1124, 2, 1),                -- ENGL B101 COMPOSITION AND RHETORIC
    (678, 1444, 2, 1),                -- GENERAL EDUCATION ELECTIVE
    (678, 13, 2, 1),                  -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2025 */
    (678, 4064, 2, 1),                -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (678, 7016, 2, 3),                -- MATH B141 CALCULUS I
    (678, 7347, 2, 2),                -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (678, 3359, 2, 1),                -- ENGL B102 COMPOSITION AND LITERATURE
    (678, 7922, 2, 1),                -- GENERAL EDUCATION ELECTIVE

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2025 */
    (678, 7177, 2, 1),                -- ISAT B145 OBJECT-ORIENTED PROGRAMMING
    (678, 8122, 2, 1),                -- ISAT B201 INTRO TO COMPUTER SECURITY
    (678, 9445, 2, 1),                -- ISAT B211 DIGITAL LOGIC DESIGN
    (678, 4929, 2, 1),                -- GENERAL EDUCATION ELECTIVE (WITH LAB)
    (678, 45, 2, 1),                  -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2026 */
    (678, 7226, 2, 1),                -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (678, 9034, 2, 3),                -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (678, 9565, 2, 2),                -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (678, 4913, 2, 1),                -- GE NATURAL SCIENCE ELECTIVE
    (678, 10851, 2, 1),               -- STAT B240 FUNDAMENTAL OF PROBABILITY & STATISTICS

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2026 */
    (678, 14229, 2, 1),      -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (678, 17155, 2, 2),      -- MGMT B371 PRINCIPLE OF MANAGEMENT AND LEADERSHIP
    (678, 16233, 2, 2),      -- ISAT B350 INTRODUCTION TO DATA STRUCTURES AND ALGORITHMS
    (678, 2171, 2, 2),       -- GE EDUCATION (GE) ELECTIVE
    (678, 14013, 2, 2),      -- ISAT B317 DIGITAL FORENSICS

    /* THIRD YEAR - SECOND SEMESTER */
    (678, 14437, 2, 1),      -- ISAT B321 DATABASE-DRIVEN APPLICATIONS DEVELOPMENT
    (678, 19125, 2, 2),      -- ISAT B416 INTRO TO COMPUTER NETWORK
    (678, 11671, 2, 2),      -- ENGL B262 INTRODUCTION TO TECHNICAL WRITING
    (678, 9082, 2, 1),      -- GENERAL EDUCATION ELECTIVE
    (678, 14065, 2, 2);      -- ISAT B318 ETHICAL HACKING

/* UP COMING CLASS - SENIOR YEAR */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (678, 20184, 1),      -- ISAT B401 INFORMATION SECURITY PRINCIPLES
    (678, 18433, 1),      -- ISAT B437 INFORMATION TECHNOLOG PROJECT MANAGEMENT
    (678, 3667, 1),      -- GENERAL EDUCATION ELECTIVE
    (678, 18681, 1)     -- ISAT B415 NETWORK SECURITY
  


-- STUDENT 679
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2024 */
    (679, 3564, 2, 1),                -- ISAT B102 INTRO TO HTML & CSS
    (679, 5990, 2, 1),                -- MATH B115 PRE-CALCULUS
    (679, 1124, 2, 1),                -- ENGL B101 COMPOSITION AND RHETORIC
    (679, 1444, 2, 1),                -- GENERAL EDUCATION ELECTIVE
    (679, 13, 2, 1),                  -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2025 */
    (679, 4064, 2, 1),                -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (679, 7016, 2, 3),                -- MATH B141 CALCULUS I
    (679, 7347, 2, 2),                -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (679, 3359, 2, 1),                -- ENGL B102 COMPOSITION AND LITERATURE
    (679, 7922, 2, 1),                -- GENERAL EDUCATION ELECTIVE

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2025 */
    (679, 7177, 2, 1),                -- ISAT B145 OBJECT-ORIENTED PROGRAMMING
    (679, 8122, 2, 1),                -- ISAT B201 INTRO TO COMPUTER SECURITY
    (679, 9445, 2, 1),                -- ISAT B211 DIGITAL LOGIC DESIGN
    (679, 4929, 2, 1),                -- GENERAL EDUCATION ELECTIVE (WITH LAB)
    (679, 45, 2, 1),                  -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2026 */
    (679, 7226, 2, 1),                -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (679, 9034, 2, 3),                -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (679, 9565, 2, 2),                -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (679, 4913, 2, 1),                -- GE NATURAL SCIENCE ELECTIVE
    (679, 10851, 2, 1),               -- STAT B240 FUNDAMENTAL OF PROBABILITY & STATISTICS

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2026 */
    (679, 14229, 2, 1),      -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (679, 17155, 2, 1),      -- MGMT B371 PRINCIPLE OF MANAGEMENT AND LEADERSHIP
    (679, 16233, 2, 2),      -- ISAT B350 INTRODUCTION TO DATA STRUCTURES AND ALGORITHMS
    (679, 2171, 2, 2),       -- GE EDUCATION (GE) ELECTIVE
    (679, 14013, 2, 1),      -- ISAT B317 DIGITAL FORENSICS

    /* THIRD YEAR - SECOND SEMESTER */
    (679, 14437, 2, 3),      -- ISAT B321 DATABASE-DRIVEN APPLICATIONS DEVELOPMENT
    (679, 19125, 2, 3),      -- ISAT B416 INTRO TO COMPUTER NETWORK
    (679, 11671, 2, 2),      -- ENGL B262 INTRODUCTION TO TECHNICAL WRITING
    (679, 9082, 2, 1),      -- GENERAL EDUCATION ELECTIVE
    (679, 14065, 2, 2);      -- ISAT B318 ETHICAL HACKING

/* UP COMING CLASS - SENIOR YEAR */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (679, 20184, 1),      -- ISAT B401 INFORMATION SECURITY PRINCIPLES
    (679, 18433, 1),      -- ISAT B437 INFORMATION TECHNOLOG PROJECT MANAGEMENT
    (679, 3667, 1),      -- GENERAL EDUCATION ELECTIVE
    (679, 18681, 1)      -- ISAT B415 NETWORK SECURITY



-- STUDENT 680
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2024 */
    (680, 3564, 2, 1),                -- ISAT B102 INTRO TO HTML & CSS
    (680, 5990, 2, 1),                -- MATH B115 PRE-CALCULUS
    (680, 1124, 2, 1),                -- ENGL B101 COMPOSITION AND RHETORIC
    (680, 1444, 2, 1),                -- GENERAL EDUCATION ELECTIVE
    (680, 13, 2, 1),                  -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2025 */
    (680, 4064, 2, 1),                -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (680, 7016, 2, 3),                -- MATH B141 CALCULUS I
    (680, 7347, 2, 2),                -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (680, 3359, 2, 1),                -- ENGL B102 COMPOSITION AND LITERATURE
    (680, 7922, 2, 1),                -- GENERAL EDUCATION ELECTIVE

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2025 */
    (680, 7177, 2, 1),                -- ISAT B145 OBJECT-ORIENTED PROGRAMMING
    (680, 8122, 2, 1),                -- ISAT B201 INTRO TO COMPUTER SECURITY
    (680, 9445, 2, 1),                -- ISAT B211 DIGITAL LOGIC DESIGN
    (680, 4929, 2, 1),                -- GENERAL EDUCATION ELECTIVE (WITH LAB)
    (680, 45, 2, 1),                  -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2026 */
    (680, 7226, 2, 1),                -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (680, 9034, 2, 3),                -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (680, 9565, 2, 2),                -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (680, 4913, 2, 1),                -- GE NATURAL SCIENCE ELECTIVE
    (680, 10851, 2, 1),               -- STAT B240 FUNDAMENTAL OF PROBABILITY & STATISTICS

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2026 */
    (680, 14229, 2, 1),      -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (680, 17155, 2, 1),      -- MGMT B371 PRINCIPLE OF MANAGEMENT AND LEADERSHIP
    (680, 16233, 2, 2),      -- ISAT B350 INTRODUCTION TO DATA STRUCTURES AND ALGORITHMS
    (680, 2171, 2, 3),       -- GE EDUCATION (GE) ELECTIVE
    (680, 14013, 2, 1),      -- ISAT B317 DIGITAL FORENSICS

    /* THIRD YEAR - SECOND SEMESTER */
    (680, 14437, 2, 3),      -- ISAT B321 DATABASE-DRIVEN APPLICATIONS DEVELOPMENT
    (680, 19125, 2, 2),      -- ISAT B416 INTRO TO COMPUTER NETWORK
    (680, 11671, 2, 2),      -- ENGL B262 INTRODUCTION TO TECHNICAL WRITING
    (680, 9082, 2, 1),      -- GENERAL EDUCATION ELECTIVE
    (680, 14065, 2, 2);      -- ISAT B318 ETHICAL HACKING

/* UP COMING CLASS - SENIOR YEAR */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (680, 20184, 1),      -- ISAT B401 INFORMATION SECURITY PRINCIPLES
    (680, 18433, 1),      -- ISAT B437 INFORMATION TECHNOLOG PROJECT MANAGEMENT
    (680, 3667, 1),      -- GENERAL EDUCATION ELECTIVE
    (680, 18681, 1)      -- ISAT B415 NETWORK SECURITY



-- STUDENT 681
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2024 */
    (681, 3564, 2, 1),                -- ISAT B102 INTRO TO HTML & CSS
    (681, 5990, 2, 1),                -- MATH B115 PRE-CALCULUS
    (681, 1124, 2, 1),                -- ENGL B101 COMPOSITION AND RHETORIC
    (681, 1444, 2, 1),                -- GENERAL EDUCATION ELECTIVE
    (681, 13, 2, 1),                  -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2025 */
    (681, 4064, 2, 1),                -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (681, 7016, 2, 3),                -- MATH B141 CALCULUS I
    (681, 7347, 2, 2),                -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (681, 3359, 2, 1),                -- ENGL B102 COMPOSITION AND LITERATURE
    (681, 7922, 2, 1),                -- GENERAL EDUCATION ELECTIVE

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2025 */
    (681, 7177, 2, 1),                -- ISAT B145 OBJECT-ORIENTED PROGRAMMING
    (681, 8122, 2, 1),                -- ISAT B201 INTRO TO COMPUTER SECURITY
    (681, 9445, 2, 1),                -- ISAT B211 DIGITAL LOGIC DESIGN
    (681, 4929, 2, 1),                -- GENERAL EDUCATION ELECTIVE (WITH LAB)
    (681, 45, 2, 1),                  -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2026 */
    (681, 7226, 2, 1),                -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (681, 9034, 2, 3),                -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (681, 9565, 2, 2),                -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (681, 4913, 2, 1),                -- GE NATURAL SCIENCE ELECTIVE
    (681, 10851, 2, 1),               -- STAT B240 FUNDAMENTAL OF PROBABILITY & STATISTICS

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2026 */
    (681, 14229, 2, 1),      -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (681, 17155, 2, 1),      -- MGMT B371 PRINCIPLE OF MANAGEMENT AND LEADERSHIP
    (681, 16233, 2, 2),      -- ISAT B350 INTRODUCTION TO DATA STRUCTURES AND ALGORITHMS
    (681, 2171, 2, 3),       -- GE EDUCATION (GE) ELECTIVE
    (681, 14013, 2, 1),      -- ISAT B317 DIGITAL FORENSICS

    /* THIRD YEAR - SECOND SEMESTER */
    (681, 14437, 2, 2),      -- ISAT B321 DATABASE-DRIVEN APPLICATIONS DEVELOPMENT
    (681, 19125, 2, 2),      -- ISAT B416 INTRO TO COMPUTER NETWORK
    (681, 11671, 2, 2),      -- ENGL B262 INTRODUCTION TO TECHNICAL WRITING
    (681, 9082, 2, 1),      -- GENERAL EDUCATION ELECTIVE
    (681, 14065, 2, 2);      -- ISAT B318 ETHICAL HACKING

/* UP COMING CLASS - SENIOR YEAR */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (681, 20184, 1),      -- ISAT B401 INFORMATION SECURITY PRINCIPLES
    (681, 18433, 1),      -- ISAT B437 INFORMATION TECHNOLOG PROJECT MANAGEMENT
    (681, 3667, 1),      -- GENERAL EDUCATION ELECTIVE
    (681, 18681, 1)      -- ISAT B415 NETWORK SECURITY


-- STUDENT 682
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2024 */
    (682, 3564, 2, 1),                -- ISAT B102 INTRO TO HTML & CSS
    (682, 5990, 2, 1),                -- MATH B115 PRE-CALCULUS
    (682, 1124, 2, 1),                -- ENGL B101 COMPOSITION AND RHETORIC
    (682, 1444, 2, 1),                -- GENERAL EDUCATION ELECTIVE
    (682, 13, 2, 1),                  -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2025 */
    (682, 4064, 2, 1),                -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (682, 7016, 2, 3),                -- MATH B141 CALCULUS I
    (682, 7347, 2, 2),                -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (682, 3359, 2, 1),                -- ENGL B102 COMPOSITION AND LITERATURE
    (682, 7922, 2, 1),                -- GENERAL EDUCATION ELECTIVE

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2025 */
    (682, 7177, 2, 1),                -- ISAT B145 OBJECT-ORIENTED PROGRAMMING
    (682, 8122, 2, 1),                -- ISAT B201 INTRO TO COMPUTER SECURITY
    (682, 9445, 2, 1),                -- ISAT B211 DIGITAL LOGIC DESIGN
    (682, 4929, 2, 1),                -- GENERAL EDUCATION ELECTIVE (WITH LAB)
    (682, 45, 2, 1),                  -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2026 */
    (682, 7226, 2, 1),                -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (682, 9034, 2, 3),                -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (682, 9565, 2, 2),                -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (682, 4913, 2, 1),                -- GE NATURAL SCIENCE ELECTIVE
    (682, 10851, 2, 1),               -- STAT B240 FUNDAMENTAL OF PROBABILITY & STATISTICS

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2026 */
    (682, 14229, 2, 1),      -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (682, 17155, 2, 1),      -- MGMT B371 PRINCIPLE OF MANAGEMENT AND LEADERSHIP
    (682, 16233, 2, 3),      -- ISAT B350 INTRODUCTION TO DATA STRUCTURES AND ALGORITHMS
    (682, 2171, 2, 1),       -- GE EDUCATION (GE) ELECTIVE
    (682, 14013, 2, 2),      -- ISAT B317 DIGITAL FORENSICS

    /* THIRD YEAR - SECOND SEMESTER */
    (682, 14437, 2, 2),      -- ISAT B321 DATABASE-DRIVEN APPLICATIONS DEVELOPMENT
    (682, 19125, 2, 2),      -- ISAT B416 INTRO TO COMPUTER NETWORK
    (682, 11671, 2, 2),      -- ENGL B262 INTRODUCTION TO TECHNICAL WRITING
    (682, 9082, 2, 1),      -- GENERAL EDUCATION ELECTIVE
    (682, 14065, 2, 1);      -- ISAT B318 ETHICAL HACKING

/* UP COMING CLASS - SENIOR YEAR */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (682, 20184, 1),      -- ISAT B401 INFORMATION SECURITY PRINCIPLES
    (682, 18433, 1),      -- ISAT B437 INFORMATION TECHNOLOG PROJECT MANAGEMENT
    (682, 3667, 1),      -- GENERAL EDUCATION ELECTIVE
    (682, 18681, 1)      -- ISAT B415 NETWORK SECURITY


-- STUDENT 683
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2024 */
    (683, 3564, 2, 1),                -- ISAT B102 INTRO TO HTML & CSS
    (683, 5990, 2, 1),                -- MATH B115 PRE-CALCULUS
    (683, 1124, 2, 1),                -- ENGL B101 COMPOSITION AND RHETORIC
    (683, 1444, 2, 1),                -- GENERAL EDUCATION ELECTIVE
    (683, 13, 2, 1),                  -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2025 */
    (683, 4064, 2, 1),                -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (683, 7016, 2, 3),                -- MATH B141 CALCULUS I
    (683, 7347, 2, 2),                -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (683, 3359, 2, 1),                -- ENGL B102 COMPOSITION AND LITERATURE
    (683, 7922, 2, 1),                -- GENERAL EDUCATION ELECTIVE

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2025 */
    (683, 7177, 2, 1),                -- ISAT B145 OBJECT-ORIENTED PROGRAMMING
    (683, 8122, 2, 1),                -- ISAT B201 INTRO TO COMPUTER SECURITY
    (683, 9445, 2, 1),                -- ISAT B211 DIGITAL LOGIC DESIGN
    (683, 4929, 2, 1),                -- GENERAL EDUCATION ELECTIVE (WITH LAB)
    (683, 45, 2, 1),                  -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2026 */
    (683, 7226, 2, 1),                -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (683, 9034, 2, 3),                -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (683, 9565, 2, 2),                -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (683, 4913, 2, 1),                -- GE NATURAL SCIENCE ELECTIVE
    (683, 10851, 2, 1),               -- STAT B240 FUNDAMENTAL OF PROBABILITY & STATISTICS

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2026 */
    (683, 14229, 2, 1),      -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (683, 17155, 2, 3),      -- MGMT B371 PRINCIPLE OF MANAGEMENT AND LEADERSHIP
    (683, 16233, 2, 2),      -- ISAT B350 INTRODUCTION TO DATA STRUCTURES AND ALGORITHMS
    (683, 2171, 2, 1),       -- GE EDUCATION (GE) ELECTIVE
    (683, 14013, 2, 2),      -- ISAT B317 DIGITAL FORENSICS

    /* THIRD YEAR - SECOND SEMESTER */
    (683, 14437, 2, 2),      -- ISAT B321 DATABASE-DRIVEN APPLICATIONS DEVELOPMENT
    (683, 19125, 2, 1),      -- ISAT B416 INTRO TO COMPUTER NETWORK
    (683, 11671, 2, 2),      -- ENGL B262 INTRODUCTION TO TECHNICAL WRITING
    (683, 9082, 2, 2),      -- GENERAL EDUCATION ELECTIVE
    (683, 14065, 2, 2);      -- ISAT B318 ETHICAL HACKING

/* UP COMING CLASS - SENIOR YEAR */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (683, 20184, 1),      -- ISAT B401 INFORMATION SECURITY PRINCIPLES
    (683, 18433, 1),      -- ISAT B437 INFORMATION TECHNOLOG PROJECT MANAGEMENT
    (683, 3667, 1),      -- GENERAL EDUCATION ELECTIVE
    (683, 18681, 1)     -- ISAT B415 NETWORK SECURITY



-- STUDENT 684
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID)
VALUES

    /* FIRST YEAR ENROLLMENTS */

    /* FALL 2024 */
    (684, 3564, 2, 1),                -- ISAT B102 INTRO TO HTML & CSS
    (684, 5990, 2, 1),                -- MATH B115 PRE-CALCULUS
    (684, 1124, 2, 1),                -- ENGL B101 COMPOSITION AND RHETORIC
    (684, 1444, 2, 1),                -- GENERAL EDUCATION ELECTIVE
    (684, 13, 2, 1),                  -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2025 */
    (684, 4064, 2, 1),                -- ISAT B104 COMPTR PROGRAMMING TECHNIQUES, PRACTICES, & TOOLS
    (684, 7016, 2, 3),                -- MATH B141 CALCULUS I
    (684, 7347, 2, 2),                -- ISAT B150 INTRO TO COMPUTER SCIENCE
    (684, 3359, 2, 1),                -- ENGL B102 COMPOSITION AND LITERATURE
    (684, 7922, 2, 1),                -- GENERAL EDUCATION ELECTIVE

    /* SECOND YEAR ENROLLMENTS */

    /* FALL 2025 */
    (684, 7177, 2, 1),                -- ISAT B145 OBJECT-ORIENTED PROGRAMMING
    (684, 8122, 2, 1),                -- ISAT B201 INTRO TO COMPUTER SECURITY
    (684, 9445, 2, 1),                -- ISAT B211 DIGITAL LOGIC DESIGN
    (684, 4929, 2, 1),                -- GENERAL EDUCATION ELECTIVE (WITH LAB)
    (684, 45, 2, 1),                  -- GENERAL EDUCATION ELECTIVE

    /* SPRING 2026 */
    (684, 7226, 2, 1),                -- ISAT B146 OBJECT-ORIENTED PROGRAMMING II
    (684, 9034, 2, 3),                -- ISAT B207 COMPUTER SYSTEM ADMINISTRATION
    (684, 9565, 2, 2),                -- ISAT B212 INTRO TO COMPUTER ARCHITECTURE
    (684, 4913, 2, 1),                -- GE NATURAL SCIENCE ELECTIVE
    (684, 10851, 2, 1),               -- STAT B240 FUNDAMENTAL OF PROBABILITY & STATISTICS

    /* THIRD YEAR ENROLLMENTS */

    /* FALL 2026 */
    (684, 14229, 2, 1),      -- ISAT B320 DATABASE MANAGEMENT SYSTEMS I
    (684, 17155, 2, 3),      -- MGMT B371 PRINCIPLE OF MANAGEMENT AND LEADERSHIP
    (684, 16233, 2, 1),      -- ISAT B350 INTRODUCTION TO DATA STRUCTURES AND ALGORITHMS
    (684, 2171, 2, 1),       -- GE EDUCATION (GE) ELECTIVE
    (684, 14013, 2, 2),      -- ISAT B317 DIGITAL FORENSICS

    /* THIRD YEAR - SECOND SEMESTER */
    (684, 14437, 2, 2),      -- ISAT B321 DATABASE-DRIVEN APPLICATIONS DEVELOPMENT
    (684, 19125, 2, 1),      -- ISAT B416 INTRO TO COMPUTER NETWORK
    (684, 11671, 2, 1),      -- ENGL B262 INTRODUCTION TO TECHNICAL WRITING
    (684, 9082, 2, 2),      -- GENERAL EDUCATION ELECTIVE
    (684, 14065, 2, 2);      -- ISAT B318 ETHICAL HACKING

/* UP COMING CLASS - SENIOR YEAR */
INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
VALUES
    (684, 20184, 1),      -- ISAT B401 INFORMATION SECURITY PRINCIPLES
    (684, 18433, 1),      -- ISAT B437 INFORMATION TECHNOLOG PROJECT MANAGEMENT
    (684, 3667, 1),      -- GENERAL EDUCATION ELECTIVE
    (684, 18681, 1)      -- ISAT B415 NETWORK SECURITY




select *
from Persons
where ProfessorID is null 
	and ClassificationID = 2
	and Major = 'ISAT'

select *
from EnrollmentStatuses

SELECT
	p.PersonalID,
    p.FirstName,
    p.LastName,
    e.*
FROM Enrollments AS e
JOIN Persons AS p
    ON p.PersonalID = e.PersonalID

SELECT *
FROM Enrollments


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

select *
from StudentTerms
order by StartDate

select *
from CourseOfferings
/* ==================================================
		StudentTerms: add a StartDate so terms sort in order
   ================================================== */

-- 1. Add the column
ALTER TABLE StudentTerms ADD StartDate DATE;
GO

-- 2. Fill in a start date for each term


/* Run these to add Term ID 
ALTER TABLE CourseOfferings ADD TermID INT;
GO

UPDATE co
SET TermID = t.TermID
FROM CourseOfferings AS co
JOIN StudentTerms AS t
    ON t.Description = co.Term;

SELECT *
FROM CourseOfferings

ALTER TABLE CourseOfferings ADD CONSTRAINT FK_CourseOfferings_TermID
    FOREIGN KEY (TermID) REFERENCES StudentTerms(TermID);

ALTER TABLE CourseOfferings DROP COLUMN Term;
*/