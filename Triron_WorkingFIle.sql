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
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (731, 3407, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (732, 3407, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (733, 3407, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (734, 3407, 2, 2 );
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
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (745, 1138, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (746, 1138, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (747, 1138, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (748, 1138, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (749, 1138, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (750, 1138, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (751, 1138, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (752, 1138, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (753, 1138, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (754, 1138, 2, 2 );
 --- Course 2 Fall 2024 (B104) Comptr Programming and Techniques, Practices, & Tools (3 Credit Hours), Days (M W F), Time: 12:40PM - 1:30 PM
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (745, 4012, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (746, 4012, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (747, 4012, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (748, 4012, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (749, 4012, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (750, 4012, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (751, 4012, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (752, 4012, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (753, 4012, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (754, 4012, 2, 1 );
 --- Course 3 Fall 2024 (B115) PreCalculus Mathematics, Days: (M W F), Time: (11:15AM - 12:20PM), (4 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (745, 5991, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (746, 5991, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (747, 5991, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (748, 5991, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (749, 5991, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (750, 5991, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (751, 5991, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (752, 5991, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (753, 5991, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (754, 5991, 2, 2 );
--- Course 4 Fall 2024 (B111) Hist Am from Discovery to 1865, Days: (T Th), Time: (9:50AM-11:05AM), (3 credit hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (745, 5023, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (746, 5023, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (747, 5023, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (748, 5023, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (749, 5023, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (750, 5023, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (751, 5023, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (752, 5023, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (753, 5023, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (754, 5023, 2, 2 );
--- Course 5 Fall 2024 (B100) Workshop for Non-Majors, Days: (T Th)  Time: (2:05PM- 4:20PM, (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (745, 14, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (746, 14, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (747, 14, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (748, 14, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (749, 14, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (750, 14, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (751, 14, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (752, 14, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (753, 14, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (754, 14, 2, 2 );

--- Senior Spring 2025 (Total 16 Credit Hours)
-- Assuming the students are currently in the spring semester and enrolling for the following fall semester
--- Course 1 Spring 2025 (B150) Introduction to Computer Science (ONLINE) (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (745, 7319, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (746, 7319, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (747, 7319, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (748, 7319, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (749, 7319, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (750, 7319, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (751, 7319, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (752, 7319, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (753, 7319, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (754, 7319, 2, 1 );
---Course 2 Spring 2025 (B141) Calculus 1, Days: (M W F), Time: (8:30AM - 9:40AM), (4 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (745, 7015, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (746, 7015, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (747, 7015, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (748, 7015, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (749, 7015, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (750, 7015, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (751, 7015, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (752, 7015, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (753, 7015, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (754, 7015, 2, 1 );
--- Course 3 Spring 2025 (B102) Composition and Literature, Days: (M W F), Time: (9:50AM-11:05AM), (3 Credit Hours)
-- Prereq: Have to have taken B101 Composition and Rhetoric First
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (745, 3375, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (746, 3375, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (747, 3375, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (748, 3375, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (749, 3375, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (750, 3375, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (751, 3375, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (752, 3375, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (753, 3375, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (754, 3375, 2, 2 );
--- Course 4 Spring 2025 (B101) Beginning Spanish 1, Days: (T Th), Time: (12:40PM-1:55PM),(3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (745, 2259, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (746, 2259, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (747, 2259, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (748, 2259, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (749, 2259, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (750, 2259, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (751, 2259, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (752, 2259, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (753, 2259, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (754, 2259, 2, 1 );
--- Course 5 Spring 2025 (B140) Public Communication, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (745, 6850, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (746, 6850, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (747, 6850, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (748, 6850, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (749, 6850, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (750, 6850, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (751, 6850, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (752, 6850, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (753, 6850, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (754, 6850, 2, 1 );

--- Senior Fall 2025 (Total 14 Credit Hours)
--- Course 1 Fall 2025 (B145) Object-Oriented Programming 1, Days: (M W F), Time: (2:05PM - 3:15PM) (4 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (745, 7163, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (746, 7163, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (747, 7163, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (748, 7163, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (749, 7163, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (750, 7163, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (751, 7163, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (752, 7163, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (753, 7163, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (754, 7163, 2, 1 );
--- Course 2 Fall 2025 (B142) Calculus 2, Days: (M W F), Time: (8:15 AM - 9:25 AM)  (4 credit hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (745, 7080, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (746, 7080, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (747, 7080, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (748, 7080, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (749, 7080, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (750, 7080, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (751, 7080, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (752, 7080, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (753, 7080, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (754, 7080, 2, 1 );
--- Course 3 Fall 2025 (B102) Introduction to HTML & CSS, Days: (T Th), Time: (12:40PM-1:55PM) (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (745, 2948, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (746, 2948, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (747, 2948, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (748, 2948, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (749, 2948, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (750, 2948, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (751, 2948, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (752, 2948, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (753, 2948, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (754, 2948, 2, 2 );
--- Course 4 Fall 2025 (B102) Beginning Spanish 2, Days: (M W), Time: (5:00PM - 6:15PM) (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (745, 3661, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (746, 3661, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (747, 3661, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (748, 3661, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (749, 3661, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (750, 3661, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (751, 3661, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (752, 3661, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (753, 3661, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (754, 3661, 2, 2 );


--- Senior Spring 2026 (15 Total Credit Hours)
--- Course 1 Spring 2026 (B146) Object-Oriented Programming 2, Days: (M W F), Time: (2:05PM-3:15PM), (4 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (745, 7217, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (746, 7217, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (747, 7217, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (748, 7217, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (749, 7217, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (750, 7217, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (751, 7217, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (752, 7217, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (753, 7217, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (754, 7217, 2, 1 );
--- Course 2 Spring 2026 (B240) Calculus 3, Days: (M W F), Time: (9:50AM-11:00AM), (4 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (745, 10841, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (746, 10841, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (747, 10841, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (748, 10841, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (749, 10841, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (750, 10841, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (751, 10841, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (752, 10841, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (753, 10841, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (754, 10841, 2, 1 );
--- Course 3 Spring 2026 (B240) C++ Programming, Days: (M W), Time: (11:15AM-12:30PM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (745, 10793, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (746, 10793, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (747, 10793, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (748, 10793, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (749, 10793, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (750, 10793, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (751, 10793, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (752, 10793, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (753, 10793, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (754, 10793, 2, 2 );
--- Course 4 Spring 2026 (B280) Computational Mathematics, Days: (M W F), Time: (8:30AM-9:40AM), (4 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (745, 11826, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (746, 11826, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (747, 11826, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (748, 11826, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (749, 11826, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (750, 11826, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (751, 11826, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (752, 11826, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (753, 11826, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (754, 11826, 2, 2 );

--- Senior Fall 2026 (16 Total Credit Hours)
--- Course 1 Fall 2026 (B350) Intro to Data Structures and Algorithms, Days: (M W F), Time: (10:50AM-11:40AM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (745, 16216, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (746, 16216, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (747, 16216, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (748, 16216, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (749, 16216, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (750, 16216, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (751, 16216, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (752, 16216, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (753, 16216, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (754, 16216, 2, 2 );
--- Course 2 Fall 2026 (B320) Database Management Systems, Days: (M W F), Time: (10:50AM-11:40AM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (745, 14161, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (746, 14161, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (747, 14161, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (748, 14161, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (749, 14161, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (750, 14161, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (751, 14161, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (752, 14161, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (753, 14161, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (754, 14161, 2, 2 );
--- Course 3 Fall 2026 (B340) Intro to Probability & Statistics, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (745, 15794, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (746, 15794, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (747, 15794, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (748, 15794, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (749, 15794, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (750, 15794, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (751, 15794, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (752, 15794, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (753, 15794, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (754, 15794, 2, 2 );
--- Course 4 Fall 2026 (B101) and (B101L) Physics of How Things Work 1 with Lab, (ONLINE), (4 Credits Together)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (745, 1599, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (746, 1599, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (747, 1599, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (748, 1599, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (749, 1599, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (750, 1599, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (751, 1599, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (752, 1599, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (753, 1599, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (754, 1599, 2, 1 );
--- (B101L)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (745, 2661, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (746, 2661, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (747, 2661, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (748, 2661, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (749, 2661, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (750, 2661, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (751, 2661, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (752, 2661, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (753, 2661, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (754, 2661, 2, 1 );
--- Course 5 Fall 2025 (B101) Introductory Sociology, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (745, 1903, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (746, 1903, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (747, 1903, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (748, 1903, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (749, 1903, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (750, 1903, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (751, 1903, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (752, 1903, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (753, 1903, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (754, 1903, 2, 2 );
--/* CSCI Senior (Spring 2026) Inserts (15 Credit Hours Total*/
---Course 1 Spring 2026 (B416) Introduction to Computer Networks, Days: (T TH), Time: (9:50AM-11:05AM), (3 Credit Hours);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (745, 19108, 2, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (746, 19108, 2, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (747, 19108, 2, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (748, 19108, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (749, 19108, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (750, 19108, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (751, 19108, 2, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (752, 19108, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (753, 19108, 2, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (754, 19108, 2, 2);
--- Course 2 Spring 2026 (B365) Computer Graphics, Days: (M W), Time: (3:30PM-4:45PM), (3 Credit Hours) 
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (745, 17014, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (746, 17014, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (747, 17014, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (748, 17014, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (749, 17014, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (750, 17014, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (751, 17014, 2, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (752, 17014, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (753, 17014, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (754, 17014, 2, 1);
--- Course 3 Spring 2026 (B422) Data Mining, Days: (T TH), Time: (11:15AM-12:30PM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (745, 19408, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (746, 19408, 2, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (747, 19408, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (748, 19408, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (749, 19408, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (750, 19408, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (751, 19408, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (752, 19408, 2, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (753, 19408, 2, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (754, 19408, 2, 2);
--- Course 4 Spring 2026 (B324) Food & Culture, (Online), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (745, 14756, 2, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (746, 14756, 2, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (747, 14756, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (748, 14756, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (749, 14756, 2, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (750, 14756, 2, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (751, 14756, 2, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (752, 14756, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (753, 14756, 2, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (754, 14756, 2, 2);
--- Course 5 Spirng 2026 (B262) Introduction to Technical Writing, Days:(T Th), Time: (8:15AM-9:30AM)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (745, 11671, 2, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (746, 11671, 2, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (747, 11671, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (748, 11671, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (749, 11671, 2, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (750, 11671, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (751, 11671, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (752, 11671, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (753, 11671, 2, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (754, 11671, 2, 1);

--- CSCI Senior Fall 2026 Enrollments
--- Course 1 Fall 2026 (B466) Data Visualization, Days(T Th), Time:(2:05PM-3:20PM) (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (745, 21226, 1, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (746, 21226, 1, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (747, 21226, 1, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (748, 21226, 1, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (749, 21226, 1, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (750, 21226, 1, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (751, 21226, 1, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (752, 21226, 1, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (753, 21226, 1, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (754, 21226, 1, 1);
--- Course 2 Fall 2026 (B450) Modeling and Simulation, Days(T TH), TIme:(11:15AM-12:30PM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (745, 20589, 1, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (746, 20589, 1, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (747, 20589, 1, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (748, 20589, 1, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (749, 20589, 1, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (750, 20589, 1, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (751, 20589, 1, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (752, 20589, 1, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (753, 20589, 1, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (754, 20589, 1, 1);
--- Course 3 (B220) Elementary Statistics for Sociology (ONLINE) (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (745, 9858, 1, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (746, 9858, 1, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (747, 9858, 1, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (748, 9858, 1, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (749, 9858, 1, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (750, 9858, 1, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (751, 9858, 1, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (752, 9858, 1, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (753, 9858, 1, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (754, 9858, 1, 2);
--- Course 4 (B210) Painting 1, Days: (M W), Time: (8:50AM - 11:05AM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (745, 9065, 1, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (746, 9065, 1, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (747, 9065, 1, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (748, 9065, 1, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (749, 9065, 1, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (750, 9065, 1, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (751, 9065, 1, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (752, 9065, 1, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (753, 9065, 1, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (754, 9065, 1, 2);
--- Course 5 (B263 ) Intro to Philosophy, (Online) (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (745, 3582, 1, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (746, 3582, 1, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (747, 3582, 1, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (748, 3582, 1, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (749, 3582, 1, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (750, 3582, 1, 1);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (751, 3582, 1, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (752, 3582, 1, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (753, 3582, 1, 2);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (754, 3582, 1, 2);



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
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 1239, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 1239, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 1239, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 1239, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 1239, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 1239, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 1239, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 1239, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 1239, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 1239, 1, 2 );
 --- Course 2 (B101) Beginning Spanish 1, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 2182, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 2182, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 2182, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 2182, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 2182, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 2182, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 2182, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 2182, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 2182, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 2182, 1, 2 );
 --- Course 3 (B101) Physics of How Things Work 1 with Lab, (ONLINE), (4 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 1599, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 1599, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 1599, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 1599, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 1599, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 1599, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 1599, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 1599, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 1599, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 1599, 1, 1 );
--(B101L) Lab
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 2661, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 2661, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 2661, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 2661, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 2661, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 2661, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 2661, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 2661, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 2661, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 2661, 1, 1 );
 --- Course 4 (B101) Introduction to Psychology, Days:(T TH), Time:(8:15AM-9:30AM)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 1710, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 1710, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 1710, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 1710, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 1710, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 1710, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 1710, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 1710, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 1710, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 1710, 1, 2 );
 --- Course 5 (B101) The Student in the University, Days:(M W), Time:(8:15AM-9:30AM)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (835, 2579, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (836, 2579, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (837, 2579, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (838, 2579, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (839, 2579, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (840, 2579, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (841, 2579, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (842, 2579, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (843, 2579, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (844, 2579, 1, 2 );


/* ==================================
	PSYC Sophmore (Fall 2025) Inserts 
========================================*/ 

-- Sophmore Fall 2025
--- Course 1 (B101) Composistion and Rhetoric, Days: (M W F), Time: (8:30AM-9:20AM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (845, 1182, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (846, 1182, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (847, 1182, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (848, 1182, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (849, 1182, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (850, 1182, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (851, 1182, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (852, 1182, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (853, 1182, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (854, 1182, 2, 2 );
 --- Course 2 (B101) Beginning Spanish 1, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (845, 2168, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (846, 2168, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (847, 2168, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (848, 2168, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (849, 2168, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (850, 2168, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (851, 2168, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (852, 2168, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (853, 2168, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (854, 2168, 2, 2 );
 --- Course 3 (B101) Physics of How Things Work 1 with Lab, (ONLINE), (4 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (845, 1598, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (846, 1598, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (847, 1598, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (848, 1598, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (849, 1598, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (850, 1598, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (851, 1598, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (852, 1598, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (853, 1598, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (854, 1598, 2, 1 );
--(B101L) Lab
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (845, 2660, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (846, 2660, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (847, 2660, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (848, 2660, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (849, 2660, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (850, 2660, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (851, 2660, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (852, 2660, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (853, 2660, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (854, 2660, 2, 2 );
 --- Course 4 (B101) Introduction to Psychology, (ONLINE)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (845, 1700, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (846, 1700, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (847, 1700, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (848, 1700, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (849, 1700, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (850, 1700, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (851, 1700, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (852, 1700, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (853, 1700, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (854, 1700, 2, 2 );
 --- Course 5 (B101) The Student in the University, Days:(M W), Time:(8:15AM-9:30AM)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (845, 2534, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (846, 2534, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (847, 2534, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (848, 2534, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (849, 2534, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (850, 2534, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (851, 2534, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (852, 2534, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (853, 2534, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (854, 2534, 2, 2 );

-- Sophmore Spring 2026
--- Course 1 (B102) Composition and Literature, Days:(M W F), Time:(2:05PM-3:20PM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (845, 3407, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (846, 3407, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (847, 3407, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (848, 3407, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (849, 3407, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (850, 3407, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (851, 3407, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (852, 3407, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (853, 3407, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (854, 3407, 2, 2 );
--- Course 2 (B102) Beginning Spanish 2, (ONLINE) (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (845, 3407, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (846, 3407, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (847, 3407, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (848, 3407, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (849, 3407, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (850, 3407, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (851, 3407, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (852, 3407, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (853, 3407, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (854, 3407, 2, 1 );
--- Course 3 (B111) US History to 1865, Days:(T TH), Time:(9:50AM-11:05AM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (845, 5070, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (846, 5070, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (847, 5070, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (848, 5070, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (849, 5070, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (850, 5070, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (851, 5070, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (852, 5070, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (853, 5070, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (854, 5070, 2, 2 );
--- Course 4 (B101) Experiential Mathematics, (ONLINE), (3 Credits)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (845, 1546, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (846, 1546, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (847, 1546, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (848, 1546, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (849, 1546, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (850, 1546, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (851, 1546, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (852, 1546, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (853, 1546, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (854, 1546, 2, 1 );
--- Course 5 (B105) History of Western Art 1, Days:(T TH), Time:(9:50 AM- 11:05AM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (845, 4179, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (846, 4179, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (847, 4179, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (848, 4179, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (849, 4179, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (850, 4179, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (851, 4179, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (852, 4179, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (853, 4179, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (854, 4179, 2, 1 );


-- Sophmore Fall 2026
--- Course 1 (B140) Public Communication, Days:(M W), Time:(9:50AM-11:05AM)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (845, 6703, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (846, 6703, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (847, 6703, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (848, 6703, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (849, 6703, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (850, 6703, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (851, 6703, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (852, 6703, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (853, 6703, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (854, 6703, 1, 2 );
--- Course 2 (B200) Research Methods in Psychology, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (845, 7763, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (846, 7763, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (847, 7763, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (848, 7763, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (849, 7763, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (850, 7763, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (851, 7763, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (852, 7763, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (853, 7763, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (854, 7763, 1, 2 );
--- Course 3 (B311) Abnormal Psychology, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (845, 13537, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (846, 13537, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (847, 13537, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (848, 13537, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (849, 13537, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (850, 13537, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (851, 13537, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (852, 13537, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (853, 13537, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (854, 13537, 1, 1 );
--- Course 4 (B321) Life Span Developmental Psyc, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (845, 14487, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (846, 14487, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (847, 14487, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (848, 14487, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (849, 14487, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (850, 14487, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (851, 14487, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (852, 14487, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (853, 14487, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (854, 14487, 1, 1 );
--- Course 5 (B100) Workshop for Non-Majors, Days:(T TH), Time:(2:30PM-4:45PM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (845, 22, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (846, 22, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (847, 22, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (848, 22, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (849, 22, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (850, 22, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (851, 22, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (852, 22, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (853, 22, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (854, 22, 1, 2 );

/* ================================
	PSYC Junior Inserts
==================================*/
-- Junior Fall 2024
--- Course 1 (B101) Composistion and Rhetoric, Days: (M W F), Time: (9:50AM-10:40AM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (855, 1135, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (856, 1135, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (857, 1135, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (858, 1135, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (859, 1135, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (860, 1135, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (861, 1135, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (862, 1135, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (863, 1135, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (864, 1135, 2, 2 );
 --- Course 2 (B101) Beginning Spanish 1, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (855, 2141, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (856, 2141, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (857, 2141, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (858, 2141, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (859, 2141, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (860, 2141, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (861, 2141, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (862, 2141, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (863, 2141, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (864, 2141, 2, 2 ); 
 --- Course 3 (B101) Physics of How Things Work 1 with Lab, (ONLINE), (4 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (855, 1597, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (856, 1597, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (857, 1597, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (858, 1597, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (859, 1597, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (860, 1597, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (861, 1597, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (862, 1597, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (863, 1597, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (864, 1597, 2, 2 );
--(B101L) Lab
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (855, 2659, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (856, 2659, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (857, 2659, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (858, 2659, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (859, 2659, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (860, 2659, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (861, 2659, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (862, 2659, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (863, 2659, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (864, 2659, 2, 1 );
 --- Course 4 (B101) Introduction to Psychology, Days:(T TH), Time:(9:50AM-11:05AM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (855, 1696, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (856, 1696, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (857, 1696, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (858, 1696, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (859, 1696, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (860, 1696, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (861, 1696, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (862, 1696, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (863, 1696, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (864, 1696, 2, 2 );
 --- Course 5 (B101) The Student in the University, Days:(M W), Time:(8:15AM-9:30AM)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (855, 2475, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (856, 2475, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (857, 2475, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (858, 2475, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (859, 2475, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (860, 2475, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (861, 2475, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (862, 2475, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (863, 2475, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (864, 2475, 2, 2 );

-- Junior Spring 2025
--- Course 1 (B102) Composition and Literature, Days:(M W F), Time:(2:05PM-3:20PM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (855, 3361, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (856, 3361, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (857, 3361, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (858, 3361, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (859, 3361, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (860, 3361, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (861, 3361, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (862, 3361, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (863, 3361, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (864, 3361, 2, 2 );
--- Course 2 (B102) Beginning Spanish 2, (ONLINE) (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (855, 3862, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (856, 3862, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (857, 3862, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (858, 3862, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (859, 3862, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (860, 3862, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (861, 3862, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (862, 3862, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (863, 3862, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (864, 3862, 2, 2 );
--- Course 3 (B111) US History to 1865, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (855, 5068, 2, 1 );			
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (856, 5068, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (857, 5068, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (858, 5068, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (859, 5068, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (860, 5068, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (861, 5068, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (862, 5068, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (863, 5068, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (864, 5068, 2, 1 );
--- Course 4 (B101) Experiential Mathematics, (ONLINE), (3 Credits)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (855, 1545, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (856, 1545, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (857, 1545, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (858, 1545, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (859, 1545, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (860, 1545, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (861, 1545, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (862, 1545, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (863, 1545, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (864, 1545, 2, 1 );
--- Course 5 (B105) History of Western Art 1, Days:(T TH), Time:(9:50 AM- 11:05AM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (855, 55, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (856, 55, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (857, 55, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (858, 55, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (859, 55, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (860, 55, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (861, 55, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (862, 55, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (863, 55, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (864, 55, 2, 2 );


-- Junior Fall 2025
--- Course 1 (B140) Public Communication, Days:(M W), Time:(9:50AM-11:05AM)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (855, 6676, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (856, 6676, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (857, 6676, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (858, 6676, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (859, 6676, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (860, 6676, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (861, 6676, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (862, 6676, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (863, 6676, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (864, 6676, 2, 2 );
--- Course 2 (B200) Research Methods in Psychology, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (855, 7762, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (856, 7762, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (857, 7762, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (858, 7762, 2, 1 );	
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (859, 7762, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (860, 7762, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (861, 7762, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (862, 7762, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (863, 7762, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (864, 7762, 2, 2 );
--- Course 3 (B311) Abnormal Psychology, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (855, 13531, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (856, 13531, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (857, 13531, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (858, 13531, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (859, 13531, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (860, 13531, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (861, 13531, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (862, 13531, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (863, 13531, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (864, 13531, 2, 2 );
--- Course 4 (B321) Life Span Developmental Psyc, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (855, 14486, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (856, 14486, 2, 1 );		
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (857, 14486, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (858, 14486, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (859, 14486, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (860, 14486, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (861, 14486, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (862, 14486, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (863, 14486, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (864, 14482, 2, 1 );
--- Course 5 (B100) Workshop for Non-Majors, Days:(T TH), Time:(2:30PM-4:45PM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (855, 18, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (856, 18, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (857, 18, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (858, 18, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (859, 18, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (860, 18, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (861, 18, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (862, 18, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (863, 18, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (864, 18, 2, 1 );

-- Spring 2026
--- Course 1 (B202) Psychological Statistics, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (855, 8819, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (856, 8819, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (857, 8819, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (858, 8819, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (859, 8819, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (860, 8819, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (861, 8819, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (862, 8819, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (863, 8819, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (864, 8819, 2, 1 );
--- Course 2 (B341) Personlity Theory, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (855, 15881, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (856, 15881, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (857, 15881, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (858, 15881, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (859, 15881, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (860, 15881, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (861, 15881, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (862, 15881, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (863, 15881, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (864, 15881, 2, 2 );
--- Course 3 (B204) Applied Psychology, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (855, 9581, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (856, 9581, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (857, 9581, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (858, 9581, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (859, 9581, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (860, 9581, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (861, 9581, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (862, 9581, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (863, 9581, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (864, 9581, 2, 1 );
--- Course 4 (B170) Fundamentals of Acting, Days:( M W F), Time:(8:30AM-9:20AM)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (855, 7471, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (856, 7471, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (857, 7471, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (858, 7471, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (859, 7471, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (860, 7471, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (861, 7471, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (862, 7471, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (863, 7471, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (864, 7471, 2, 2 );
--- Course 5 (B380) Cultural Psychology, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (855, 17450, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (856, 17450, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (857, 17450, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (858, 17450, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (859, 17450, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (860, 17450, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (861, 17450, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (862, 17450, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (863, 17450, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (864, 17450, 2, 1 );

--- Fall 2026
--- Course 1 (B302) Learning and Memory, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (855, 12909, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (856, 12909, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (857, 12909, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (858, 12909, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (859, 12909, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (860, 12909, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (861, 12909, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (862, 12909, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (863, 12909, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (864, 12909, 1, 2 );
--- Course 2 (B214) Human Sexual Behavior
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (855, 9600, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (856, 9600, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (857, 9600, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (858, 9600, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (859, 9600, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (860, 9600, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (861, 9600, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (862, 9600, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (863, 9600, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (864, 9600, 1, 2 );
--- Course 3 (B200) Intro to Physical Geography, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (855, 7709, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (856, 7709, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (857, 7709, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (858, 7709, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (859, 7709, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (860, 7709, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (861, 7709, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (862, 7709, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (863, 7709, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (864, 7709, 1, 1 );
--- Course 4 (B110) Formal Logical Deduction Info, (ONLINE),  (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (855, 4712, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (856, 4712, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (857, 4712, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (858, 4712, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (859, 4712, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (860, 4712, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (861, 4712, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (862, 4712, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (863, 4712, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (864, 4712, 1, 2 );
--- Course 5 (B211) Contemporary Moral Issues, Days:( M W), Time: (8:50AM-11:05AM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (855, 9065, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (856, 9065, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (857, 9065, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (858, 9065, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (859, 9065, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (860, 9065, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (861, 9065, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (862, 9065, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (863, 9065, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (864, 9065, 1, 2 );

/* =====================================
	PSYC Senior (Fall 2026) Inserts
===================================== */
-- Fall 2023
--- Course 1 (B101) Composistion and Rhetoric, Days: (M W F), Time: (9:00-9:50AM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (865, 1087, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (866, 1087, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (867, 1087, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (868, 1087, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (869, 1087, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (870, 1087, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (871, 1087, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (872, 1087, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (873, 1087, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (874, 1087, 2, 1 );
 --- Course 2 (B101) Beginning Spanish 1, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (865, 2123, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (866, 2123, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (867, 2123, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (868, 2123, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (869, 2123, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (870, 2123, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (871, 2123, 2, 1 );--
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (872, 2123, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (873, 2123, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (874, 2123, 2, 1 ); 
 --- Course 3 (B101) Physics of How Things Work 1 with Lab, (ONLINE), (4 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (865, 1596, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (866, 1596, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (867, 1596, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (868, 1596, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (869, 1596, 2, 2 );--
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (870, 1596, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (871, 1596, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (872, 1596, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (873, 1596, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (874, 1596, 2, 2 );
--(B101L) Lab
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (865, 2658, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (866, 2658, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (867, 2658, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (868, 2658, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (869, 2658, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (870, 2658, 2, 1 );--
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (871, 2658, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (872, 2658, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (873, 2658, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (874, 2658, 2, 1 );
 --- Course 4 (B101) Introduction to Psychology, Days:(T TH), Time:(6:00PM-7:15PM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (865, 1688, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (866, 1688, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (867, 1688, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (868, 1688, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (869, 1688, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (870, 1688, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (871, 1688, 2, 1 );--
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (872, 1688, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (873, 1688, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (874, 1688, 2, 2 );
 --- Course 5 (B101) The Student in the University, Days:(T TH), Time:(8:00AM-9:15AM)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (865, 2439, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (866, 2439, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (867, 2439, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (868, 2439, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (869, 2439, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (870, 2439, 2, 1 );--
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (871, 2439, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (872, 2439, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (873, 2439, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (874, 2439, 2, 1 );

-- Senior Spring 2024
--- Course 1 (B102) Composition and Literature, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (865, 3328, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (866, 3328, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (867, 3328, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (868, 3328, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (869, 3328, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (870, 3328, 2, 1 );--
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (871, 3328, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (872, 3328, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (873, 3328, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (874, 3328, 2, 1 );
--- Course 2 (B102) Beginning Spanish 2, (ONLINE) (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (865, 3844, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (866, 3844, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (867, 3844, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (868, 3844, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (869, 3844, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (870, 3844, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (871, 3844, 2, 2 ); --
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (872, 3844, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (873, 3844, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (874, 3844, 2, 1 );
--- Course 3 (B301) Womens History, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (865, 6130, 2, 1 );			
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (866, 6130, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (867, 6130, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (868, 6130, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (869, 6130, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (870, 6130, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (871, 6130, 2, 1 ); --
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (872, 6130, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (873, 6130, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (874, 6130, 2, 2 );
--- Course 4 (B101) Experiential Mathematics, (ONLINE), (3 Credits)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (865, 1542, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (866, 1542, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (867, 1542, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (868, 1542, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (869, 1542, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (870, 1542, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (871, 1542, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (872, 1542, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (873, 1542, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (874, 1542, 2, 1 );
--- Course 5 (B105) History of Western Art 1, Days:(T TH), Time:(9:50 AM- 11:05AM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (865, 4175, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (866, 4175, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (867, 4175, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (868, 4175, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (869, 4175, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (870, 4175, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (871, 4175, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (872, 4175, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (873, 4175, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (874, 4175, 2, 2 );

-- Senior Fall 2024
--- Course 1 (B140) Public Communication, Days:(M W), Time:(9:50AM-11:05AM)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (865, 6665, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (866, 6665, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (867, 6665, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (868, 6665, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (869, 6665, 2, 2 ); -- Section Done
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (870, 6665, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (871, 6665, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (872, 6665, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (873, 6665, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (874, 6665, 2, 1 );
--- Course 2 (B200) Research Methods in Psychology, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (865, 7759, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (866, 7759, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (867, 7759, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (868, 7759, 2, 2 );	
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (869, 7759, 2, 2 ); -- 
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (870, 7759, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (871, 7759, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (872, 7759, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (873, 7759, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (874, 7759, 2, 1 );
--- Course 3 (B311) Abnormal Psychology, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (865, 13527, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (866, 13527, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (867, 13527, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (868, 13527, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (869, 13527, 2, 2 );-- 
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (870, 13527, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (871, 13527, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (872, 13527, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (873, 13527, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (874, 13527, 2, 2 );
--- Course 4 (B321) Life Span Developmental Psyc, Days:(M W), Time:(11:15AM-12:30PM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (865, 14480, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (866, 14480, 2, 1 );		
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (867, 14480, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (868, 14480, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (869, 14480, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (870, 14480, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (871, 14480, 2, 1 );-- 
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (872, 14480, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (873, 14480, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (874, 14480, 2, 2 );
--- Course 5 (B100) Workshop for Non-Majors, Days:(T TH), Time:(2:05PM-4:20PM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (865, 14, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (866, 14, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (867, 14, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (868, 14, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (869, 14, 2, 2 ); -- 
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (870, 14, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (871, 14, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (872, 14, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (873, 14, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (874, 14, 2, 1 );

-- Spring 2025
--- Course 1 (B202) Psychological Statistics, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (865, 8818, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (866, 8818, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (867, 8818, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (868, 8818, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (869, 8818, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (870, 8818, 2, 2 ); --
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (871, 8818, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (872, 8818, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (873, 8818, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (874, 8818, 2, 2 );
--- Course 2 (B341) Personlity Theory, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (865, 15879, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (866, 15879, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (867, 15879, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (868, 15879, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (869, 15879, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (870, 15879, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (871, 15879, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (872, 15879, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (873, 15879, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (874, 15879, 2, 1 );
--- Course 3 (B230) Human Sexual Behavior, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (865, 9616, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (866, 9616, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (867, 9616, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (868, 9616, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (869, 9616, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (870, 9616, 2, 2 ); 
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (871, 9616, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (872, 9616, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (873, 9616, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (874, 9616, 2, 2 );
--- Course 4 (B170) Fundamentals of Acting, Days:( M W F), Time:(8:30AM-9:20AM)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (865, 7467, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (866, 7467, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (867, 7467, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (868, 7467, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (869, 7467, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (870, 7467, 2, 2 ); --- section done
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (871, 7467, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (872, 7467, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (873, 7467, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (874, 7467, 2, 1 );
--- Course 5 (B380) Cultural Psychology, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (865, 17449, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (866, 17449, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (867, 17449, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (868, 17449, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (869, 17449, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (870, 17449, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (871, 17449, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (872, 17449, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (873, 17449, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (874, 17449, 2, 1 );


--- Fall 2025
--- Course 1 (B302) Learning and Memory, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (865, 12905, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (866, 12905, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (867, 12905, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (868, 12905, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (869, 12905, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (870, 12905, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (871, 12905, 2, 1 ); --
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (872, 12905, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (873, 12905, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (874, 12905, 2, 1 );
--- Course 2 (B214) Human Sexual Behavior
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (865, 9599, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (866, 9599, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (867, 9599, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (868, 9599, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (869, 9599, 2, 1 );-- 
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (870, 9599, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (871, 9599, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (872, 9599, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (873, 9599, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (874, 9599, 2, 2 );
--- Course 3 (B200) Intro to Physical Geography, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (865, 7708, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (866, 7708, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (867, 7708, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (868, 7708, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (869, 7708, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (870, 7708, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (871, 7708, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (872, 7708, 2, 2 ); --
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (873, 7708, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (874, 7708, 2, 2 );
--- Course 4 (B104) Computer Programming Techniques,  (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (865, 4014, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (866, 4014, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (867, 4014, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (868, 4014, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (869, 4014, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (870, 4014, 2, 2 ); -- 
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (871, 4014, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (872, 4014, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (873, 4014, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (874, 4014, 2, 1 );
--- Course 5 (B211) Digital Logic Design, Days:(T TH), Time:(12:40PM-1:55PM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (865, 9386, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (866, 9386, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (867, 9386, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (868, 9386, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (869, 9386, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (870, 9386, 2, 1 ); -- 
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (871, 9386, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (872, 9386, 2, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (873, 9386, 2, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (874, 9386, 2, 1 );
--Spring 2026
--- Course 1 (B361) Biological Psychology, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (865, 16869, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (866, 16869, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (867, 16869, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (868, 16869, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (869, 16869, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (870, 16869, 1, 2 ); 
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (871, 16869, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (872, 16869, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (873, 16869, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (874, 16869, 1, 2 );
--- Course 2 (B409) Positive Psychology, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (865, 18707, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (866, 18707, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (867, 18707, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (868, 18707, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (869, 18707, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (870, 18707, 1, 2 ); 
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (871, 18707, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (872, 18707, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (873, 18707, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (874, 18707, 1, 1 );
--- Course 3 (B221) Microeconomics, Days:(M W F), Time:(8:30AM-9:20AM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (865, 9927, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (866, 9927, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (867, 9927, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (868, 9927, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (869, 9927, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (870, 9927, 1, 1 ); 
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (871, 9927, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (872, 9927, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (873, 9927, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (874, 9927, 1, 2 );
--- Course 4 (B110) Introduction to Music, (ONLINE) (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (865, 4661, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (866, 4661, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (867, 4661, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (868, 4661, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (869, 4661, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (870, 4661, 1, 2 ); 
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (871, 4661, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (872, 4661, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (873, 4661, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (874, 4661, 1, 1 );
--- Course 5 (B341) Personality Theory, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (865, 15881, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (866, 15881, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (867, 15881, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (868, 15881, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (869, 15881, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (870, 15881, 1, 1 ); 
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (871, 15881, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (872, 15881, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (873, 15881, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (874, 15881, 1, 1 );

-- Fall 2026
--- Course 1 (B494) Advanced Research Methods Psyc, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (865, 22186, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (866, 22186, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (867, 22186, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (868, 22186, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (869, 22186, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (870, 22186, 1, 1 ); 
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (871, 22186, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (872, 22186, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (873, 22186, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (874, 22186, 1, 1 );
--- Course 2 (B413) Trauma and Recovery, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (865, 22186, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (866, 22186, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (867, 22186, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (868, 22186, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (869, 22186, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (870, 22186, 1, 1 ); 
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (871, 22186, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (872, 22186, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (873, 22186, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (874, 22186, 1, 2 );
--- Course 3 (B324) Food and Culture, Days: (T TH), Time: (3:30PM-4:45PM), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (865, 14752, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (866, 14752, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (867, 14752, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (868, 14752, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (869, 14752, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (870, 14752, 1, 2 ); 
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (871, 14752, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (872, 14752, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (873, 14752, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (874, 14752, 1, 1 );
--- Course 4 (B101) Basic Health, (ONLINE), (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (865, 1824, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (866, 1824, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (867, 1824, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (868, 1824, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (869, 1824, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (870, 1824, 1, 2 ); 
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (871, 1824, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (872, 1824, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (873, 1824, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (874, 1824, 1, 1 );
--- Course 5 (Nutrition), ONLINE, (3 Credit Hours)
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (865, 10948, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (866, 10948, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (867, 10948, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (868, 10948, 1, 1 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (869, 10948, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (870, 10948, 1, 1 ); 
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (871, 10948, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (872, 10948, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (873, 10948, 1, 2 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID, GradeID) VALUES (874, 10948, 1, 1 );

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