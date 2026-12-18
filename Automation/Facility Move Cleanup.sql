USE [DataPipe_PROD]
GO

	DECLARE	@SOURCE_ORG2_ID	VARCHAR(12)	= NULL
	DECLARE	@SOURCE_ORG9_ID	VARCHAR(12)	= NULL
	DECLARE	@DESTIN_ORG2_ID	VARCHAR(12)	= NULL
	DECLARE	@DESTIN_ORG9_ID	VARCHAR(12)	= NULL

	SET	@SOURCE_ORG2_ID = '110167'
	SET	@SOURCE_ORG9_ID = '301980'
	SET	@DESTIN_ORG2_ID = '161498'
	SET	@DESTIN_ORG9_ID = '319334'

	--SELECT * FROM dbo.EXM_FACILITY_COPYMERGE_LOG WHERE DESTIN_ORG9_id = @DESTIN_ORG9_ID
/*
	DECLARE	@DESTIN_ORG9_NAME	VARCHAR(50)
	DECLARE @VAR_WO_No			VARCHAR(20)
	DECLARE @VAR_ServiceStart	DATETIME
	DECLARE @VAR_ServiceEnd		DATETIME
	DECLARE @VAR_ServiceType	VARCHAR(20)
	DECLARE @VAR_RegionNo		VARCHAR(20)
	DECLARE @VAR_CurrentUser	VARCHAR(20)

	SET @VAR_ServiceStart	= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
	SET @VAR_ServiceEnd		= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
	SET @VAR_ServiceType	= 'DATASVCS'
	SET @VAR_CurrentUser	= 'FACILITY COPY'

	--========================================================================================================================================
	-- Create new WO
	--========================================================================================================================================
	PRINT 'Create New WO for ' + @DESTIN_ORG9_ID

	-- Get the Region Number based on the Customer
	SET @VAR_RegionNo = (	SELECT TOP 1 RR.region_no
							FROM EXM_NAVISION.dbo.Examinetics$region_rule RR
								INNER JOIN EXM_NAVISION.dbo.Examinetics$region_mgmt RM ON RM.region_no = RR.region_no
							WHERE RR.type = 'CUSTOMER'
								AND RR.target = @DESTIN_ORG2_ID
								AND COALESCE(NULLIF(RM.date_start, '17530101'), '99991231') <= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
								AND COALESCE(NULLIF(RM.date_stop, '17530101'), '99991231') > CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
							ORDER BY RM.priority 
									, RM.date_start desc)

	IF @VAR_RegionNo IS NULL
	BEGIN
		-- Get the Region Number based on the Company
		SET @VAR_RegionNo = (	SELECT TOP 1 RR.region_no
								FROM EXM_NAVISION.dbo.Examinetics$region_rule RR
									INNER JOIN EXM_NAVISION.dbo.Examinetics$region_mgmt RM ON RM.region_no = RR.region_no
								WHERE RR.type = 'COMPANY'
									AND RR.target = @DESTIN_ORG2_ID
									AND COALESCE(NULLIF(RM.date_start, '17530101'), '99991231') <= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
									AND COALESCE(NULLIF(RM.date_stop, '17530101'), '99991231') > CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
								ORDER BY RM.priority 
										, RM.date_start desc)
	END
			
	IF @VAR_RegionNo IS NULL
	BEGIN
		-- Get the Region Number based on the ZIPCODE
		SET @VAR_RegionNo = (	SELECT TOP 1 RR.region_no
								FROM EXM_NAVISION.dbo.Examinetics$Customer C 
									INNER JOIN EXM_NAVISION.dbo.Examinetics$region_rule RR 
											INNER JOIN EXM_NAVISION.dbo.Examinetics$region_mgmt RM ON RM.region_no = RR.region_no
										ON RR.target = C.[Post Code]
											AND RR.type = 'ZIPCODE'
											AND COALESCE(NULLIF(RM.date_start, '17530101'), '99991231') <= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
											AND COALESCE(NULLIF(RM.date_stop, '17530101'), '99991231') > CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
								WHERE C.company_no = @DESTIN_ORG2_ID
								ORDER BY RM.priority 
										, RM.date_start desc)
	END

	IF @VAR_RegionNo IS NULL
	BEGIN
		-- Get the Region Number based on the STATE
		SET @VAR_RegionNo = (	SELECT TOP 1 RR.region_no
								FROM EXM_NAVISION.dbo.Examinetics$Customer C
									INNER JOIN EXM_NAVISION.dbo.Examinetics$region_rule RR 
											INNER JOIN EXM_NAVISION.dbo.Examinetics$region_mgmt RM ON RM.region_no = RR.region_no
										ON RR.target = C.County
											AND RR.type = 'STATE'
											AND COALESCE(NULLIF(RM.date_start, '17530101'), '99991231') <= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
											AND COALESCE(NULLIF(RM.date_stop, '17530101'), '99991231') > CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
								WHERE C.company_no = @DESTIN_ORG2_ID
								ORDER BY RM.priority 
										, RM.date_start desc)
	END

	IF @VAR_RegionNo IS NULL
	BEGIN
		SET @VAR_RegionNo = ''
	END

	-- dbo.[Examinetics$Work Order Header]
	PRINT 'Create WO in [Examinetics$Work Order Header] ' + CONVERT(VARCHAR(27), GETDATE()) 
	-- Parameters Customer No, Account Administrator, Service Start Date, Service End Date, Service Type, Region No
	EXEC dbo.up_EXM_WorkorderInsert @DESTIN_ORG9_ID, @VAR_CurrentUser, @VAR_ServiceStart, @VAR_ServiceEnd, @VAR_ServiceType, @VAR_RegionNo, @WO_No = @VAR_WO_No OUTPUT

	EXEC dbo.up_EXM_WorkorkorderCustomerInsert @VAR_WO_No, @DESTIN_ORG9_ID 

	EXEC dbo.up_EXM_WorkorderLineInsert_DMS_5034_Only @VAR_WO_No, @DESTIN_ORG9_ID

	--=======================================================================================================================================================
	-- Batch Creation
	--=======================================================================================================================================================
	PRINT 'Start Batch Creation ' + CONVERT(VARCHAR(27), GETDATE())
	BEGIN TRANSACTION
		
	DECLARE @BatchCount				INT 
	DECLARE @BatchCurrentNumberOUT	INT
	DECLARE @BatchNewSerialNumberLow INT

	EXEC dbo.up_EXM_GetSerialNumber 'BATCH', 1, @BatchCurrentNumberOUT OUTPUT

	IF @BatchCurrentNumberOUT <= 0 
	BEGIN
		PRINT 'ERROR: Could not acquire new IDs for new batch.' 
		RETURN
	END

	INSERT INTO dbo.BATCH (BATCH_ID, MOD_USR_NAME, MOD_DATE_TIME, DESCRIPTION, WO_No, Source_Type, Source_Detail, Company_No)
		SELECT	@BatchCurrentNumberOUT			AS BATCH_ID
				, @VAR_CurrentUser				AS MOD_USR_NAME
				, GETDATE()						AS MOD_DATE_TIME
				, 'FACILITY COPY AND MERGE'		AS DESCRIPTION
				, @VAR_WO_No					AS WO_No
				, 'OTHER'						AS Source_Type
				, 'COPY FROM COMPANY:' + @SOURCE_ORG2_ID + 'FACILITY:' + @SOURCE_ORG9_ID AS Source_Detail
				, @DESTIN_ORG2_ID				AS Company_No
	COMMIT


	UPDATE EXM_NAVISION.dbo.[Examinetics$Work Order Header]
	SET Closed = 1
		, date_closed = @VAR_ServiceEnd
		, Status = 'CLOSED'
		, Modified_By = 'FACILITY.COPY'
		, Modified_Date = @VAR_ServiceEnd 
	WHERE No_ = @VAR_WO_No

	PRINT 'Facility copy successful - WO ' + @VAR_WO_No + ' BATCH ' + CONVERT(VARCHAR(20), @BatchCurrentNumberOUT)
*/
--SELECT * FROM dbo.BATCH WHERE WO_No = '762938'
/*
--=====================================================================================
--  Identify new employees created after the original facility copy 
-- Change the ORG2_ID, ORG9_ID and BATCH_ID
--=====================================================================================
--SELECT *
UPDATE H
SET MOD_DATE_TIME = GETDATE()
	, MOD_USR_NAME = SYSTEM_USER
	, ORG2_ID = @DESTIN_ORG2_ID
	, ORG9_ID = @DESTIN_ORG9_ID
	, BATCH_ID = '5069296'
FROM dbo.HEARING H
	INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
	LEFT OUTER JOIN dbo.EXM_FACILITY_COPY_PERS_LOG FP ON FP.SOURCE_EMPLOYEE_ID  = H.EMPLOYEE_ID
WHERE B.WO_No = '708025'
	AND FP.SOURCE_EMPLOYEE_ID IS NULL

--SELECT *
UPDATE H
SET MOD_DATE_TIME = GETDATE()
	, MOD_USR_NAME = SYSTEM_USER
	, ORG2_ID = @DESTIN_ORG2_ID
	, ORG9_ID = @DESTIN_ORG9_ID
	, BATCH_ID = '5069296'
FROM dbo.QUESTIONNAIRE H
	INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
	LEFT OUTER JOIN dbo.EXM_FACILITY_COPY_PERS_LOG FP ON FP.SOURCE_EMPLOYEE_ID  = H.EMPLOYEE_ID
WHERE B.WO_No = '708025'
	AND FP.SOURCE_EMPLOYEE_ID IS NULL
*/

