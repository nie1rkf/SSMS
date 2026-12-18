DECLARE @PARM_INTERNALID			VARCHAR(25)
DECLARE @PARM_TESTDATETIME			DATETIME
DECLARE	@PARM_NON_CLEARANCE_REASON	INT
DECLARE @PARM_USAGE					VARCHAR(10)

SET @PARM_INTERNALID			= '14641340'
SET @PARM_TESTDATETIME			= '2014-1-6 00:00:00.000'
SET @PARM_NON_CLEARANCE_REASON	= 1
SET @PARM_INTERNALID	 = '1749933'
SET @PARM_TESTDATETIME = '2014-11-12 00:01:00.000'

DECLARE @VAR_ClearanceLevel	INT
SET @VAR_ClearanceLevel = (	SELECT LEVEL_ID 
							FROM dbo.EXM_Clearance C
							WHERE EMPLOYEE_ID = @PARM_INTERNALID
								AND TEST_DATE + TEST_TIME = @PARM_TESTDATETIME
								AND REVIEW_CATEGORY_ID = 2)

-- ===================================================================
-- Paragraph 1, explain the program and regulatory agency
	DECLARE		@VAR_p1			varchar(max)
	IF (@VAR_ClearanceLevel IN (4,5))
		SET @VAR_p1 = 'Thank you for completing the OSHA Respirator Medical Questionnaire which is part of the respirator-use medical clearance process.'
	ELSE
		SET @VAR_p1 = 'Thank you for participating in the BNSF Respirator-Use Clearance Process.'

-- ===================================================================
-- Paragraph 2, lead-in to result of clearance
	DECLARE		@VAR_p2			varchar(max)

	IF @VAR_ClearanceLevel IN (4,5)
		SET @VAR_p2 = 'Based on a review of this questionnaire, no medical reasons for disallowing your using a respirator were noted.'
	ELSE
		SET @VAR_p2 = 'Based on '
					+ CASE @PARM_NON_CLEARANCE_REASON
						WHEN 1 THEN 'your responses to the OSHA Respirator Medical Questionnaire'
						WHEN 2 THEN 'medical information received from your treating provider'
						WHEN 3 THEN 'blood pressure readings taken during on-site mobile unit visit'
						WHEN 4 THEN 'lung functions measured during on-site mobile unit visit'
						WHEN 5 THEN 'fit test process'
						WHEN 6 THEN 'certain criterea' END
					+ ', it has been determined that it would be unsafe for you to wear a half-faced or full-faced negative pressure respirator.'

-- ===================================================================
-- Paragraph 3 % 4, LIST of valid respirators
	DECLARE		@VAR_p3			varchar(max)
	DECLARE		@VAR_p4			varchar(max)

	IF @VAR_ClearanceLevel IN (4,5)
	BEGIN
		SET @VAR_p3 =	'You are cleared to wear the following types of respirators:'
		SET @VAR_p4 =	'> Half-face negative pressure respirator' + CHAR(13) + CHAR(10) +
						'> Full-face negative pressure respirator'
	END
	ELSE
	BEGIN
		SET @VAR_p3 = 'You are not currently medically cleared to wear such a respirator.'
	END

-- ===================================================================
-- Paragraph 5 & 6, Reminders about Re-evaluation
	DECLARE		@VAR_p5			varchar(max)
	DECLARE		@VAR_p6			varchar(max)
	IF @VAR_ClearanceLevel IN (4,5)
	BEGIN
		SET @VAR_p5 =	'Please note that the other part of the respirator-use medical clearance process is a fit test to determine if you can physically wear a respirator.  Such fit testing is performed at on site testing vans or in designated evaluation sites.'
		SET @VAR_p6 =	'The specific brand(s)/model(s) of respirator(s) to be worn will be determined by BNSF.  BNSF Engineering Department has been informed of this clearance status.  If you have any questions as to what to do next, please contact your Supervisor.'
	END
	ELSE
	BEGIN
		SET @VAR_p5 = NULL
		SET @VAR_p6 = NULL
	END

