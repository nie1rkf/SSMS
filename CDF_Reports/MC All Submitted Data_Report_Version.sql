DECLARE @Importid uniqueidentifier
SET @Importid = '4fb89cf1-c2df-4fa0-b516-594906797db5'


IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
    DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	TableSort	INT
	, TableName	VARCHAR(25)
	, SORT		INT
	, C1		VARCHAR(800)
	, C2		VARCHAR(800)
	, C3		VARCHAR(800)
	, C4		VARCHAR(800)
	, C5		VARCHAR(800)
	, C6		VARCHAR(800)
	, C7		VARCHAR(800)
	, C8		VARCHAR(800)
	, C9		VARCHAR(800)
	, C10		VARCHAR(800)
	, C11		VARCHAR(800)
	, C12		VARCHAR(800)
	, C13		VARCHAR(800)
	, C14		VARCHAR(800)
	, C15		VARCHAR(800)
	, C16		VARCHAR(800)
	, C17		VARCHAR(800)
	, C18		VARCHAR(800)
	, C19		VARCHAR(800)
	, C20		VARCHAR(800)
	, C21		VARCHAR(800)
	, C22		VARCHAR(800)
	, C23		VARCHAR(800)
	, C24		VARCHAR(800)
	, C25		VARCHAR(800)
	, C26		VARCHAR(800)
	, C27		VARCHAR(800)
	, C28		VARCHAR(800)
	, C29		VARCHAR(800)
	, C30		VARCHAR(800)
	, C31		VARCHAR(800)
	, C32		VARCHAR(800)
	, C33		VARCHAR(800)
	, C34		VARCHAR(800)
	, C35		VARCHAR(800)
	, C36		VARCHAR(800)
	, C37		VARCHAR(800)
	, C38		VARCHAR(800)
	, C39		VARCHAR(800)
	, C40		VARCHAR(800)
	, C41		VARCHAR(800)
	, C42		VARCHAR(800)
	, C43		VARCHAR(800)
	, C44		VARCHAR(800)
	, C45		VARCHAR(800)
	, C46		VARCHAR(800)
	, C47		VARCHAR(800)
	, C48		VARCHAR(800)
	, C49		VARCHAR(800)
)

