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
	--Grade VARCHAR(2) NULL,		-- NULL until the course is completed
	
	
	CONSTRAINT UQ_Enrollments_Person_Course UNIQUE (PersonalID, CourseOfferingID),
    CONSTRAINT FK_Enrollments_PersonalID
		FOREIGN KEY (PersonalID) REFERENCES Persons(PersonalID),
	CONSTRAINT FK_Enrollments_CourseOfferingID
		FOREIGN KEY (CourseOfferingID) REFERENCES CourseOfferings(CourseOfferingID),
	--CONSTRAINT FK_Enrollments_StatusID
	--	FOREIGN KEY (EnrollmentStatusID) REFERENCES EnrollmentStatuses(EnrollmentStatusID)
);
GO


 /*Run this when adding the EnrollmentStatus

ALTER TABLE Enrollments ADD EnrollmentStatusID INT NULL;
GO

ALTER TABLE Enrollments ADD Grade  VARCHAR(2) NULL;
GO

ALTER TABLE Enrollments ALTER COLUMN EnrollmentStatusID INT NOT NULL;

ALTER TABLE Enrollments ADD CONSTRAINT FK_Enrollments_StatusID
    FOREIGN KEY (EnrollmentStatusID) REFERENCES EnrollmentStatuses(EnrollmentStatusID);
GO
*/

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
  --  Grade              VARCHAR(2) NULL,  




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
-------------------- Populate Table: Patients
--SET IDENTITY_INSERT Patients ON

--INSERT INTO Patients(PatientID,LastName,FirstName,SSN,Phone,Email,Address1,Address2,City,State) VALUES (1,'Yurtsev','Meaghan','872-44-5568','678-382-5649','myurtsevf@netvibes.com','9 Kings Pass',NULL,'Duluth','GA');
--INSERT INTO Patients(PatientID,LastName,FirstName,SSN,Phone,Email,Address1,Address2,City,State) VALUES (2,'Rechert','Tristam','821-21-7414','803-304-7744','trechert2@ebay.co.uk','4231 Redwing Avenue',NULL,'Columbia','SC');
--INSERT INTO Patients(PatientID,LastName,FirstName,SSN,Phone,Email,Address1,Address2,City,State) VALUES (3,'Binnion','Marty','750-88-5595','404-347-0967','mbinnioni@rediff.com','55099 Del Mar Road',NULL,'Atlanta','GA');
--INSERT INTO Patients(PatientID,LastName,FirstName,SSN,Phone,Email,Address1,Address2,City,State) VALUES (4,'Lackney','Juliette','691-21-2961','770-472-2495','jlackneyd@buzzfeed.com','7779 Dunning Parkway',NULL,'Atlanta','GA');
--INSERT INTO Patients(PatientID,LastName,FirstName,SSN,Phone,Email,Address1,Address2,City,State) VALUES (5,'McCowen','Tibold','664-50-8193','404-756-7013','tmccowen0@yahoo.com','298 Division Point','Room 1595','Atlanta','GA');
--INSERT INTO Patients(PatientID,LastName,FirstName,SSN,Phone,Email,Address1,Address2,City,State) VALUES (6,'Von Welden','Don','609-11-1794','803-500-4511','dvonwelden1@domainmarket.com','6836 Chive Point',NULL,'Columbia','SC');
--INSERT INTO Patients(PatientID,LastName,FirstName,SSN,Phone,Email,Address1,Address2,City,State) VALUES (7,'Sheppard','Julie','587-69-8180','843-489-7338','jsheppardj@dedecms.com','67708 Quincy Center',NULL,'Charleston','SC');
--INSERT INTO Patients(PatientID,LastName,FirstName,SSN,Phone,Email,Address1,Address2,City,State) VALUES (8,'Slimme','Dilan','537-13-9226','404-193-1670','dslimme6@wufoo.com','46350 West Road',NULL,'Atlanta','GA');
--INSERT INTO Patients(PatientID,LastName,FirstName,SSN,Phone,Email,Address1,Address2,City,State) VALUES (9,'Harroway','Latisha','532-46-8331','706-304-4693','lharroway9@canalblog.com','62249 Glendale Circle',NULL,'Augusta','GA');
--INSERT INTO Patients(PatientID,LastName,FirstName,SSN,Phone,Email,Address1,Address2,City,State) VALUES (10,'Ralph','Melvin','525-33-3273','912-111-4459','mralphg@facebook.com','46 Delaware Parkway',NULL,'Savannah','GA');
--INSERT INTO Patients(PatientID,LastName,FirstName,SSN,Phone,Email,Address1,Address2,City,State) VALUES (11,'Godsafe','Saxe','471-62-1196','770-471-5427','sgodsafe7@statcounter.com','83 Donald Hill',NULL,'Duluth','GA');
--INSERT INTO Patients(PatientID,LastName,FirstName,SSN,Phone,Email,Address1,Address2,City,State) VALUES (12,'Noble','Orazio','468-43-2630','404-321-8008','onoble4@cnbc.com','327 Merchant Pass',NULL,'Atlanta','GA');
--INSERT INTO Patients(PatientID,LastName,FirstName,SSN,Phone,Email,Address1,Address2,City,State) VALUES (13,'Lenahan','Isaak','466-90-1812','770-429-1594','ilenahanb@usgs.gov','691 Arkansas Alley',NULL,'Duluth','GA');
--INSERT INTO Patients(PatientID,LastName,FirstName,SSN,Phone,Email,Address1,Address2,City,State) VALUES (14,'Farrans','Michaelina','446-53-8870','864-422-4618','mfarrans8@accuweather.com','6 Fulton Hill',NULL,'Greenville','SC');
--INSERT INTO Patients(PatientID,LastName,FirstName,SSN,Phone,Email,Address1,Address2,City,State) VALUES (15,'Bromell','Zebadiah','382-04-9405','843-938-8518','zbromell5@cafepress.com','7642 Garrison Crossing',NULL,'Myrtle Beach','SC');
--INSERT INTO Patients(PatientID,LastName,FirstName,SSN,Phone,Email,Address1,Address2,City,State) VALUES (16,'Greensmith','Gerda','330-64-4528','912-580-4678','ggreensmithh@ted.com','2390 Sullivan Street',NULL,'Savannah','GA');
--INSERT INTO Patients(PatientID,LastName,FirstName,SSN,Phone,Email,Address1,Address2,City,State) VALUES (17,'Tarbet','Gard','293-63-9618','404-299-1273','gtarbete@tmall.com','6735 Northwestern Court','Apt 706','Atlanta','GA');
--INSERT INTO Patients(PatientID,LastName,FirstName,SSN,Phone,Email,Address1,Address2,City,State) VALUES (18,'Auty','Daniele','276-02-5173','404-414-4949','dautya@nba.com','65 Texas Street',NULL,'Atlanta','GA');
--INSERT INTO Patients(PatientID,LastName,FirstName,SSN,Phone,Email,Address1,Address2,City,State) VALUES (19,'Cruess','Amie','247-12-7127','404-183-0435','acruessc@blogspot.com','34 Sullivan Terrace',NULL,'Atlanta','GA');
--INSERT INTO Patients(PatientID,LastName,FirstName,SSN,Phone,Email,Address1,Address2,City,State) VALUES (20,'Kliment','Corbett','244-14-2994','912-771-7571','ckliment3@barnesandnoble.com','63369 Monterey Junction',NULL,'Savannah','GA');

