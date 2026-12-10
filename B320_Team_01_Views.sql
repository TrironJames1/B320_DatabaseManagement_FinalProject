/*
	Developer:  Dessaure, Terrance & James, Triron
	Course:     B320
	Assignment: Final Project - Views

	Run FinalProject_Fixed.sql first (it creates and fills the tables).
	This script can be run as many times as needed: every view and
	function is dropped at the top before it is created again.
*/

SET NOCOUNT ON;
GO

/* ==================================================================
		0. DROP STATEMENTS
===================================================================== */
-- Required views
DROP VIEW IF EXISTS v1_Completion_Report;
DROP VIEW IF EXISTS v2a_Student_Progress_Report_GoodStanding;
DROP VIEW IF EXISTS v2b_Student_Progress_Report_AcademicProbation;
DROP VIEW IF EXISTS v3_Student_GPA_Report;
DROP VIEW IF EXISTS v4_Student_Academic_Probation_Report;
DROP VIEW IF EXISTS v5_Student_Repeating_Courses_Report;
DROP VIEW IF EXISTS v6_Course_Completion_Report;
DROP VIEW IF EXISTS v7_Course_GPA_Bottom_Report;
DROP VIEW IF EXISTS v8_Classroom_Usage_Report;
DROP VIEW IF EXISTS v9a_Instructor_Teaching_Load_Classes_Report;
DROP VIEW IF EXISTS v9b_Instructor_Teaching_Load_Students_Report;
DROP VIEW IF EXISTS v10_Name_Change_Report;
-- Supporting views
DROP VIEW IF EXISTS vw_EnrollmentDetails;
DROP VIEW IF EXISTS vw_CurrentStudents;
DROP VIEW IF EXISTS vw_SemesterGPA;
DROP VIEW IF EXISTS vw_RecentTerms;

-- Supporting functions
DROP FUNCTION IF EXISTS dbo.fn_StudentGPA;
DROP FUNCTION IF EXISTS dbo.fn_StudentGPAThroughDate;
DROP FUNCTION IF EXISTS dbo.fn_DeptCourseResults;
GO


/* ==================================================================
		1. SUPPORTING VIEWS
		A view is a saved SELECT that works like a table.
		It stores no data; it reads the real tables every time.
===================================================================== */

-- Every enrollment with the student, course, term, status, and grade.
-- Writes the joins once so every view below can skip them.
CREATE VIEW vw_EnrollmentDetails AS
SELECT
    e.EnrollmentID,
    p.PersonalID,
    p.FirstName,
    p.LastName,
    p.Major,
    p.ClassificationID,
    cl.StudentClassificationDescription AS Classification,
    t.TermID,
    t.Description                       AS Term,
    t.StartDate,
    co.CourseOfferingID,
    c.CourseSubject,
    c.CourseNum,
    c.CourseSubject + ' ' + c.CourseNum AS Course,
    c.CourseTitle,
    c.CreditMin                         AS Credits,
    e.EnrollmentStatusID,
    es.StatusDescription                AS Status,
    g.LetterGrade,
    g.GradePoints
FROM Enrollments AS e
INNER JOIN Persons AS p             ON p.PersonalID = e.PersonalID
LEFT JOIN Classifications AS cl     ON cl.ClassificationID = p.ClassificationID   -- LEFT: professors have no classification
INNER JOIN CourseOfferings AS co    ON co.CourseOfferingID = e.CourseOfferingID
INNER JOIN Courses AS c             ON c.CourseID = co.CourseID
INNER JOIN StudentTerms AS t        ON t.TermID = co.TermID
INNER JOIN EnrollmentStatuses AS es ON es.EnrollmentStatusID = e.EnrollmentStatusID
LEFT JOIN Grades AS g               ON g.GradeID = e.GradeID;                     -- LEFT: Enrolled classes have no grade yet
GO

