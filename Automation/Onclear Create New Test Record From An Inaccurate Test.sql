DECLARE @SOURCE_XID			VARCHAR(25)
DECLARE @SOURCE_TESTDATE	DATETIME
DECLARE @DESTIN_XID			VARCHAR(25)

SET @SOURCE_XID			= '16364297'
SET @SOURCE_TESTDATE	= '2025-08-19 00:00:00.000'
SET @DESTIN_XID			= '16274161'

SELECT ORG2_ID, BIRTH_DATE, * FROM dbo.PERSONNEL WHERE EMPLOYEE_ID IN (@SOURCE_XID, @DESTIN_XID)

SELECT * FROM dbo.QUESTIONNAIRE WHERE EMPLOYEE_ID = @SOURCE_XID AND APPLY_DATE = @SOURCE_TESTDATE

SELECT * FROM dbo.QUESASK WHERE EMPLOYEE_ID = @SOURCE_XID AND APPLY_DATE = @SOURCE_TESTDATE

SELECT * FROM dbo.EXM_Clearance WHERE EMPLOYEE_ID = @SOURCE_XID	AND Test_Date = @SOURCE_TESTDATE


INSERT INTO dbo.QUESTIONNAIRE ([QUESTIONNAIRE_ID], [APPLY_DATE], [APPLY_TIME], [EMPLOYEE_ID], [MOD_USR_NAME], [MOD_DATE_TIME], [ESTAB_NUM], [ESTAB_ID], [INCIDENT_ID], [ORG0_NUM], [ORG0_ID], [ORG1_NUM], [ORG1_ID], [ORG2_NUM], [ORG2_ID], [ORG3_NUM], [ORG3_ID], [ORG4_NUM], [ORG4_ID], [ORG5_NUM], [ORG5_ID], [ORG6_NUM], [ORG6_ID], [ORG7_NUM], [ORG7_ID], [ORG8_NUM], [ORG8_ID], [ORG9_NUM], [ORG9_ID], [PROCTOR_ID], [NOTE], [VERSION_DATE], [BATCH_ID], [DOUBLE_CHECKED], [CHK_USR_NAME], [CHK_DATE_TIME], [REVIEW_USR_NAME_ID], [REVIEW_DATE], [REVIEW_LOCK], [REVIEW_NOTE], [T0])
SELECT [QUESTIONNAIRE_ID], [APPLY_DATE], [APPLY_TIME], @DESTIN_XID AS [EMPLOYEE_ID], [MOD_USR_NAME], [MOD_DATE_TIME], [ESTAB_NUM], [ESTAB_ID], [INCIDENT_ID], [ORG0_NUM], [ORG0_ID], [ORG1_NUM], [ORG1_ID], [ORG2_NUM], [ORG2_ID], [ORG3_NUM], [ORG3_ID], [ORG4_NUM], [ORG4_ID], [ORG5_NUM], [ORG5_ID], [ORG6_NUM], [ORG6_ID], [ORG7_NUM], [ORG7_ID], [ORG8_NUM], [ORG8_ID], [ORG9_NUM], [ORG9_ID], [PROCTOR_ID], [NOTE], [VERSION_DATE], [BATCH_ID], [DOUBLE_CHECKED], [CHK_USR_NAME], [CHK_DATE_TIME], [REVIEW_USR_NAME_ID], [REVIEW_DATE], [REVIEW_LOCK], [REVIEW_NOTE], [T0]
FROM dbo.QUESTIONNAIRE
WHERE EMPLOYEE_ID = @SOURCE_XID
	AND APPLY_DATE = @SOURCE_TESTDATE

INSERT INTO dbo.QUESASK ([QUESTIONNAIRE_ID], [APPLY_DATE], [APPLY_TIME], [EMPLOYEE_ID], [ORDER_L1], [ORDER_L2], [ORDER_L3], [ORDER_L4], [ORDER_L5], [ORDER_L6], [MOD_USR_NAME], [MOD_DATE_TIME], [QUESTION_ID], [ANSWER])
SELECT [QUESTIONNAIRE_ID], [APPLY_DATE], [APPLY_TIME], @DESTIN_XID AS [EMPLOYEE_ID], [ORDER_L1], [ORDER_L2], [ORDER_L3], [ORDER_L4], [ORDER_L5], [ORDER_L6], [MOD_USR_NAME], [MOD_DATE_TIME], [QUESTION_ID], [ANSWER]
FROM dbo.QUESASK
WHERE EMPLOYEE_ID = @SOURCE_XID
	AND APPLY_DATE = @SOURCE_TESTDATE

INSERT INTO dbo.EXM_Clearance ([Employee_ID], [Test_Date], [Test_Time], [Review_Category_ID], [Mod_Usr_Name], [Mod_Date_Time], [Org0_Num], [Org0_ID], [Org1_Num], [Org1_ID], [Org2_Num], [Org2_ID], [Org3_Num], [Org3_ID], [Org4_Num], [Org4_ID], [Org5_Num], [Org5_ID], [Org6_Num], [Org6_ID], [Org7_Num], [Org7_ID], [Org8_Num], [Org8_ID], [Org9_Num], [Org9_ID], [Batch_ID], [Protocol_ID], [Target_Minimum_Level_ID], [Level_ID], [Review_Responsibility], [Status], [Regulatory_Agency_ID], [Date_Initialized], [Date_Completed], [Issue_Display_Format], [Expired], [Ignore_As_Effective_Clearance], [Requested_HCP_Contact_Call], [Export_Flag], [Export_Date], [Questionnaire_ID], [Office_Use_Comments], [Questionnaire_Date_Time], [Client_Oriented_Comments], [Special_Processing_Code], [Medical_Review_Completed])
SELECT @DESTIN_XID AS [Employee_ID], [Test_Date], [Test_Time], [Review_Category_ID], [Mod_Usr_Name], [Mod_Date_Time], [Org0_Num], [Org0_ID], [Org1_Num], [Org1_ID], [Org2_Num], [Org2_ID], [Org3_Num], [Org3_ID], [Org4_Num], [Org4_ID], [Org5_Num], [Org5_ID], [Org6_Num], [Org6_ID], [Org7_Num], [Org7_ID], [Org8_Num], [Org8_ID], [Org9_Num], [Org9_ID], [Batch_ID], [Protocol_ID], [Target_Minimum_Level_ID], [Level_ID], [Review_Responsibility], [Status], [Regulatory_Agency_ID], [Date_Initialized], [Date_Completed], [Issue_Display_Format], [Expired], [Ignore_As_Effective_Clearance], [Requested_HCP_Contact_Call], [Export_Flag], [Export_Date], [Questionnaire_ID], [Office_Use_Comments], [Questionnaire_Date_Time], [Client_Oriented_Comments], [Special_Processing_Code], [Medical_Review_Completed]
FROM dbo.EXM_Clearance
WHERE EMPLOYEE_ID = @SOURCE_XID
	AND Test_Date = @SOURCE_TESTDATE


DELETE FROM dbo.QUESASK		WHERE EMPLOYEE_ID = @SOURCE_XID and APPLY_DATE = @SOURCE_TESTDATE
DELETE FROM dbo.QUESTIONNAIRE	WHERE EMPLOYEE_ID = @SOURCE_XID and APPLY_DATE = @SOURCE_TESTDATE
DELETE FROM dbo.EXM_Clearance WHERE EMPLOYEE_ID = @SOURCE_XID and Test_Date = @SOURCE_TESTDATE