--SET IDENTITY_INSERT Patients OFF

-- Populate table: Enrollments (CSCI and PSYC)

SET IDENTITY_INSERT Enrollments ON
/* ================================
-- CSCI Inserts
=================================== */
-- Assuming all incoming students information has been processed however since they arent freshmen they arent enrolled in any courses
-- Also assuming the incoming students have no course enrollmentstatusID due to not being enrolled in courses
-- ALSO assuming EnrollmentStatusID is null 
-- UNDER the assumption that the Grade

-- CSCI Incoming (Fall 2026) Inserts
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID) VALUES (705, NULL, NULL );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID) VALUES (706, NULL, NULL );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID) VALUES (707, NULL, NULL );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID) VALUES (708, NULL, NULL );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID) VALUES (709, NULL, NULL );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID) VALUES (710, NULL, NULL );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID) VALUES (711, NULL, NULL );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID) VALUES (712, NULL, NULL );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID) VALUES (713, NULL, NULL );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID) VALUES (714, NULL, NULL );

-- CSCI Freshman (Fall 2026) Inserts

/* Freshman Enrollment into B101*/
--- Course 1
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (715, 1223, 1, NULL );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (716, 1223, 1, NULL );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (717, 1223, 1, NULL );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (718, 1223, 1, NULL );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (719, 1223, 1, NULL );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (720, 1223, 1, NULL );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (721, 1223, 1, NULL );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (722, 1223, 1, NULL );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (723, 1223, 1, NULL );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (724, 1223, 1, NULL );
 --- Course 2
 --- Course 3
 --- Course 4
 --- possible Course 5
 --- Ensure Credit total is under 18