-- Students who are currently at USCB:
-- not professors, not alumni, not transferred (4), not expelled (5).
CREATE VIEW vw_CurrentStudents AS
SELECT
    p.PersonalID,
    p.FirstName,
    p.LastName,
    p.Major,
    p.ClassificationID,
    cl.StudentClassificationDescription AS Classification
FROM Persons AS p
INNER JOIN Classifications AS cl
    ON cl.ClassificationID = p.ClassificationID
WHERE p.ProfessorID IS NULL
    AND cl.StudentClassificationDescription <> 'Alumni'
    AND p.PersonalID NOT IN (
        SELECT PersonalID
        FROM StudentStandings
        WHERE StandingID IN (4, 5)          -- 4 = Transferred, 5 = Expelled
    );
GO

-- Each student's GPA for each semester (completed classes only, weighted by credits).
CREATE VIEW vw_SemesterGPA AS
SELECT
    PersonalID,
    TermID,
    Term,
    StartDate,
    CAST(SUM(GradePoints * Credits) / NULLIF(SUM(Credits), 0) AS DECIMAL(3,2)) AS SemesterGPA
FROM vw_EnrollmentDetails
WHERE EnrollmentStatusID = 2                -- Completed
GROUP BY PersonalID, TermID, Term, StartDate;
GO

-- The terms in the past 3 academic years, plus the current one.
-- An academic year starts August 1. The start date is worked out from today's
-- date, so the view stays correct as time passes.
CREATE VIEW vw_RecentTerms AS
SELECT TermID, Description, StartDate
FROM StudentTerms
WHERE StartDate >= DATEFROMPARTS(
                       YEAR(GETDATE())
                       - CASE WHEN MONTH(GETDATE()) < 8 THEN 1 ELSE 0 END   -- start year of the current academic year
                       - 3,                                                 -- go back 3 academic years
                       8, 1)
    AND StartDate <= GETDATE();             -- no future terms
GO


/* ==================================================================
		2. SUPPORTING FUNCTIONS
===================================================================== */

-- A student's overall GPA from completed classes, weighted by credits.
CREATE FUNCTION dbo.fn_StudentGPA (@PersonalID INT)
RETURNS DECIMAL(3,2)
AS
BEGIN
    RETURN (
        SELECT CAST(SUM(GradePoints * Credits) / NULLIF(SUM(Credits), 0) AS DECIMAL(3,2))
        FROM vw_EnrollmentDetails
        WHERE PersonalID = @PersonalID
            AND EnrollmentStatusID = 2      -- Completed
    );
END;
GO

-- Acts very similar to the other GPA function however it calculates the GPA
-- of the completed courses that started on or before @AsOfDate
CREATE FUNCTION dbo.fn_StudentGPAThroughDate (@PersonalID INT, @AsOfDate DATE)
RETURNS DECIMAL(3,2)
AS
BEGIN
    RETURN (
        SELECT CAST(SUM(GradePoints * Credits) / NULLIF(SUM(Credits), 0) AS DECIMAL(3,2))
        FROM vw_EnrollmentDetails
        WHERE PersonalID = @PersonalID
            AND EnrollmentStatusID = 2
            AND StartDate <= @AsOfDate      -- Accounts for Course Start date being before or on @AsOfDate
    );
END;
GO