/*
--=====================================================================================
--  Identify mapped employees and add new HEARING tests
--=====================================================================================
INSERT INTO dbo.HEARING ([EMPLOYEE_ID], [TEST_DATE], [TEST_TIME], [MOD_USR_NAME], [MOD_DATE_TIME], [ESTAB_NUM], [ESTAB_ID], [ORG0_NUM], [ORG0_ID], [ORG1_NUM], [ORG1_ID], [ORG2_NUM], [ORG2_ID], [ORG3_NUM], [ORG3_ID], [ORG4_NUM], [ORG4_ID], [ORG5_NUM], [ORG5_ID], [ORG6_NUM], [ORG6_ID], [ORG7_NUM], [ORG7_ID], [ORG8_NUM], [ORG8_ID], [ORG9_NUM], [ORG9_ID], [TEST_TYPE], [PROTECTION_USED], [INSTRUMENT_ID], [NOISE_EXPOSURE], [UNPROTECTED_EXPOSURE], [PROVIDER_ID], [VENDOR_ID], [TEST_NOTES], [LEFT_250HZ], [LEFT_500HZ], [LEFT_750HZ], [LEFT_1KHZ], [LEFT_2KHZ], [LEFT_3KHZ], [LEFT_4KHZ], [LEFT_6KHZ], [LEFT_8KHZ], [LEFT_1KHZRT], [RIGHT_250HZ], [RIGHT_500HZ], [RIGHT_750HZ], [RIGHT_1KHZ], [RIGHT_2KHZ], [RIGHT_3KHZ], [RIGHT_4KHZ], [RIGHT_6KHZ], [RIGHT_8KHZ], [RIGHT_1KHZRT], [LEFT_VOLUME], [LEFT_PEAK_PRESSURE], [LEFT_ME_PRESSURE], [LEFT_TYMP_TYPE], [LEFT_OSCOPE], [RIGHT_VOLUME], [RIGHT_PEAK_PRESSURE], [RIGHT_ME_PRESSURE], [RIGHT_TYMP_TYPE], [RIGHT_OSCOPE], [SRT], [SDISC], [SDB], [SHIFT_ESTAB_NUM], [SHIFT_ESTAB_ID], [SHIFT_ID], [WORKFLOW_ID], [MASTER_FORM_ID], [BATCH_ID], [DOUBLE_CHECKED], [CHK_USR_NAME], [CHK_DATE_TIME], [REVIEW_USR_NAME_ID], [REVIEW_DATE], [REVIEW_LOCK], [REVIEW_NOTE], [T0], [T1], [D1], [Daily_Validation_ID], [Ambient_Noise_Certification_ID], [Proctor_Name], [Proctor_CAOHC_No], [EXM_Instrument_ID])
SELECT FP.NEW_EMPLOYEE_ID AS [EMPLOYEE_ID], H.[TEST_DATE], H.[TEST_TIME], SYSTEM_USER AS [MOD_USR_NAME], GETDATE() AS [MOD_DATE_TIME], H.[ESTAB_NUM], H.[ESTAB_ID]
		, H.[ORG0_NUM], H.[ORG0_ID], H.[ORG1_NUM], H.[ORG1_ID], H.[ORG2_NUM], @DESTIN_ORG2_ID AS [ORG2_ID], H.[ORG3_NUM], H.[ORG3_ID], H.[ORG4_NUM], H.[ORG4_ID]
		, H.[ORG5_NUM], H.[ORG5_ID], H.[ORG6_NUM], H.[ORG6_ID], H.[ORG7_NUM], H.[ORG7_ID], H.[ORG8_NUM], H.[ORG8_ID], H.[ORG9_NUM], @DESTIN_ORG9_ID AS [ORG9_ID]
		, [TEST_TYPE], [PROTECTION_USED], [INSTRUMENT_ID], [NOISE_EXPOSURE], [UNPROTECTED_EXPOSURE], [PROVIDER_ID], [VENDOR_ID], [TEST_NOTES]
		, [LEFT_250HZ], [LEFT_500HZ], [LEFT_750HZ], [LEFT_1KHZ], [LEFT_2KHZ], [LEFT_3KHZ], [LEFT_4KHZ], [LEFT_6KHZ], [LEFT_8KHZ], [LEFT_1KHZRT]
		, [RIGHT_250HZ], [RIGHT_500HZ], [RIGHT_750HZ], [RIGHT_1KHZ], [RIGHT_2KHZ], [RIGHT_3KHZ], [RIGHT_4KHZ], [RIGHT_6KHZ], [RIGHT_8KHZ], [RIGHT_1KHZRT]
		, [LEFT_VOLUME], [LEFT_PEAK_PRESSURE], [LEFT_ME_PRESSURE], [LEFT_TYMP_TYPE], [LEFT_OSCOPE], [RIGHT_VOLUME], [RIGHT_PEAK_PRESSURE], [RIGHT_ME_PRESSURE]
		, [RIGHT_TYMP_TYPE], [RIGHT_OSCOPE], [SRT], [SDISC], [SDB], H.[SHIFT_ESTAB_NUM], H.[SHIFT_ESTAB_ID], H.[SHIFT_ID], [WORKFLOW_ID], [MASTER_FORM_ID]
		, '5069296' AS [BATCH_ID], [DOUBLE_CHECKED], [CHK_USR_NAME], [CHK_DATE_TIME], [REVIEW_USR_NAME_ID], [REVIEW_DATE], [REVIEW_LOCK], [REVIEW_NOTE], [T0], [T1], [D1]
		, [Daily_Validation_ID], [Ambient_Noise_Certification_ID], [Proctor_Name], [Proctor_CAOHC_No], [EXM_Instrument_ID]
FROM dbo.HEARING H
	INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
	INNER JOIN dbo.EXM_FACILITY_COPY_PERS_LOG FP ON FP.SOURCE_EMPLOYEE_ID  = H.EMPLOYEE_ID
WHERE B.WO_No = '708025'

INSERT INTO [dbo].[EXM_Hearing]([EMPLOYEE_ID], [TEST_DATE], [TEST_TIME], SYSTEM_USER AS [MOD_USR_NAME], GETDATE() AS [MOD_DATE_TIME], [Test_Year], [Test_Reason], [Age], [Left_Mid_Range_Avg], [Left_Mid_Range_Avg_Age_Corr], [Left_10dB_Change], [Left_10dB_Change_Age_Corr], [Left_25dB_Change], [Left_25dB_Change_Age_Corr], [Left_10dB_Shift], [Left_10dB_Shift_Age_Corr], [Left_25dB_Shift], [Left_25dB_Shift_Age_Corr], [Left_10dB_Baseline], [Left_10dB_Baseline_Age_Corr], [Left_25dB_Baseline], [Left_25dB_Baseline_Age_Corr], [Left_Impairment], [Left_Baseline_Eligible], [Right_Mid_Range_Avg], [Right_Mid_Range_Avg_Age_Corr], [Right_10dB_Change], [Right_10dB_Change_Age_Corr], [Right_25dB_Change], [Right_25dB_Change_Age_Corr], [Right_10dB_Shift], [Right_10dB_Shift_Age_Corr], [Right_25dB_Shift], [Right_25dB_Shift_Age_Corr], [Right_10dB_Baseline], [Right_10dB_Baseline_Age_Corr], [Right_25dB_Baseline], [Right_25dB_Baseline_Age_Corr], [Right_Impairment], [Right_Baseline_Eligible], [Binaural_Impairment], [Impairment_Formula], [Profile_State], [Profile_State_Revision_Date], [Left_10dB_BL_Revision_Date], [Left_10dB_BL_Revision_Date_Age_Corr], [Left_25dB_BL_Revision_Date], [Left_25dB_BL_Revision_Date_Age_Corr], [Left_10dB_BL_Revision_Name], [Left_10dB_BL_Revision_Name_Age_Corr], [Left_25dB_BL_Revision_Name], [Left_25dB_BL_Revision_Name_Age_Corr], [Left_10dB_BL_Revision_Reason], [Left_10dB_BL_Revision_Reason_Age_Corr], [Left_25dB_BL_Revision_Reason], [Left_25dB_BL_Revision_Reason_Age_Corr], [Right_10dB_BL_Revision_Date], [Right_10dB_BL_Revision_Date_Age_Corr], [Right_25dB_BL_Revision_Date], [Right_25dB_BL_Revision_Date_Age_Corr], [Right_10dB_BL_Revision_Name], [Right_10dB_BL_Revision_Name_Age_Corr], [Right_25dB_BL_Revision_Name], [Right_25dB_BL_Revision_Name_Age_Corr], [Right_10dB_BL_Revision_Reason], [Right_10dB_BL_Revision_Reason_Age_Corr], [Right_25dB_BL_Revision_Reason], [Right_25dB_BL_Revision_Reason_Age_Corr], [Left_STS], [Left_STS_Change], [Left_STS_Shift], [Left_STS_Baseline], [Left_STS_Revision_Date], [Left_STS_Revision_Name], [Left_STS_Revision_Reason], [Right_STS], [Right_STS_Change], [Right_STS_Shift], [Right_STS_Baseline], [Right_STS_Revision_Date], [Right_STS_Revision_Name], [Right_STS_Revision_Reason], [Left_PR], [Left_PR_Change], [Left_PR_Shift], [Left_PR_Baseline], [Left_PR_Revision_Date], [Left_PR_Revision_Name], [Left_PR_Revision_Reason], [Right_PR], [Right_PR_Change], [Right_PR_Shift], [Right_PR_Baseline], [Right_PR_Revision_Date], [Right_PR_Revision_Name], [Right_PR_Revision_Reason], [Age_Correction_Applied], [Age_Correction_Factor], [Date_Created], [Date_Work_Relatedness_Evaluation_Received], [Left_10dB_Age_Correction_Factor], [Left_25dB_Age_Correction_Factor], [Right_10dB_Age_Correction_Factor], [Right_25dB_Age_Correction_Factor], [Baseline_Revision_Notes], [Left_10dB_BL_DateTime], [Left_25dB_BL_DateTime], [Right_10dB_BL_DateTime], [Right_25dB_BL_DateTime])
SELECT FP.NEW_EMPLOYEE_ID AS [EMPLOYEE_ID], EH.[TEST_DATE], EH.[TEST_TIME], EH.[MOD_USR_NAME], EH.[MOD_DATE_TIME], [Test_Year], [Test_Reason], [Age], [Left_Mid_Range_Avg], [Left_Mid_Range_Avg_Age_Corr]
		, [Left_10dB_Change], [Left_10dB_Change_Age_Corr], [Left_25dB_Change], [Left_25dB_Change_Age_Corr], [Left_10dB_Shift], [Left_10dB_Shift_Age_Corr], [Left_25dB_Shift], [Left_25dB_Shift_Age_Corr], [Left_10dB_Baseline]
		, [Left_10dB_Baseline_Age_Corr], [Left_25dB_Baseline], [Left_25dB_Baseline_Age_Corr], [Left_Impairment], [Left_Baseline_Eligible], [Right_Mid_Range_Avg], [Right_Mid_Range_Avg_Age_Corr]
		, [Right_10dB_Change], [Right_10dB_Change_Age_Corr], [Right_25dB_Change], [Right_25dB_Change_Age_Corr], [Right_10dB_Shift], [Right_10dB_Shift_Age_Corr], [Right_25dB_Shift]
		, [Right_25dB_Shift_Age_Corr], [Right_10dB_Baseline], [Right_10dB_Baseline_Age_Corr], [Right_25dB_Baseline], [Right_25dB_Baseline_Age_Corr], [Right_Impairment], [Right_Baseline_Eligible]
		, [Binaural_Impairment], [Impairment_Formula], [Profile_State], [Profile_State_Revision_Date]
		, [Left_10dB_BL_Revision_Date], [Left_10dB_BL_Revision_Date_Age_Corr], [Left_25dB_BL_Revision_Date], [Left_25dB_BL_Revision_Date_Age_Corr], [Left_10dB_BL_Revision_Name], [Left_10dB_BL_Revision_Name_Age_Corr]
		, [Left_25dB_BL_Revision_Name], [Left_25dB_BL_Revision_Name_Age_Corr], [Left_10dB_BL_Revision_Reason], [Left_10dB_BL_Revision_Reason_Age_Corr], [Left_25dB_BL_Revision_Reason], [Left_25dB_BL_Revision_Reason_Age_Corr]
		, [Right_10dB_BL_Revision_Date], [Right_10dB_BL_Revision_Date_Age_Corr], [Right_25dB_BL_Revision_Date], [Right_25dB_BL_Revision_Date_Age_Corr], [Right_10dB_BL_Revision_Name], [Right_10dB_BL_Revision_Name_Age_Corr]
		, [Right_25dB_BL_Revision_Name], [Right_25dB_BL_Revision_Name_Age_Corr], [Right_10dB_BL_Revision_Reason], [Right_10dB_BL_Revision_Reason_Age_Corr], [Right_25dB_BL_Revision_Reason], [Right_25dB_BL_Revision_Reason_Age_Corr]
		, [Left_STS], [Left_STS_Change], [Left_STS_Shift], [Left_STS_Baseline], [Left_STS_Revision_Date], [Left_STS_Revision_Name], [Left_STS_Revision_Reason], [Right_STS], [Right_STS_Change], [Right_STS_Shift], [Right_STS_Baseline], [Right_STS_Revision_Date], [Right_STS_Revision_Name], [Right_STS_Revision_Reason]
		, [Left_PR], [Left_PR_Change], [Left_PR_Shift], [Left_PR_Baseline], [Left_PR_Revision_Date], [Left_PR_Revision_Name], [Left_PR_Revision_Reason]
		, [Right_PR], [Right_PR_Change], [Right_PR_Shift], [Right_PR_Baseline], [Right_PR_Revision_Date], [Right_PR_Revision_Name], [Right_PR_Revision_Reason]
		, [Age_Correction_Applied], [Age_Correction_Factor], EH.[Date_Created], [Date_Work_Relatedness_Evaluation_Received], [Left_10dB_Age_Correction_Factor], [Left_25dB_Age_Correction_Factor]
		, [Right_10dB_Age_Correction_Factor], [Right_25dB_Age_Correction_Factor], [Baseline_Revision_Notes], [Left_10dB_BL_DateTime], [Left_25dB_BL_DateTime], [Right_10dB_BL_DateTime], [Right_25dB_BL_DateTime]
FROM dbo.HEARING H
	INNER JOIN dbo.EXM_HEARING EH ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
							AND EH.TEST_DATE = H.TEST_DATE
							AND EH.TEST_TIME = H.TEST_TIME
	INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
	INNER JOIN dbo.EXM_FACILITY_COPY_PERS_LOG FP ON FP.SOURCE_EMPLOYEE_ID  = H.EMPLOYEE_ID
WHERE B.WO_No = '708025'

INSERT INTO [dbo].[EXM_MedicalReviewIssues] ([Employee_ID], [Test_Date], [Test_Time], [Review_Category_ID], [Type_ID], [Level_ID], [Clearance_Issue_Result_Name], [Clearance_Issue_Result], [Clearance_Print_Flag], [Clearance_Effective_Level_Flag], [Hearing_Ears_Affected], [Date_Created], [Name_Creator], [Clearance_Rule_Type])
SELECT FP.NEW_EMPLOYEE_ID AS [Employee_ID], EH.[Test_Date], EH.[Test_Time], [Review_Category_ID], [Type_ID], [Level_ID], [Clearance_Issue_Result_Name], [Clearance_Issue_Result], [Clearance_Print_Flag], [Clearance_Effective_Level_Flag], [Hearing_Ears_Affected], EH.[Date_Created], [Name_Creator], [Clearance_Rule_Type]
FROM dbo.HEARING H
	INNER JOIN dbo.EXM_MedicalReviewIssues EH ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
							AND EH.TEST_DATE = H.TEST_DATE
							AND EH.TEST_TIME = H.TEST_TIME
	INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
	INNER JOIN dbo.EXM_FACILITY_COPY_PERS_LOG FP ON FP.SOURCE_EMPLOYEE_ID  = H.EMPLOYEE_ID
WHERE B.WO_No = '708025'

INSERT INTO [dbo].[EXM_MedicalReviewFindings]([Employee_ID], [Test_Date], [Test_Time], [Review_Category_ID], [Review_Issue_ID], [Reviewer_Name], [Review_Date], [Reviewer_Role], [Review_Action], [Review_Status], [ReviewComments], [Clearance_Effective_Level_Flag], [Clearance_Not_Reached], [Date_Created], [Name_Creator])
SELECT FP.NEW_EMPLOYEE_ID AS [Employee_ID], EH.[Test_Date], EH.[Test_Time], EH.[Review_Category_ID], MRI.Issue_ID AS [Review_Issue_ID], EH.[Reviewer_Name], EH.[Review_Date], EH.[Reviewer_Role], EH.[Review_Action], EH.[Review_Status], EH.[ReviewComments], EH.[Clearance_Effective_Level_Flag], EH.[Clearance_Not_Reached], EH.[Date_Created], EH.[Name_Creator]
FROM dbo.HEARING H
	INNER JOIN dbo.EXM_MedicalReviewFindings EH ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
							AND EH.TEST_DATE = H.TEST_DATE
							AND EH.TEST_TIME = H.TEST_TIME
	INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
	INNER JOIN dbo.EXM_FACILITY_COPY_PERS_LOG FP ON FP.SOURCE_EMPLOYEE_ID  = H.EMPLOYEE_ID
	INNER JOIN dbo.EXM_MedicalReviewIssues MRI ON MRI.EMPLOYEE_ID = FP.NEW_EMPLOYEE_ID
							AND MRI.TEST_DATE = H.TEST_DATE
							AND MRI.TEST_TIME = H.TEST_TIME
WHERE B.WO_No = '708025'


--SELECT *
--FROM dbo.HEARING H
--	INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
--	INNER JOIN dbo.EXM_FACILITY_COPY_PERS_LOG FP ON FP.SOURCE_EMPLOYEE_ID  = H.EMPLOYEE_ID
--WHERE B.WO_No = '708025'

*/
--=====================================================================================
--  Identify mapped employees and add new QUESTIONNAIRE tests
--=====================================================================================
INSERT INTO dbo.QUESTIONNAIRE ([QUESTIONNAIRE_ID], [APPLY_DATE], [APPLY_TIME], [EMPLOYEE_ID], [MOD_USR_NAME], [MOD_DATE_TIME], [ESTAB_NUM], [ESTAB_ID], [INCIDENT_ID], [ORG0_NUM], [ORG0_ID], [ORG1_NUM], [ORG1_ID], [ORG2_NUM], [ORG2_ID], [ORG3_NUM], [ORG3_ID], [ORG4_NUM], [ORG4_ID], [ORG5_NUM], [ORG5_ID], [ORG6_NUM], [ORG6_ID], [ORG7_NUM], [ORG7_ID], [ORG8_NUM], [ORG8_ID], [ORG9_NUM], [ORG9_ID], [PROCTOR_ID], [NOTE], [VERSION_DATE], [BATCH_ID], [DOUBLE_CHECKED], [CHK_USR_NAME], [CHK_DATE_TIME], [REVIEW_USR_NAME_ID], [REVIEW_DATE], [REVIEW_LOCK], [REVIEW_NOTE], [T0])
SELECT Q.[QUESTIONNAIRE_ID], Q.[APPLY_DATE], Q.[APPLY_TIME], FP.NEW_EMPLOYEE_ID AS [EMPLOYEE_ID], SYSTEM_USER AS [MOD_USR_NAME], GETDATE() AS [MOD_DATE_TIME],  Q.[ESTAB_NUM],  Q.[ESTAB_ID],  Q.[INCIDENT_ID]
		,  Q.[ORG0_NUM],  Q.[ORG0_ID],  Q.[ORG1_NUM],  Q.[ORG1_ID],  Q.[ORG2_NUM], @DESTIN_ORG2_ID AS [ORG2_ID],  Q.[ORG3_NUM],  Q.[ORG3_ID],  Q.[ORG4_NUM],  Q.[ORG4_ID],  Q.[ORG5_NUM],  Q.[ORG5_ID],  Q.[ORG6_NUM],  Q.[ORG6_ID],  Q.[ORG7_NUM],  Q.[ORG7_ID],  Q.[ORG8_NUM],  Q.[ORG8_ID],  Q.[ORG9_NUM], @DESTIN_ORG9_ID AS [ORG9_ID]
		,  Q.[PROCTOR_ID],  Q.[NOTE],  Q.[VERSION_DATE], '5069296' AS [BATCH_ID],  Q.[DOUBLE_CHECKED],  Q.[CHK_USR_NAME],  Q.[CHK_DATE_TIME],  Q.[REVIEW_USR_NAME_ID],  Q.[REVIEW_DATE],  Q.[REVIEW_LOCK],  Q.[REVIEW_NOTE],  Q.[T0]