-- ===================================================================
-- Paragraph 7, Final Information Provided and How to Contact Us for Follow Up
	DECLARE		@VAR_p7			varchar(max)

	IF @VAR_ClearanceLevel IN (4,5)
		SET @VAR_p7 =	'Should your health status change or should you be observed having problems using the respirator approved for you, re-evaluation of your ability to wear a respirator may be needed.'
						+ CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) +
						'If you have any questions about your respirator-use clearance, please call the Medical Clearance Review Nurse at 1-913-323-2441.'
	ELSE
		SET @VAR_p7 =	'Should you have any questions about this decision, please call the Examinetics’ Medical Clearance Review Nurse at 1-913-323-2441.'
						+ CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) +
						'BNSF Engineering Department has been informed of this status.'
						+ CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) +
						'Since you are not cleared to wear the standard issue negative pressure type respirator, you may not be able to perform your job duties.  This is an employer decision.  However, an accommodation may be available for you.  A Powered Air Purifying Respirator (PAPR) may afford you the same protection.'
						+ CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) +
						'You will be contacted by the BNSF Medical and Environmental Health Department regarding the possibility of such an accommodation.'

-- ===================================================================
-- Paragraph 8, Employee request to be contacted by the HCP
	DECLARE		@VAR_p8			varchar(max)
		SET @VAR_p8 = '(On your medical questionnaire, you indicated that you wanted to speak with a health care professional. If you still would like to do so, you can reach us at 1-913-323-2441.)'
		

-- ===================================================================
-- FINISH - Report results

			SELECT	P.EMPLOYEE_ID
					, SECOND_ID AS USE_ID_VALUE
					, LAST_NAME + ', ' + FIRST_NAME + COALESCE(' ' + NICKNAME, '') AS LNF_NAME
					, FIRST_NAME + ' ' + LAST_NAME + COALESCE(' ' + NICKNAME, '') AS FNL_NAME
					, P.ORG2_ID AS CLIENT_ID
					, O2.ORG_NAME AS CLIENT_NAME
					, P.ORG9_ID AS FACILITY_ID
					, O9.ORG_NAME AS FACILITY_NAME
					, COALESCE(WO_No, 'B' + C.BATCH_ID) AS EVENT_ID
					, C.BATCH_ID
					, TEST_DATE + TEST_TIME AS TEST_DATETIME
					, LEVEL_ID AS CLEARLEVEL
					, dbo.uf_EXM_SourceType(B.SOURCE_TYPE) AS SOURCE_NAME
					, CASE WHEN LEVEL_ID IN ('4','5') 
						THEN 'RESPIRATOR USE CLEARANCE NOTIFICATION TO BNSF EMPLOYEE'
						ELSE 'NON CLEARANCE NOTIFICATION TO BNSF EMPLOYEE' END AS CLEARHEADER
					, @VAR_p1 AS P1
					, @VAR_p2 AS P2
					, @VAR_p3 AS P3
					, @VAR_p4 AS P4
					, @VAR_p5 AS P5
					, @VAR_p6 AS P6
					, @VAR_p7 AS P7
					, CASE WHEN Requested_HCP_Contact_Call = 'True'
						THEN @VAR_p8 END AS P8
			FROM	dbo.PERSONNEL P
				INNER JOIN dbo.EXM_Clearance C ON C.EMPLOYEE_ID = P.EMPLOYEE_ID
				INNER JOIN dbo.ORGINFO O2 ON O2.ORG_INFO_ID = P.ORG2_ID
				LEFT OUTER JOIN dbo.ORGINFO O9 ON O9.ORG_INFO_ID = P.ORG9_ID
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = C.BATCH_ID
			WHERE P.EMPLOYEE_ID = @PARM_INTERNALID
				AND TEST_DATE + TEST_TIME = @PARM_TESTDATETIME
				--AND (COALESCE(WO_No, 'B' + EX.BATCH_ID) = COALESCE(@PARM_EVENTID, @PARM_T_EVENTID))
				AND REVIEW_CATEGORY_ID = 2