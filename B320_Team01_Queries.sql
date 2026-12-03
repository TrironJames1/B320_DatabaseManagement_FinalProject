/*
	Developer:  Dessaure, Terrance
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


/* ==================================================================
		3. QUERIES
===================================================================== */

/* ------------------------------------------------------------------
   QUERY 1: STUDENT TRANSCRIPT
   The Registrar's office has to generate student transcripts.
   Change the 695 to any student's PersonalID.
------------------------------------------------------------------ */
SELECT *, dbo.fn_StudentGPA(695) AS CumulativeGPA
FROM dbo.fn_Transcript(695)
ORDER BY StartDate, Course;


/* ------------------------------------------------------------------
   QUERY 2: CS STUDENTS BY CLASSIFICATION
   At the beginning of each year, Dr. Canada reports the number of
   Computer Science students by classification (1st year CSCI, ...,
   1st year ISAT, ...).
------------------------------------------------------------------ */
SELECT
    Major,
    Classification,
    COUNT(*) AS NumberOfStudents
FROM vw_CurrentStudents
WHERE Major IN ('CSCI', 'ISAT')
GROUP BY Major, ClassificationID, Classification
ORDER BY Major, ClassificationID;


/* ------------------------------------------------------------------
   QUERY 3: STUDENTS WHO PASSED ALL COURSES WITH A C OR BETTER
   Each semester, Dr. Canada reports the number of Computer Science
   students who completed all courses with a C or better, broken out
   by semester and by the student's classification in that semester.
------------------------------------------------------------------ */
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
GROUP BY Term, StartDate, Major, (SemesterNum + 1) / 2
ORDER BY StartDate, Major, (SemesterNum + 1) / 2;


/* ------------------------------------------------------------------
   QUERY 4: CS & MATH COURSES - C OR BETTER vs. NOT
   Each semester, Dr. Canada reports every class offered by the
   Department of Computer Science and Mathematics, with the number and
   percentage of CS students who did / did not finish with a C or better.
   Change the semester to run another one.
------------------------------------------------------------------ */
SELECT *
FROM dbo.fn_DeptCourseResults('Spring 2026')
ORDER BY Course;


/* ------------------------------------------------------------------
   QUERY 5: LOW-ENROLLMENT COURSE OFFERINGS (UNDER 10 STUDENTS)
   A course offering needs 10 students to break even. Dr. Canada must
   identify (and justify not cancelling) every offering with fewer.
   Change the semester to check another one.
------------------------------------------------------------------ */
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
    AND t.Description = 'Fall 2026'
    AND (co.MeetingTypeDesc IS NULL OR co.MeetingTypeDesc <> 'Exam')   -- skip exam-only rows
GROUP BY t.Description, co.CourseOfferingID, c.CourseSubject, c.CourseNum,
         c.CourseTitle, co.[Days], co.[Time]
HAVING COUNT(ed.EnrollmentID) < 10
ORDER BY StudentsEnrolled, Course;