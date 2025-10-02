--1
SELECT S.FirstName, S.LastName
FROM Student S
JOIN Enrollment E ON S.StudentID = E.StudentID
JOIN Course C ON E.CourseID = C.CourseID
WHERE C.CourseName = 'Introduction to Programming';

--2
SELECT P.FirstName, P.LastName
FROM Professor P
JOIN Teaches T ON P.ProfessorID = T.ProfessorID
JOIN Course C ON T.CourseID = C.CourseID
WHERE C.CourseName = 'Data Structures and Algorithms';

--3
SELECT S.FirstName, S.LastName, COUNT(ER.ExamID) AS ExamCount
FROM Student S
JOIN ExamResult ER ON S.StudentID = ER.StudentID
GROUP BY S.StudentID
HAVING COUNT(ER.ExamID) = (
  SELECT MAX(ExamCount)
  FROM (
    SELECT COUNT(*) AS ExamCount
    FROM ExamResult
    GROUP BY StudentID
  ) AS ExamCounts
);

--4
SELECT D.DepartmentName, COUNT(C.CourseID) AS CourseCount
FROM Department D
JOIN Course C ON D.DepartmentID = C.DepartmentID
GROUP BY D.DepartmentID
HAVING COUNT(C.CourseID) = (
  SELECT MAX(CourseCount)
  FROM (
    SELECT COUNT(*) AS CourseCount
    FROM Course
    GROUP BY DepartmentID
  ) AS CourseCounts
);

--5
SELECT DISTINCT S.FirstName, S.LastName
FROM Student S
JOIN DormAssignment DA ON S.StudentID = DA.StudentID
JOIN BookLoan B ON S.StudentID = B.StudentID
GROUP BY S.StudentID
HAVING COUNT(DISTINCT B.BookID) >= 2;

--6
SELECT C.CourseName
FROM Course C
JOIN Prerequisite P ON C.CourseID = P.CourseID
GROUP BY C.CourseID
HAVING COUNT(P.PrerequisiteCourseID) >= 2;

--7
SELECT AVG(CoursesTaken) AS AverageCoursesTaken
FROM (
  SELECT COUNT(DISTINCT E.CourseID) AS CoursesTaken
  FROM Student S
  JOIN Enrollment E ON S.StudentID = E.StudentID
  GROUP BY S.StudentID
) AS CourseCounts;

--8
SELECT S.FirstName, S.LastName, COUNT(*) AS BooksBorrowed
FROM Student S
JOIN BookLoan B ON S.StudentID = B.StudentID
GROUP BY S.StudentID
HAVING COUNT(*) = (
  SELECT MAX(BooksCount)
  FROM (
    SELECT COUNT(*) AS BooksCount
    FROM BookLoan
    GROUP BY StudentID
  ) AS BookCounts
);

--9
SELECT P.FirstName, P.LastName, COUNT(*) AS CoursesTaught
FROM Professor P
JOIN Teaches T ON P.ProfessorID = T.ProfessorID
GROUP BY P.ProfessorID
HAVING COUNT(*) = (
  SELECT MAX(CoursesCount)
  FROM (
    SELECT COUNT(*) AS CoursesCount
    FROM Teaches
    GROUP BY ProfessorID
  ) AS CourseCounts
);

--10
SELECT S.FirstName, S.LastName, D.DormName
FROM Student S
JOIN DormAssignment DA ON S.StudentID = DA.StudentID
JOIN Dormitory D ON DA.DormID = D.DormID
JOIN BookLoan BL ON S.StudentID = BL.StudentID
JOIN StudentActivity SA ON S.StudentID = SA.StudentID
JOIN Enrollment E ON S.StudentID = E.StudentID
GROUP BY S.StudentID, D.DormName
HAVING COUNT(DISTINCT BL.LoanID) >= 2 AND 
  COUNT(DISTINCT E.CourseID) >= 2;

--11
SELECT S.FirstName, S.LastName, AvgScores.AvgScore
FROM (
  SELECT ER.StudentID, AVG(ER.Score) AS AvgScore
  FROM ExamResult ER
  GROUP BY ER.StudentID
) AS AvgScores
JOIN Student S ON S.StudentID = AvgScores.StudentID
WHERE AvgScores.AvgScore = (
  SELECT MAX(InnerAvg.AvgScore)
  FROM (
    SELECT AVG(Score) AS AvgScore
    FROM ExamResult
    GROUP BY StudentID
  ) AS InnerAvg
);

--12
CREATE VIEW StudentAverageScore AS
SELECT S.FirstName, S.LastName, AVG(ER.Score) AS AverageScore
FROM Student S
JOIN ExamResult ER ON S.StudentID = ER.StudentID
GROUP BY S.StudentID;

--13
CREATE VIEW StudentsBestExamScore AS
SELECT S.FirstName, S.LastName, ER.Score, C.CourseName
FROM Student S
JOIN ExamResult ER ON S.StudentID = ER.StudentID
JOIN Exam E ON ER.ExamID = E.ExamID
JOIN Course C ON E.CourseID = C.CourseID
WHERE (S.StudentID, ER.Score) IN (
  SELECT StudentID, MAX(Score)
  FROM ExamResult
  GROUP BY StudentID
);

--14
CREATE VIEW ProlificProfessors AS
SELECT P.FirstName, P.LastName, D.DepartmentName, COUNT(DISTINCT T.CourseID) AS CoursesTaught
FROM Professor P
JOIN Teaches T ON P.ProfessorID = T.ProfessorID
JOIN Department D ON P.DepartmentID = D.DepartmentID
GROUP BY P.ProfessorID
HAVING COUNT(DISTINCT T.CourseID) > (
  SELECT AVG(CourseCount)
  FROM (
    SELECT COUNT(*) AS CourseCount
    FROM Teaches
    GROUP BY ProfessorID
  ) AS AvgCourses
);

--15
CREATE TRIGGER CheckScoreBeforeInsert
BEFORE INSERT ON ExamResult
FOR EACH ROW
BEGIN
  IF NEW.Score > 100 THEN
    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'Score cannot exceed 100';
  END IF;
END;

--16
CREATE TRIGGER CheckStudentEmailBeforeUpdate
BEFORE UPDATE ON Student
FOR EACH ROW
BEGIN
  IF NEW.Email IS NULL OR NEW.Email = '' THEN
    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'Email cannot be empty';
  END IF;
END;

--17
CREATE TRIGGER CheckDormCapacity
BEFORE INSERT ON DormAssignment
FOR EACH ROW
BEGIN
  DECLARE current_count INT;
  DECLARE capacity INT;

  SELECT COUNT(*) INTO current_count
  FROM DormAssignment
  WHERE DormID = NEW.DormID;

  SELECT Capacity INTO capacity
  FROM Dormitory
  WHERE DormID = NEW.DormID;

  IF current_count >= capacity THEN
    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'Dormitory capacity exceeded';
  END IF;
END;