-- For one semester: every CS & Math department course, with the number and
-- percentage of CSCI/ISAT students who did / did not finish with a C or better.
CREATE FUNCTION dbo.fn_DeptCourseResults (@Semester VARCHAR(50))
RETURNS TABLE
AS
RETURN (
    WITH CSEnrollments AS (              -- finished classes for CSCI and ISAT students
        SELECT EnrollmentID, CourseOfferingID, GradePoints
        FROM vw_EnrollmentDetails
        WHERE Major IN ('CSCI', 'ISAT')
            AND EnrollmentStatusID IN (2, 3)   -- 2 = Completed, 3 = Dropped
    )
    SELECT
        t.Description                       AS Semester,
        c.CourseSubject + ' ' + c.CourseNum AS Course,
        c.CourseTitle,
        COUNT(cs.EnrollmentID)              AS CSStudents,

        SUM(CASE WHEN cs.GradePoints >= 2.00 THEN 1 ELSE 0 END) AS PassedCOrBetter,
        CAST(100.0 * SUM(CASE WHEN cs.GradePoints >= 2.00 THEN 1 ELSE 0 END)
             / NULLIF(COUNT(cs.EnrollmentID), 0) AS DECIMAL(5,1))          AS PctPassed,

        SUM(CASE WHEN cs.EnrollmentID IS NOT NULL
                  AND (cs.GradePoints < 2.00 OR cs.GradePoints IS NULL)
                 THEN 1 ELSE 0 END)                                        AS NotPassed,
        CAST(100.0 * SUM(CASE WHEN cs.EnrollmentID IS NOT NULL
                               AND (cs.GradePoints < 2.00 OR cs.GradePoints IS NULL)
                              THEN 1 ELSE 0 END)
             / NULLIF(COUNT(cs.EnrollmentID), 0) AS DECIMAL(5,1))          AS PctNotPassed
    FROM CourseOfferings AS co
    INNER JOIN Courses AS c      ON c.CourseID = co.CourseID
    INNER JOIN StudentTerms AS t ON t.TermID = co.TermID
    LEFT JOIN CSEnrollments AS cs                   -- LEFT: keep courses with no CS students
        ON cs.CourseOfferingID = co.CourseOfferingID
    WHERE c.CourseSubject IN ('CSCI', 'ISAT', 'MATH', 'STAT')   -- Dept. of Computer Science & Mathematics
        AND t.Description = @Semester
    GROUP BY t.Description, c.CourseSubject, c.CourseNum, c.CourseTitle
);
GO


/* ==================================================================
		3. REQUIRED VIEWS
===================================================================== */

/* ------------------------------------------------------------------
   v1_Completion_Report
   At the beginning of each academic year, Dr. Canada must report the
   current number of Computer Science students and alumni by student
   classification and major (1st year CSCI, ..., alumni CSCI, 1st year ISAT, ...).
   Transferred and expelled students are not counted.
------------------------------------------------------------------ */
CREATE VIEW v1_Completion_Report AS
SELECT
    p.Major,
    cl.StudentClassificationDescription AS Classification,
    COUNT(*)                            AS NumberOfStudents
FROM Persons AS p
INNER JOIN Classifications AS cl
    ON cl.ClassificationID = p.ClassificationID
WHERE p.ProfessorID IS NULL
    AND p.Major IN ('CSCI', 'ISAT')
    AND p.PersonalID NOT IN (
        SELECT PersonalID
        FROM StudentStandings
        WHERE StandingID IN (4, 5)          -- 4 = Transferred, 5 = Expelled
    )
GROUP BY p.Major, cl.ClassificationID, cl.StudentClassificationDescription;
GO


/* ------------------------------------------------------------------
   v2a_Student_Progress_Report_GoodStanding
   Each semester, the number of current Computer Science students with a
   SEMESTER GPA of 2.0 or better, by classification and major.
   The view holds every semester; pick one with WHERE Semester = '...'.
------------------------------------------------------------------ */
CREATE VIEW v2a_Student_Progress_Report_GoodStanding AS
SELECT
    g.Term          AS Semester,
    cs.Major,
    cs.Classification,
    COUNT(*)        AS NumberOfStudents
FROM vw_SemesterGPA AS g
INNER JOIN vw_CurrentStudents AS cs
    ON cs.PersonalID = g.PersonalID
WHERE cs.Major IN ('CSCI', 'ISAT')
    AND g.SemesterGPA >= 2.00
GROUP BY g.Term, cs.Major, cs.Classification;
GO


