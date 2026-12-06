/*
	Developer:  Dessaure, Terrance & James, Triron
	Course:     B320
	Assignment: Final Project - Views, Functions, and Queries

	Run FinalProject_Fixed.sql first (it creates and fills the tables).
	Then run this whole file once to create the views and functions.
	After that, each query can be run on its own.
*/

SET NOCOUNT ON;
GO

/* ==================================================================
		1. VIEWS
		A view is a saved SELECT that works like a table.
		It stores no data; it reads the real tables every time.
===================================================================== */

-- Every enrollment with the student, course, term, status, and grade.
-- Writes the 7 joins once so every query below can skip them.
DROP VIEW IF EXISTS vw_EnrollmentDetails;
GO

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
DROP VIEW IF EXISTS vw_CurrentStudents;
GO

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

/* ==================================================================
		2. FUNCTIONS
		Like views, but they take a parameter.
===================================================================== */

-- A student's GPA from completed classes, weighted by credits.
DROP FUNCTION IF EXISTS dbo.fn_StudentGPA;
GO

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

-- A student's transcript: every class, with any academic standing note for that term.
DROP FUNCTION IF EXISTS dbo.fn_Transcript;
GO

CREATE FUNCTION dbo.fn_Transcript (@PersonalID INT)
RETURNS TABLE
AS
RETURN (
    SELECT
        ed.FirstName,
        ed.LastName,
        ed.Major,
        ed.Term,
        ed.StartDate,
        ed.Course,
        ed.CourseTitle,
        ed.Credits,
        ed.LetterGrade AS Grade,
        ed.Status,
        st.Notes       AS StandingNote
    FROM vw_EnrollmentDetails AS ed
    LEFT JOIN StudentStandings AS st             -- LEFT: most terms have no standing row
        ON st.PersonalID = ed.PersonalID
        AND st.TermID = ed.TermID
    WHERE ed.PersonalID = @PersonalID
);
GO

-- For one semester: every CS & Math department course, with the number and
-- percentage of CSCI/ISAT students who did / did not finish with a C or better.
DROP FUNCTION IF EXISTS dbo.fn_DeptCourseResults;
GO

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


-- Acts very similar to the other GPA function however it calculates the GPA
-- of the completed courses that started on or before @AsOfDate
DROP FUNCTION IF EXISTS dbo.fn_StudentGPAThroughDate;
GO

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
/* ==================================================================
		3. QUERIES
===================================================================== */

/* ------------------------------------------------------------------
   QUERY 1: STUDENT TRANSCRIPT
   The Registrar's office has to generate student transcripts.
   The view holds every student's transcript; pick a student with WHERE.
------------------------------------------------------------------ */
DROP VIEW IF EXISTS vw_Transcript;
GO

CREATE VIEW vw_Transcript AS
SELECT p.PersonalID, tr.*, dbo.fn_StudentGPA(p.PersonalID) AS CumulativeGPA
FROM Persons AS p
CROSS APPLY dbo.fn_Transcript(p.PersonalID) AS tr;      -- runs the transcript function for each person
GO

-- Change the 695 to any student's PersonalID.
SELECT *
FROM vw_Transcript
WHERE PersonalID = 695
ORDER BY StartDate, Course;


/* ------------------------------------------------------------------
   QUERY 2: CS STUDENTS BY CLASSIFICATION
   At the beginning of each year, Dr. Canada reports the number of
   Computer Science students by classification (1st year CSCI, ...,
   1st year ISAT, ...).
------------------------------------------------------------------ */
DROP VIEW IF EXISTS vw_CSStudentsByClassification;
GO

CREATE VIEW vw_CSStudentsByClassification AS
SELECT
    Major,
    Classification,
    COUNT(*) AS NumberOfStudents
FROM vw_CurrentStudents
WHERE Major IN ('CSCI', 'ISAT')
GROUP BY Major, ClassificationID, Classification;
GO

SELECT v.*
FROM vw_CSStudentsByClassification AS v
INNER JOIN Classifications AS cl                -- joined only to sort by year (Incoming ... Alumni)
    ON cl.StudentClassificationDescription = v.Classification
ORDER BY v.Major, cl.ClassificationID;


/* ------------------------------------------------------------------
   QUERY 3: STUDENTS WHO PASSED ALL COURSES WITH A C OR BETTER
   Each semester, Dr. Canada reports the number of Computer Science
   students who completed all courses with a C or better, broken out
   by semester and by the student's classification in that semester.
------------------------------------------------------------------ */
DROP VIEW IF EXISTS vw_PassedAllCOrBetter;
GO

