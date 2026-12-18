-- MP3600_EmployerClearanceLetter.rdl

DECLARE @PARM_INTERNALID VARCHAR(20)
DECLARE @PARM_TESTDATETIME DATETIME

SET @PARM_INTERNALID = '2185344'
SET @PARM_TESTDATETIME = '2015-05-22 14:16:12'


DECLARE @TBL_FINAL AS TABLE 
(
	EMPLOYEE_ID				VARCHAR(25)
	, USE_ID				VARCHAR(20)
	, USE_ID_VALUE			VARCHAR(20)
	, LNF_NAME				VARCHAR(200)
	, FNL_NAME				VARCHAR(200)
	, CLIENT_ID				VARCHAR(12)
	, CLIENT_NAME			VARCHAR(50)
	, FACILITY_ID			VARCHAR(12)
	, FACILITY_NAME			VARCHAR(50)
	, BATCH_ID				VARCHAR(20)
	, EVENT_ID				VARCHAR(20)
	, TEST_DATE				DATETIME
	, TEST_DATE_TIME		DATETIME
	, REGAGENCY				VARCHAR(20)
	, LEVEL_ID				INT 
	, Category_Precedence	INT
	, SOURCE_NAME			VARCHAR(50)
)

INSERT INTO @TBL_FINAL 
	SELECT	C.EMPLOYEE_ID
			, O2.USE_ID
			, CASE WHEN O2.USE_ID = 'EID' THEN SECOND_ID
				WHEN O2.USE_ID = 'GID' THEN SOCIAL_ID	
				WHEN O2.USE_ID = 'NONE' THEN ''
				ELSE C.EMPLOYEE_ID END AS USE_ID_VALUE
			, LAST_NAME + COALESCE(' ' + NICKNAME, 0) + ', ' + FIRST_NAME AS LNF_NAME
			, FIRST_NAME + ' ' + LAST_NAME + COALESCE(' ' + NICKNAME, 0) AS FNL_NAME
			, P.ORG2_ID
			, O2.ORG_NAME
			, P.ORG9_ID
			, O9.ORG_NAME
			, C.BATCH_ID
			, COALESCE(WO_No, 'B' +  C.BATCH_ID) AS EVENTID
			, TEST_DATE
			, TEST_DATE + TEST_TIME AS TEST_DATE_TIME
			, COALESCE(O9.REGULATORY_AGENCY, O2.REGULATORY_AGENCY) AS REGAGENCY
			, C.LEVEL_ID
			, NULL as Category_Precedence
			, CASE WHEN B.SOURCE_TYPE IN ('LAB', 'UNIT', 'OTHER') THEN 'Internal'
				WHEN B.SOURCE_TYPE IN ('3RD_PARTY') THEN '3rd Party'
				WHEN B.SOURCE_TYPE IN ('CLIENT') THEN 'Client'
				WHEN B.SOURCE_TYPE IN ('CLINIC') THEN 'Clinic'
				ELSE B.SOURCE_TYPE END AS SOURCE_NAME
	FROM dbo.EXM_Clearance C
		INNER JOIN dbo.BATCH B ON B.BATCH_ID = C.BATCH_ID
		INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = C.EMPLOYEE_ID
		INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = P.ORG2_ID
		LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = P.ORG9_ID
		INNER JOIN dbo.EXM_ClearanceLevels CL ON CL.Level_ID = C.Level_ID
											AND CL.REVIEW_CATEGORY_ID = C.REVIEW_CATEGORY_ID
	WHERE C.EMPLOYEE_ID = @PARM_INTERNALID
		AND TEST_DATE + TEST_TIME = @PARM_TESTDATETIME
		AND C.REVIEW_CATEGORY_ID = '2'

select * from @TBL_FINAL

DECLARE @PARM_CLIENTID AS VARCHAR(12)
DECLARE @TBL_testdatetime AS DATETIME
DECLARE @TBL_regagency AS VARCHAR(10)
DECLARE @TBL_ClearanceLevel AS INT
DECLARE	@TBL_ClearanceHead	VARCHAR(MAX)
DECLARE @TBL_Highest_Category_Precedence AS INT
DECLARE @TBL_Category_Precedence AS INT
DECLARE @PARM_CATEGORY AS INT