/* ------------------------------------------------------------------
   v2b_Student_Progress_Report_AcademicProbation
   Each semester, the number of current Computer Science students with a
   SEMESTER GPA less than 2.0, by classification and major.
   The view holds every semester; pick one with WHERE Semester = '...'.
------------------------------------------------------------------ */
CREATE VIEW v2b_Student_Progress_Report_AcademicProbation AS
SELECT
    g.Term          AS Semester,
    cs.Major,
    cs.Classification,
    COUNT(*)        AS NumberOfStudents
FROM vw_SemesterGPA AS g
INNER JOIN vw_CurrentStudents AS cs
    ON cs.PersonalID = g.PersonalID
WHERE cs.Major IN ('CSCI', 'ISAT')
    AND g.SemesterGPA < 2.00
GROUP BY g.Term, cs.Major, cs.Classification;
GO


/* ------------------------------------------------------------------
   v3_Student_GPA_Report
   The number of current Computer Science students by OVERALL GPA range,
   by classification and major. Alumni are not included.
   Students with no completed classes yet (no GPA) are not counted.
------------------------------------------------------------------ */
CREATE VIEW v3_Student_GPA_Report AS
SELECT
    Major,
    Classification,
    GPARange,
    COUNT(*) AS StudentCount
FROM (
    SELECT
        s.Major,
        s.Classification,
        CASE
            WHEN s.GPA >= 3.7 THEN 'A'
            WHEN s.GPA >= 3.3 THEN 'B+'
            WHEN s.GPA >= 3.0 THEN 'B'          --- Assigns Classificiations for students with particular GPAs
            WHEN s.GPA >= 2.7 THEN 'C+'
            WHEN s.GPA >= 2.0 THEN 'C'
            ELSE 'Below C'
        END AS GPARange
    FROM (
        SELECT cs.Major, cs.Classification, dbo.fn_StudentGPA(cs.PersonalID) AS GPA
        FROM vw_CurrentStudents AS cs            -- current students only (no alumni)
        WHERE cs.Major IN ('CSCI', 'ISAT')
    ) AS s
    WHERE s.GPA IS NOT NULL                      -- Dont count the values that are null
) AS r
GROUP BY Major, Classification, GPARange;
GO


/* ------------------------------------------------------------------
   v4_Student_Academic_Probation_Report
   Each semester, the CSCI / ISAT / MATH students who went on academic
   probation that semester (their GPA fell below 2.0 at the end of the
   prior semester). Shows name, major, classification, the semester GPA
   that put them on probation, and their overall GPA at that time.
   The view holds every semester; pick one with WHERE Semester = '...'.
------------------------------------------------------------------ */
CREATE VIEW v4_Student_Academic_Probation_Report AS
WITH StudentSemesters AS (       -- every semester each department student attended
    SELECT DISTINCT PersonalID, TermID, Term, StartDate
    FROM vw_EnrollmentDetails
    WHERE Major IN ('CSCI', 'ISAT', 'MATH')
),
WithNextSemester AS (            -- LEAD looks ahead to the student's next semester
    SELECT *,
           LEAD(Term) OVER (PARTITION BY PersonalID ORDER BY StartDate) AS NextTerm
    FROM StudentSemesters
)
SELECT
    w.NextTerm                          AS Semester,          -- the semester they are on probation
    p.FirstName + ' ' + p.LastName      AS StudentName,
    p.Major,
    cl.StudentClassificationDescription AS Classification,
    w.Term                              AS LowGPASemester,    -- the semester that caused it
    g.SemesterGPA,
    dbo.fn_StudentGPAThroughDate(p.PersonalID, w.StartDate) AS OverallGPA
FROM WithNextSemester AS w
INNER JOIN vw_SemesterGPA AS g
    ON g.PersonalID = w.PersonalID
    AND g.TermID = w.TermID
INNER JOIN Persons AS p
    ON p.PersonalID = w.PersonalID
