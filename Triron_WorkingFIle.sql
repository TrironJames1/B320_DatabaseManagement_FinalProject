/*
	Developer:	James, Triron & Terrance Dessaure
	Course:		B320
	Assignment: Final Project
*/

/* ==================================================================
		1. DROP TABLES
		Child tables (the ones holding foreign keys) are dropped first,
		otherwise SQL Server refuses to drop a table another table points to.
===================================================================== */

DROP TABLE IF EXISTS Enrollments;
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
DROP TABLE IF EXISTS EnrollmentStatuses;
GO

-- Imported source data

/* ===============================================================
   2.Create look up tables first (the ones without foriegn keys)
==================================================================== */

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
-- Possibly get rid of due to one column containing all of the information that we need from this table
-- Deleted Date due to the column Academic_Period_Desc within the CourseOfferings table 
-- offering both the term and the year of the term
-- Instead of the date will just input the Academic_Period_Desc into the Desction for the table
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
	StudentClassificationDescription VARCHAR(MAX),
	StudentType VARCHAR(MAX)
);
GO

--Tables with foreign keys need to created after their parents
-- TRIRON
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

CREATE TABLE GradeIDs (
    GradeIDID     INT IDENTITY(1,1) PRIMARY KEY,
    LetterGradeID VARCHAR(2) NOT NULL UNIQUE,
    GradeIDPoints DECIMAL(3,2) NOT NULL
);
GO

-- Good Standing, Academic Probation, Disciplinary Warning, Transferred, Expelled
CREATE TABLE AcademicStandings (
    StandingID          INT IDENTITY(1,1) PRIMARY KEY,
    StandingDescription VARCHAR(50) NOT NULL UNIQUE
);
GO
 

/* ==================================================================
		3. CREATE TABLES WITH FOREIGN KEYS (after their parents)
===================================================================== */

-- TRIRON
CREATE TABLE CourseOfferings (
	CourseOfferingID INT IDENTITY(1,1) PRIMARY KEY,
	CourseID INT,
	TermID VARCHAR(20),
	CourseNumber VARCHAR(50),
	Professor VARCHAR(100),
	Credits VARCHAR(10),
	MeetingTypeDesc VARCHAR(50),
	[Days] VARCHAR(20),
	[Time] VARCHAR(50),
	LocationID INT,
	
	CONSTRAINT FK_CourseOfferings_CourseID
		FOREIGN KEY (CourseID) REFERENCES Courses(CourseID),
	CONSTRAINT FK_CourseOfferings_LocationID
		FOREIGN KEY (LocationID) REFERENCES Locations(LocationID)
);
GO

