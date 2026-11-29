
-- ISAT Fall 2026 courses
SELECT
    co.CourseOfferingID,
    co.TermID,
    t.Description AS Term,
    c.CourseSubject,
    c.CourseNum,
    c.CourseTitle,
    co.Professor,
    co.[Days],
    co.[Time]
FROM CourseOfferings AS co
JOIN Courses AS c       ON c.CourseID = co.CourseID
JOIN StudentTerms AS t  ON t.TermID = co.TermID
WHERE c.CourseSubject = 'ISAT'  AND t.TermID = 29     
ORDER BY t.StartDate, c.CourseNum;

-- MATH Fall 2026 couses
SELECT
    co.CourseOfferingID,
    co.TermID,
    t.Description AS Term,
    c.CourseSubject,
    c.CourseNum,
    c.CourseTitle,
    co.Professor,
    co.[Days],
    co.[Time]
FROM CourseOfferings AS co
JOIN Courses AS c       ON c.CourseID = co.CourseID
JOIN StudentTerms AS t  ON t.TermID = co.TermID
WHERE c.CourseSubject = 'MATH'  AND t.TermID = 29     
ORDER BY t.StartDate, c.CourseNum;

-- ENGL Fall 2026 courses
SELECT
    co.CourseOfferingID,
    co.TermID,
    t.Description AS Term,
    c.CourseSubject,
    c.CourseNum,
    c.CourseTitle,
    co.Professor,
    co.[Days],
    co.[Time]
FROM CourseOfferings AS co
JOIN Courses AS c       ON c.CourseID = co.CourseID
JOIN StudentTerms AS t  ON t.TermID = co.TermID
WHERE c.CourseSubject = 'ENGL'  AND t.TermID = 29     
ORDER BY t.StartDate, c.CourseNum;

-- HIST Fall 2026 course
SELECT
    co.CourseOfferingID,
    co.TermID,
    t.Description AS Term,
    c.CourseSubject,
    c.CourseNum,
    c.CourseTitle,
    co.Professor,
    co.[Days],
    co.[Time]
FROM CourseOfferings AS co
JOIN Courses AS c       ON c.CourseID = co.CourseID
JOIN StudentTerms AS t  ON t.TermID = co.TermID
WHERE c.CourseSubject = 'HIST'  AND t.TermID = 29     
ORDER BY t.StartDate, c.CourseNum;

-- ARTS Fall 2026 courses
SELECT
    co.CourseOfferingID,
    co.TermID,
    t.Description AS Term,
    c.CourseSubject,
    c.CourseNum,
    c.CourseTitle,
    co.Professor,
    co.[Days],
    co.[Time]
FROM CourseOfferings AS co
JOIN Courses AS c       ON c.CourseID = co.CourseID
JOIN StudentTerms AS t  ON t.TermID = co.TermID
WHERE c.CourseSubject = 'ARTS'  AND t.TermID = 29     
ORDER BY t.StartDate, c.CourseNum;

SELECT DISTINCT CourseSubject
FROM Courses
ORDER BY CourseSubject;