LEFT JOIN Classifications AS cl
    ON cl.ClassificationID = p.ClassificationID
WHERE g.SemesterGPA < 2.00
    AND w.NextTerm IS NOT NULL;          -- they came back the next semester
GO


/* ------------------------------------------------------------------
   v5_Student_Repeating_Courses_Report
   CSCI / ISAT / MATH students who have repeated or are currently
   repeating a course: the course, the first and final semesters, and
   both grades. If they are retaking it now, the final grade shows 'In progress'.
------------------------------------------------------------------ */
CREATE VIEW v5_Student_Repeating_Courses_Report AS
WITH Attempts AS (
    SELECT PersonalID, FirstName, LastName, Course, CourseTitle,
           Term, StartDate, EnrollmentStatusID, LetterGrade,
           ROW_NUMBER() OVER (PARTITION BY PersonalID, Course ORDER BY StartDate) AS AttemptNo,    ---- Row number assigns unique ints to each row
           COUNT(*)     OVER (PARTITION BY PersonalID, Course)                    AS Attempts      --- Partition by divides result sets into smaller groups
    FROM vw_EnrollmentDetails
    WHERE EnrollmentStatusID <> 3            -- ignores the courses that were drops
        AND Major IN ('CSCI', 'ISAT', 'MATH')
)
SELECT f.PersonalID,
       f.FirstName + ' ' + f.LastName AS FullName,
       f.Course, f.CourseTitle, f.Attempts,
       f.Term        AS InitialTerm,
       f.LetterGrade AS InitialGrade,
       l.Term        AS FinalTerm,
       CASE WHEN l.EnrollmentStatusID = 2 THEN l.LetterGrade
            ELSE 'In progress' END AS FinalGrade
FROM Attempts AS f
INNER JOIN Attempts AS l
        ON l.PersonalID = f.PersonalID
       AND l.Course = f.Course
       AND l.AttemptNo = l.Attempts          -- l = last attempt
WHERE f.AttemptNo = 1 AND f.Attempts > 1;    -- f = first attempt
GO


/* ------------------------------------------------------------------
   v6_Course_Completion_Report
   Each semester, every class offered by the Department of Computer
   Science and Mathematics, with the number and percentage of CS students
   who did / did not finish with a C or better.
   The view holds every semester; pick one with WHERE Semester = '...'.
------------------------------------------------------------------ */
CREATE VIEW v6_Course_Completion_Report AS
SELECT r.*
FROM StudentTerms AS t
CROSS APPLY dbo.fn_DeptCourseResults(t.Description) AS r;   -- runs the function for each semester
GO


/* ------------------------------------------------------------------
   v7_Course_GPA_Bottom_Report
   The 5 Department of Computer Science classes (CSCI and ISAT) where
   students historically received the lowest grades, with the average
   grade points earned in each (the class's average GPA).
------------------------------------------------------------------ */
CREATE VIEW v7_Course_GPA_Bottom_Report AS
SELECT TOP 5                                 -- TOP lets a view use ORDER BY
    Course,
    CourseTitle,
    COUNT(*)                                 AS GradesEarned,
    CAST(AVG(GradePoints) AS DECIMAL(3,2))   AS AverageGPA
FROM vw_EnrollmentDetails
WHERE CourseSubject IN ('CSCI', 'ISAT')
    AND EnrollmentStatusID = 2               -- Completed (has a grade)
GROUP BY Course, CourseTitle
ORDER BY AVG(GradePoints) ASC;               -- lowest averages first
GO