-- TRIRON
-- EnrollmentID removed: Enrollments already stores StudentID, so having
-- Students point back at Enrollments made a circular reference.
CREATE TABLE Persons (
	PersonalID INT IDENTITY(1,1) PRIMARY KEY,
	ProfessorID INT,
	FirstName VARCHAR(50),
	LastName VARCHAR(50),
	RestrictionID INT,           -- was VARCHAR(MAX); must match Restrictions.RestrictionID (INT)
	DegreeID INT,                -- was VARCHAR(MAX); must match Degrees.DegreeID (INT)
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
-- Making the assumption that all students financial responsibilities to the school are taken car of
CREATE TABLE Enrollments ( -- Got rid of CourseBillingLineItems and input that information here
	EnrollmentID INT IDENTITY(1,1) PRIMARY KEY,
	PersonalID INT NOT NULL,
	CourseOfferingID INT NOT NULL,
	--EnrollementStatusID INT NULL,
	--GradeID VARCHAR(2) NULL,		-- NULL until the course is completed
	
	
	CONSTRAINT UQ_Enrollments_Person_Course UNIQUE (PersonalID, CourseOfferingID),
    CONSTRAINT FK_Enrollments_PersonalID
		FOREIGN KEY (PersonalID) REFERENCES Persons(PersonalID),
	CONSTRAINT FK_Enrollments_CourseOfferingID
		FOREIGN KEY (CourseOfferingID) REFERENCES CourseOfferings(CourseOfferingID),
	CONSTRAINT FK_Enrollments_StatusID
	    FOREIGN KEY (EnrollmentStatusID) REFERENCES EnrollmentStatuses(EnrollmentStatusID),
    CONSTRAINT FK_Enrollments_GradeIDID          
        FOREIGN KEY (GradeIDID) REFERENCES GradeIDs(GradeIDID)
);
GO


 /*Run this when adding the EnrollmentStatus

ALTER TABLE Enrollments ADD EnrollmentStatusID INT NULL;
GO

ALTER TABLE Enrollments ADD GradeID  VARCHAR(2) NULL;
GO

ALTER TABLE Enrollments ALTER COLUMN EnrollmentStatusID INT NOT NULL;

ALTER TABLE Enrollments ADD CONSTRAINT FK_Enrollments_StatusID
    FOREIGN KEY (EnrollmentStatusID) REFERENCES EnrollmentStatuses(EnrollmentStatusID);
GO
*/

-- A student's standing in a given term. No row for a term = Good Standing.
CREATE TABLE StudentStandings (
    StudentStandingID INT IDENTITY(1,1) PRIMARY KEY,
    PersonalID        INT NOT NULL,
    TermID            INT NOT NULL,
    StandingID        INT NOT NULL,
    Notes             VARCHAR(MAX) NULL,

    CONSTRAINT UQ_StudentStandings_Person_Term
        UNIQUE (PersonalID, TermID),
    CONSTRAINT FK_StudentStandings_PersonalID
        FOREIGN KEY (PersonalID) REFERENCES Persons(PersonalID),
    CONSTRAINT FK_StudentStandings_TermID
        FOREIGN KEY (TermID) REFERENCES StudentTerms(TermID),
    CONSTRAINT FK_StudentStandings_StandingID
        FOREIGN KEY (StandingID) REFERENCES AcademicStandings(StandingID)
);
GO


/* ========================================================
						4.Data Scrubbing
 ============================================================ */
/*
-- Course Catalog Table Deletions
-- getting rid of:
-- Minimum_Billing, Maximum_Billing, Billing_Indicator
-- Maximum_Contact, Contact_Indicator, Minimum_Lecture, Maximum_Lecture
-- Lecture_Indicator, Minimum_Lab, Maximum_Lab, Lab_Indicator
-- More_Text_Narrative, Course_Degree_Attributes, Course_Degree_Attribute_Count
-- No_Of_Repeats_Allowed, Maximum_Repeat_Credits, Repeat_Status_Code, Repeat_Status_Description
-- Prereq_Waiver_Authorization_Type, Prereq_Waiver_Authorization_Type_Description, Tuition_Fee_Exempt
-- Additional_Fees_Indicator, Prereq_Check_Method, Course_Coreq_Count, Corequisite_Text, Course_Fee,
-- Course_Area_Restrictions, Course_Department_Restrictions, Course_Major_Minor_Concentrations_Restrictions, Course_Class_Restrictions
-- Course_Level_Restrictions, Course_Degree_Restrictions, Course_Program_Restrictions,
-- Course_Campus_Restrictions, Course_College_Restrictions, Course_Std_Attribute_Restrictions, Course_Cohort_Restrictions
*/ 
-- TRIRONs Course Catalog Responsibility:
-- Minimum_Billing, Maximum_Billing, Billing_Indicator
-- Maximum_Contact, Contact_Indicator, Minimum_Lecture, Maximum_Lecture
-- Lecture_Indicator, Minimum_Lab, Maximum_Lab, Lab_Indicator
-- More_Text_Narrative, Course_Degree_Attributes, Course_Degree_Attribute_Count
-- No_Of_Repeats_Allowed, Maximum_Repeat_Credits, Repeat_Status_Code, Repeat_Status_Description


-- Terrance Course Catalog Responsibility:
-- Prereq_Waiver_Authorization_Type, Prereq_Waiver_Authorization_Type_Description, Tuition_Fee_Exempt
-- Additional_Fees_Indicator, Prereq_Check_Method, Course_Coreq_Count, Corequisite_Text, Course_Fee
-- Course_Area_Restrictions, Course_Department_Restrictions, Course_Major_Minor_Concentrations_Restrictions, Course_Class_Restrictions
-- Course_Level_Restrictions, Course_Degree_Restrictions, Course_Program_Restrictions
-- Course_Campus_Restrictions, Course_College_Restrictions, Course_Std_Attribute_Restrictions, Course_Cohort_Restrictions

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

/*
======================================================
			5.POPULATE LOOKUP TABLES
====================================================== */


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
SELECT Course_Level_Restrictions
FROM [USCB Course Catalog - 11.4.26]
WHERE Course_Level_Restrictions IS NOT NULL;
GO

-- Now that Restrictions is populated, drop the two restriction columns
ALTER TABLE [USCB Course Catalog - 11.4.26]
DROP COLUMN IF EXISTS
	Course_Major_Minor_Concentration_Restrictions, ---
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
        (0, 'ISAT'),       -- ← replace with your real major names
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
  --INSERT INTO Enrollments (PersonalID, CourseOfferingID, EnrollmentStatusID)
  --SELECT PersonalID
  --FROM Persons
  --JOIN 
  --SELECT CourseOfferingID
  --FROM CourseOfferings
  --JOIN
  --SELECT EnrollmentStatusID
  --FROM EnrollmentStatuses

  --SELECT *
  --FROM CourseOfferings
  
  --EnrollmentID       INT IDENTITY(1,1) PRIMARY KEY,
  --  PersonalID         INT NOT NULL,
  --  CourseOfferingID   INT NOT NULL,
  --  EnrollmentStatusID INT NOT NULL,
  --  GradeID              VARCHAR(2) NULL, -- GradeID will need to allow for null and non null values GradeID  VARCHAR(4) 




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

--select *
--from StudentTerms
--order by StartDate

--select *
--from CourseOfferings
/* ==================================================
		StudentTerms: add a StartDate so terms sort in order
   ================================================== */

-- 1. Add the column
ALTER TABLE StudentTerms ADD StartDate DATE;
GO


-- 2. Fill in a start date for each term
--    (dates only need to be in the right order, not exact)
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

/*
-- Run these to add Term ID 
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

/* =================================================
		7. INSERTS INTO ENROLLMENTS TABLE (CSCI and PSYC)
=================================================== */  
SET IDENTITY_INSERT Enrollments ON
/* ================================
-- CSCI Inserts
=================================== */
-- Assuming all incoming students information has been processed however since they arent freshmen they arent enrolled in any courses
-- Also assuming the incoming students have no course enrollmentstatusID due to not being enrolled in courses
-- ALSO assuming EnrollmentStatusID is null 
-- UNDER the assumption that the GradeID
	/*=======================
		Freshman ENROLLMENT
	======================== */
-- CSCI Incoming (Fall 2026) Inserts (16 Credit Hours)
--- Course 1 (B101) Composistion and Rhetoric (3 Credit Hours), Days: (M W F), TIme: 8:30AM - 9:20AM
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (715, 1223, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (716, 1223, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (717, 1223, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (718, 1223, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (719, 1223, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (720, 1223, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (721, 1223, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (722, 1223, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (723, 1223, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (724, 1223, 1, 1 );
 --- Course 2 (B104) Comptr Programming and Techniques, Practices, & Tools (3 Credit Hours), Days: (M W F), Time: 9:50AM - 10:40 AM
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (715, 4017, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (716, 4017, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (717, 4017, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (718, 4017, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (719, 4017, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (720, 4017, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (721, 4017, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (722, 4017, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (723, 4017, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (724, 4017, 1, 1 );
 --- Course 3 (B115) Pre-Calculus (4 Credit Hours), Days: (M W F) Time: 11:15am-12:25 PM
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (715, 6008, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (716, 6008, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (717, 6008, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (718, 6008, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (719, 6008, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (720, 6008, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (721, 6008, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (722, 6008, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (723, 6008, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (724, 6008, 1, 1 );
--- Course 4 (B111) Hist Am from Discovery to 1865 (ONLINE)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (715, 5039, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (716, 5039, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (717, 5039, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (718, 5039, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (719, 5039, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (720, 5039, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (721, 5039, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (722, 5039, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (723, 5039, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (724, 5039, 1, 2 );
--- Course 5 (B100) Workshop for Non-Majors, Days: (T Th)  Time: 2:20PM-4:45PM
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (715, 6008, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (716, 6008, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (717, 6008, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (718, 6008, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (719, 6008, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (720, 6008, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (721, 6008, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (722, 6008, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (723, 6008, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (724, 6008, 1, 2 );


/* =======================
	Sophmore ENROLLMENT
	=======================*/
-- CSCI Sophmore (Fall 2025) Inserts: (16 Total Credit Hours)
--- Course 1 Fall 2025 (B101) Composistion and Rhetoric (3 Credit Hours) TIme: 8:30AM - 9:20AM
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (725, 1182, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (726, 1182, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (727, 1182, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (728, 1182, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (729, 1182, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (730, 1182, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (731, 1182, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (732, 1182, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (733, 1182, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (734, 1182, 2, 1 );
 --- Course 2 Fall 2025 (B104) Comptr Programming and Techniques, Practices, & Tools (3 Credit Hours), Days (M W F), Time: 12:40PM - 1:30 PM
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (725, 4014, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (726, 4014, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (727, 4014, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (728, 4014, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (729, 4014, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (730, 4014, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (731, 4014, 2, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (732, 4014, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (733, 4014, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (734, 4014, 2, 1 );
 --- Course 3 Fall 2025 (B115) Pre-Calculus (4 Credit Hours), (ONLINE)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (725, 5992, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (726, 5992, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (727, 5992, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (728, 5992, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (729, 5992, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (730, 5992, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (731, 5992, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (732, 5992, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (733, 5992, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (734, 5992, 2, 2 );
--- Course 4 Fall 2025 (B111) Hist Am from Discovery to 1865, Days: (M W), Time 10:00 Am - 11:15AM, (3 credit hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (725, 5030, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (726, 5030, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (727, 5030, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (728, 5030, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (729, 5030, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (730, 5030, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (731, 5030, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (732, 5030, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (733, 5030, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (734, 5030, 2, 1 );
--- Course 5 Fall 2025 (B100) Workshop for Non-Majors, Days: (T Th)  Time: 2:30PM-4:45PM
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (725, 18, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (726, 18, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (727, 18, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (728, 18, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (729, 18, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (730, 18, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (731, 18, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (732, 18, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (733, 18, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (734, 18, 2, 1 );

--- Sophmore Spring 2026 (Total 16 Credit Hours)
-- Assuming the students are currently in the spring semester and enrolling for the following fall semester
--- Course 1 Spring 2026 (B150) Introduction to Computer Science (ONLINE) (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (725, 7322, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (726, 7322, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (727, 7322, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (728, 7322, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (729, 7322, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (730, 7322, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (731, 7322, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (732, 7322, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (733, 7322, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (734, 7322, 2, 2 );
---Course 2 Spring 2026 (B141) Calculus 1, Days: (M W F), Time: (8:30AM - 9:40AM), (4 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (725, 7022, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (726, 7022, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (727, 7022, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (728, 7022, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (729, 7022, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (730, 7022, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (731, 7022, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (732, 7022, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (733, 7022, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (734, 7022, 2, 2 );
--- Course 3 Spring 2026 (B102) Composition and Literature, Days: (M W F), Time: (9:50AM-10:40AM), (3 Credit Hours)
-- Prereq: Have to have taken B101 Composition and Rhetoric First
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (725, 3407, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (726, 3407, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (727, 3407, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (728, 3407, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (729, 3407, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (730, 3407, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (721, 3407, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (722, 3407, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (723, 3407, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (724, 3407, 2, 2 );
--- Course 4 Spring 2026 (B101) Beginning Spanish 1, Days: (T Th), Time: (12:40PM-1:55PM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (725, 2265, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (726, 2265, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (727, 2265, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (728, 2265, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (729, 2265, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (730, 2265, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (731, 2265, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (732, 2265, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (733, 2265, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (734, 2265, 2, 1 );
--- Course 5 Spring 2026 (B140) Public Communication, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (725, 6855, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (726, 6855, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (727, 6855, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (728, 6855, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (729, 6855, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (730, 6855, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (731, 6855, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (732, 6855, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (733, 6855, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (734, 6855, 2, 2 );

--- Sophmore Fall 2026 (Total 14 Credit Hours)
--- Course 1 Fall 2026 (B145) Object-Oriented Programming 1 (4 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (725, 7165, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (726, 7165, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (727, 7165, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (728, 7165, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (729, 7165, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (730, 7165, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (731, 7165, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (732, 7165, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (733, 7165, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (734, 7165, 2, 2 );
--- Course 2 Fall 2026 (B142) Calculus 2, Days: (M W F), Time: (8:15 AM - 9:25 AM)  (4 credit hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (725, 7085, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (726, 7085, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (727, 7085, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (728, 7085, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (729, 7085, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (730, 7085, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (731, 7085, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (732, 7085, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (733, 7085, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (734, 7085, 2, 1 );
--- Course 3 Fall 2026 (B102) Introduction to HTML & CSS, Days: (T Th), Time: (12:40PM-1:55PM) (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (725, 2949, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (726, 2949, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (727, 2949, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (728, 2949, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (729, 2949, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (730, 2949, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (731, 2949, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (732, 2949, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (733, 2949, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (734, 2949, 2, 2 );
--- Course 4 Fall 2026 (B102) Beginning Spanish 2, Days: (M W F), Time: (2:05 PM - 3:45 PM) (4 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (725, 124, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (726, 124, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (727, 124, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (728, 124, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (729, 124, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (730, 124, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (731, 124, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (732, 124, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (733, 124, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (734, 124, 2, 2 );
 
 /* =========================
		Junior ENROLLMENT
	========================== */
/* CSCI Junior (Fall 2024) Inserts */
--- Course 1
--- Course 1 Fall 2024 (B101) Composistion and Rhetoric (3 Credit Hours) (ONLINE)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (735, 1138, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (736, 1138, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (737, 1138, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (738, 1138, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (739, 1138, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (740, 1138, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (741, 1138, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (742, 1138, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (743, 1138, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (744, 1138, 2, 2 );
 --- Course 2 Fall 2024 (B104) Comptr Programming and Techniques, Practices, & Tools (3 Credit Hours), Days (M W F), Time: 12:40PM - 1:30 PM
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (735, 4012, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (736, 4012, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (737, 4012, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (738, 4012, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (739, 4012, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (740, 4012, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (741, 4012, 2, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (742, 4012, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (743, 4012, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (744, 4012, 2, 2 );
 --- Course 3 Fall 2024 (B115) PreCalculus Mathematics, Days: (M W F), Time: (11:15AM - 12:20PM), (4 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (735, 5991, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (736, 5991, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (737, 5991, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (738, 5991, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (739, 5991, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (740, 5991, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (741, 5991, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (742, 5991, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (743, 5991, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (744, 5991, 2, 2 );
--- Course 4 Fall 2024 (B111) Hist Am from Discovery to 1865, Days: (T Th), Time: (9:50AM-11:05AM), (3 credit hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (735, 5023, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (736, 5023, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (737, 5023, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (738, 5023, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (739, 5023, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (740, 5023, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (741, 5023, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (742, 5023, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (743, 5023, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (744, 5023, 2, 1 );
--- Course 5 Fall 2024 (B100) Workshop for Non-Majors, Days: (T Th)  Time: (2:05PM- 4:20PM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (735, 14, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (736, 14, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (737, 14, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (738, 14, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (739, 14, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (740, 14, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (741, 14, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (742, 14, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (743, 14, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (744, 14, 2, 1 );

--- Junior Spring 2025 (Total 16 Credit Hours)
-- Assuming the students are currently in the spring semester and enrolling for the following fall semester
--- Course 1 Spring 2025 (B150) Introduction to Computer Science (ONLINE) (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (735, 7319, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (736, 7319, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (737, 7319, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (738, 7319, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (739, 7319, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (740, 7319, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (741, 7319, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (742, 7319, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (743, 7319, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (744, 7319, 2, 2 );
---Course 2 Spring 2025 (B141) Calculus 1, Days: (M W F), Time: (8:30AM - 9:40AM), (4 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (735, 7015, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (736, 7015, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (737, 7015, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (738, 7015, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (739, 7015, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (740, 7015, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (741, 7015, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (742, 7015, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (743, 7015, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (744, 7015, 2, 1 );
--- Course 3 Spring 2025 (B102) Composition and Literature, Days: (M W F), Time: (9:50AM-11:05AM), (3 Credit Hours)
-- Prereq: Have to have taken B101 Composition and Rhetoric First
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (735, 3375, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (736, 3375, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (737, 3375, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (738, 3375, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (739, 3375, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (740, 3375, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (741, 3375, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (742, 3375, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (743, 3375, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (744, 3375, 2, 2 );
--- Course 4 Spring 2025 (B101) Beginning Spanish 1, Days: (T Th), Time: (12:40PM-1:55PM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (735, 2259, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (736, 2259, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (737, 2259, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (738, 2259, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (739, 2259, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (740, 2259, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (741, 2259, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (742, 2259, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (743, 2259, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (744, 2259, 2, 1 );
--- Course 5 Spring 2025 (B140) Public Communication, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (735, 6850, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (736, 6850, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (737, 6850, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (738, 6850, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (739, 6850, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (740, 6850, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (741, 6850, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (742, 6850, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (743, 6850, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (744, 6850, 2, 2 );

--- Junior Fall 2025 (Total 14 Credit Hours)
--- Course 1 Fall 2025 (B145) Object-Oriented Programming 1, Days: (M W F), Time: (2:05PM - 3:15PM) (4 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (735, 7163, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (736, 7163, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (737, 7163, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (738, 7163, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (739, 7163, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (740, 7163, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (741, 7163, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (742, 7163, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (743, 7163, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (744, 7163, 2, 1 );
--- Course 2 Fall 2025 (B142) Calculus 2, Days: (M W F), Time: (8:15 AM - 9:25 AM)  (4 credit hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (735, 7080, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (736, 7080, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (737, 7080, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (738, 7080, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (739, 7080, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (740, 7080, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (741, 7080, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (742, 7080, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (743, 7080, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (744, 7080, 2, 2 );
--- Course 3 Fall 2025 (B102) Introduction to HTML & CSS, Days: (T Th), Time: (12:40PM-1:55PM) (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (735, 2948, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (736, 2948, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (737, 2948, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (738, 2948, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (739, 2948, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (740, 2948, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (741, 2948, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (742, 2948, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (743, 2948, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (744, 2948, 2, 2 );
--- Course 4 Fall 2025 (B102) Beginning Spanish 2, Days: (M W), Time: (5:00PM - 6:15PM) (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (735, 3661, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (736, 3661, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (737, 3661, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (738, 3661, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (739, 3661, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (740, 3661, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (741, 3661, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (742, 3661, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (743, 3661, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (744, 3661, 2, 2 );


--- Junior Spring 2026 (15 Total Credit Hours)
--- Course 1 Spring 2026 (B146) Object-Oriented Programming 2, Days: (M W F), Time: (2:05PM-3:15PM), (4 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (735, 7217, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (736, 7217, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (737, 7217, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (738, 7217, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (739, 7217, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (740, 7217, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (741, 7217, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (742, 7217, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (743, 7217, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (744, 7217, 2, 1 );
--- Course 2 Spring 2026 (B240) Calculus 3, Days: (M W F), Time: (9:50AM-11:00AM), (4 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (735, 10841, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (736, 10841, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (737, 10841, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (738, 10841, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (739, 10841, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (740, 10841, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (741, 10841, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (742, 10841, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (743, 10841, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (744, 10841, 2, 2 );
--- Course 3 Spring 2026 (B240) C++ Programming, Days: (M W), Time: (11:15AM-12:30PM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (735, 10793, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (736, 10793, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (737, 10793, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (738, 10793, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (739, 10793, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (740, 10793, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (741, 10793, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (742, 10793, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (743, 10793, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (744, 10793, 2, 2 );
--- Course 4 Spring 2026 (B280) Computational Mathematics, Days: (M W F), Time: (8:30AM-9:40AM), (4 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (735, 11826, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (736, 11826, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (737, 11826, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (738, 11826, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (739, 11826, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (740, 11826, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (741, 11826, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (742, 11826, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (743, 11826, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (744, 11826, 2, 2 );


--- Junior Fall 2026 (16 Total Credit Hours)
--- Course 1 Fall 2026 (B350) Intro to Data Structures and Algorithms, Days: (M W F), Time: (10:50AM-11:40AM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (735, 16216, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (736, 16216, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (737, 16216, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (738, 16216, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (739, 16216, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (740, 16216, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (741, 16216, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (742, 16216, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (743, 16216, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (744, 16216, 1, 2 );
--- Course 2 Fall 2026 (B320) Database Management Systems, Days: (M W F), Time: (10:50AM-11:40AM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (735, 14161, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (736, 14161, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (737, 14161, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (738, 14161, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (739, 14161, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (740, 14161, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (741, 14161, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (742, 14161, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (743, 14161, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (744, 14161, 1, 1 );
--- Course 3 Fall 2026 (B340) Intro to Probability & Statistics, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (735, 15794, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (736, 15794, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (737, 15794, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (738, 15794, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (739, 15794, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (740, 15794, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (741, 15794, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (742, 15794, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (743, 15794, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (744, 15794, 1, 1 );
--- Course 4 Fall 2026 (B101) and (B101L) Physics of How Things Work 1 with Lab, (ONLINE), (4 Credits Together)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (735, 1599, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (736, 1599, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (737, 1599, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (738, 1599, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (739, 1599, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (740, 1599, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (741, 1599, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (742, 1599, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (743, 1599, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (744, 1599, 1, 2 );
--- (B101L)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (735, 2661, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (736, 2661, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (737, 2661, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (738, 2661, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (739, 2661, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (740, 2661, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (741, 2661, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (742, 2661, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (743, 2661, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (744, 2661, 1, 1 );
--- Course 5 Fall 2026 (B101) Introductory Sociology, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (735, 1906, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (736, 1906, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (737, 1906, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (738, 1906, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (739, 1906, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (740, 1906, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (741, 1906, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (742, 1906, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (743, 1906, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (744, 1906, 1, 2 );
-- /* =========================
--		Senior ENROLLMENT
-- ============================ */
/* CSCI Senior (Fall 2024) Inserts */
--- Course 1
--- Course 1 Fall 2024 (B101) Composistion and Rhetoric (3 Credit Hours) (ONLINE)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (755, 1138, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (756, 1138, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (757, 1138, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (758, 1138, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (759, 1138, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (760, 1138, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (761, 1138, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (762, 1138, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (763, 1138, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (764, 1138, 2, 2 );
 --- Course 2 Fall 2024 (B104) Comptr Programming and Techniques, Practices, & Tools (3 Credit Hours), Days (M W F), Time: 12:40PM - 1:30 PM
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (755, 4012, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (756, 4012, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (757, 4012, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (758, 4012, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (759, 4012, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (760, 4012, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (761, 4012, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (762, 4012, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (763, 4012, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (764, 4012, 2, 1 );
 --- Course 3 Fall 2024 (B115) PreCalculus Mathematics, Days: (M W F), Time: (11:15AM - 12:20PM), (4 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (755, 5991, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (756, 5991, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (757, 5991, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (758, 5991, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (759, 5991, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (760, 5991, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (761, 5991, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (762, 5991, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (763, 5991, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (764, 5991, 2, 2 );
--- Course 4 Fall 2024 (B111) Hist Am from Discovery to 1865, Days: (T Th), Time: (9:50AM-11:05AM), (3 credit hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (755, 5023, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (756, 5023, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (757, 5023, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (758, 5023, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (759, 5023, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (760, 5023, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (761, 5023, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (762, 5023, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (763, 5023, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (764, 5023, 2, 2 );
--- Course 5 Fall 2024 (B100) Workshop for Non-Majors, Days: (T Th)  Time: (2:05PM- 4:20PM, (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (755, 14, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (756, 14, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (757, 14, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (758, 14, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (759, 14, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (760, 14, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (761, 14, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (762, 14, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (763, 14, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (764, 14, 2, 2 );

--- Senior Spring 2025 (Total 16 Credit Hours)
-- Assuming the students are currently in the spring semester and enrolling for the following fall semester
--- Course 1 Spring 2025 (B150) Introduction to Computer Science (ONLINE) (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (755, 7319, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (756, 7319, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (757, 7319, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (758, 7319, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (7596, 7319, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (760, 7319, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (761, 7319, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (762, 7319, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (763, 7319, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (764, 7319, 2, 1 );
---Course 2 Spring 2025 (B141) Calculus 1, Days: (M W F), Time: (8:30AM - 9:40AM), (4 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (755, 7015, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (756, 7015, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (757, 7015, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (758, 7015, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (759, 7015, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (760, 7015, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (761, 7015, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (762, 7015, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (763, 7015, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (764, 7015, 2, 1 );
--- Course 3 Spring 2025 (B102) Composition and Literature, Days: (M W F), Time: (9:50AM-11:05AM), (3 Credit Hours)
-- Prereq: Have to have taken B101 Composition and Rhetoric First
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (755, 3375, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (756, 3375, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (757, 3375, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (758, 3375, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (759, 3375, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (760, 3375, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (761, 3375, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (762, 3375, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (763, 3375, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (764, 3375, 2, 2 );
--- Course 4 Spring 2025 (B101) Beginning Spanish 1, Days: (T Th), Time: (12:40PM-1:55PM),(3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (755, 2259, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (756, 2259, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (757, 2259, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (758, 2259, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (759, 2259, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (760, 2259, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (761, 2259, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (762, 2259, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (763, 2259, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (764, 2259, 2, 1 );
--- Course 5 Spring 2025 (B140) Public Communication, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (755, 6850, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (756, 6850, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (757, 6850, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (758, 6850, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (759, 6850, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (760, 6850, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (761, 6850, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (762, 6850, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (763, 6850, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (764, 6850, 2, 1 );

--- Senior Fall 2025 (Total 14 Credit Hours)
--- Course 1 Fall 2025 (B145) Object-Oriented Programming 1, Days: (M W F), Time: (2:05PM - 3:15PM) (4 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (755, 7163, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (756, 7163, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (757, 7163, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (758, 7163, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (759, 7163, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (760, 7163, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (761, 7163, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (762, 7163, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (763, 7163, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (764, 7163, 2, 1 );
--- Course 2 Fall 2025 (B142) Calculus 2, Days: (M W F), Time: (8:15 AM - 9:25 AM)  (4 credit hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (755, 7080, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (756, 7080, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (757, 7080, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (758, 7080, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (759, 7080, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (760, 7080, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (761, 7080, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (762, 7080, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (763, 7080, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (764, 7080, 2, 1 );
--- Course 3 Fall 2025 (B102) Introduction to HTML & CSS, Days: (T Th), Time: (12:40PM-1:55PM) (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (755, 2948, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (756, 2948, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (757, 2948, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (758, 2948, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (759, 2948, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (760, 2948, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (761, 2948, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (762, 2948, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (763, 2948, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (764, 2948, 2, 2 );
--- Course 4 Fall 2025 (B102) Beginning Spanish 2, Days: (M W), Time: (5:00PM - 6:15PM) (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (755, 3661, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (756, 3661, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (757, 3661, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (758, 3661, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (759, 3661, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (760, 3661, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (761, 3661, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (762, 3661, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (763, 3661, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (764, 3661, 2, 2 );


--- Senior Spring 2026 (15 Total Credit Hours)
--- Course 1 Spring 2026 (B146) Object-Oriented Programming 2, Days: (M W F), Time: (2:05PM-3:15PM), (4 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (755, 7217, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (756, 7217, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (757, 7217, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (758, 7217, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (759, 7217, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (760, 7217, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (761, 7217, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (762, 7217, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (763, 7217, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (764, 7217, 2, 1 );
--- Course 2 Spring 2026 (B240) Calculus 3, Days: (M W F), Time: (9:50AM-11:00AM), (4 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (755, 10841, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (756, 10841, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (757, 10841, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (758, 10841, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (759, 10841, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (760, 10841, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (761, 10841, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (762, 10841, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (763, 10841, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (764, 10841, 2, 1 );
--- Course 3 Spring 2026 (B240) C++ Programming, Days: (M W), Time: (11:15AM-12:30PM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (755, 10793, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (756, 10793, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (757, 10793, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (758, 10793, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (759, 10793, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (760, 10793, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (761, 10793, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (762, 10793, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (763, 10793, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (764, 10793, 2, 2 );
--- Course 4 Spring 2026 (B280) Computational Mathematics, Days: (M W F), Time: (8:30AM-9:40AM), (4 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (755, 11826, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (756, 11826, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (757, 11826, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (758, 11826, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (759, 11826, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (760, 11826, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (761, 11826, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (762, 11826, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (763, 11826, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (764, 11826, 2, 2 );

--- Senior Fall 2026 (16 Total Credit Hours)
--- Course 1 Fall 2026 (B350) Intro to Data Structures and Algorithms, Days: (M W F), Time: (10:50AM-11:40AM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (755, 16216, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (756, 16216, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (757, 16216, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (758, 16216, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (759, 16216, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (760, 16216, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (761, 16216, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (762, 16216, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (763, 16216, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (764, 16216, 2, 2 );
--- Course 2 Fall 2026 (B320) Database Management Systems, Days: (M W F), Time: (10:50AM-11:40AM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (755, 14161, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (756, 14161, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (757, 14161, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (758, 14161, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (759, 14161, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (760, 14161, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (761, 14161, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (762, 14161, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (763, 14161, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (764, 14161, 2, 2 );
--- Course 3 Fall 2026 (B340) Intro to Probability & Statistics, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (755, 15794, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (756, 15794, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (757, 15794, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (758, 15794, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (759, 15794, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (760, 15794, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (761, 15794, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (762, 15794, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (763, 15794, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (764, 15794, 2, 2 );
--- Course 4 Fall 2026 (B101) and (B101L) Physics of How Things Work 1 with Lab, (ONLINE), (4 Credits Together)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (755, 1599, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (756, 1599, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (757, 1599, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (758, 1599, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (759, 1599, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (760, 1599, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (761, 1599, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (762, 1599, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (763, 1599, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (764, 1599, 2, 1 );
--- (B101L)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (755, 2661, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (756, 2661, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (757, 2661, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (758, 2661, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (759, 2661, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (760, 2661, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (761, 2661, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (762, 2661, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (763, 2661, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (764, 2661, 2, 1 );
--- Course 5 Fall 2025 (B101) Introductory Sociology, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (755, 1903, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (756, 1903, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (757, 1903, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (758, 1903, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (759, 1903, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (760, 1903, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (761, 1903, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (762, 1903, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (763, 1903, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (764, 1903, 2, 2 );
--/* CSCI Senior (Spring 2026) Inserts (15 Credit Hours Total*/
---Course 1 Spring 2026 (B416) Introduction to Computer Networks, Days: (T TH), Time: (9:50AM-11:05AM), (3 Credit Hours);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (755, 19108, 2, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (756, 19108, 2, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (757, 19108, 2, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (758, 19108, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (759, 19108, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (760, 19108, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (761, 19108, 2, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (762, 19108, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (763, 19108, 2, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (764, 19108, 2, 2);
--- Course 2 Spring 2026 (B365) Computer Graphics, Days: (M W), Time: (3:30PM-4:45PM), (3 Credit Hours) 
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (755, 17014, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (756, 17014, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (757, 17014, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (758, 17014, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (759, 17014, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (760, 17014, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (761, 17014, 2, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (762, 17014, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (763, 17014, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (764, 17014, 2, 1);
--- Course 3 Spring 2026 (B422) Data Mining, Days: (T TH), Time: (11:15AM-12:30PM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (755, 19408, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (756, 19408, 2, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (757, 19408, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (758, 19408, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (759, 19408, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (760, 19408, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (761, 19408, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (762, 19408, 2, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (763, 19408, 2, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (764, 19408, 2, 2);
--- Course 4 Spring 2026 (B324) Food & Culture, (Online), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (755, 14756, 2, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (756, 14756, 2, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (757, 14756, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (758, 14756, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (759, 14756, 2, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (760, 14756, 2, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (761, 14756, 2, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (762, 14756, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (763, 14756, 2, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (764, 14756, 2, 2);
--- Course 5 Spirng 2026 (B262) Introduction to Technical Writing, Days:(T Th), Time: (8:15AM-9:30AM)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (755, 11671, 2, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (756, 11671, 2, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (757, 11671, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (758, 11671, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (759, 11671, 2, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (760, 11671, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (761, 11671, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (762, 11671, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (763, 11671, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (764, 11671, 2, 1);

--- CSCI Senior Fall 2026 Enrollments
--- Course 1 Fall 2026 (B466) Data Visualization, Days(T Th), Time:(2:05PM-3:20PM) (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (755, 21226, 1, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (756, 21226, 1, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (757, 21226, 1, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (758, 21226, 1, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (759, 21226, 1, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (760, 21226, 1, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (761, 21226, 1, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (762, 21226, 1, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (763, 21226, 1, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (764, 21226, 1, 1);
--- Course 2 Fall 2026 (B450) Modeling and Simulation, Days(T TH), TIme:(11:15AM-12:30PM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (755, 20589, 1, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (756, 20589, 1, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (757, 20589, 1, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (758, 20589, 1, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (759, 20589, 1, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (760, 20589, 1, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (761, 20589, 1, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (762, 20589, 1, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (763, 20589, 1, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (764, 20589, 1, 1);
--- Course 3 (B220) Elementary Statistics for Sociology (ONLINE) (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (755, 9858, 1, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (756, 9858, 1, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (757, 9858, 1, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (758, 9858, 1, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (759, 9858, 1, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (760, 9858, 1, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (761, 9858, 1, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (762, 9858, 1, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (763, 9858, 1, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (764, 9858, 1, 2);
--- Course 4 (B210) Painting 1, Days: (M W), Time: (8:50AM - 11:05AM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (755, 9065, 1, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (756, 9065, 1, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (757, 9065, 1, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (758, 9065, 1, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (759, 9065, 1, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (760, 9065, 1, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (761, 9065, 1, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (762, 9065, 1, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (763, 9065, 1, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (764, 9065, 1, 2);
--- Course 5 (B263 ) Intro to Philosophy, (Online) (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (755, 3582, 1, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (756, 3582, 1, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (757, 3582, 1, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (758, 3582, 1, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (759, 3582, 1, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (760, 3582, 1, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (761, 3582, 1, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (762, 3582, 1, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (763, 3582, 1, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (764, 3582, 1, 2);



-- /* =============================
--		ALUMNI ENROLLMENT
--	============================ */
--/* CSCI Alumni (Fall 2026) Inserts */
---- Alumni possibly doesn't need to go into the enrollments table unless the purpose is to see enrollment history
--INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (755);
--INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (756 );
--INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (757 );
--INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (758 );
--INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (759);
--INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (760 );
--INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (761 );
--INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (762 );
--INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (763);
--INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (764 );

--/* ================================
---- PSYC Freshman Insert
--=================================== */
---- PSYC Freshman (Fall 2026) Inserts

----- Course 1
--/* Freshman Enrollment into B101*/
--- Course 1 (B101) Composistion and Rhetoric, Days: (M W), Time: (9:50AM-11:05AM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (825, 1239, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (826, 1239, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (827, 1239, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (828, 1239, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (829, 1239, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (830, 1239, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (831, 1239, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (832, 1239, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (833, 1239, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (834, 1239, 1, 2 );
 --- Course 2 (B101) Beginning Spanish 1, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (825, 2182, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (826, 2182, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (827, 2182, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (828, 2182, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (829, 2182, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (830, 2182, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (831, 2182, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (832, 2182, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (833, 2182, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (834, 2182, 1, 2 );
 --- Course 3 (B101) Physics of How Things Work 1 with Lab, (ONLINE), (4 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (825, 1599, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (826, 1599, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (827, 1599, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (828, 1599, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (829, 1599, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (830, 1599, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (831, 1599, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (832, 1599, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (833, 1599, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (834, 1599, 1, 1 );
--(B101L) Lab
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (825, 2661, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (826, 2661, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (827, 2661, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (828, 2661, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (829, 2661, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (830, 2661, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (831, 2661, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (832, 2661, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (833, 2661, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (834, 2661, 1, 1 );
 --- Course 4 (B101) Introduction to Psychology, Days:(T TH), Time:(8:15AM-9:30AM)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (825, 1710, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (826, 1710, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (827, 1710, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (828, 1710, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (829, 1710, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (830, 1710, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (831, 1710, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (832, 1710, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (833, 1710, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (834, 1710, 1, 2 );
 --- Course 5 (B101) The Student in the University, Days:(M W), Time:(8:15AM-9:30AM)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (825, 2579, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (826, 2579, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (827, 2579, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (828, 2579, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (829, 2579, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (830, 2579, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (831, 2579, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (832, 2579, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (833, 2579, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (834, 2579, 1, 2 );


/* ==================================
	PSYC Sophmore (Fall 2025) Inserts 
========================================*/ 

-- Sophmore Fall 2025
--- Course 1 (B101) Composistion and Rhetoric, Days: (M W F), Time: (8:30AM-9:20AM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 1182, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 1182, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 1182, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 1182, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 1182, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 1182, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 1182, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 1182, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 1182, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 1182, 2, 2 );
 --- Course 2 (B101) Beginning Spanish 1, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 2168, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 2168, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 2168, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 2168, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 2168, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 2168, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 2168, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 2168, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 2168, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 2168, 2, 2 );
 --- Course 3 (B101) Physics of How Things Work 1 with Lab, (ONLINE), (4 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 1598, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 1598, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 1598, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 1598, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 1598, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 1598, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 1598, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 1598, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 1598, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 1598, 2, 1 );
--(B101L) Lab
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 2660, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 2660, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 2660, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 2660, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 2660, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 2660, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 2660, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 2660, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 2660, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 2660, 2, 2 );
 --- Course 4 (B101) Introduction to Psychology, (ONLINE)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 1700, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 1700, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 1700, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 1700, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 1700, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 1700, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 1700, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 1700, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 1700, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 1700, 2, 2 );
 --- Course 5 (B101) The Student in the University, Days:(M W), Time:(8:15AM-9:30AM)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 2534, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 2534, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 2534, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 2534, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 2534, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 2534, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 2534, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 2534, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 2534, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 2534, 2, 2 );

-- Sophmore Spring 2026
--- Course 1 (B102) Composition and Literature, Days:(M W F), Time:(2:05PM-3:20PM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 3407, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 3407, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 3407, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 3407, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 3407, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 3407, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 3407, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 3407, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 3407, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 3407, 2, 2 );
--- Course 2 (B102) Beginning Spanish 2, (ONLINE) (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 3407, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 3407, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 3407, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 3407, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 3407, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 3407, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 3407, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 3407, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 3407, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 3407, 2, 1 );
--- Course 3 (B111) US History to 1865, Days:(T TH), Time:(9:50AM-11:05AM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 5070, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 5070, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 5070, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 5070, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 5070, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 5070, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 5070, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 5070, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 5070, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 5070, 2, 2 );
--- Course 4 (B101) Experiential Mathematics, (ONLINE), (3 Credits)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 1546, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 1546, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 1546, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 1546, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 1546, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 1546, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 1546, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 1546, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 1546, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 1546, 2, 1 );
--- Course 5 (B105) History of Western Art 1, Days:(T TH), Time:(9:50 AM- 11:05AM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 4179, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 4179, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 4179, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 4179, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 4179, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 4179, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 4179, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 4179, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 4179, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 4179, 2, 1 );


-- Sophmore Fall 2026
--- Course 1 (B140) Public Communication, Days:(M W), Time:(9:50AM-11:05AM)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 6703, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 6703, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 6703, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 6703, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 6703, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 6703, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 6703, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 6703, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 6703, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 6703, 1, 2 );
--- Course 2 (B200) Research Methods in Psychology, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 7763, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 7763, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 7763, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 7763, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 7763, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 7763, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 7763, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 7763, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 7763, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 7763, 1, 2 );
--- Course 3 (B311) Abnormal Psychology, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 13537, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 13537, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 13537, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 13537, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 13537, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 13537, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 13537, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 13537, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 13537, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 13537, 1, 1 );
--- Course 4 (B321) Life Span Developmental Psyc, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 14487, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 14487, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 14487, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 14487, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 14487, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 14487, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 14487, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 14487, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 14487, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 14487, 1, 1 );
--- Course 5 (B100) Workshop for Non-Majors, Days:(T TH), Time:(2:30PM-4:45PM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 22, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 22, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 22, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 22, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 22, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 22, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 22, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 22, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 22, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 22, 1, 2 );

/* ================================
	PSYC Junior Inserts
==================================*/
-- Junior Fall 2024
--- Course 1 (B101) Composistion and Rhetoric, Days: (M W F), Time: (9:50AM-10:40AM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 1135, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 1135, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 1135, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 1135, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 1135, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 1135, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 1135, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 1135, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 1135, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 1135, 2, 2 );
 --- Course 2 (B101) Beginning Spanish 1, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 2141, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 2141, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 2141, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 2141, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 2141, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 2141, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 2141, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 2141, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 2141, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 2141, 2, 2 ); 
 --- Course 3 (B101) Physics of How Things Work 1 with Lab, (ONLINE), (4 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 1597, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 1597, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 1597, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 1597, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 1597, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 1597, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 1597, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 1597, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 1597, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 1597, 2, 2 );
--(B101L) Lab
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 2659, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 2659, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 2659, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 2659, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 2659, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 2659, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 2659, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 2659, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 2659, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 2659, 2, 1 );
 --- Course 4 (B101) Introduction to Psychology, Days:(T TH), Time:(9:50AM-11:05AM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 1696, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 1696, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 1696, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 1696, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 1696, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 1696, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 1696, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 1696, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 1696, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 1696, 2, 2 );
 --- Course 5 (B101) The Student in the University, Days:(M W), Time:(8:15AM-9:30AM)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 2475, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 2475, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 2475, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 2475, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 2475, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 2475, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 2475, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 2475, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 2475, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 2475, 2, 2 );

-- Junior Spring 2025
--- Course 1 (B102) Composition and Literature, Days:(M W F), Time:(2:05PM-3:20PM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 3361, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 3361, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 3361, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 3361, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 3361, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 3361, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 3361, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 3361, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 3361, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 3361, 2, 2 );
--- Course 2 (B102) Beginning Spanish 2, (ONLINE) (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 3862, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 3862, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 3862, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 3862, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 3862, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 3862, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 3862, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 3862, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 3862, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 3862, 2, 2 );
--- Course 3 (B111) US History to 1865, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 5068, 2, 1 );			
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 5068, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 5068, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 5068, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 5068, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 5068, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 5068, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 5068, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 5068, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 5068, 2, 1 );
--- Course 4 (B101) Experiential Mathematics, (ONLINE), (3 Credits)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 1545, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 1545, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 1545, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 1545, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 1545, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 1545, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 1545, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 1545, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 1545, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 1545, 2, 1 );
--- Course 5 (B105) History of Western Art 1, Days:(T TH), Time:(9:50 AM- 11:05AM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 55, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 55, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 55, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 55, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 55, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 55, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 55, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 55, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 55, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 55, 2, 2 );


-- Junior Fall 2025
--- Course 1 (B140) Public Communication, Days:(M W), Time:(9:50AM-11:05AM)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 6676, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 6676, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 6676, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 6676, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 6676, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 6676, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 6676, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 6676, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 6676, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 6676, 2, 2 );
--- Course 2 (B200) Research Methods in Psychology, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 7762, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 7762, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 7762, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 7762, 2, 1 );	
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 7762, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 7762, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 7762, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 7762, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 7762, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 7762, 2, 2 );
--- Course 3 (B311) Abnormal Psychology, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 13531, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 13531, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 13531, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 13531, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 13531, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 13531, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 13531, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 13531, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 13531, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 13531, 2, 2 );
--- Course 4 (B321) Life Span Developmental Psyc, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 14486, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 14486, 2, 1 );		
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 14486, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 14486, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 14486, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 14486, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 14486, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 14486, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 14486, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 14482, 2, 1 );
--- Course 5 (B100) Workshop for Non-Majors, Days:(T TH), Time:(2:30PM-4:45PM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 18, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 18, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 18, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 18, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 18, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 18, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 18, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 18, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 18, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 18, 2, 1 );

-- Spring 2026
--- Course 1 (B202) Psychological Statistics, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 8819, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 8819, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 8819, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 8819, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 8819, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 8819, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 8819, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 8819, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 8819, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 8819, 2, 1 );
--- Course 2 (B341) Personlity Theory, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 15881, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 15881, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 15881, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 15881, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 15881, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 15881, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 15881, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 15881, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 15881, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 15881, 2, 2 );
--- Course 3 (B204) Applied Psychology, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 9581, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 9581, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 9581, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 9581, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 9581, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 9581, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 9581, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 9581, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 9581, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 9581, 2, 1 );
--- Course 4 (B170) Fundamentals of Acting, Days:( M W F), Time:(8:30AM-9:20AM)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 7471, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 7471, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 7471, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 7471, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 7471, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 7471, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 7471, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 7471, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 7471, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 7471, 2, 2 );
--- Course 5 (B380) Cultural Psychology, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 17450, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 17450, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 17450, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 17450, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 17450, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 17450, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 17450, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 17450, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 17450, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 17450, 2, 1 );

--- Fall 2026
--- Course 1 (B302) Learning and Memory, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 12909, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 12909, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 12909, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 12909, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 12909, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 12909, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 12909, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 12909, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 12909, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 12909, 1, 2 );
--- Course 2 (B214) Human Sexual Behavior
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 9600, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 9600, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 9600, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 9600, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 9600, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 9600, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 9600, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 9600, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 9600, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 9600, 1, 2 );
--- Course 3 (B200) Intro to Physical Geography, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 7709, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 7709, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 7709, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 7709, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 7709, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 7709, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 7709, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 7709, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 7709, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 7709, 1, 1 );
--- Course 4 (B110) Formal Logical Deduction Info, (ONLINE),  (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 4712, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 4712, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 4712, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 4712, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 4712, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 4712, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 4712, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 4712, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 4712, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 4712, 1, 2 );
--- Course 5 (B211) Contemporary Moral Issues, Days:( M W), Time: (8:50AM-11:05AM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 9065, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 9065, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 9065, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 9065, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 9065, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 9065, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 9065, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 9065, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 9065, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 9065, 1, 2 );

/* =====================================
	PSYC Senior (Fall 2026) Inserts
===================================== */
-- Fall 2023
--- Course 1 (B101) Composistion and Rhetoric, Days: (M W F), Time: (9:00-9:50AM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 1087, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 1087, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 1087, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 1087, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 1087, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 1087, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 1087, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 1087, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 1087, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 1087, 2, 1 );
 --- Course 2 (B101) Beginning Spanish 1, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 2123, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 2123, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 2123, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 2123, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 2123, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 2123, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 2123, 2, 1 );--
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 2123, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 2123, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 2123, 2, 1 ); 
 --- Course 3 (B101) Physics of How Things Work 1 with Lab, (ONLINE), (4 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 1596, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 1596, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 1596, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 1596, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 1596, 2, 2 );--
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 1596, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 1596, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 1596, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 1596, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 1596, 2, 2 );
--(B101L) Lab
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 2658, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 2658, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 2658, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 2658, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 2658, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 2658, 2, 1 );--
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 2658, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 2658, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 2658, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 2658, 2, 1 );
 --- Course 4 (B101) Introduction to Psychology, Days:(T TH), Time:(6:00PM-7:15PM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 1688, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 1688, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 1688, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 1688, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 1688, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 1688, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 1688, 2, 1 );--
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 1688, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 1688, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 1688, 2, 2 );
 --- Course 5 (B101) The Student in the University, Days:(T TH), Time:(8:00AM-9:15AM)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 2439, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 2439, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 2439, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 2439, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 2439, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 2439, 2, 1 );--
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 2439, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 2439, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 2439, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 2439, 2, 1 );

-- Senior Spring 2024
--- Course 1 (B102) Composition and Literature, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 3328, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 3328, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 3328, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 3328, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 3328, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 3328, 2, 1 );--
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 3328, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 3328, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 3328, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 3328, 2, 1 );
--- Course 2 (B102) Beginning Spanish 2, (ONLINE) (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 3844, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 3844, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 3844, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 3844, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 3844, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 3844, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 3844, 2, 2 ); --
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 3844, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 3844, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 3844, 2, 1 );
--- Course 3 (B301) Womens History, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 6130, 2, 1 );			
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 6130, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 6130, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 6130, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 6130, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 6130, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 6130, 2, 1 ); --
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 6130, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 6130, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 6130, 2, 2 );
--- Course 4 (B101) Experiential Mathematics, (ONLINE), (3 Credits)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 1542, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 1542, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 1542, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 1542, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 1542, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 1542, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 1542, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 1542, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 1542, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 1542, 2, 1 );
--- Course 5 (B105) History of Western Art 1, Days:(T TH), Time:(9:50 AM- 11:05AM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 4175, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 4175, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 4175, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 4175, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 4175, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 4175, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 4175, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 4175, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 4175, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 4175, 2, 2 );

-- Senior Fall 2024
--- Course 1 (B140) Public Communication, Days:(M W), Time:(9:50AM-11:05AM)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 6665, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 6665, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 6665, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 6665, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 6665, 2, 2 ); -- Section Done
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 6665, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 6665, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 6665, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 6665, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 6665, 2, 1 );
--- Course 2 (B200) Research Methods in Psychology, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 7759, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 7759, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 7759, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 7759, 2, 2 );	
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 7759, 2, 2 ); -- 
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 7759, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 7759, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 7759, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 7759, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 7759, 2, 1 );
--- Course 3 (B311) Abnormal Psychology, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 13527, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 13527, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 13527, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 13527, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 13527, 2, 2 );-- 
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 13527, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 13527, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 13527, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 13527, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 13527, 2, 2 );
--- Course 4 (B321) Life Span Developmental Psyc, Days:(M W), Time:(11:15AM-12:30PM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 14480, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 14480, 2, 1 );		
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 14480, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 14480, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 14480, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 14480, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 14480, 2, 1 );-- 
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 14480, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 14480, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 14480, 2, 2 );
--- Course 5 (B100) Workshop for Non-Majors, Days:(T TH), Time:(2:05PM-4:20PM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 14, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 14, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 14, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 14, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 14, 2, 2 ); -- 
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 14, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 14, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 14, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 14, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 14, 2, 1 );

-- Spring 2025
--- Course 1 (B202) Psychological Statistics, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 8818, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 8818, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 8818, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 8818, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 8818, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 8818, 2, 2 ); --
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 8818, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 8818, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 8818, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 8818, 2, 2 );
--- Course 2 (B341) Personlity Theory, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 15879, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 15879, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 15879, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 15879, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 15879, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 15879, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 15879, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 15879, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 15879, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 15879, 2, 1 );
--- Course 3 (B230) Human Sexual Behavior, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 9616, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 9616, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 9616, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 9616, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 9616, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 9616, 2, 2 ); 
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 9616, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 9616, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 9616, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 9616, 2, 2 );
--- Course 4 (B170) Fundamentals of Acting, Days:( M W F), Time:(8:30AM-9:20AM)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 7467, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 7467, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 7467, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 7467, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 7467, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 7467, 2, 2 ); --- section done
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 7467, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 7467, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 7467, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 7467, 2, 1 );
--- Course 5 (B380) Cultural Psychology, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 17449, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 17449, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 17449, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 17449, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 17449, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 17449, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 17449, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 17449, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 17449, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 17449, 2, 1 );


--- Fall 2025
--- Course 1 (B302) Learning and Memory, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 12905, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 12905, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 12905, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 12905, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 12905, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 12905, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 12905, 2, 1 ); --
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 12905, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 12905, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 12905, 2, 1 );
--- Course 2 (B214) Human Sexual Behavior
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 9599, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 9599, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 9599, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 9599, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 9599, 2, 1 );-- 
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 9599, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 9599, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 9599, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 9599, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 9599, 2, 2 );
--- Course 3 (B200) Intro to Physical Geography, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 7708, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 7708, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 7708, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 7708, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 7708, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 7708, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 7708, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 7708, 2, 2 ); --
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 7708, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 7708, 2, 2 );
--- Course 4 (B104) Computer Programming Techniques,  (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 4014, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 4014, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 4014, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 4014, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 4014, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 4014, 2, 2 ); -- 
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 4014, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 4014, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 4014, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 4014, 2, 1 );
--- Course 5 (B211) Digital Logic Design, Days:(T TH), Time:(12:40PM-1:55PM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 9386, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 9386, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 9386, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 9386, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 9386, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 9386, 2, 1 ); -- 
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 9386, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 9386, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 9386, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 9386, 2, 1 );
--Spring 2026
--- Course 1 (B361) Biological Psychology, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 16869, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 16869, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 16869, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 16869, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 16869, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 16869, 1, 2 ); 
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 16869, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 16869, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 16869, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 16869, 1, 2 );
--- Course 2 (B409) Positive Psychology, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 18707, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 18707, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 18707, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 18707, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 18707, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 18707, 1, 2 ); 
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 18707, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 18707, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 18707, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 18707, 1, 1 );
--- Course 3 (B221) Microeconomics, Days:(M W F), Time:(8:30AM-9:20AM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 9927, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 9927, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 9927, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 9927, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 9927, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 9927, 1, 1 ); 
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 9927, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 9927, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 9927, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 9927, 1, 2 );
--- Course 4 (B110) Introduction to Music, (ONLINE) (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 4661, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 4661, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 4661, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 4661, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 4661, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 4661, 1, 2 ); 
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 4661, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 4661, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 4661, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 4661, 1, 1 );
--- Course 5 (B341) Personality Theory, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 15881, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 15881, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 15881, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 15881, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 15881, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 15881, 1, 1 ); 
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 15881, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 15881, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 15881, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 15881, 1, 1 );

-- Fall 2026
--- Course 1 (B494) Advanced Research Methods Psyc, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 22186, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 22186, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 22186, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 22186, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 22186, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 22186, 1, 1 ); 
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 22186, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 22186, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 22186, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 22186, 1, 1 );
--- Course 2 (B413) Trauma and Recovery, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 22186, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 22186, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 22186, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 22186, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 22186, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 22186, 1, 1 ); 
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 22186, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 22186, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 22186, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 22186, 1, 2 );
--- Course 3 (B324) Food and Culture, Days: (T TH), Time: (3:30PM-4:45PM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 14752, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 14752, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 14752, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 14752, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 14752, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 14752, 1, 2 ); 
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 14752, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 14752, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 14752, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 14752, 1, 1 );
--- Course 4 (B101) Basic Health, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 1824, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 1824, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 1824, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 1824, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 1824, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 1824, 1, 2 ); 
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 1824, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 1824, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 1824, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 1824, 1, 1 );
--- Course 5 (Nutrition), ONLINE, (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 10948, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 10948, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 10948, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 10948, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 10948, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 10948, 1, 1 ); 
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 10948, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 10948, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 10948, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 10948, 1, 1 );

SET IDENTITY_INSERT Enrollments OFF

 SELECT *
 FROM GradeIDs
 SELECT *
 FROM CourseOfferings
 WHERE CourseID = 284 AND MeetingTypeDesc = 'Class' AND TermID = 'Fall 2026' 

 SELECT *
 FROM Courses
 WHERE CourseSubject = 'PUBH'  AND CourseNum = 'B242'
-- ENGL B101 has a courseID = 13
SELECT DISTINCT CourseSubject
FROM Courses

ORDER BY CourseSubject;
 SELECT * 
 FROM Persons
 WHERE Major = 'CSCI'

  SELECT *
 FROM Classifications

 SELECT *
 FROM CourseOfferings
 WHERE CourseID = 52 AND MeetingTypeDesc = 'Class' AND TermID = 'Fall 2025' 

 SELECT *
 FROM Courses
 WHERE CourseSubject = 'CSCI'  AND CourseNum = 'B104'
 --WHERE CourseSubject = 'CSCI' AND CourseNum = 'B150'

 SELECT *
 FROM EnrollmentStatuses

 SELECT *
 FROM Locations
 WHERE LocationID = 95



 /* =======================
		CSCI Course List
	====================== */

 --- Course 1 Fall 2024 (B101) Composistion and Rhetoric (3 Credit Hours) (ONLINE)
 --- Course 2 Fall 2024 (B104) Comptr Programming and Techniques, Practices, & Tools (3 Credit Hours), Days (M W F), Time: 12:40PM - 1:30 PM
 --- Course 3 Fall 2024 (B115) PreCalculus Mathematics, Days: (M W F), Time: (11:15AM - 12:20PM), (4 Credit Hours)
--- Course 4 Fall 2024 (B111) Hist Am from Discovery to 1865, Days: (T Th), Time: (9:50AM-11:05AM), (3 credit hours)
--- Course 5 Fall 2024 (B100) Workshop for Non-Majors, Days: (T Th)  Time: (2:05PM- 4:20PM), (3 Credit Hours)

--- Sophmore Spring 2025 (Total 16 Credit Hours)
-- Assuming the students are currently in the spring semester and enrolling for the following fall semester
--- Course 1 Spring 2025 (B150) Introduction to Computer Science (ONLINE) (3 Credit Hours)
---Course 2 Spring 2025 (B141) Calculus 1, Days: (M W F), Time: (8:30AM - 9:40AM), (4 Credit Hours)
--- Course 3 Spring 2025 (B102) Composition and Literature, Days: (M W F), Time: (9:50AM-11:05AM), (3 Credit Hours)
-- Prereq: Have to have taken B101 Composition and Rhetoric First
--- Course 4 Spring 2025 (B101) Beginning Spanish 1, Days: (T Th), Time: (12:40PM-1:55PM), (3 Credit Hours)
--- Course 5 Spring 2025 (B140) Public Communication, (ONLINE), (3 Credit Hours)

--- Sophmore Fall 2025 (Total 14 Credit Hours)
--- Course 1 Fall 2025 (B145) Object-Oriented Programming 1, Days: (M W F), Time: (2:05PM - 3:15PM) (4 Credit Hours)
--- Course 2 Fall 2025 (B142) Calculus 2, Days: (M W F), Time: (8:15 AM - 9:25 AM)  (4 credit hours)
--- Course 3 Fall 2025 (B102) Introduction to HTML & CSS, Days: (T Th), Time: (12:40PM-1:55PM) (3 Credit Hours)
--- Course 4 Fall 2025 (B102) Beginning Spanish 2, Days: (M W), Time: (5:00PM - 6:15PM) (3 Credit Hours)

--- Sophmore Spring 2026 (15 Total Credit Hours)
--- Course 1 Spring 2026 (B146) Object-Oriented Programming 2, Days: (M W F), Time: (2:05PM-3:15PM), (4 Credit Hours)
--- Course 2 Spring 2026 (B240) Calculus 3, Days: (M W F), Time: (9:50AM-11:00AM), (4 Credit Hours)
--- Course 3 Spring 2026 (B240) C++ Programming, Days: (M W), Time: (11:15AM-12:30PM), (3 Credit Hours)
--- Course 4 Spring 2026 (B280) Computational Mathematics, Days: (M W F), Time: (8:30AM-9:40AM), (4 Credit Hours)

--- Sophmore Fall 2026 (16 Total Credit Hours)
--- Course 1 Fall 2026 (B350) Intro to Data Structures and Algorithms, Days: (M W F), Time: (10:50AM-11:40AM), (3 Credit Hours)
--- Course 2 Fall 2026 (B320) Database Management Systems, Days: (M W F), Time: (10:50AM-11:40AM), (3 Credit Hours)
--- Course 3 Fall 2026 (B340) Intro to Probability & Statistics, (ONLINE), (3 Credit Hours)
--- Course 4 Fall 2026 (B101) and (B101L) Physics of How Things Work 1 with Lab, (ONLINE), (4 Credits Together)
--- (B101L)
--- Course 5 Fall 2026 (B101) Introductory Sociology, (ONLINE), (3 Credit Hours)
--/* CSCI Junior (Spring 2026) Inserts (15 Credit Hours Total*/
---Course 1 (B416) Introduction to Computer Networks, Days: (T TH), Time: (9:50AM-11:05AM), (3 Credit Hours);
--- Course 2 (B365) Computer Graphics, Days: (M W), Time: (3:30PM-4:45PM), (3 Credit Hours) 
--- Course 3 (B422) Data Mining, Days: (T TH), Time: (11:15AM-12:30PM), (3 Credit Hours)
--- Course 4 (B324) Food & Culture, (Online), (3 Credit Hours)
--- Course 5 Spirng 2026 (B262) Introduction to Technical Writing, Days:(T Th), Time: (8:15AM-9:30AM)