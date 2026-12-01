--Q1
BEGIN TRANSACTION;

UPDATE Patients
SET WardId = 2
WHERE Id = 1;

COMMIT TRANSACTION;

--Q2
BEGIN TRANSACTION;

UPDATE Consultants
SET Salary = Salary + 5000
WHERE Id = 1;

ROLLBACK TRANSACTION;
--Q3
BEGIN TRANSACTION;

UPDATE Patients
SET WardId = 3
WHERE Id = 1;

UPDATE Nurses
SET ServesInWardId = 3
WHERE Number = 1;

COMMIT TRANSACTION;
--Q4
BEGIN TRANSACTION;

UPDATE Patients
SET WardId = 2
WHERE Id = 1;

SAVE TRANSACTION PatientUpdate;

UPDATE Patients
SET Name = 'Temporary Patient Name'
WHERE Id = 1;

ROLLBACK TRANSACTION PatientUpdate;

COMMIT TRANSACTION;
--Q5
BEGIN TRY

    BEGIN TRANSACTION;

    UPDATE Consultants
    SET Salary = Salary + 3000
    WHERE Id = 1;

    COMMIT TRANSACTION;

END TRY
BEGIN CATCH

    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    SELECT
        ERROR_NUMBER() AS ErrorNumber,
        ERROR_MESSAGE() AS ErrorMessage;

END CATCH;
--Q6
GO
CREATE VIEW vw_ConsultantPatientStatistics
AS
SELECT
    C.Id AS ConsultantID,
    C.Name AS ConsultantName,
    C.Salary,
    COUNT(PCA.PatientId) AS PatientCount
FROM Consultants C
LEFT JOIN PatientConsultantAssignments PCA
ON C.Id = PCA.ConsultantId
GROUP BY C.Id, C.Name, C.Salary;
--Q7
SELECT *
FROM vw_ConsultantPatientStatistics
WHERE PatientCount > 5;
--Q8
CREATE VIEW dbo.vw_IndexedConsultantPatientCount
WITH SCHEMABINDING
AS
SELECT
    ConsultantId,
    COUNT_BIG(*) AS PatientCount
FROM dbo.PatientConsultantAssignments
GROUP BY ConsultantId;
GO

CREATE UNIQUE CLUSTERED INDEX IX_ConsultantPatientCount
ON dbo.vw_IndexedConsultantPatientCount (ConsultantId);
--Q9
SELECT *
FROM dbo.vw_IndexedConsultantPatientCount
WHERE PatientCount > 5;
--Q10
SELECT
    name AS ViewName,
    create_date AS CreationDate,
    modify_date AS ModificationDate
FROM sys.views;
--Q11
EXEC sp_helptext 'vw_PatientInformation';
--Q12
ALTER VIEW vw_PatientInformation
AS
SELECT
    Id,
    Name,
    DOB
FROM Patients;
--Q13
DROP VIEW vw_ConsultantSalary;
--Q14
CREATE VIEW vw_PatientHospitalReport
AS
SELECT
    P.Id AS PatientID,
    P.Name AS PatientName,
    P.DOB,
    W.Name AS WardName,
    C.Name AS ConsultantName
FROM Patients P
LEFT JOIN Wards W
ON P.WardId = W.Id
LEFT JOIN PatientConsultantAssignments PCA
ON P.Id = PCA.PatientId
LEFT JOIN Consultants C
ON PCA.ConsultantId = C.Id;
--Q15
SELECT *
FROM vw_PatientHospitalReport
WHERE ConsultantName IS NOT NULL;
--Q16
SELECT
    PatientName,
    WardName,
    ConsultantName
FROM vw_PatientHospitalReport
WHERE WardName = 'Ward Name';
--Q17
SELECT TOP 1 *
FROM vw_ConsultantPatientStatistics
ORDER BY PatientCount DESC;
--Q18
SELECT *
FROM vw_PatientAgeInformation
WHERE Age > 60;
--Q19
SELECT *
FROM vw_ConsultantPatientStatistics
ORDER BY PatientCount DESC;
--Q20
SELECT
    WardName,
    COUNT(*) AS PatientCount
FROM vw_PatientWardInformation
GROUP BY WardName;
--Q21

SELECT
    S.name AS SchemaName,
    V.name AS ViewName,
    I.name AS IndexName,
    I.type_desc AS IndexType
FROM sys.views V
INNER JOIN sys.schemas S
ON V.schema_id = S.schema_id
INNER JOIN sys.indexes I
ON V.object_id = I.object_id
WHERE I.index_id > 0;