CREATE VIEW vw_PassedAllCOrBetter AS
WITH StudentSemesters AS (       -- one row per student per semester, with their lowest grade
    SELECT
        PersonalID,
        Major,
        Term,
        StartDate,
        MIN(GradePoints) AS LowestGrade
    FROM vw_EnrollmentDetails
    WHERE Major IN ('CSCI', 'ISAT')
        AND EnrollmentStatusID = 2                    -- Completed classes only
    GROUP BY PersonalID, Major, Term, StartDate
),
Numbered AS (                    -- number each student's semesters 1, 2, 3, ... in order
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY PersonalID ORDER BY StartDate) AS SemesterNum
    FROM StudentSemesters
)
SELECT
    Term AS Semester,
    Major,
    CASE (SemesterNum + 1) / 2                        -- semesters 1-2 -> 1, 3-4 -> 2, ...
        WHEN 1 THEN 'First Year'
        WHEN 2 THEN 'Second Year'
        WHEN 3 THEN 'Third Year'
        ELSE 'Fourth Year'
    END AS Classification,
    SUM(CASE WHEN LowestGrade >= 2.00 THEN 1 ELSE 0 END) AS PassedAllWithCOrBetter,
    COUNT(*) AS TotalStudents
FROM Numbered
GROUP BY Term, StartDate, Major, (SemesterNum + 1) / 2;
GO

SELECT v.*
FROM vw_PassedAllCOrBetter AS v
INNER JOIN StudentTerms AS t                    -- joined only to sort semesters by date
    ON t.Description = v.Semester
ORDER BY t.StartDate, v.Major,
         CASE v.Classification WHEN 'First Year' THEN 1 WHEN 'Second Year' THEN 2
                               WHEN 'Third Year' THEN 3 ELSE 4 END;


/* ------------------------------------------------------------------
   QUERY 4: CS & MATH COURSES - C OR BETTER vs. NOT
   Each semester, Dr. Canada reports every class offered by the
   Department of Computer Science and Mathematics, with the number and
   percentage of CS students who did / did not finish with a C or better.
   The view holds every semester; pick one with WHERE.
------------------------------------------------------------------ */
DROP VIEW IF EXISTS vw_DeptCourseResults;
GO

CREATE VIEW vw_DeptCourseResults AS
SELECT r.*
FROM StudentTerms AS t
CROSS APPLY dbo.fn_DeptCourseResults(t.Description) AS r;   -- runs the function for each semester
GO

-- Change the semester to run another one.
SELECT *
FROM vw_DeptCourseResults
WHERE Semester = 'Spring 2026'
ORDER BY Course;


/* ------------------------------------------------------------------
   QUERY 5: LOW-ENROLLMENT COURSE OFFERINGS (UNDER 10 STUDENTS)
   A course offering needs 10 students to break even. Dr. Canada must
   identify (and justify not cancelling) every offering with fewer.
   The view holds every semester; pick one with WHERE.
------------------------------------------------------------------ */
DROP VIEW IF EXISTS vw_LowEnrollmentOfferings;
GO

CREATE VIEW vw_LowEnrollmentOfferings AS
SELECT
    t.Description                       AS Semester,
    co.CourseOfferingID,
    c.CourseSubject + ' ' + c.CourseNum AS Course,
    c.CourseTitle,
    (SELECT STRING_AGG(p.LastName + ', ' + p.FirstName, '; ')    -- all instructors (co-taught = 2 names)
     FROM OfferingInstructors AS oi
     INNER JOIN Professors AS p ON p.ProfessorID = oi.ProfessorID
     WHERE oi.CourseOfferingID = co.CourseOfferingID) AS Professors,
    co.[Days],
    co.[Time],
    COUNT(ed.EnrollmentID)              AS StudentsEnrolled,
    10 - COUNT(ed.EnrollmentID)         AS StudentsShortOfBreakEven