SET @PARM_CATEGORY = '2'
SET @PARM_CLIENTID = (SELECT CLIENT_ID FROM @TBL_FINAL)
SET @TBL_testdatetime = (SELECT TEST_DATE_TIME FROM @TBL_FINAL)
SET @TBL_regagency = (SELECT REGAGENCY FROM @TBL_FINAL)
SET @TBL_ClearanceLevel = (SELECT LEVEL_ID FROM @TBL_FINAL)
SET @TBL_Category_Precedence = (SELECT Category_Precedence FROM @TBL_FINAL)
SET @TBL_Highest_Category_Precedence = (SELECT TOP 1 CL.Category_Precedence
										FROM dbo.EXM_Clearance C
											INNER JOIN dbo.EXM_ClearanceProtocolLevels CP ON CP.Protocol_ID = C.Protocol_ID
											INNER JOIN dbo.EXM_ClearanceLevels CL ON CL.Level_ID = CP.Level_ID
											INNER JOIN @TBL_FINAL V ON V.EMPLOYEE_ID = C.EMPLOYEE_ID
																	AND V.BATCH_ID = C.BATCH_ID
																	AND V.TEST_DATE_TIME = C.TEST_DATE + C.TEST_TIME
										WHERE C.REVIEW_CATEGORY_ID = @PARM_CATEGORY
										ORDER BY CL.Category_Precedence)

-- ===================================================================
-- Paragraph 1, explain the program and regulatory agency
	DECLARE @TBL_p1	VARCHAR(8000)

	SET @TBL_p1 = 'The following individual has participated in the Medical Evaluation for Respirator Clearance Use program' +
		CASE @TBL_regagency
			WHEN 'OSHA' THEN ' as required by the Occupational Safety & Health Act under 29CFR1910.134'
			WHEN 'CAL/OSHA' THEN 'as required by the Occupational Safety & Health Act under 29CFR1910.134 and the CAL/OSHA Respiratory Protection Standard, Title 8, CCR 5144'
			WHEN 'FRA' THEN ''
			WHEN 'MSHA' THEN 'as recommended by the Mine Safety & Health Administration'
		END
		+ '.'

	IF (@PARM_CLIENTID = '102457')		-- custom BNSF text
	BEGIN
		IF (@TBL_ClearanceLevel IN (4,5))
			SET @TBL_p1 = 'Thank you for completing the OSHA Respirator Medical Questionnaire which is part of the respirator-use medical clearance process.'
		ELSE
			SET @TBL_p1 = 'Thank you for participating in the BNSF Respirator-Use Clearance Process.'
	END


-- ===================================================================
-- Paragraph 2, lead-in to result of clearance
	DECLARE @TBL_p2	VARCHAR(8000)

	SET @TBL_p2 = 'Based on this Medical Evaluation'
		+
		CASE WHEN	COALESCE((
							SELECT	COUNT(Finding_ID)
							FROM	dbo.EXM_MedicalReviewFindings MRF
										INNER JOIN @TBL_FINAL V ON V.EMPLOYEE_ID = MRF.EMPLOYEE_ID
															AND V.TEST_DATE_TIME = MRF.TEST_DATE + ' ' + MRF.TEST_TIME
									AND Review_Category_ID = @PARM_CATEGORY
									AND Clearance_Not_Reached = 0
						), 0) > 0 THEN ' and follow-up review by Examinetics'
			ELSE '' END
		+ ', this individual has been cleared to wear the following types of respirators:'

	IF (@PARM_CLIENTID = '102457')		-- custom BNSF text
	BEGIN
		IF @TBL_ClearanceLevel IN (4,5)
			SET @TBL_p2 = 'Based on a review of this questionnaire, no medical reasons for disallowing your using a respirator were noted.'
		ELSE
			SET @TBL_p2 = 'It has been determined that it would be unsafe for you to wear a half-faced or full-faced negative pressure respirator.'
	END

-- ===================================================================
-- Paragraph 3, LIST of valid respirators
	DECLARE @TBL_p3	VARCHAR(8000)

	SET @TBL_p3 = 
		CASE @TBL_ClearanceLevel
			WHEN 4 THEN '- Disposable particulate filter mask' + CHAR(13) + CHAR(10) +
						'- Half-face negative pressure respirator' + CHAR(13) + CHAR(10) +
						'- Full-face negative pressure respirator' + CHAR(13) + CHAR(10) +
						'- Powered air purifying respirators (PAPR)' + CHAR(13) + CHAR(10) +
						'- SCBA' + CHAR(13) + CHAR(10) +
						'- Positive Pressure respirator' 
			WHEN 5 THEN '- Disposable particulate filter mask' + CHAR(13) + CHAR(10) +
						'- Half-face negative pressure respirator' + CHAR(13) + CHAR(10) +
						'- Full-face negative pressure respirator' + CHAR(13) + CHAR(10) +
						'- Powered air purifying respirators (PAPR)' + CHAR(13) + CHAR(10) +
						'- SCBA for escape use only' + CHAR(13) + CHAR(10) +
						'- Positive Pressure respirator' 
			WHEN 6 THEN '- Disposable particulate filter mask' + CHAR(13) + CHAR(10) +
						'- Powered air purifying respirators (PAPR)' + CHAR(13) + CHAR(10) +
						'- SCBA for escape use only' + CHAR(13) + CHAR(10) +
						'- Positive Pressure respirator' 
			WHEN 7 THEN 'Further personal medical evaluation is required before you can be given a medical clearance to wear any type of respirator.'
			ELSE        'Further personal medical history evaluation is required before you can be given a medical clearance to wear any type of respirator.'
		END

	IF (@PARM_CLIENTID = '102457')		-- custom BNSF text
	BEGIN
		IF @TBL_ClearanceLevel IN (4,5)
			SET @TBL_p3 =	'> Half-face negative pressure respirator' + CHAR(13) + CHAR(10) +
							'> Full-face negative pressure respirator'
		ELSE
			SET @TBL_p3 = 'You are not currently medically cleared to wear such a respirator.'
	END