/* ------------------------------------------------------------------
   v8_Classroom_Usage_Report
   For each classroom, the number of classes taught in it by semester
   for the past 3 academic years. Rooms with no classes show 0, not NULL.
   Online / unassigned locations (no room number) are left out.
------------------------------------------------------------------ */
CREATE VIEW v8_Classroom_Usage_Report AS
WITH ClassCounts AS (            -- classes per room per term
    SELECT LocationID, TermID, COUNT(*) AS Classes
    FROM CourseOfferings
    WHERE MeetingTypeDesc = 'Class'         -- exams are not classes
    GROUP BY LocationID, TermID
)
SELECT
    l.CollegeDescription        AS Campus,
    l.BuildingDescription       AS Building,
    l.RoomNum                   AS Room,
    t.Description               AS Semester,
    ISNULL(cc.Classes, 0)       AS ClassesTaught             -- 0 instead of NULL
FROM Locations AS l
CROSS JOIN vw_RecentTerms AS t                               -- every room paired with every recent term
LEFT JOIN ClassCounts AS cc
    ON cc.LocationID = l.LocationID
    AND cc.TermID = t.TermID
WHERE l.RoomNum IS NOT NULL;
GO


/* ------------------------------------------------------------------
   v9a_Instructor_Teaching_Load_Classes_Report
------------------------------------------------------------------ */

CREATE VIEW v9a_Instructor_Teaching_Load_Classes_Report AS
WITH DeptClasses AS
(
SELECT oi.ProfessorID, co.CourseOfferingID, co.TermID
FROM OfferingInstructors AS oi
INNER JOIN CourseOfferings AS co ON co.CourseOfferingID = oi.CourseOfferingID
INNER JOIN Courses AS c ON c.CourseID = co.CourseID
WHERE c.CourseSubject IN ('CSCI', 'ISAT', 'MATH')
    AND co.MeetingTypeDesc = 'Class' -- Excludes exams
)
SELECT  (p.FirstName + ' ' + p.LastName) AS InstructorName,
        t.Description AS semester,
        t.StartDate,
        COUNT(d.CourseOfferingID) AS ClassesTaught,
        SUM(COUNT(d.CourseOfferingID)) OVER(PARTITION BY p.ProfessorID) AS
        TotalClasses
FROM Persons AS P
CROSS JOIN vw_RecentTerms AS t -- every instructor that matches with every recent term
LEFT JOIN DeptClasses AS d
    ON d.ProfessorID = p.ProfessorID AND d.TermID = t.TermID
WHERE p.ProfessorID IN (SELECT ProfessorID FROM DeptClasses) -- only instructors who teach the specified subjects 'CSCI, 'ISAT', 'MATH'
GROUP BY p.ProfessorID, p.FirstName, p.LastName, t.Description, t.StartDate;
GO
        


/* ------------------------------------------------------------------
   v9b_Instructor_Teaching_Load_Students_Report
------------------------------------------------------------------ */
CREATE VIEW v9b_Instructor_Teaching_Load_Students_Report AS 
WITH DeptClasses AS 
(
    SELECT oi.ProfessorID, co.CourseOfferingID, co.TermID
    FROM OfferingInstructors AS oi
    INNER JOIN CourseOfferings AS co ON co.CourseOfferingID = oi.CourseOfferingID
    INNER JOIN Courses AS c ON c.CourseID = co.CourseID
    WHERE c.CourseSubject IN ('CSCI', 'ISAT', 'MATH')
        AND co.MeetingTypeDesc = 'Class'
)
SELECT  p.FirstName + ' ' + p.LastName AS InstructorName,
        t.Description AS semester,
        t.StartDate,
        COUNT(DISTINCT s.PersonalID) AS StudentsTaught, -- Counts number of different student the professor taught
        SUM(COUNT(DISTINCT s.PersonalID)) OVER (PARTITION BY p.ProfessorID) AS TotalStudentSemesters 
FROM Persons AS p
CROSS JOIN vw_RecentTerms AS t
LEFT JOIN DeptClasses AS d
    ON d.ProfessorID = p.ProfessorID AND d.TermID = t.TermID
LEFT JOIN vw_EnrollmentDetails AS s
    ON s.CourseOfferingID = d.CourseOfferingID
    AND s.EnrollmentStatusID != 3