FROM CourseOfferings AS co
INNER JOIN Courses AS c      ON c.CourseID = co.CourseID
INNER JOIN StudentTerms AS t ON t.TermID = co.TermID
LEFT JOIN vw_EnrollmentDetails AS ed            -- LEFT: keep offerings with 0 students
    ON ed.CourseOfferingID = co.CourseOfferingID
    AND ed.EnrollmentStatusID IN (1, 2)         -- Enrolled or Completed (Dropped doesn't count)
WHERE c.CourseSubject IN ('CSCI', 'ISAT', 'MATH', 'STAT')
    AND (co.MeetingTypeDesc IS NULL OR co.MeetingTypeDesc <> 'Exam')   -- skip exam-only rows
GROUP BY t.Description, co.CourseOfferingID, c.CourseSubject, c.CourseNum,
         c.CourseTitle, co.[Days], co.[Time]
HAVING COUNT(ed.EnrollmentID) < 10;
GO

-- Change the semester to check another one.
SELECT *
FROM vw_LowEnrollmentOfferings
WHERE Semester = 'Fall 2026'
ORDER BY StudentsEnrolled, Course;


/* --------------------------------------------------------------------
    Query 6: Each semester, Dr. Canada has to be able to report the 
    number of Computer Science students by "GPA range". That is, the number 
    with a GPA in the A range, the number with a GPA in the B+ range, 
    the number with a GPA in the B range, etc.
    -------------------------------------------------------------------- */

--- This gets the A range students however I need to return a count

DROP VIEW IF EXISTS vw_CSGPARanges;
GO

CREATE VIEW vw_CSGPARanges AS
SELECT GPARange, Count(*) AS StudentCount
FROM 
    (
        SELECT PERSONALID,
            CASE
                WHEN dbo.fn_StudentGPA(PersonalID) >= 3.7 THEN 'A'
                WHEN dbo.fn_StudentGPA(PersonalID) >= 3.3 THEN 'B+'
                WHEN dbo.fn_StudentGPA(PersonalID) >= 3.0 THEN 'B'      --- Assigns Classificiations for students with particular GPAs
                WHEN dbo.fn_StudentGPA(PersonalID) >= 2.7 THEN 'C+'
                WHEN dbo.fn_StudentGPA(PersonalID) >= 2.0 THEN 'C'
                ELSE 'Below C'
            END AS GPARange
        FROM 
            (
                SELECT DISTINCT PersonalID
                FROM vw_EnrollmentDetails
                WHERE Major = 'CSCI' -- Specifies for Computer science students due to Dr. Canada being the department head
            ) AS s
        WHERE dbo.fn_StudentGPA(PersonalID) IS NOT NULL -- Dont count the values that are null
    ) AS r
GROUP BY GPARange;
GO

SELECT *
FROM vw_CSGPARanges
ORDER BY CASE GPARange WHEN 'A' THEN 1 WHEN 'B+' THEN 2 WHEN 'B' THEN 3 -- Assigns values to each GPA classification  
                       WHEN 'C+' THEN 4 WHEN 'C' THEN 5 ELSE 6 END;


/* --------------------------------------------------------------
    Query 7: Write a query identifying the students whose GPA falls 
    lower than a 2.0 and go on academic probation each semester. 
    Query must be dynamic.
    ------------------------------------------------------------ */
    DECLARE @Semester VARCHAR(50) =
    (SELECT TOP 1 Term FROM vw_EnrollmentDetails
     WHERE EnrollmentStatusID = 2 ORDER BY StartDate DESC);
DECLARE @TermStart DATE =
    (SELECT TOP 1 StartDate FROM vw_EnrollmentDetails WHERE Term = @Semester);

SELECT cs.PersonalID,
       cs.FirstName + ' ' + cs.LastName AS FullName,                                        ---- Not returning anything because there are currently no students who begin with a low GPA . May need to ajust searching from TOP 1 Term instead of initiating some type of way to search between terms.
       cs.Major,
       @Semester AS Semester,
       g.PreviousGPA,
       g.CurrentGPA
FROM vw_CurrentStudents AS cs
CROSS APPLY (
    SELECT dbo.fn_StudentGPAThroughDate(cs.PersonalID, DATEADD(DAY, -1, @TermStart)) AS PreviousGPA,
           dbo.fn_StudentGPAThroughDate(cs.PersonalID, @TermStart)                   AS CurrentGPA
) AS g
WHERE EXISTS (SELECT 1 FROM vw_EnrollmentDetails AS ed        -- finished classes this semester
              WHERE ed.PersonalID = cs.PersonalID
                AND ed.Term = @Semester AND ed.EnrollmentStatusID = 2)
  AND g.CurrentGPA < 2.00
  AND (g.PreviousGPA IS NULL OR g.PreviousGPA >= 2.00)
ORDER BY g.CurrentGPA;
GO

/* --------------------------------------------------------------
    Query 8: Write a query identifying the students whose GPA rises 
    higher than a 2.0 from the previous semester and exits from 
    academic probation.
    Query must be dynamic.
    ------------------------------------------------------------ */
    DECLARE @Semester VARCHAR(50) =
    (SELECT TOP 1 Term FROM vw_EnrollmentDetails
     WHERE EnrollmentStatusID = 2 ORDER BY StartDate DESC);
DECLARE @TermStart DATE =
    (SELECT TOP 1 StartDate FROM vw_EnrollmentDetails WHERE Term = @Semester);

SELECT cs.PersonalID,
       cs.FirstName + ' ' + cs.LastName AS FullName,                                ---- Same as number 7 execept opposite logic in a sense.
       cs.Major,
       @Semester AS Semester,                                                             
       g.PreviousGPA,
       g.CurrentGPA
FROM vw_CurrentStudents AS cs
CROSS APPLY (                                                               --- Cross apply instead of cross join because cross apply looks for correlation on a row to row basis.
    SELECT dbo.fn_StudentGPAThroughDate(cs.PersonalID, DATEADD(DAY, -1, @TermStart)) AS PreviousGPA,
           dbo.fn_StudentGPAThroughDate(cs.PersonalID, @TermStart)                   AS CurrentGPA
) AS g
WHERE EXISTS (SELECT 1 FROM vw_EnrollmentDetails AS ed
              WHERE ed.PersonalID = cs.PersonalID
                AND ed.Term = @Semester AND ed.EnrollmentStatusID = 2)
  AND g.PreviousGPA < 2.00
  AND g.CurrentGPA >= 2.00
ORDER BY g.CurrentGPA DESC;
GO


    /* --------------------------------------------------------
    Quesry 9: Write a query showing the numbner of students in each
    program at that current time, the overall GPA of the students 
    enrolled in the program at that  time, the number of students 
    on academic probation at that time, and the number of students 
    graduating at that time
    ----------------------------------------------------------*/
DROP VIEW IF EXISTS vw_ProgramSummary;
GO

CREATE VIEW vw_ProgramSummary AS
    SELECT s.Major AS Program,
       COUNT(*) AS Students,
       CAST(AVG(s.GPA) AS DECIMAL(3,2)) AS OverallGPA,
       SUM(CASE WHEN s.GPA < 2.00 THEN 1 ELSE 0 END) AS OnProbation,
       SUM(CASE WHEN s.Classification = 'Fourth Year' THEN 1 ELSE 0 END) AS Graduating
FROM (
    SELECT cs.PersonalID, cs.Major, cs.Classification,
           dbo.fn_StudentGPA(cs.PersonalID) AS GPA
    FROM vw_CurrentStudents AS cs
) AS s
GROUP BY s.Major;
GO

SELECT *
FROM vw_ProgramSummary
ORDER BY Program;


    /* --------------------------------------------------------------
    Query 10: Write a query that tracks the students that have repreated 
    courses in the past or are currently repreating a course. The query 
    must also return the semesters in which the course was taken as well 
    as the two course grades for each attempt. Initial attempt and final attempt.
    For final attempt if the student is currently retaking the course display 
    'in progress'
    ------------------------------------------------------------------- */
DROP VIEW IF EXISTS vw_RepeatedCourses;
GO

CREATE VIEW vw_RepeatedCourses AS
    WITH Attempts AS (
    SELECT PersonalID, FirstName, LastName, Course, CourseTitle,
           Term, StartDate, EnrollmentStatusID, LetterGrade,
           ROW_NUMBER() OVER (PARTITION BY PersonalID, Course ORDER BY StartDate) AS AttemptNo,    ---- Row number assigns unique ints to each row
           COUNT(*)     OVER (PARTITION BY PersonalID, Course)                    AS Attempts      --- Partition by divides result sets into smaller groups
    FROM vw_EnrollmentDetails
    WHERE EnrollmentStatusID <> 3            -- ignores the courses that were drops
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

SELECT v.*
FROM vw_RepeatedCourses AS v
INNER JOIN Persons AS p                         -- joined only to sort by last name
    ON p.PersonalID = v.PersonalID
ORDER BY p.LastName, p.FirstName, v.Course;
GO