-- ===================================================================
-- Paragraph 4, LIST of restrictions
	DECLARE @TBL_p4	VARCHAR(8000)

	IF @PARM_CLIENTID NOT IN ('102457')		-- exclude BNSF
	BEGIN
		SET @TBL_p4 = 
			CASE WHEN @TBL_Category_Precedence > @TBL_Highest_Category_Precedence THEN
				CASE @TBL_ClearanceLevel
						WHEN 4 THEN 'The following restrictions apply: None'
						WHEN 5 THEN 'The following restrictions apply: SCBA use is not allowed (except for emergency escape)'
						WHEN 6 THEN 'The following restrictions apply: You may not wear an SCBA, full-face or half-face negative pressure respirator (except for emergency escape)'
						ELSE ''
				END
				ELSE 'The following restrictions apply: None' END
	END

-- ===================================================================
-- Paragraph 5, LIST of reasons for restrictions  
	DECLARE @TBL_p5				VARCHAR(8000)
	DECLARE	@TBL_reason			VARCHAR(8000)
	DECLARE	@TBL_reasoncount	int

	IF (@TBL_Category_Precedence > @TBL_Highest_Category_Precedence AND (@PARM_CLIENTID NOT IN ('102457')))		-- exclude BNSF
	BEGIN
		SET @TBL_p5 = ''
			DECLARE		CURS_REASONS			CURSOR FOR
												SELECT	DISTINCT CR.Rule_Text AS REASON_TEXT
												FROM	dbo.EXM_MedicalReviewIssues MRI 
														INNER JOIN dbo.EXM_ClearanceRules CR ON MRI.Type_ID = CR.Rule_ID
														INNER JOIN @TBL_FINAL V ON V.EMPLOYEE_ID = MRI.EMPLOYEE_ID
																			AND V.TEST_DATE_TIME = MRI.TEST_DATE + ' ' + MRI.TEST_TIME
														AND MRI.Review_Category_ID = @PARM_CATEGORY
														AND MRI.Clearance_Effective_Level_Flag = 1
			OPEN CURS_REASONS
			WHILE (@@FETCH_STATUS <> -1) OR (@TBL_reason IS NULL)
			BEGIN
				SET @TBL_reasoncount = COALESCE(@TBL_reasoncount, 0)
				FETCH NEXT
				FROM CURS_REASONS
				INTO @TBL_reason
				SET @TBL_reason = COALESCE(@TBL_reason, 0)
				IF (@@FETCH_STATUS <> -1) AND (@TBL_reason <> '')
				BEGIN
					SET @TBL_p5 = @TBL_p5 + '- ' + @TBL_reason + CHAR(13) + CHAR(10)
					SET @TBL_reasoncount = @TBL_reasoncount +1
				END
			END
			CLOSE CURS_REASONS
			DEALLOCATE CURS_REASONS

			IF (LEN(@TBL_p5) > 2)
			BEGIN
				SET @TBL_p5 = LEFT(@TBL_p5, LEN(@TBL_p5) -2)
				SET @TBL_p5 = CASE WHEN @TBL_reasoncount > 1 THEN 'These restrictions' ELSE 'This restriction' END + ' resulted from:' + CHAR(13) + CHAR(10) + @TBL_p5
			END
	END


-- ===================================================================
-- Paragraph 6, Contact Us for Improved Clearance
	DECLARE @TBL_p6	VARCHAR(8000)
	DECLARE		@TBL_notreached	int

	SET @TBL_notreached =	(
								SELECT	TOP (1)	Clearance_Not_Reached
										FROM	EXM_MedicalReviewFindings MRF
										INNER JOIN @TBL_FINAL V ON V.EMPLOYEE_ID = MRF.EMPLOYEE_ID
															AND V.TEST_DATE_TIME = MRF.TEST_DATE + ' ' + MRF.TEST_TIME
										WHERE Review_Category_ID = @PARM_CATEGORY
											AND Reviewer_Role = 2
							)
	IF ( COALESCE(@TBL_notreached, 0) > 0 ) AND (@PARM_CATEGORY = 2) AND (@PARM_CLIENTID NOT IN ('102457'))		-- exclude BNSF
	BEGIN
			SET @TBL_p6 = 'The restriction(s) might be modified by having the employee review the findings with an appropriate physician or other licensed healthcare professional.'
	END