WHERE p.ProfessorID IN (SELECT ProfessorID FROM DeptClasses)
GROUP BY p.ProfessorID, p.FirstName, p.LastName, t.Description, t.StartDate;
GO

/* ------------------------------------------------------------------
   v10_Name_Change_Report
------------------------------------------------------------------ */
CREATE VIEW v10_Name_Change_Report AS
SELECT  p.PersonalID,
        p.FirstName + ' ' + p.LastName AS CurrentName,      -- Current Name
        n.PriorFirstName + ' ' + n.PriorLastName AS PriorName, -- Prior Name
        t.Description AS ChangeSemester,
        t.StartDate AS ApproximateChangeDate,
        CASE
        WHEN p.ProfessorID IS NOT NULL AND p.ClassificationID IS NOT NULL THEN 'Both' -- Identifies professors that are also students
        WHEN p.ProfessorID IS NOT NULL THEN 'Professor' -- classifies professors
        ELSE 'Student' END AS Role -- classifies students
FROM NameChanges AS n
INNER JOIN Persons AS p ON p.PersonalID = n.PersonalID
INNER JOIN vw_RecentTerms AS t ON t.TermID = n.ChangeTermID;
GO








/* ==================================================================
		4. TEST EACH VIEW
		Sorting goes here, because a view can't use ORDER BY (except with TOP).
===================================================================== */

-- v1: CS students and alumni by major and classification
SELECT v.*
FROM v1_Completion_Report AS v
INNER JOIN Classifications AS cl ON cl.StudentClassificationDescription = v.Classification   -- only to sort by year
ORDER BY v.Major, cl.ClassificationID;

-- v2a / v2b: semester GPA 2.0+ and below 2.0 (change the semester as needed)
SELECT * 
FROM v2a_Student_Progress_Report_GoodStanding    
WHERE Semester = 'Spring 2026' 
ORDER BY Major, Classification;

SELECT * 
FROM v2b_Student_Progress_Report_AcademicProbation 
WHERE Semester = 'Fall 2025'   
ORDER BY Major, Classification;

-- v3: overall GPA ranges
SELECT *
FROM v3_Student_GPA_Report
ORDER BY Major, Classification,
         CASE GPARange WHEN 'A' THEN 1 WHEN 'B+' THEN 2 WHEN 'B' THEN 3
                       WHEN 'C+' THEN 4 WHEN 'C' THEN 5 ELSE 6 END;

-- v4: students who went on probation (all semesters)
SELECT v.*
FROM v4_Student_Academic_Probation_Report AS v
INNER JOIN StudentTerms AS t ON t.Description = v.Semester    -- only to sort by date
ORDER BY t.StartDate, v.StudentName;

-- v5: repeated courses
SELECT * 
FROM v5_Student_Repeating_Courses_Report 
ORDER BY FullName, Course;

-- v6: course completion (change the semester as needed)
SELECT * 
FROM v6_Course_Completion_Report 
WHERE Semester = 'Spring 2026' ORDER BY Course;

-- v7: bottom 5 CS classes by average GPA
SELECT * 
FROM v7_Course_GPA_Bottom_Report ORDER BY AverageGPA;

-- v8: classroom usage
SELECT v.*
FROM v8_Classroom_Usage_Report AS v
INNER JOIN StudentTerms AS t ON t.Description = v.Semester
ORDER BY v.Building, v.Room, t.StartDate;

-- v9a / v9b: instructor teaching load
--v9a
SELECT*
FROM v9a_Instructor_Teaching_Load_Classes_Report
ORDER BY InstructorName, Semester, StartDate

--v9b
SELECT *
FROM v9b_Instructor_Teaching_Load_Students_Report
ORDER BY InstructorName, Semester, StartDate

-- v10: name changes
SELECT *
FROM v10_Name_Change_Report