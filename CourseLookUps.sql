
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


-- BOIL Fall 2026 courses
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
WHERE c.CourseSubject = 'BOIL'  AND t.TermID = 29     
ORDER BY t.StartDate, c.CourseNum;

-- SPAN Fall 2026 courses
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
WHERE c.CourseSubject = 'SPAN'  AND t.TermID = 29     
ORDER BY t.StartDate, c.CourseNum;

-- MGMT Fall 2026 courses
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
WHERE c.CourseSubject = 'MGMT'  AND t.TermID = 29     
ORDER BY t.StartDate, c.CourseNum;

-- AFAM FALL 2026 COURSES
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
WHERE c.CourseSubject = 'AFAM'  AND t.TermID = 29     
ORDER BY t.StartDate, c.CourseNum;


SELECT DISTINCT CourseSubject
FROM Courses
ORDER BY CourseSubject;

SELECT *
FROM Persons


/* ==========================
    FRESHMAN ISAT LOOK UPS (FALL)
============================== */

-- ISAT FALL 2025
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
WHERE c.CourseSubject = 'ISAT'  AND t.TermID = 35    
ORDER BY t.StartDate, c.CourseNum;

-- MATH FALL 2025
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
WHERE c.CourseSubject = 'MATH'  AND t.TermID = 35   
ORDER BY t.StartDate, c.CourseNum;

-- ENGL FALL 2025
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
WHERE c.CourseSubject = 'ENGL'  AND t.TermID = 35   
ORDER BY t.StartDate, c.CourseNum;

-- HIST Fall 2025 course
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
WHERE c.CourseSubject = 'HIST'  AND t.TermID = 35    
ORDER BY t.StartDate, c.CourseNum;

-- ARTS Fall 2025 courses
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

/* ==========================
    FRESHMAN ISAT LOOK UPS (SPRING)
============================== */

-- ISAT SPRING 2026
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
WHERE c.CourseSubject = 'SPAN'  AND t.TermID = 14   
ORDER BY t.StartDate, c.CourseNum;

SELECT *
FROM StudentTerms
ORDER BY StartDate

-- MATH SPRING 2026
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
WHERE c.CourseSubject = 'MATH'  AND t.TermID = 27 
ORDER BY t.StartDate, c.CourseNum;

-- ENGL SPRING 2026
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
WHERE c.CourseSubject = 'ENGL'  AND t.TermID = 27
ORDER BY t.StartDate, c.CourseNum;

-- HIST SPRING 2026 course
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
WHERE c.CourseSubject = 'HIST'  AND t.TermID = 27
ORDER BY t.StartDate, c.CourseNum;

-- ARTS SPRING 2026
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
WHERE c.CourseSubject = 'ARTS'  AND t.TermID = 27    
ORDER BY t.StartDate, c.CourseNum;

-- CHEM SPRING 2026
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
WHERE c.CourseSubject = 'CHEM'  AND t.TermID = 27    
ORDER BY t.StartDate, c.CourseNum;



/* ==========================
    SOFTMORE ISAT LOOK UPS 
============================== */

-- ISAT FALL 2024 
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
WHERE c.CourseSubject = 'ISAT'  AND t.TermID = 15    
ORDER BY t.StartDate, c.CourseNum;

-- MATH FALL 2024 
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
WHERE c.CourseSubject = 'MATH'  AND t.TermID = 15 
ORDER BY t.StartDate, c.CourseNum;

-- ENGL FALL 2024 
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
WHERE c.CourseSubject = 'ENGL'  AND t.TermID = 15
ORDER BY t.StartDate, c.CourseNum;

-- HIST FALL 2024 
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
WHERE c.CourseSubject = 'HIST'  AND t.TermID = 15
ORDER BY t.StartDate, c.CourseNum;

-- ARTS FALL 2024 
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
WHERE c.CourseSubject = 'ARTS'  AND t.TermID = 15    
ORDER BY t.StartDate, c.CourseNum;

-- ISAT SPRING 2025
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
WHERE c.CourseSubject = 'ISAT'  AND t.TermID = 40
ORDER BY t.StartDate, c.CourseNum;

-- MATH SPRING 2025 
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
WHERE c.CourseSubject = 'MATH'  AND t.TermID = 40 
ORDER BY t.StartDate, c.CourseNum;

-- ENGL SPRING 2025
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
WHERE c.CourseSubject = 'ENGL'  AND t.TermID = 40
ORDER BY t.StartDate, c.CourseNum;

-- HIST SPRING 2025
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
WHERE c.CourseSubject = 'HIST'  AND t.TermID = 40
ORDER BY t.StartDate, c.CourseNum;