-- ===================================================================
-- Paragraph 7 & 8, Reminders about Re-evaluation
	DECLARE @TBL_p7 VARCHAR(8000)
	DECLARE @TBL_p8	VARCHAR(8000)
	SET @TBL_p7 =	'Additionally, this individual must immediately be re-evaluated if:'
	SET @TBL_p8 =	'- He/she reports any signs or symptoms that might affect his/her ability to wear a respirator.' + CHAR(13) + CHAR(10) +
					'- A change occurs in the workplace conditions that may result in a substantial increase in the' + CHAR(13) + CHAR(10) + '    physiological burden placed upon him/her.' + CHAR(13) + CHAR(10) +
					'- Information from the respiratory protection program, including fit testing and program evaluation,' + CHAR(13) + CHAR(10) + '    indicates a need for re-evaluation.' + CHAR(13) + CHAR(10) +
					'- His/her supervisor or the respirator program administrator recommends reevaluation.'

	IF (@PARM_CLIENTID = '102457')		-- custom BNSF text
	BEGIN
		IF @TBL_ClearanceLevel IN (4,5)
		BEGIN
			SET @TBL_p7 =	'Please note that the other part of the respirator-use medical clearance process is a fit test to determine if you can physically wear a respirator.  Such fit testing is performed at on site testing vans or in designated evaluation sites.'
			SET @TBL_p8 =	'The specific brand(s)/model(s) of respirator(s) to be worn will be determined by BNSF.  BNSF Engineering Department has been informed of this clearance status.  If you have any questions as to what to do next, please contact your Supervisor.'
		END
		ELSE
		BEGIN
			SET @TBL_p7 = NULL
			SET @TBL_p8 = NULL
		END
	END


-- ===================================================================
-- Paragraph 9, Final Information Provided and How to Contact Us for Follow Up
	DECLARE @TBL_p9 VARCHAR(8000)
	SET @TBL_p9 = 'This recommendation has been mailed to the above individual, along with an explanation that the specific brand(s)/model(s) of respirators(s) to be worn are determined by the employer.'

	IF (@PARM_CLIENTID = '102457')		-- custom BNSF text
	BEGIN
		IF @TBL_ClearanceLevel IN (4,5)
			SET @TBL_p9 =	'Should your health status change or should you be observed having problems using the respirator approved for you, re-evaluation of your ability to wear a respirator may be needed.'
							+ CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) +
							'If you have any questions about your respirator-use clearance, please call the Medical Clearance Review Nurse at 1-913-748-2128.'
		ELSE
			SET @TBL_p9 =	'Should you have any questions about this decision, please call the Examinetics’ Medical Clearance Review Nurse at 1-913-748-2128.'
							+ CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) +
							'BNSF Engineering Department has been informed of this status.'
							+ CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) +
							'Since you are not cleared to wear the standard issue negative pressure type respirator, you may not be able to perform your job duties.  This is an employer decision.  However, an accommodation may be available for you.  A Powered Air Purifying Respirator (PAPR) may afford you the same protection.'
							+ CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) +
							'You will be contacted by the BNSF Medical and Environmental Health Department regarding the possibility of such an accommodation.'
	END


-- ===================================================================
-- FINISH - Report results

SELECT	EMPLOYEE_ID
		, USE_ID
		, USE_ID_VALUE
		, LNF_NAME
		, FNL_NAME
		, CLIENT_ID
		, CLIENT_NAME
		, FACILITY_ID
		, FACILITY_NAME
		, EVENT_ID
		, BATCH_ID
		, TEST_DATE_TIME
		, LEVEL_ID AS CLEARLEVEL
		, REGAGENCY
		, SOURCE_NAME
		, CASE WHEN @PARM_CLIENTID <> '102457' 
				THEN 'RESPIRATOR CLEARANCE NOTIFICATION TO EMPLOYER'
			WHEN @PARM_CLIENTID = '102457' AND LEVEL_ID IN ('4','5') 
				THEN 'RESPIRATOR USE CLEARANCE NOTIFICATION TO BNSF EMPLOYER'
				ELSE 'NON CLEARANCE NOTIFICATION TO BNSF EMPLOYER' END AS CLEARHEADER
		, @TBL_p1 AS P1
		, @TBL_p2 AS P2
		, @TBL_p3 AS P3
		, @TBL_p4 AS P4
		, @TBL_p5 AS P5
		, @TBL_p6 AS P6
		, @TBL_p7 AS P7
		, @TBL_p8 AS P8
		, @TBL_p9 AS P9
FROM	@TBL_FINAL