/* CSCI Sophmore (Fall 2026) Inserts */
--- Course 1
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (725);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (726 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (727 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (728 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (729);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (730 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (731 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (732 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (733);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (734 );
 --- Course 2
 --- Course 3
 --- Course 4
 --- possible Course 5
 --- Ensure Credit total is under 18

/* CSCI Junior (Fall 2026) Inserts */
--- Course 1
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (735);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (736 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (737 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (738 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (739);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (740 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (741 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (742 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (743);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (744 );
 --- Course 2
 --- Course 3
 --- Course 4
 --- possible Course 5
 --- Ensure Credit total is under 18

/* CSCI Senior (Fall 2026) Inserts */
--- Course 1
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (745);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (746 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (747 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (748 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (749);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (750 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (751 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (752 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (753);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (754 );
 --- Course 2
 --- Course 3
 --- Course 4
 --- possible Course 5
 --- Ensure Credit total is under 18

/* CSCI Alumni (Fall 2026) Inserts */
-- Alumni possibly doesn't need to go into the enrollments table unless the purpose is to see enrollment history
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (755);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (756 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (757 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (758 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (759);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (760 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (761 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (762 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (763);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (764 );

/* ================================
-- PSYC Incoming Insert
=================================== */
-- PSYC Incoming (Fall 2026) Inserts
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID) VALUES (705, NULL, NULL );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID) VALUES (706, NULL, NULL );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID) VALUES (707, NULL, NULL );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID) VALUES (708, NULL, NULL );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID) VALUES (709, NULL, NULL );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID) VALUES (710, NULL, NULL );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID) VALUES (711, NULL, NULL );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID) VALUES (712, NULL, NULL );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID) VALUES (713, NULL, NULL );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID) VALUES (714, NULL, NULL );

-- PSYC Freshman (Fall 2026) Inserts

--- Course 1
/* Freshman Enrollment into B101*/
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (825, 1223, 1, NULL );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (826, 1223, 1, NULL );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (827, 1223, 1, NULL );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (828, 1223, 1, NULL );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (829, 1223, 1, NULL );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (830, 1223, 1, NULL );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (831, 1223, 1, NULL );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (832, 1223, 1, NULL );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (833, 1223, 1, NULL );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (834, 1223, 1, NULL );
 --- Course 2
 --- Course 3
 --- Course 4
 --- possible Course 5
 --- Ensure Credit total is under 18

/* PSYC Sophmore (Fall 2026) Inserts */
--- Course 1
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (835);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (836 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (837 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (838 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (839);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (840 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (841 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (842 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (843);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (844 );
 --- Course 2
 --- Course 3
 --- Course 4
 --- possible Course 5
 --- Ensure Credit total is under 18

/* PSYC Junior (Fall 2026) Inserts */
--- Course 1
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (845);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (846 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (847 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (848 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (849);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (850 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (851 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (852 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (853);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (854 );
 --- Course 2
 --- Course 3
 --- Course 4
 --- possible Course 5
 --- Ensure Credit total is under 18

/* PSYC Senior (Fall 2026) Inserts */
--- Course 1
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (855);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (856 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (857 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (858 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (859);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (860 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (861 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (862 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (863);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (864 );
 --- Course 2
 --- Course 3
 --- Course 4
 --- possible Course 5
 --- Ensure Credit total is under 18

/* PSYC Alumni (Fall 2026) Inserts */
-- Alumni possibly doesn't need to go into the enrollments table unless the purpose is to see enrollment history
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (865);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (866 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (867 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (868 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (869);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (870 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (871 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (872 );
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (873);
INSERT INTO Enrollments(PersonalID, CourseOfferingID, EnrollmentStatusID/*, Grade*/) VALUES (874 );


SET IDENTITY_INSERT Enrollments OFF

-- ENGL B101 has a courseID = 13
SELECT DISTINCT CourseSubject
FROM Courses

ORDER BY CourseSubject;
 SELECT * 
 FROM Persons
 WHERE Major = 'PSYC'

  SELECT *
 FROM Classifications

 SELECT *
 FROM CourseOfferings
 WHERE CourseID = '13' AND TermID = 'Fall 2026' AND MeetingTypeDesc = 'Class' AND CourseOfferingID = '1223'

 SELECT *
 FROM Courses
 WHERE CourseSubject = 'ENGL' 

 SELECT *
 FROM EnrollmentStatuses