FROM dbo.QUESTIONNAIRE Q
	INNER JOIN dbo.BATCH B ON B.BATCH_ID = Q.BATCH_ID
	INNER JOIN dbo.EXM_FACILITY_COPY_PERS_LOG FP ON FP.SOURCE_EMPLOYEE_ID  = Q.EMPLOYEE_ID
WHERE B.WO_No = '708025'

INSERT INTO [dbo].[QUESASK]([QUESTIONNAIRE_ID], [APPLY_DATE], [APPLY_TIME], [EMPLOYEE_ID], [ORDER_L1], [ORDER_L2], [ORDER_L3], [ORDER_L4], [ORDER_L5], [ORDER_L6], [MOD_USR_NAME], [MOD_DATE_TIME], [QUESTION_ID], [ANSWER])
SELECT EH.[QUESTIONNAIRE_ID], EH.[APPLY_DATE], EH.[APPLY_TIME], FP.NEW_EMPLOYEE_ID AS [EMPLOYEE_ID], EH.[ORDER_L1], EH.[ORDER_L2], EH.[ORDER_L3], EH.[ORDER_L4], EH.[ORDER_L5], EH.[ORDER_L6], SYSTEM_USER AS [MOD_USR_NAME], GETDATE() AS [MOD_DATE_TIME], EH.[QUESTION_ID], EH.[ANSWER]
FROM dbo.QUESTIONNAIRE H
	INNER JOIN dbo.QUESASK EH ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
							AND EH.APPLY_DATE = H.APPLY_DATE
							AND EH.APPLY_TIME = H.APPLY_TIME
	INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
	INNER JOIN dbo.EXM_FACILITY_COPY_PERS_LOG FP ON FP.SOURCE_EMPLOYEE_ID  = H.EMPLOYEE_ID
WHERE B.WO_No = '708025'

SELECT *
FROM dbo.QUESTIONNAIRE H
	--INNER JOIN dbo.QUESASK EH ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
	--						AND EH.APPLY_DATE = H.APPLY_DATE
	--						AND EH.APPLY_TIME = H.APPLY_TIME
	INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
	INNER JOIN dbo.EXM_FACILITY_COPY_PERS_LOG FP ON FP.SOURCE_EMPLOYEE_ID  = H.EMPLOYEE_ID
WHERE B.WO_No = '708025'