	DECLARE	@VAR_CurrentUser	VARCHAR(25)	-- Current User
	DECLARE	@VAR_ORG1_ID		VARCHAR(12)	-- Examinetics
	DECLARE	@VAR_ORG2_ID		VARCHAR(12)	-- 110630
	DECLARE	@VAR_ORG9_ID		VARCHAR(12)	-- 110630

	SET @VAR_CurrentUser	= 'Hanwha_Demo'	-- For MOD_USER_NAME
	SET @VAR_ORG1_ID		= 'EXAMINETICS'	-- Default ORG1_ID
	SET @VAR_ORG2_ID		= '111928'		-- Default ORG2_ID
	SET @VAR_ORG9_ID		= '334625'		-- Default ORG2_ID

	IF OBJECT_ID('tempdb..#TMP_NEW_PERSONNEL') IS NOT NULL
		DROP TABLE #TMP_NEW_PERSONNEL

	CREATE TABLE #TMP_NEW_PERSONNEL 
	(
		[ID] [int] IDENTITY(1,1) NOT NULL,
		[EMPLOYEE_ID] [varchar](25) NULL,
		[MOD_USR_NAME] [varchar](20) NULL,
		[MOD_DATE_TIME] [datetime] NULL,
		[SECOND_ID] [varchar](25) NULL,
		[LAST_NAME] [varchar](30) NULL,
		[FIRST_NAME] [varchar](30) NULL,
		[MIDDLE_NAME] [varchar](30) NULL,
		[FORMER_NAME] [varchar](30) NULL,
		[NICKNAME] [varchar](30) NULL,
		[WORK_ADDRESS] [varchar](250) NULL,
		[WORK_PHONE] [varchar](25) NULL,
		[WORK_FAX] [varchar](25) NULL,
		[WORK_MOBILE] [varchar](25) NULL,
		[WORK_PAGER] [varchar](25) NULL,
		[WORK_EMAIL] [varchar](256) NULL,
		[SUPERVISOR_ID] [varchar](25) NULL,
		[ESTAB_NUM] [char](1) NULL,
		[ESTAB_ID] [varchar](12) NULL,
		[EMPLOYMENT_STATUS] [varchar](12) NULL,
		[SENIORITY_DATE] [datetime] NULL,
		[GRADE] [varchar](12) NULL,
		[TITLE] [varchar](30) NULL,
		[WORK_FREQUENCY] [varchar](6) NULL,
		[FIRST_START_DATE] [datetime] NULL,
		[CURRENT_START_DATE] [datetime] NULL,
		[LAST_WORKED_DATE] [datetime] NULL,
		[CONTRACTOR_ID] [varchar](12) NULL,
		[EMPLOYEE_TYPE] [varchar](12) NULL,
		[PAY_BASIS] [varchar](10) NULL,
		[SHIFT_ESTAB_NUM] [char](1) NULL,
		[SHIFT_ESTAB_ID] [varchar](12) NULL,
		[SHIFT_ID] [varchar](12) NULL,
		[GENDER] [varchar](6) NULL DEFAULT ('Male'),
		[MARITAL_STATUS] [varchar](10) NULL DEFAULT ('Yes'),
		[RACE] [varchar](10) NULL,
		[HOME_ADDRESS] [varchar](250) NULL,
		[HOME_CITY] [varchar](50) NULL,
		[HOME_COUNTY_PARISH] [varchar](20) NULL,
		[HOME_STATE_PROV] [varchar](10) NULL,
		[HOME_ZIP_PC] [varchar](10) NULL,
		[HOME_COUNTRY] [varchar](20) NULL,
		[CITIZENSHIP] [varchar](20) NULL,
		[BIRTH_DATE] [datetime] DEFAULT CONVERT([datetime],'19700101',0),
		[SOCIAL_ID] [varchar](25) NULL,
		[DEPENDENTS_NUMBER] [smallint] NULL,
		[EMERGENCY_CONTACT] [text] NULL,
		[HOME_PHONE] [varchar](25) NULL,
		[HOME_MOBILE] [varchar](25) NULL,
		[HOME_EMAIL] [varchar](256) NULL,
		[PERSONAL_NOTES] [text] NULL,
		[ORG0_NUM] [char](1) NULL DEFAULT ('0'),
		[ORG0_ID] [varchar](12) NULL,
		[ORG1_NUM] [char](1) NULL DEFAULT ('1'),
		[ORG1_ID] [varchar](12) NULL,
		[ORG2_NUM] [char](1) NULL DEFAULT ('2'),
		[ORG2_ID] [varchar](12) NULL,
		[ORG3_NUM] [char](1) NULL DEFAULT ('3'),
		[ORG3_ID] [varchar](12) NULL,
		[ORG4_NUM] [char](1) NULL DEFAULT ('4'),
		[ORG4_ID] [varchar](12) NULL,
		[ORG5_NUM] [char](1) NULL DEFAULT ('5'),
		[ORG5_ID] [varchar](12) NULL,
		[ORG6_NUM] [char](1) NULL DEFAULT ('6'),
		[ORG6_ID] [varchar](12) NULL,
		[ORG7_NUM] [char](1) NULL DEFAULT ('7'),
		[ORG7_ID] [varchar](12) NULL,
		[ORG8_NUM] [char](1) NULL DEFAULT ('8'),
		[ORG8_ID] [varchar](12) NULL,
		[ORG9_NUM] [char](1) NULL DEFAULT ('9'),
		[ORG9_ID] [varchar](12) NULL,
		[ORG_DATE] [datetime] NULL
	)


	--===========================================================================================================================================
	-- All new employees to dbo.PERSONNEL table
	--===========================================================================================================================================
	INSERT INTO #TMP_NEW_PERSONNEL
			([MOD_USR_NAME], [MOD_DATE_TIME], [SECOND_ID], [LAST_NAME], [FIRST_NAME], [MIDDLE_NAME], [FORMER_NAME], [NICKNAME], [WORK_ADDRESS], [WORK_PHONE], [WORK_FAX], [WORK_MOBILE], [WORK_PAGER], [WORK_EMAIL], [SUPERVISOR_ID], [ESTAB_NUM], [ESTAB_ID], [EMPLOYMENT_STATUS], [SENIORITY_DATE], [GRADE], [TITLE], [WORK_FREQUENCY], [FIRST_START_DATE], [CURRENT_START_DATE], [LAST_WORKED_DATE], [CONTRACTOR_ID], [EMPLOYEE_TYPE], [PAY_BASIS], [SHIFT_ESTAB_NUM], [SHIFT_ESTAB_ID], [SHIFT_ID], [GENDER], [MARITAL_STATUS], [RACE], [HOME_ADDRESS], [HOME_CITY], [HOME_COUNTY_PARISH], [HOME_STATE_PROV], [HOME_ZIP_PC], [HOME_COUNTRY], [CITIZENSHIP], [BIRTH_DATE], [SOCIAL_ID], [DEPENDENTS_NUMBER], [EMERGENCY_CONTACT], [HOME_PHONE], [HOME_MOBILE], [HOME_EMAIL], [PERSONAL_NOTES]
			, [ORG0_NUM], [ORG0_ID], [ORG1_NUM], [ORG1_ID], [ORG2_NUM], [ORG2_ID], [ORG3_NUM], [ORG3_ID], [ORG4_NUM], [ORG4_ID], [ORG5_NUM], [ORG5_ID], [ORG6_NUM], [ORG6_ID], [ORG7_NUM], [ORG7_ID], [ORG8_NUM], [ORG8_ID], [ORG9_NUM], [ORG9_ID], [ORG_DATE])
		SELECT	SYSTEM_USER AS [MOD_USR_NAME], GETDATE() AS [MOD_DATE_TIME], [SECOND_ID], [LAST_NAME], [FIRST_NAME], [MIDDLE_NAME], [FORMER_NAME], [NICKNAME]
				, [WORK_ADDRESS], [WORK_PHONE], [WORK_FAX], [WORK_MOBILE], [WORK_PAGER], [WORK_EMAIL], [SUPERVISOR_ID]
				, [ESTAB_NUM], [ESTAB_ID], [EMPLOYMENT_STATUS], [SENIORITY_DATE], [GRADE], [TITLE], [WORK_FREQUENCY]
				, [FIRST_START_DATE], [CURRENT_START_DATE], [LAST_WORKED_DATE], [CONTRACTOR_ID], [EMPLOYEE_TYPE]
				, [PAY_BASIS], [SHIFT_ESTAB_NUM], [SHIFT_ESTAB_ID], [SHIFT_ID], [GENDER], [MARITAL_STATUS], [RACE]
				, [HOME_ADDRESS], [HOME_CITY], [HOME_COUNTY_PARISH], [HOME_STATE_PROV], [HOME_ZIP_PC], [HOME_COUNTRY], [CITIZENSHIP]
				, [BIRTH_DATE], [SOCIAL_ID], [DEPENDENTS_NUMBER], [EMERGENCY_CONTACT], [HOME_PHONE], [HOME_MOBILE], [HOME_EMAIL], [PERSONAL_NOTES]
				, [ORG0_NUM], [ORG0_ID], [ORG1_NUM], [ORG1_ID], [ORG2_NUM], @VAR_ORG2_ID AS [ORG2_ID], [ORG3_NUM], [ORG3_ID], [ORG4_NUM], [ORG4_ID], [ORG5_NUM], [ORG5_ID]
				, [ORG6_NUM], [ORG6_ID], [ORG7_NUM], [ORG7_ID], [ORG8_NUM], [ORG8_ID], [ORG9_NUM], @VAR_ORG9_ID AS [ORG9_ID], [ORG_DATE]
		FROM dbo.PERSONNEL
		where org2_id = '164234'
			and ORG9_ID is null

	--SELECT * FROM #TMP_NEW_PERSONNEL

	IF EXISTS (SELECT TOP 1 ID FROM #TMP_NEW_PERSONNEL)
	BEGIN
		BEGIN TRANSACTION 

		DECLARE @Count				INT 
		DECLARE @CurrentNumberOUT	INT
		DECLARE @NewSerialNumberLow INT

		SET @Count = (SELECT COUNT(*) FROM #TMP_NEW_PERSONNEL)

		EXEC dbo.up_EXM_GetSerialNumber 'PERSONNEL', @Count, @CurrentNumberOUT output

		IF @CurrentNumberOUT <= 0 
		BEGIN
			PRINT 'ERROR: Could not acquire new IDs for new personnel.' 
			RETURN
		END

		SET @NewSerialNumberLow = @CurrentNumberOUT - (@Count - 1)

		UPDATE #TMP_NEW_PERSONNEL 
		SET EMPLOYEE_ID = @NewSerialNumberLow + (ID - 1)

		INSERT INTO dbo.PERSONNEL
				(EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME
				, MIDDLE_NAME, FORMER_NAME, NICKNAME, WORK_ADDRESS, WORK_PHONE, WORK_FAX
				, WORK_MOBILE, WORK_PAGER, WORK_EMAIL, SUPERVISOR_ID, ESTAB_NUM, ESTAB_ID, EMPLOYMENT_STATUS
				, SENIORITY_DATE, GRADE,TITLE, WORK_FREQUENCY, FIRST_START_DATE, CURRENT_START_DATE
				, LAST_WORKED_DATE, CONTRACTOR_ID, EMPLOYEE_TYPE, PAY_BASIS, SHIFT_ESTAB_NUM
				, SHIFT_ESTAB_ID, SHIFT_ID, GENDER, MARITAL_STATUS, RACE, HOME_ADDRESS, HOME_CITY
				, HOME_COUNTY_PARISH, HOME_STATE_PROV, HOME_ZIP_PC, HOME_COUNTRY, CITIZENSHIP, BIRTH_DATE
				, SOCIAL_ID, DEPENDENTS_NUMBER, EMERGENCY_CONTACT, HOME_PHONE, HOME_MOBILE, HOME_EMAIL
				, PERSONAL_NOTES, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID ,ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID
				, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, ORG_DATE)
			SELECT	EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME
					, MIDDLE_NAME, FORMER_NAME, NICKNAME, WORK_ADDRESS, WORK_PHONE, WORK_FAX
					, WORK_MOBILE, WORK_PAGER, WORK_EMAIL, SUPERVISOR_ID, ESTAB_NUM, ESTAB_ID, EMPLOYMENT_STATUS
					, SENIORITY_DATE, GRADE, TITLE, WORK_FREQUENCY, FIRST_START_DATE, CURRENT_START_DATE
					, LAST_WORKED_DATE, CONTRACTOR_ID, EMPLOYEE_TYPE, PAY_BASIS, SHIFT_ESTAB_NUM
					, SHIFT_ESTAB_ID, SHIFT_ID, GENDER, MARITAL_STATUS, RACE, HOME_ADDRESS, HOME_CITY
					, HOME_COUNTY_PARISH, HOME_STATE_PROV, HOME_ZIP_PC, HOME_COUNTRY, CITIZENSHIP, BIRTH_DATE
					, SOCIAL_ID, DEPENDENTS_NUMBER, EMERGENCY_CONTACT, HOME_PHONE, HOME_MOBILE, HOME_EMAIL
					, PERSONAL_NOTES, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID
					, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID
					, ORG9_NUM, ORG9_ID, ORG_DATE
			FROM #TMP_NEW_PERSONNEL

		--	ROLLBACK 
			COMMIT 
	END

	SELECT *
	FROM #TMP_NEW_PERSONNEL
	ORDER BY LAST_NAME, FIRST_NAME


	DECLARE	@VAR_CurrentUser	VARCHAR(25)	-- Current User
	DECLARE	@VAR_ORG1_ID		VARCHAR(12)	-- Examinetics
	DECLARE	@VAR_ORG2_ID		VARCHAR(12)	-- 110630
	DECLARE	@VAR_ORG9_ID		VARCHAR(12)	-- 110630

	SET @VAR_CurrentUser	= 'Hanwha_Demo'	-- For MOD_USER_NAME
	SET @VAR_ORG1_ID		= 'EXAMINETICS'	-- Default ORG1_ID
	SET @VAR_ORG2_ID		= '111928'		-- Default ORG2_ID
	SET @VAR_ORG9_ID		= '334625'		-- Default ORG2_ID

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	OLD_XID		VARCHAR(25)
	, NEW_XID	VARCHAR(25)

)
INSERT INTO #TBL_TEMP
VALUES
 ('23828090', '24474817')
, ('23781007', '24474813')
, ('23716995', '24474792')
, ('23716992', '24474790')
, ('23169565', '24474788')
, ('23826919', '24474814')
, ('23716994', '24474791')
, ('24139233', '24474826')
, ('23717000', '24474793')
, ('23761746', '24474806')
, ('23761750', '24474807')
, ('23717003', '24474794')
, ('23717006', '24474795')
, ('23717009', '24474796')
, ('23197105', '24474789')
, ('23717010', '24474797')
, ('23717011', '24474798')
, ('24028682', '24474821')
, ('24110308', '24474824')
, ('23764965', '24474812')
, ('24012781', '24474819')
, ('23827375', '24474815')
, ('23717012', '24474799')
, ('24012785', '24474820')
, ('23761782', '24474808')
, ('23717014', '24474800')
, ('24164055', '24474827')
, ('24083081', '24474822')
, ('23761881', '24474810')
, ('23864334', '24474818')
, ('23717025', '24474801')
, ('24083289', '24474823')
, ('23717027', '24474802')
, ('23717028', '24474803')
, ('23725984', '24474805')
, ('23761821', '24474809')
, ('23827387', '24474816')
, ('23764957', '24474811')
, ('24116218', '24474825')
, ('23717030', '24474804')


INSERT INTO dbo.HEARING([EMPLOYEE_ID], [TEST_DATE], [TEST_TIME], [MOD_USR_NAME], [MOD_DATE_TIME], [ESTAB_NUM], [ESTAB_ID], [ORG0_NUM], [ORG0_ID], [ORG1_NUM], [ORG1_ID], [ORG2_NUM], [ORG2_ID], [ORG3_NUM], [ORG3_ID], [ORG4_NUM], [ORG4_ID], [ORG5_NUM], [ORG5_ID], [ORG6_NUM], [ORG6_ID], [ORG7_NUM], [ORG7_ID], [ORG8_NUM], [ORG8_ID], [ORG9_NUM], [ORG9_ID], [TEST_TYPE], [PROTECTION_USED], [INSTRUMENT_ID], [NOISE_EXPOSURE], [UNPROTECTED_EXPOSURE], [PROVIDER_ID], [VENDOR_ID], [TEST_NOTES], [LEFT_250HZ], [LEFT_500HZ], [LEFT_750HZ], [LEFT_1KHZ], [LEFT_2KHZ], [LEFT_3KHZ], [LEFT_4KHZ], [LEFT_6KHZ], [LEFT_8KHZ], [LEFT_1KHZRT], [RIGHT_250HZ], [RIGHT_500HZ], [RIGHT_750HZ], [RIGHT_1KHZ], [RIGHT_2KHZ], [RIGHT_3KHZ], [RIGHT_4KHZ], [RIGHT_6KHZ], [RIGHT_8KHZ], [RIGHT_1KHZRT], [LEFT_VOLUME], [LEFT_PEAK_PRESSURE], [LEFT_ME_PRESSURE], [LEFT_TYMP_TYPE], [LEFT_OSCOPE], [RIGHT_VOLUME], [RIGHT_PEAK_PRESSURE], [RIGHT_ME_PRESSURE], [RIGHT_TYMP_TYPE], [RIGHT_OSCOPE], [SRT], [SDISC], [SDB], [SHIFT_ESTAB_NUM], [SHIFT_ESTAB_ID], [SHIFT_ID], [WORKFLOW_ID], [MASTER_FORM_ID], [BATCH_ID], [DOUBLE_CHECKED], [CHK_USR_NAME], [CHK_DATE_TIME], [REVIEW_USR_NAME_ID], [REVIEW_DATE], [REVIEW_LOCK], [REVIEW_NOTE], [T0], [T1], [D1], [Daily_Validation_ID], [Ambient_Noise_Certification_ID], [Proctor_Name], [Proctor_CAOHC_No], [EXM_Instrument_ID])
select T.NEW_XID AS [EMPLOYEE_ID], [TEST_DATE], [TEST_TIME], [MOD_USR_NAME], [MOD_DATE_TIME], [ESTAB_NUM], [ESTAB_ID]
		, [ORG0_NUM], [ORG0_ID], [ORG1_NUM], [ORG1_ID], [ORG2_NUM], @VAR_ORG2_ID AS [ORG2_ID], [ORG3_NUM], [ORG3_ID], [ORG4_NUM], [ORG4_ID], [ORG5_NUM], [ORG5_ID]
		, [ORG6_NUM], [ORG6_ID], [ORG7_NUM], [ORG7_ID], [ORG8_NUM], [ORG8_ID], [ORG9_NUM],  @VAR_ORG9_ID AS [ORG9_ID], [TEST_TYPE], [PROTECTION_USED], [INSTRUMENT_ID]
		, [NOISE_EXPOSURE], [UNPROTECTED_EXPOSURE], [PROVIDER_ID], [VENDOR_ID], [TEST_NOTES]
		, [LEFT_250HZ], [LEFT_500HZ], [LEFT_750HZ], [LEFT_1KHZ], [LEFT_2KHZ], [LEFT_3KHZ], [LEFT_4KHZ], [LEFT_6KHZ], [LEFT_8KHZ], [LEFT_1KHZRT]
		, [RIGHT_250HZ], [RIGHT_500HZ], [RIGHT_750HZ], [RIGHT_1KHZ], [RIGHT_2KHZ], [RIGHT_3KHZ], [RIGHT_4KHZ], [RIGHT_6KHZ], [RIGHT_8KHZ], [RIGHT_1KHZRT]
		, [LEFT_VOLUME], [LEFT_PEAK_PRESSURE], [LEFT_ME_PRESSURE], [LEFT_TYMP_TYPE], [LEFT_OSCOPE], [RIGHT_VOLUME], [RIGHT_PEAK_PRESSURE], [RIGHT_ME_PRESSURE]
		, [RIGHT_TYMP_TYPE], [RIGHT_OSCOPE], [SRT], [SDISC], [SDB], [SHIFT_ESTAB_NUM], [SHIFT_ESTAB_ID], [SHIFT_ID], [WORKFLOW_ID], [MASTER_FORM_ID]
		, '5077456' AS [BATCH_ID], [DOUBLE_CHECKED], [CHK_USR_NAME], [CHK_DATE_TIME], [REVIEW_USR_NAME_ID], [REVIEW_DATE], [REVIEW_LOCK], [REVIEW_NOTE], [T0], [T1], [D1]
		, [Daily_Validation_ID], [Ambient_Noise_Certification_ID], [Proctor_Name], [Proctor_CAOHC_No], [EXM_Instrument_ID]
from dbo.hearing H
	INNER JOIN #TBL_TEMP T ON T.OLD_XID = H.EMPLOYEE_ID

insert into dbo.EXM_Hearing ([EMPLOYEE_ID], [TEST_DATE], [TEST_TIME], [MOD_USR_NAME], [MOD_DATE_TIME], [Test_Year], [Test_Reason], [Age], [Left_Mid_Range_Avg], [Left_Mid_Range_Avg_Age_Corr], [Left_10dB_Change], [Left_10dB_Change_Age_Corr], [Left_25dB_Change], [Left_25dB_Change_Age_Corr], [Left_10dB_Shift], [Left_10dB_Shift_Age_Corr], [Left_25dB_Shift], [Left_25dB_Shift_Age_Corr], [Left_10dB_Baseline], [Left_10dB_Baseline_Age_Corr], [Left_25dB_Baseline], [Left_25dB_Baseline_Age_Corr], [Left_Impairment], [Left_Baseline_Eligible], [Right_Mid_Range_Avg], [Right_Mid_Range_Avg_Age_Corr], [Right_10dB_Change], [Right_10dB_Change_Age_Corr], [Right_25dB_Change], [Right_25dB_Change_Age_Corr], [Right_10dB_Shift], [Right_10dB_Shift_Age_Corr], [Right_25dB_Shift], [Right_25dB_Shift_Age_Corr], [Right_10dB_Baseline], [Right_10dB_Baseline_Age_Corr], [Right_25dB_Baseline], [Right_25dB_Baseline_Age_Corr], [Right_Impairment], [Right_Baseline_Eligible], [Binaural_Impairment], [Impairment_Formula], [Profile_State], [Profile_State_Revision_Date], [Left_10dB_BL_Revision_Date], [Left_10dB_BL_Revision_Date_Age_Corr], [Left_25dB_BL_Revision_Date], [Left_25dB_BL_Revision_Date_Age_Corr], [Left_10dB_BL_Revision_Name], [Left_10dB_BL_Revision_Name_Age_Corr], [Left_25dB_BL_Revision_Name], [Left_25dB_BL_Revision_Name_Age_Corr], [Left_10dB_BL_Revision_Reason], [Left_10dB_BL_Revision_Reason_Age_Corr], [Left_25dB_BL_Revision_Reason], [Left_25dB_BL_Revision_Reason_Age_Corr], [Right_10dB_BL_Revision_Date], [Right_10dB_BL_Revision_Date_Age_Corr], [Right_25dB_BL_Revision_Date], [Right_25dB_BL_Revision_Date_Age_Corr], [Right_10dB_BL_Revision_Name], [Right_10dB_BL_Revision_Name_Age_Corr], [Right_25dB_BL_Revision_Name], [Right_25dB_BL_Revision_Name_Age_Corr], [Right_10dB_BL_Revision_Reason], [Right_10dB_BL_Revision_Reason_Age_Corr], [Right_25dB_BL_Revision_Reason], [Right_25dB_BL_Revision_Reason_Age_Corr], [Left_STS], [Left_STS_Change], [Left_STS_Shift], [Left_STS_Baseline], [Left_STS_Revision_Date], [Left_STS_Revision_Name], [Left_STS_Revision_Reason], [Right_STS], [Right_STS_Change], [Right_STS_Shift], [Right_STS_Baseline], [Right_STS_Revision_Date], [Right_STS_Revision_Name], [Right_STS_Revision_Reason], [Left_PR], [Left_PR_Change], [Left_PR_Shift], [Left_PR_Baseline], [Left_PR_Revision_Date], [Left_PR_Revision_Name], [Left_PR_Revision_Reason], [Right_PR], [Right_PR_Change], [Right_PR_Shift], [Right_PR_Baseline], [Right_PR_Revision_Date], [Right_PR_Revision_Name], [Right_PR_Revision_Reason], [Age_Correction_Applied], [Age_Correction_Factor], [Date_Created], [Date_Work_Relatedness_Evaluation_Received], [Left_10dB_Age_Correction_Factor], [Left_25dB_Age_Correction_Factor], [Right_10dB_Age_Correction_Factor], [Right_25dB_Age_Correction_Factor], [Baseline_Revision_Notes], [Left_10dB_BL_DateTime], [Left_25dB_BL_DateTime], [Right_10dB_BL_DateTime], [Right_25dB_BL_DateTime])
select T.NEW_XID AS [EMPLOYEE_ID], [TEST_DATE], [TEST_TIME], [MOD_USR_NAME], [MOD_DATE_TIME], [Test_Year], [Test_Reason], [Age], [Left_Mid_Range_Avg]
		, [Left_Mid_Range_Avg_Age_Corr], [Left_10dB_Change], [Left_10dB_Change_Age_Corr], [Left_25dB_Change], [Left_25dB_Change_Age_Corr], [Left_10dB_Shift], [Left_10dB_Shift_Age_Corr]
		, [Left_25dB_Shift], [Left_25dB_Shift_Age_Corr], [Left_10dB_Baseline], [Left_10dB_Baseline_Age_Corr], [Left_25dB_Baseline], [Left_25dB_Baseline_Age_Corr]
		, [Left_Impairment], [Left_Baseline_Eligible], [Right_Mid_Range_Avg], [Right_Mid_Range_Avg_Age_Corr], [Right_10dB_Change], [Right_10dB_Change_Age_Corr]
		, [Right_25dB_Change], [Right_25dB_Change_Age_Corr], [Right_10dB_Shift], [Right_10dB_Shift_Age_Corr], [Right_25dB_Shift], [Right_25dB_Shift_Age_Corr]
		, [Right_10dB_Baseline], [Right_10dB_Baseline_Age_Corr], [Right_25dB_Baseline], [Right_25dB_Baseline_Age_Corr], [Right_Impairment], [Right_Baseline_Eligible]
		, [Binaural_Impairment], [Impairment_Formula], [Profile_State], [Profile_State_Revision_Date], [Left_10dB_BL_Revision_Date], [Left_10dB_BL_Revision_Date_Age_Corr]
		, [Left_25dB_BL_Revision_Date], [Left_25dB_BL_Revision_Date_Age_Corr], [Left_10dB_BL_Revision_Name], [Left_10dB_BL_Revision_Name_Age_Corr], [Left_25dB_BL_Revision_Name]
		, [Left_25dB_BL_Revision_Name_Age_Corr], [Left_10dB_BL_Revision_Reason], [Left_10dB_BL_Revision_Reason_Age_Corr], [Left_25dB_BL_Revision_Reason]
		, [Left_25dB_BL_Revision_Reason_Age_Corr], [Right_10dB_BL_Revision_Date], [Right_10dB_BL_Revision_Date_Age_Corr], [Right_25dB_BL_Revision_Date]
		, [Right_25dB_BL_Revision_Date_Age_Corr], [Right_10dB_BL_Revision_Name], [Right_10dB_BL_Revision_Name_Age_Corr], [Right_25dB_BL_Revision_Name]
		, [Right_25dB_BL_Revision_Name_Age_Corr], [Right_10dB_BL_Revision_Reason], [Right_10dB_BL_Revision_Reason_Age_Corr], [Right_25dB_BL_Revision_Reason]
		, [Right_25dB_BL_Revision_Reason_Age_Corr], [Left_STS], [Left_STS_Change], [Left_STS_Shift], [Left_STS_Baseline], [Left_STS_Revision_Date], [Left_STS_Revision_Name]
		, [Left_STS_Revision_Reason], [Right_STS], [Right_STS_Change], [Right_STS_Shift], [Right_STS_Baseline], [Right_STS_Revision_Date], [Right_STS_Revision_Name]
		, [Right_STS_Revision_Reason], [Left_PR], [Left_PR_Change], [Left_PR_Shift], [Left_PR_Baseline], [Left_PR_Revision_Date], [Left_PR_Revision_Name], [Left_PR_Revision_Reason]
		, [Right_PR], [Right_PR_Change], [Right_PR_Shift], [Right_PR_Baseline], [Right_PR_Revision_Date], [Right_PR_Revision_Name], [Right_PR_Revision_Reason]
		, [Age_Correction_Applied], [Age_Correction_Factor], [Date_Created], [Date_Work_Relatedness_Evaluation_Received]
		, [Left_10dB_Age_Correction_Factor], [Left_25dB_Age_Correction_Factor], [Right_10dB_Age_Correction_Factor], [Right_25dB_Age_Correction_Factor]
		, [Baseline_Revision_Notes], [Left_10dB_BL_DateTime], [Left_25dB_BL_DateTime], [Right_10dB_BL_DateTime], [Right_25dB_BL_DateTime]
from dbo.EXM_Hearing H
	INNER JOIN #TBL_TEMP T ON T.OLD_XID = H.EMPLOYEE_ID

insert into dbo.QUESTIONNAIRE ([QUESTIONNAIRE_ID], [APPLY_DATE], [APPLY_TIME], [EMPLOYEE_ID], [MOD_USR_NAME], [MOD_DATE_TIME], [ESTAB_NUM], [ESTAB_ID], [INCIDENT_ID], [ORG0_NUM], [ORG0_ID], [ORG1_NUM], [ORG1_ID], [ORG2_NUM], [ORG2_ID], [ORG3_NUM], [ORG3_ID], [ORG4_NUM], [ORG4_ID], [ORG5_NUM], [ORG5_ID], [ORG6_NUM], [ORG6_ID], [ORG7_NUM], [ORG7_ID], [ORG8_NUM], [ORG8_ID], [ORG9_NUM], [ORG9_ID], [PROCTOR_ID], [NOTE], [VERSION_DATE], [BATCH_ID], [DOUBLE_CHECKED], [CHK_USR_NAME], [CHK_DATE_TIME], [REVIEW_USR_NAME_ID], [REVIEW_DATE], [REVIEW_LOCK], [REVIEW_NOTE], [T0])
select [QUESTIONNAIRE_ID], [APPLY_DATE], [APPLY_TIME], T.NEW_XID AS  [EMPLOYEE_ID], [MOD_USR_NAME], [MOD_DATE_TIME], [ESTAB_NUM], [ESTAB_ID], [INCIDENT_ID]
		, [ORG0_NUM], [ORG0_ID], [ORG1_NUM], [ORG1_ID], [ORG2_NUM], @VAR_ORG2_ID as [ORG2_ID], [ORG3_NUM], [ORG3_ID], [ORG4_NUM], [ORG4_ID], [ORG5_NUM], [ORG5_ID]
		, [ORG6_NUM], [ORG6_ID], [ORG7_NUM], [ORG7_ID], [ORG8_NUM], [ORG8_ID], [ORG9_NUM], @VAR_ORG9_ID as [ORG9_ID], [PROCTOR_ID], [NOTE], [VERSION_DATE]
		, '5077456' AS [BATCH_ID], [DOUBLE_CHECKED], [CHK_USR_NAME], [CHK_DATE_TIME], [REVIEW_USR_NAME_ID], [REVIEW_DATE], [REVIEW_LOCK], [REVIEW_NOTE], [T0]
from dbo.QUESTIONNAIRE H
	INNER JOIN #TBL_TEMP T ON T.OLD_XID = H.EMPLOYEE_ID

insert into dbo.QUESASK ([QUESTIONNAIRE_ID], [APPLY_DATE], [APPLY_TIME], [EMPLOYEE_ID], [ORDER_L1], [ORDER_L2], [ORDER_L3], [ORDER_L4], [ORDER_L5], [ORDER_L6], [MOD_USR_NAME], [MOD_DATE_TIME], [QUESTION_ID], [ANSWER])
select [QUESTIONNAIRE_ID], [APPLY_DATE], [APPLY_TIME], T.NEW_XID AS [EMPLOYEE_ID], [ORDER_L1], [ORDER_L2], [ORDER_L3], [ORDER_L4], [ORDER_L5], [ORDER_L6], [MOD_USR_NAME], [MOD_DATE_TIME], [QUESTION_ID], [ANSWER]
from dbo.QUESASK H
	INNER JOIN #TBL_TEMP T ON T.OLD_XID = H.EMPLOYEE_ID

--SELECT *
--FROM DBO.BATCH
--WHERE COMPANY_NO = '111928'
--AND MOD_USR_NAME = 'FACILITY COPY'
--AND Source_Type = 'ONLINE'
--AND Source_Detail LIKE 'XMPORTAL%'