-- CHEM SPRING 2025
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
WHERE c.CourseSubject = 'CHEM'  AND t.TermID = 40    
ORDER BY t.StartDate, c.CourseNum;


-- STAT SPRING 2025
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
WHERE c.CourseSubject = 'STAT'  AND t.TermID = 40    
ORDER BY t.StartDate, c.CourseNum;

SELECT
    t.Description AS Term,
    c.CourseSubject,
    c.CourseNum,
    c.CourseTitle,
    co.CourseOfferingID
FROM CourseOfferings AS co
JOIN Courses AS c       ON c.CourseID = co.CourseID
JOIN StudentTerms AS t  ON t.TermID = co.TermID
WHERE t.Description IN ('Fall 2022', 'Spring 2023', 'Fall 2023', 'Spring 2024',
                        'Fall 2024', 'Spring 2025', 'FALL 2025')
  AND c.CourseSubject =  'SPAN'
ORDER BY t.StartDate, c.CourseSubject, c.CourseNum;

/* ==========================
    ALUMNI ISAT LOOK UPS 
============================== */

-- ISAT FALL 2022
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
WHERE c.CourseSubject = 'ISAT'  AND t.TermID = 7    
ORDER BY t.StartDate, c.CourseNum

-- ISAT FALL 2023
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
WHERE c.CourseSubject = 'ISAT'  AND t.TermID = 33
ORDER BY t.StartDate, c.CourseNum
;

-- ISAT FALL 2024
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
WHERE c.CourseSubject = 'ISAT'  AND t.TermID = 15
ORDER BY t.StartDate, c.CourseNum

-- ISAT FALL 2025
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
WHERE c.CourseSubject = 'ISAT'  AND t.TermID = 35
ORDER BY t.StartDate, c.CourseNum

-- MATH FALL 2024 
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
WHERE c.CourseSubject = 'MATH'  AND t.TermID = 15 
ORDER BY t.StartDate, c.CourseNum;

-- ENGL FALL 2024 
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
WHERE c.CourseSubject = 'ENGL'  AND t.TermID = 15
ORDER BY t.StartDate, c.CourseNum;

-- HIST FALL 2024 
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
WHERE c.CourseSubject = 'HIST'  AND t.TermID = 15
ORDER BY t.StartDate, c.CourseNum;

-- ARTS FALL 2024 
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
WHERE c.CourseSubject = 'ARTS'  AND t.TermID = 15    
ORDER BY t.StartDate, c.CourseNum;

-- ISAT SPRING 2025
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
WHERE c.CourseSubject = 'ISAT'  AND t.TermID = 40
ORDER BY t.StartDate, c.CourseNum;

-- MATH SPRING 2025 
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
WHERE c.CourseSubject = 'MATH'  AND t.TermID = 40 
ORDER BY t.StartDate, c.CourseNum;

-- ENGL SPRING 2025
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
WHERE c.CourseSubject = 'ENGL'  AND t.TermID = 40
ORDER BY t.StartDate, c.CourseNum;

-- HIST SPRING 2025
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
WHERE c.CourseSubject = 'HIST'  AND t.TermID = 40
ORDER BY t.StartDate, c.CourseNum;

-- CHEM SPRING 2025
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
WHERE c.CourseSubject = 'CHEM'  AND t.TermID = 40    
ORDER BY t.StartDate, c.CourseNum;


-- STAT SPRING 2025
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
WHERE c.CourseSubject = 'STAT'  AND t.TermID = 40    
ORDER BY t.StartDate, c.CourseNum;


SELECT CourseSubject
FROM Courses



SELECT * 
FROM Persons
WHERE ClassificationID = 4 AND Major = 'ISAT'

SELECT * 
FROM Enrollments

SELECT *
FROM StudentTerms
ORDER BY StartDate

select *
from Grades

SELECT *
FROM EnrollmentStatuses

select *
from Classifications


-- All course offerings from Fall 2022 through Fall 2026
SELECT
    t.TermID,
    t.Description      AS Term,
    t.StartDate,
    co.CourseOfferingID,
    c.CourseSubject,
    c.CourseNum,
    c.CourseTitle,
    co.Credits
FROM CourseOfferings AS co
JOIN Courses AS c       ON c.CourseID = co.CourseID
JOIN StudentTerms AS t  ON t.TermID = co.TermID
WHERE t.StartDate BETWEEN '2022-08-01' AND '2026-12-31'
  AND t.Description NOT LIKE 'Summer%'
ORDER BY t.StartDate, c.CourseSubject, c.CourseNum, co.CourseOfferingID;