INSERT INTO #TBL_TEMP
	SELECT	1				AS TableSort
			, 'FDI_Import'	AS TableName
			, 1				AS SORT
			, 'ImportId', 'ImportStatus', 'Exception', 'Filepath', 'OriginalImportDate', 'LastImportDate', 'OriginalStarted', 'OriginalCompleted', 'Started', 'Completed', 'WorkOrder', 'BatchId', 'Org2_ID', 'ORG2_NAME', 'Org9_ID', 'ORG9_NAME', 'Unit', 'Tech', 'TestingDate', 'TestingDevice', 'ParticipantCount'
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL

	UNION ALL
	SELECT	1				AS TableSort
			, 'FDI_Import'	AS TableName
			, 2				AS SORT
			, CONVERT(VARCHAR(800), FI.ImportId)	AS C1	-- ImportId			
			, FI.ImportStatus		AS C2	-- ImportStatus		
			, FI.Exception			AS C3	-- Exception			
			, FI.Filepath			AS C4	-- Filepath			
			, CONVERT(VARCHAR(10), FI.OriginalImportDate, 101) + ' ' + CONVERT(VARCHAR(5), FI.OriginalImportDate, 114)	AS C5	-- OriginalImportDate	
			, CONVERT(VARCHAR(10), FI.LastImportDate, 101) + ' ' + CONVERT(VARCHAR(5), FI.LastImportDate, 114)			AS C6	-- LastImportDate	
			, CONVERT(VARCHAR(10), FI.OriginalStarted, 101) + ' ' + CONVERT(VARCHAR(5), FI.OriginalStarted, 114)		AS C7	-- OriginalStarted	
			, CONVERT(VARCHAR(10), FI.OriginalCompleted, 101) + ' ' + CONVERT(VARCHAR(5), FI.OriginalCompleted, 114)	AS C8	-- OriginalCompleted	
			, CONVERT(VARCHAR(10), FI.Started, 101) + ' ' + CONVERT(VARCHAR(5), FI.Started, 114)						AS C9	-- Started	
			, CONVERT(VARCHAR(10), FI.Completed, 101) + ' ' + CONVERT(VARCHAR(5), FI.Completed, 114)					AS C10	-- Completed	
			, FI.WorkOrder			AS C11	-- WorkOrder			
			, FI.BatchId			AS C12	-- BatchId			
			, FI.Org2_ID			AS C13	-- Org2_ID			
			, O2.ORG_NAME			AS C14	-- ORG2_NAME			
			, FI.Org9_ID			AS C15	-- Org9_ID			
			, O9.ORG_NAME			AS C16	-- ORG9_NAME			
			, FI.Unit				AS C17	-- Unit				
			, FI.Tech				AS C18	-- Tech				
			, CONVERT(VARCHAR(10), FI.TestingDate, 101)	AS C19	-- TestingDate	
			, FI.TestingDevice		AS C20	-- TestingDevice		
			, COALESCE(CONVERT(VARCHAR(5), FI.ParticipantCount), '0')	AS C21	-- ParticipantCount	
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
	FROM dbo.EXM_FDI_Import FI
		INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = FI.Org2_ID
		LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = FI.Org9_ID
	WHERE ImportId = @Importid

	UNION ALL
	SELECT	2					AS TableSort
			, 'FDI_Personnel'	AS TableName
			, 1					AS SORT
			, 'ImportId', 'ImportStatus', 'Exception', 'Last_Name', 'First_Name', 'Middle_Name', 'Employee_ID', 'Org2_ID', 'Second_ID', 'JobTitle', 'Dept_Code', 'Shift', 'Gender', 'Birth_Date', 'Current_Start_Date', 'ECC', 'EPC', 'XID', 'AppVersion', 'SchemaVersion'
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL

	UNION ALL
	SELECT	2						AS TableSort
			, 'FDI_Personnel'		AS TableName
			, 2						AS SORT
			, CONVERT(VARCHAR(800), ImportId)	AS C1	-- ImportId			
			, ImportStatus			AS C2	-- ImportStatus		 
			, Exception				AS C3	-- Exception			 
			, Last_Name				AS C4	-- Last_Name			 
			, First_Name			AS C5	-- First_Name		 
			, Middle_Name			AS C6	-- Middle_Name		 
			, Employee_ID			AS C7	-- Employee_ID		 
			, Org2_ID				AS C8	-- Org2_ID			 
			, Second_ID				AS C9	-- Second_ID			 
			, JobTitle				AS C10	-- JobTitle			 
			, Dept_Code				AS C11	-- Dept_Code			 
			, [Shift]				AS C12	-- [Shift]			 
			, Gender				AS C13	-- Gender			 
			, CONVERT(VARCHAR(10), Birth_Date, 101) AS C14	-- Birth_Date		 
			, CONVERT(VARCHAR(10), Current_Start_Date, 101)	AS C15	-- Current_Start_Date 
			, ECC					AS C16	-- ECC				 
			, EPC					AS C17	-- EPC				 
			, XID					AS C18	-- XID				 
			, AppVersion			AS C19	-- AppVersion		 
			, SchemaVersion			AS C20	-- SchemaVersion		 
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
	FROM dbo.EXM_FDI_Personnel
	WHERE ImportId = @Importid

	UNION ALL
	SELECT	3						AS TableSort
			, 'FDI_Certification'	AS TableName
			, 1						AS SORT
			, 'ImportId', 'Employee_ID', 'Test Date/Time', 'ImportStatus', 'Exception', 'Tech', 'CertificationType', 'CertificationResult', 'CardIssued', 'ExceptionLetter', 'DOTOK', 'Proficiency', 'TestException', 'HearingID', 'Vision_Master_Type', 'VisionID', 'AppVersion', 'SchemaVersion'
			, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL

	UNION ALL
	SELECT	3						AS TableSort
			, 'FDI_Certification'	AS TableName
			, 2						AS SORT
			, CONVERT(VARCHAR(800), ImportId)	AS C1	-- ImportId			
			, Employee_ID			AS C2	-- Employee_ID			
			, CONVERT(VARCHAR(10), TestDate, 101) + ' ' + CONVERT(VARCHAR(5), TestTime, 114) AS C3	-- TestDate	+ TestTime		
			, ImportStatus			AS C4	-- ImportStatus			
			, Exception				AS C5	-- Exception				
			, Tech					AS C6	-- Tech					
			, CertificationType		AS C7	-- CertificationType		
			, CertificationResult	AS C8	-- CertificationResult	
			, CONVERT(VARCHAR(5), CardIssued)	AS C9	-- CardIssued			
			, CONVERT(VARCHAR(5), ExceptionLetter)	AS C10	-- ExceptionLetter		
			, CONVERT(VARCHAR(5), DOTOK)	AS C11	-- DOTOK					
			, Proficiency			AS C12	-- Proficiency			
			, TestException			AS C13	-- TestException			
			, CONVERT(VARCHAR(5), HearingID)	AS C14	-- HearingID				
			, Vision_Master_Type	AS C15	-- Vision_Master_Type	
			, CONVERT(VARCHAR(5), VisionID)	AS C16	-- VisionID				
			, AppVersion			AS C17	-- AppVersion			
			, SchemaVersion			AS C18	-- SchemaVersion			
			, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
	FROM dbo.EXM_FDI_Certification
	WHERE ImportId = @Importid

	UNION ALL
	SELECT	3				AS TableSort
			, 'FDI_CVisit'	AS TableName
			, 1				AS SORT
			, 'ImportId', 'Employee_ID', 'Test Date/Time', 'AltTestTime', 'ClinicVisitKey', 'ImportStatus', 'Exception', 'Height', 'HeightUnit', 'Weight', 'WeightUnit', 'BMI', 'Tech', 'Created', 'LastModified', 'AppVersion', 'SchemaVersion'
			, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL

	UNION ALL
	SELECT	3				AS TableSort
			, 'FDI_CVisit'	AS TableName
			, 2				AS SORT
			, CONVERT(VARCHAR(800), ImportId)	AS C1	-- ImportId			
			, Employee_ID		AS C2	-- Employee_ID		
			, CONVERT(VARCHAR(10), TestDate, 101) + ' ' + CONVERT(VARCHAR(5), TestTime, 114) AS C3	-- TestDate	+ TestTime		
			, CONVERT(VARCHAR(5), AltTestTime, 114)	AS C4	-- AltTestTime		
			, CONVERT(VARCHAR(250), ClinicVisitKey)	AS C5	-- ClinicVisitKey	
			, ImportStatus		AS C6	-- ImportStatus		
			, Exception			AS C7	-- Exception				
			, CONVERT(VARCHAR(250), Height)			AS C8	-- Height			
			, HeightUnit		AS C9	-- HeightUnit		
			, CONVERT(VARCHAR(250), Weight)			AS C10	-- Weight			
			, WeightUnit		AS C11	-- WeightUnit		
			, CONVERT(VARCHAR(250), BMI)	AS C12	-- BMI				
			, Tech				AS C13	-- Tech				
			, CONVERT(VARCHAR(10), Created, 101)	AS C14	-- Created			
			, CONVERT(VARCHAR(10), LastModified)	AS C15	-- LastModified		
			, AppVersion		AS C16	-- AppVersion		
			, SchemaVersion		AS C17	-- SchemaVersion		
			, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
	FROM dbo.EXM_FDI_CVisit
	WHERE ImportId = @Importid

	UNION ALL
	SELECT	3					AS TableSort
			, 'FDI_CVisVital'	AS TableName
			, 1					AS SORT
			, 'ImportId', 'Employee_ID', 'Test Date/Time', 'AltTestTime', 'VitalTime', 'ClinicVisitKey', 'ImportStatus', 'Exception', 'EffortNumber', 'Pulse', 'BP_LeftSystolic', 'BP_LeftDiastolic', 'BP_RightSystolic', 'BP_RightDiastolic', 'Condition', 'Respirations', 'Position', 'Tech', 'Created', 'LastModified', 'AppVersion', 'SchemaVersion'
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL

	UNION ALL
	SELECT	3					AS TableSort
			, 'FDI_CVisVital'	AS TableName
			, 2					AS SORT
			, CONVERT(VARCHAR(800), ImportId)	AS C1	-- ImportId			
			, Employee_ID		AS C2	-- Employee_ID	
			, CONVERT(VARCHAR(10), TestDate, 101) + ' ' + CONVERT(VARCHAR(5), TestTime, 114) AS C3	-- TestDate	+ TestTime		
			, CONVERT(VARCHAR(5), AltTestTime, 114)	AS C4	-- AltTestTime		
			, CONVERT(VARCHAR(5), VitalTime) AS C5	-- VitalTime
			, CONVERT(VARCHAR(250), ClinicVisitKey)	AS C6	-- ClinicVisitKey	
			, ImportStatus		AS C7	-- ImportStatus		
			, Exception			AS C8	-- Exception			
			, CONVERT(VARCHAR(250), EffortNumber)			AS C9	-- EffortNumber
			, CONVERT(VARCHAR(250), Pulse)				AS C10	-- Pulse
			, CONVERT(VARCHAR(250), BP_LeftSystolic)		AS C11	-- BP_LeftSystolic
			, CONVERT(VARCHAR(250), BP_LeftDiastolic)		AS C12	-- BP_LeftDiastolic
			, CONVERT(VARCHAR(250), BP_RightSystolic)		AS C13	-- BP_RightSystolic
			, CONVERT(VARCHAR(250), BP_RightDiastolic)	AS C14	-- BP_RightDiastolic
			, Condition		AS C15	-- Condition
			, CONVERT(VARCHAR(250), Respirations)	AS C16	-- Respirations
			, Position		AS C17	-- Position	
			, Tech			AS C18	-- Tech		
			, CONVERT(VARCHAR(10), Created, 101)	AS C19	-- Created			
			, CONVERT(VARCHAR(10), LastModified, 101)	AS C20	-- LastModified		
			, AppVersion		AS C21
			, SchemaVersion		AS C22
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
	FROM dbo.EXM_FDI_CVisVital
	WHERE ImportId = @Importid

	UNION ALL
	SELECT	3					AS TableSort
			, 'FDI_Document'	AS TableName
			, 1					AS SORT
			, 'ImportId', 'Employee_ID', 'Test Date/Time', 'ImportStatus', 'Exception', 'TableRef', 'DocumentType', 'Dir', 'FileName', 'AppVersion', 'SchemaVersion'
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL

	UNION ALL
	SELECT	3					AS TableSort
			, 'FDI_Document'	AS TableName
			, 2					AS SORT
			, CONVERT(VARCHAR(800), ImportId)	AS C1	-- ImportId			
			, Employee_ID		AS C2	-- Employee_ID
			, CONVERT(VARCHAR(10), TestDate, 101) + ' ' + CONVERT(VARCHAR(5), TestTime, 114) AS C3	-- TestDate	+ TestTime		
			, ImportStatus		AS C4	-- ImportStatus	
			, Exception			AS C5	-- Exception	
			, TableRef			AS C6	-- TableRef		
			, DocumentType		AS C7	-- DocumentType	
			, Dir				AS C8	-- Dir			
			, FileName			AS C9	-- FileName		
			, AppVersion		AS C10	-- AppVersion	
			, SchemaVersion		AS C11	-- SchemaVersion	
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
	FROM dbo.EXM_FDI_Document
	WHERE ImportId = @Importid

	UNION ALL
	SELECT	3					AS TableSort
			, 'FDI_Farnsworth'	AS TableName
			, 1					AS SORT
			, 'ImportId', 'Employee_ID', 'Test Date/Time', 'ImportStatus', 'Exception', 'Tech', 'TestData', 'Result', 'ExamKey', 'GroupKey', 'AppVersion', 'SchemaVersion'
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL

	UNION ALL
	SELECT	3					AS TableSort
			, 'FDI_Farnsworth'	AS TableName
			, 2					AS SORT
			, CONVERT(VARCHAR(800), ImportId)	AS C1	-- ImportId			
			, Employee_ID		AS C2	-- Employee_ID
			, CONVERT(VARCHAR(10), TestDate, 101) + ' ' + CONVERT(VARCHAR(5), TestTime, 114) AS C3	-- TestDate	+ TestTime		
			, ImportStatus		AS C4	-- ImportStatus	
			, Exception			AS C5	-- Exception	
			, Tech				AS C6	-- 
			, TestData			AS C7	-- 
			, CONVERT(VARCHAR(5), Result) AS C8	-- 
			, CONVERT(VARCHAR(5), ExamKey)	AS C9	-- 
			, CONVERT(VARCHAR(5), GroupKey)	AS C10	-- 
			, AppVersion		AS C11	-- 
			, SchemaVersion		AS C12	-- 
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
	FROM dbo.EXM_FDI_Farnsworth
	WHERE ImportId = @Importid

	UNION ALL
	SELECT	3					AS TableSort
			, 'FDI_Hearing'		AS TableName
			, 1					AS SORT
			, 'ImportId', 'Employee_ID', 'Test Date/Time', 'ImportStatus', 'Exception', 'Org2_ID', 'CCode', 'PCode', 'Test_Type', 'Left_500HZ', 'Left_1KHZ', 'Left_2KHZ', 'Left_3KHZ', 'Left_4KHZ', 'Left_6KHZ', 'Left_8KHZ', 'Right_500HZ', 'Right_1KHZ', 'Right_2KHZ', 'Right_3KHZ', 'Right_4KHZ', 'Right_6KHZ', 'Right_8KHZ', 'Right_1KHZRT', 'Left_Low_Range_Avg', 'Left_Mid_Range_Avg', 'Left_High_Range_Avg', 'Right_Low_Range_Avg', 'Right_Mid_Range_Avg', 'Right_High_Range_Avg', 'EarProtectionUsed', 'RecentNoiseExposure', 'RecentCold', 'RecentPhysicianVisit', 'HearingProtectionUsed', 'Noise_Exposure', 'Calibration_Date', 'Left_Oscope', 'Right_Oscope', 'Comment1', 'Comment2', 'Audiometer_Make', 'Audiometer_Model', 'Audiometer_Serial', 'Pass', 'ExamKey', 'GroupKey', 'AppVersion', 'SchemaVersion'

	UNION ALL
	SELECT	3					AS TableSort
			, 'FDI_Hearing'		AS TableName
			, 2					AS SORT
			, CONVERT(VARCHAR(800), ImportId)	AS C1	-- ImportId			
			, Employee_ID									AS C2	-- Employee_ID
			, CONVERT(VARCHAR(10), Test_Date, 101) + ' ' + CONVERT(VARCHAR(5), Test_Time, 114) AS C3	-- TestDate	+ TestTime		
			, ImportStatus									AS C4	-- ImportStatus	
			, Exception										AS C5	-- Exception	
			, Org2_ID										AS C6	-- Org2_ID				
			, CCode											AS C7	-- CCode					
			, PCode											AS C8	-- PCode					
			, Test_Type										AS C9	-- Test_Type				
			, CONVERT(VARCHAR(800), Left_500HZ)				AS C10	-- Left_500HZ			
			, CONVERT(VARCHAR(800), Left_1KHZ)				AS C11	-- Left_1KHZ				
			, CONVERT(VARCHAR(800), Left_2KHZ)				AS C12	-- Left_2KHZ				
			, CONVERT(VARCHAR(800), Left_3KHZ)				AS C13	-- Left_3KHZ				
			, CONVERT(VARCHAR(800), Left_4KHZ)				AS C14	-- Left_4KHZ				
			, CONVERT(VARCHAR(800), Left_6KHZ)				AS C15	-- Left_6KHZ				
			, CONVERT(VARCHAR(800), Left_8KHZ)				AS C16	-- Left_8KHZ				
			, CONVERT(VARCHAR(800), Right_500HZ)			AS C17	-- Right_500HZ			
			, CONVERT(VARCHAR(800), Right_1KHZ)				AS C18	-- Right_1KHZ			
			, CONVERT(VARCHAR(800), Right_2KHZ)				AS C19	-- Right_2KHZ			
			, CONVERT(VARCHAR(800), Right_3KHZ)				AS C20	-- Right_3KHZ			
			, CONVERT(VARCHAR(800), Right_4KHZ)				AS C21	-- Right_4KHZ			
			, CONVERT(VARCHAR(800), Right_6KHZ)				AS C22	-- Right_6KHZ			
			, CONVERT(VARCHAR(800), Right_8KHZ)				AS C23	-- Right_8KHZ			
			, CONVERT(VARCHAR(800), Right_1KHZRT)			AS C24	-- Right_1KHZRT			
			, CONVERT(VARCHAR(800), Left_Low_Range_Avg)		AS C25	-- Left_Low_Range_Avg	
			, CONVERT(VARCHAR(800), Left_Mid_Range_Avg)		AS C26	-- Left_Mid_Range_Avg	
			, CONVERT(VARCHAR(800), Left_High_Range_Avg)	AS C27	-- Left_High_Range_Avg	
			, CONVERT(VARCHAR(800), Right_Low_Range_Avg)	AS C28	-- Right_Low_Range_Avg	
			, CONVERT(VARCHAR(800), Right_Mid_Range_Avg)	AS C29	-- Right_Mid_Range_Avg	
			, CONVERT(VARCHAR(800), Right_High_Range_Avg)	AS C30	-- Right_High_Range_Avg	
			, EarProtectionUsed								AS C31	-- EarProtectionUsed		
			, RecentNoiseExposure							AS C32	-- RecentNoiseExposure	
			, RecentCold									AS C33	-- RecentCold			
			, RecentPhysicianVisit							AS C34	-- RecentPhysicianVisit	
			, HearingProtectionUsed							AS C35	-- HearingProtectionUsed	
			, CONVERT(VARCHAR(800), Noise_Exposure)			AS C36	-- Noise_Exposure		
			, CONVERT(VARCHAR(10), Calibration_Date, 101)	AS C37	-- Calibration_Date		
			, Left_Oscope									AS C38	-- Left_Oscope			
			, Right_Oscope									AS C39	-- Right_Oscope			
			, Comment1										AS C40	-- Comment1				
			, Comment2										AS C41	-- Comment2				
			, Audiometer_Make								AS C42	-- Audiometer_Make		
			, Audiometer_Model								AS C43	-- Audiometer_Model		
			, Audiometer_Serial								AS C44	-- Audiometer_Serial		
			, CONVERT(VARCHAR(800), Pass)					AS C45	-- Pass					
			, CONVERT(VARCHAR(800), ExamKey)				AS C46	-- ExamKey				
			, CONVERT(VARCHAR(800), GroupKey)				AS C47	-- GroupKey				
			, AppVersion									AS C48	-- AppVersion			
			, SchemaVersion									AS C49	-- SchemaVersion			
	FROM dbo.EXM_FDI_Hearing
	WHERE ImportId = @Importid

	UNION ALL
	SELECT	3					AS TableSort
			, 'FDI_QCS_Inbound'	AS TableName
			, 1					AS SORT
			, 'ImportId', 'ImportStatus', 'Exception', 'Employee_ID', 'Test Date/Time', 'AltTestTime', 'TableRef', 'OptionType', 'OptionId', 'OtherKey2', 'Tech', 'Created', 'LastModified', 'AppVersion', 'SchemaVersion'
			, NULL, NULL, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL

	UNION ALL
	SELECT	3					AS TableSort
			, 'FDI_QCS_Inbound'	AS TableName
			, 2					AS SORT
			, CONVERT(VARCHAR(800), ImportId)	AS C1	-- ImportId			
			, ImportStatus		AS C2	-- ImportStatus	
			, Exception			AS C3	-- Exception		
			, Employee_ID		AS C4	-- Employee_ID	
			, CONVERT(VARCHAR(10), TestDate, 101) + ' ' + CONVERT(VARCHAR(5), TestTime, 114) AS C5	-- TestDate	+ TestTime		
			, CONVERT(VARCHAR(5), AltTestTime, 114) AS C6	-- AltTestTime
			, TableRef			AS C7
			, OptionType		AS C8
			, OptionId			AS C9
			, OtherKey2			AS C10
			, Tech				AS C11
			, CONVERT(VARCHAR(10), Created, 101)		AS C12
			, CONVERT(VARCHAR(10), LastModified, 101)	AS C13
			, AppVersion		AS C14
			, SchemaVersion		AS C15
			, NULL, NULL, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
	FROM dbo.EXM_FDI_QCS_Inbound
	WHERE ImportId = @Importid

	UNION ALL
	SELECT	3					AS TableSort
			, 'FDI_Qualfit'	AS TableName
			, 1					AS SORT
			, 'ImportId', 'Employee_ID', 'Test Date/Time', 'ImportStatus', 'Exception', 'Test_Type', 'PPE_ID', 'Protocol', 'Exercise_Results', 'Overall_Pass', 'AppVersion', 'SchemaVersion'
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL

	UNION ALL
	SELECT	3					AS TableSort
			, 'FDI_Qualfit'	AS TableName
			, 2					AS SORT
			, CONVERT(VARCHAR(800), ImportId)	AS C1	-- ImportId			
			, Employee_ID	AS C2
			, CONVERT(VARCHAR(10), TestDate, 101) + ' ' + CONVERT(VARCHAR(5), TestTime, 114) AS C3	-- TestDate	+ TestTime		
			, ImportStatus		AS C4
			, Exception			AS C5
			, Test_Type			AS C6
			, CONVERT(VARCHAR(800), PPE_ID)		AS C7
			, CONVERT(VARCHAR(800), Protocol)	AS C8
			, Exercise_Results	AS C9
			, CONVERT(VARCHAR(800), Overall_Pass)	AS C10
			, AppVersion		AS C11
			, SchemaVersion		AS C12
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
	FROM dbo.EXM_FDI_Qualfit
	WHERE ImportId = @Importid

	UNION ALL
	SELECT	3						AS TableSort
			, 'FDI_RespFit'			AS TableName
			, 1						AS SORT
			, 'ImportId', 'Employee_ID', 'TestDate', 'ImportStatus', 'Exception', 'Operator', 'MaskBrand', 'MaskModel', 'MaskType', 'MaskSize', 'FitFactor', 'OverallEvaluation', 'NormBreathing', 'DeepBreathing', 'TurnHead', 'NodHead', 'Reading', 'Grimace', 'Bending', 'QuantitativeOverall', 'SerialNumber'
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL

	UNION ALL
	SELECT	3						AS TableSort
			, 'FDI_RespFit'			AS TableName
			, 2						AS SORT
			, CONVERT(VARCHAR(800), ImportId)	AS C1	-- ImportId			
			, Employee_ID			AS C2
			, CONVERT(VARCHAR(10), TestDate, 101) AS C3
			, ImportStatus			AS C4
			, Exception				AS C5
			, Operator				AS C6
			, MaskBrand				AS C7
			, MaskModel				AS C8
			, MaskType				AS C9
			, MaskSize				AS C10
			, FitFactor				AS C11
			, OverallEvaluation		AS C12
			, NormBreathing			AS C13
			, DeepBreathing			AS C14
			, TurnHead				AS C15
			, NodHead				AS C16
			, Reading				AS C17
			, Grimace				AS C18
			, Bending				AS C19
			, QuantitativeOverall	AS C20
			, SerialNumber			AS C21
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
	FROM dbo.EXM_FDI_RespFit
	WHERE ImportId = @Importid

	UNION ALL
	SELECT	3						AS TableSort
			, 'FDI_Spiro'			AS TableName
			, 1						AS SORT
			, 'ImportId', 'Spirometry_ID', 'Employee_ID', 'Test Date/Time', 'ImportStatus', 'Exception', 'Calibration', 'Satellite_Serial_Number', 'Patient_ID', 'Age', 'Height_Value', 'Height_Units', 'Race', 'Sex', 'Predict_Method', 'Predicted_FVC', 'Predicted_FEV1', 'Predicted_FEF_25_75', 'PDFPath', 'JSRPath', 'Tech', 'Created', 'LastModified', 'AppVersion', 'SchemaVersion'
			, NULL, NULL, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL

	UNION ALL
	SELECT	3						AS TableSort
			, 'FDI_Spiro'			AS TableName
			, 2						AS SORT
			, CONVERT(VARCHAR(800), ImportId)	AS C1	-- ImportId			
			, CONVERT(VARCHAR(800), Spirometry_ID)	AS C2
			, Employee_ID			AS C3
			, CONVERT(VARCHAR(10), TestDate, 101) + ' ' + CONVERT(VARCHAR(5), TestTime, 114) AS C4	-- TestDate	+ TestTime		
			, ImportStatus				AS C5
			, Exception					AS C6
			, Calibration				AS C7
			, Satellite_Serial_Number	AS C8
			, Patient_ID				AS C9
			, CONVERT(VARCHAR(800), Age)	AS C10
			, CONVERT(VARCHAR(800), Height_Value) AS C11
			, Height_Units			AS C12
			, Race					AS C13
			, Sex					AS C14
			, Predict_Method		AS C15
			, CONVERT(VARCHAR(800), Predicted_FVC)	AS C16
			, CONVERT(VARCHAR(800), Predicted_FEV1)	AS C17
			, CONVERT(VARCHAR(800), Predicted_FEF_25_75)	AS C18
			, PDFPath				AS C19
			, JSRPath				AS C20
			, Tech					AS C21
			, CONVERT(VARCHAR(10), Created, 101)		AS C22
			, CONVERT(VARCHAR(10), LastModified, 101)	AS C23
			, AppVersion			AS C24
			, SchemaVersion			AS C25
			, NULL, NULL, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
	FROM dbo.EXM_FDI_Spiro
	WHERE ImportId = @Importid

	UNION ALL
	SELECT	3						AS TableSort
			, 'FDI_Spiro_Effort'	AS TableName
			, 1						AS SORT
			, 'ImportId', 'Spirometry_ID', 'Test Date/Time', 'Effort_Rank_ID', 'Effort_Sequence_ID', 'ImportStatus', 'Exception', 'FVC', 'FEV1', 'FEV1_Percentage', 'FEF2575', 'PEFR', 'FEV_Half_1', 'FEV3', 'FEV6', 'FEF25', 'FEF50', 'FEF75', 'PIFR', 'FIF25', 'FIF50', 'FIF75', 'FIVC', 'FET', 'TPEF', 'VEZ', 'FVC_Percent_Predicted', 'FEV1_Percent_Predicted', 'FEF2575_Percent_Predicted', 'AppVersion', 'SchemaVersion'
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL

	UNION ALL
	SELECT	3						AS TableSort
			, 'FDI_Spiro_Effort'	AS TableName
			, 2						AS SORT
			, CONVERT(VARCHAR(800), ImportId)		AS C1	-- ImportId			
			, CONVERT(VARCHAR(800), Spirometry_ID)	AS C2
			, CONVERT(VARCHAR(10), Effort_Test_Date, 101) + ' ' + CONVERT(VARCHAR(5), Effort_Test_Time, 114) AS C3	-- TestDate	+ TestTime		
			, CONVERT(VARCHAR(800), Effort_Rank_ID)				AS C4
			, CONVERT(VARCHAR(800), Effort_Sequence_ID)			AS C5
			, ImportStatus										AS C6
			, Exception											AS C7
			, CONVERT(VARCHAR(800), FVC)						AS C8
			, CONVERT(VARCHAR(800), FEV1)						AS C9
			, CONVERT(VARCHAR(800), FEV1_Percentage)			AS C10
			, CONVERT(VARCHAR(800), FEF2575)					AS C11
			, CONVERT(VARCHAR(800), PEFR)						AS C12
			, CONVERT(VARCHAR(800), FEV_Half_1)					AS C13
			, CONVERT(VARCHAR(800), FEV3)						AS C14
			, CONVERT(VARCHAR(800), FEV6)						AS C15
			, CONVERT(VARCHAR(800), FEF25)						AS C16
			, CONVERT(VARCHAR(800), FEF50)						AS C17
			, CONVERT(VARCHAR(800), FEF75)						AS C18
			, CONVERT(VARCHAR(800), PIFR)						AS C19
			, CONVERT(VARCHAR(800), FIF25)						AS C20
			, CONVERT(VARCHAR(800), FIF50)						AS C21
			, CONVERT(VARCHAR(800), FIF75)						AS C22
			, CONVERT(VARCHAR(800), FIVC)						AS C23
			, CONVERT(VARCHAR(800), FET)						AS C24
			, CONVERT(VARCHAR(800), TPEF)						AS C25
			, CONVERT(VARCHAR(800), VEZ)						AS C26
			, CONVERT(VARCHAR(800), FVC_Percent_Predicted)		AS C27
			, CONVERT(VARCHAR(800), FEV1_Percent_Predicted)		AS C28
			, CONVERT(VARCHAR(800), FEF2575_Percent_Predicted)	AS C29
			, AppVersion				AS C30
			, SchemaVersion				AS C31
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
	FROM dbo.EXM_FDI_Spiro_Effort
	WHERE ImportId = @Importid

	UNION ALL
	SELECT	3						AS TableSort
			, 'FDI_Vision'			AS TableName
			, 1						AS SORT
			, 'ImportId', 'Employee_ID', 'Test Date/Time', 'ImportStatus', 'Exception', 'Tech', 'FarLeftAcuity', 'FarRightAcuity', 'FarBothAcuity', 'FarLeftValues', 'FarRightValues', 'FarBothValues', 'FarPass', 'ColorNumberCorrect', 'ColorNumberPossible', 'ColorValues', 'ColorPass', 'NearLeftAcuity', 'NearRightAcuity', 'NearBothAcuity', 'NearLeftValues', 'NearRightValues', 'NearBothValues', 'NearPass', 'RightHVF85', 'RightHVF70', 'RightHVF55', 'RightHVFNasal', 'LeftHVF85', 'LeftHVF70', 'LeftHVF55', 'LeftHVFNasal', 'NFPass', 'NPGlasses', 'ExamKey', 'GroupKey'
			, NULL, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL

	UNION ALL
	SELECT	3						AS TableSort
			, 'FDI_Vision'			AS TableName
			, 2						AS SORT
			, CONVERT(VARCHAR(800), ImportId)		AS C1	-- ImportId			
			, Employee_ID			AS C2
			, CONVERT(VARCHAR(10), TestDate, 101) + ' ' + CONVERT(VARCHAR(5), TestTime, 114) AS C3	-- TestDate	+ TestTime		
			, ImportStatus			AS C4
			, Exception				AS C5
			, Tech					AS C6
			, CONVERT(VARCHAR(800), FarLeftAcuity)	AS C7
			, CONVERT(VARCHAR(800), FarRightAcuity)	AS C8
			, CONVERT(VARCHAR(800), FarBothAcuity)	AS C9
			, FarLeftValues			AS C10
			, FarRightValues		AS C11
			, FarBothValues			AS C12
			, CONVERT(VARCHAR(800), FarPass)	AS C13
			, CONVERT(VARCHAR(800), ColorNumberCorrect)		AS C14
			, CONVERT(VARCHAR(800), ColorNumberPossible)	AS C15
			, ColorValues			AS C16
			, CONVERT(VARCHAR(800), ColorPass)			AS C17
			, CONVERT(VARCHAR(800), NearLeftAcuity)		AS C18
			, CONVERT(VARCHAR(800), NearRightAcuity)	AS C19
			, CONVERT(VARCHAR(800), NearBothAcuity)		AS C20
			, NearLeftValues		AS C21
			, NearRightValues		AS C22
			, NearBothValues		AS C23
			, CONVERT(VARCHAR(800), NearPass)		AS C24
			, CONVERT(VARCHAR(800), RightHVF85)		AS C25
			, CONVERT(VARCHAR(800), RightHVF70)		AS C26
			, CONVERT(VARCHAR(800), RightHVF55)		AS C27
			, CONVERT(VARCHAR(800), RightHVFNasal)	AS C28
			, CONVERT(VARCHAR(800), LeftHVF85)		AS C29
			, CONVERT(VARCHAR(800), LeftHVF70)		AS C30
			, CONVERT(VARCHAR(800), LeftHVF55)		AS C31
			, CONVERT(VARCHAR(800), LeftHVFNasal)	AS C32
			, CONVERT(VARCHAR(800), NFPass)			AS C33
			, CONVERT(VARCHAR(800), NPGlasses)		AS C34
			, CONVERT(VARCHAR(800), ExamKey)		AS C35
			, CONVERT(VARCHAR(800), GroupKey)		AS C36
			, NULL, NULL, NULL, NULL
			, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
	FROM dbo.EXM_FDI_Vision
	WHERE ImportId = @Importid

	UNION ALL
	SELECT	3						AS TableSort
			, 'FDI_VisionKeystone'	AS TableName
			, 1						AS SORT
			, 'ImportId', 'Employee_ID', 'Test Date/Time', 'ImportStatus', 'Exception', 'Tech', 'TypeTest', 'Far_Point_Corrective_Lenses_Worn', 'Far_Point_Both_Results', 'Far_Point_Right_Results', 'Far_Point_Left_Results', 'Far_Point_Acuity_Both', 'Far_Point_Acuity_Right', 'Far_Point_Acuity_Left', 'Far_Point_Pass', 'Near_Point_Corrective_Lenses_Worn', 'Near_Point_Both_Results', 'Near_Point_Right_Results', 'Near_Point_Left_Results', 'Near_Point_Acuity_Both', 'Near_Point_Acuity_Right', 'Near_Point_Acuity_Left', 'Near_Point_Pass', 'Stereo_Depth_Results', 'Stereo_Depth_Angle', 'Ishihara_Color_Results', 'Ishihara_Color_Possible', 'Ishihara_Color_Correct', 'Ishihara_Color_Pass', 'Peripheral_Right_85', 'Peripheral_Right_70', 'Peripheral_Right_55', 'Peripheral_Right_Nasal', 'Peripheral_Left_85', 'Peripheral_Left_70', 'Peripheral_Left_55', 'Peripheral_Left_Nasal', 'Peripheral_Pass', 'TISC_Red', 'TISC_Yellow', 'TISC_Blue', 'TISC_Green', 'TISC_Pass', 'AppVersion', 'SchemaVersion'
			, NULL, NULL, NULL, NULL

	UNION ALL
	SELECT	3						AS TableSort
			, 'FDI_VisionKeystone'	AS TableName
			, 2						AS SORT
			, CONVERT(VARCHAR(800), ImportId)		AS C1	-- ImportId			
			, Employee_ID			AS C2
			, CONVERT(VARCHAR(10), TestDate, 101) + ' ' + CONVERT(VARCHAR(5), TestTime, 114) AS C3	-- TestDate	+ TestTime		
			, ImportStatus								AS C4
			, Exception									AS C5
			, Tech										AS C6
			, TypeTest									AS C7
			, CONVERT(VARCHAR(800), Far_Point_Corrective_Lenses_Worn) AS C8
			, Far_Point_Both_Results					AS C9
			, Far_Point_Right_Results					AS C10
			, Far_Point_Left_Results					AS C11
			, CONVERT(VARCHAR(800), Far_Point_Acuity_Both)				AS C12
			, CONVERT(VARCHAR(800), Far_Point_Acuity_Right)				AS C13
			, CONVERT(VARCHAR(800), Far_Point_Acuity_Left)				AS C14
			, CONVERT(VARCHAR(800), Far_Point_Pass)						AS C15
			, CONVERT(VARCHAR(800), Near_Point_Corrective_Lenses_Worn)	AS C16
			, Near_Point_Both_Results					AS C17
			, Near_Point_Right_Results					AS C18
			, Near_Point_Left_Results					AS C19
			, CONVERT(VARCHAR(800), Near_Point_Acuity_Both)		AS C20
			, CONVERT(VARCHAR(800), Near_Point_Acuity_Right)	AS C21
			, CONVERT(VARCHAR(800), Near_Point_Acuity_Left)		AS C22
			, CONVERT(VARCHAR(800), Near_Point_Pass)			AS C23
			, Stereo_Depth_Results						AS C24
			, CONVERT(VARCHAR(800), Stereo_Depth_Angle)	AS C25
			, CONVERT(VARCHAR(800), Ishihara_Color_Results)		AS C26
			, CONVERT(VARCHAR(800), Ishihara_Color_Possible)	AS C27
			, CONVERT(VARCHAR(800), Ishihara_Color_Correct)		AS C28
			, CONVERT(VARCHAR(800), Ishihara_Color_Pass)		AS C29
			, CONVERT(VARCHAR(800), Peripheral_Right_85)		AS C30
			, CONVERT(VARCHAR(800), Peripheral_Right_70)		AS C31
			, CONVERT(VARCHAR(800), Peripheral_Right_55)		AS C32
			, CONVERT(VARCHAR(800), Peripheral_Right_Nasal)		AS C33
			, CONVERT(VARCHAR(800), Peripheral_Left_85)			AS C34
			, CONVERT(VARCHAR(800), Peripheral_Left_70)			AS C35
			, CONVERT(VARCHAR(800), Peripheral_Left_55)			AS C36
			, CONVERT(VARCHAR(800), Peripheral_Left_Nasal)		AS C37
			, CONVERT(VARCHAR(800), Peripheral_Pass)			AS C38
			, CONVERT(VARCHAR(800), TISC_Red)					AS C39
			, CONVERT(VARCHAR(800), TISC_Yellow)				AS C40
			, CONVERT(VARCHAR(800), TISC_Blue)					AS C41
			, CONVERT(VARCHAR(800), TISC_Green)					AS C42
			, CONVERT(VARCHAR(800), TISC_Pass)					AS C43
			, AppVersion								AS C44
			, SchemaVersion								AS C45
			, NULL, NULL, NULL, NULL
	FROM dbo.EXM_FDI_VisionKeystone
	WHERE ImportId = @Importid

	UNION ALL
	SELECT	3						AS TableSort
			, 'FDI_VisionTitmus'	AS TableName
			, 1						AS SORT
			, 'ImportId', 'Employee_ID', 'Test Date/Time', 'ImportStatus', 'Exception', 'Tech', 'Type_Test', 'Far_Point_Corrective_Lenses_Worn', 'Far_Point_Both_Results', 'Far_Point_Right_Results', 'Far_Point_Left_Results', 'Far_Point_Acuity_Both', 'Far_Point_Acuity_Right', 'Far_Point_Acuity_Left', 'Far_Point_Pass', 'Near_Point_Corrective_Lenses_Worn', 'Near_Point_Both_Results', 'Near_Point_Right_Results', 'Near_Point_Left_Results', 'Near_Point_Acuity_Both', 'Near_Point_Acuity_Right', 'Near_Point_Acuity_Left', 'Near_Point_Pass', 'Stereo_Depth_Results', 'Stereo_Depth_Angle', 'Ishihara_Color_Results', 'Ishihara_Color_Possible', 'Ishihara_Color_Correct', 'Ishihara_Color_Pass', 'Peripheral_Right_85', 'Peripheral_Right_70', 'Peripheral_Right_55', 'Peripheral_Right_Nasal', 'Peripheral_Left_85', 'Peripheral_Left_70', 'Peripheral_Left_55', 'Peripheral_Left_Nasal', 'Peripheral_Pass', 'TISC_Red', 'TISC_Yellow', 'TISC_Blue', 'TISC_Green', 'TISC_Pass', 'AppVersion', 'SchemaVersion'
			, NULL, NULL, NULL, NULL

	UNION ALL
	SELECT	3						AS TableSort
			, 'FDI_VisionTitmus'	AS TableName
			, 2						AS SORT
			, CONVERT(VARCHAR(800), ImportId)		AS C1	-- ImportId			
			, Employee_ID			AS C2
			, CONVERT(VARCHAR(10), TestDate, 101) + ' ' + CONVERT(VARCHAR(5), TestTime, 114) AS C3	-- TestDate	+ TestTime		
			, ImportStatus								AS C4
			, Exception									AS C5
			, Tech										AS C6
			, Type_Test									AS C7
			, CONVERT(VARCHAR(800), Far_Point_Corrective_Lenses_Worn) AS C8
			, Far_Point_Both_Results					AS C9
			, Far_Point_Right_Results					AS C10
			, Far_Point_Left_Results					AS C11
			, CONVERT(VARCHAR(800), Far_Point_Acuity_Both)	AS C12
			, CONVERT(VARCHAR(800), Far_Point_Acuity_Right)	AS C13
			, CONVERT(VARCHAR(800), Far_Point_Acuity_Left)	AS C14
			, CONVERT(VARCHAR(800), Far_Point_Pass)			AS C15
			, CONVERT(VARCHAR(800), Near_Point_Corrective_Lenses_Worn)	AS C16
			, Near_Point_Both_Results					AS C17
			, Near_Point_Right_Results					AS C18
			, Near_Point_Left_Results					AS C19
			, CONVERT(VARCHAR(800), Near_Point_Acuity_Both)		AS C20
			, CONVERT(VARCHAR(800), Near_Point_Acuity_Right)	AS C21
			, CONVERT(VARCHAR(800), Near_Point_Acuity_Left)		AS C22
			, CONVERT(VARCHAR(800), Near_Point_Pass)			AS C23
			, Stereo_Depth_Results						AS C24
			, CONVERT(VARCHAR(800), Stereo_Depth_Angle)	AS C25
			, Ishihara_Color_Results					AS C26
			, CONVERT(VARCHAR(800), Ishihara_Color_Possible)	AS C27
			, CONVERT(VARCHAR(800), Ishihara_Color_Correct)		AS C28
			, CONVERT(VARCHAR(800), Ishihara_Color_Pass)		AS C29
			, CONVERT(VARCHAR(800), Peripheral_Right_85)		AS C30
			, CONVERT(VARCHAR(800), Peripheral_Right_70)		AS C31
			, CONVERT(VARCHAR(800), Peripheral_Right_55)		AS C32
			, CONVERT(VARCHAR(800), Peripheral_Right_Nasal)		AS C33
			, CONVERT(VARCHAR(800), Peripheral_Left_85)			AS C34
			, CONVERT(VARCHAR(800), Peripheral_Left_70)			AS C35
			, CONVERT(VARCHAR(800), Peripheral_Left_55)			AS C36
			, CONVERT(VARCHAR(800), Peripheral_Left_Nasal)		AS C37
			, CONVERT(VARCHAR(800), Peripheral_Pass)			AS C38
			, CONVERT(VARCHAR(800), TISC_Red)					AS C39
			, CONVERT(VARCHAR(800), TISC_Yellow)				AS C40
			, CONVERT(VARCHAR(800), TISC_Blue)					AS C41
			, CONVERT(VARCHAR(800), TISC_Green)					AS C42
			, CONVERT(VARCHAR(800), TISC_Pass)					AS C43
			, AppVersion								AS C44
			, SchemaVersion								AS C45
			, NULL, NULL, NULL, NULL
	FROM dbo.EXM_FDI_VisionTitmus
	WHERE ImportId = @Importid


SELECT T.*
FROM #TBL_TEMP T
	INNER JOIN
		(	
			SELECT	DISTINCT TableName
			FROM #TBL_TEMP
			WHERE SORT = 2
		) T1 ON T1.TableName = T.TableName
ORDER BY TableSort
		, TableName
		, SORT
