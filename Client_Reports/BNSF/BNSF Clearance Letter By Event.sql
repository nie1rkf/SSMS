declare @PARM_INTERNALID as varchar(10)
declare @PARM_EVENTID as varchar(20)
declare @PARM_BATCHID as varchar(20)
declare @PARM_FACILITYID as varchar(10)

DECLARE @PARM_START AS DATETIME
DECLARE @PARM_STOP AS DATETIME

--set @PARM_INTERNALID = '1513073'
--set @PARM_EVENTID = 'B177025'
SET @PARM_START = '1/1/2012'
SET @PARM_STOP = '1/31/2012'

DECLARE @VAR_BATCHID AS TABLE 
(
	EMPLOYEE_ID		VARCHAR (25),
	ORG2_ID			VARCHAR(12),
	ORG9_ID			VARCHAR(12),
	BATCH_ID		VARCHAR(20),
	EVENT_ID		VARCHAR(20),
	TEST_DATE		DATETIME,
	LEVEL_ID		INT,
	SOURCE_TYPE		VARCHAR(20),
	Requested_HCP	BIT
)

IF @PARM_EVENTID IS NOT NULL
BEGIN
	
	INSERT INTO @VAR_BATCHID 
		SELECT C.EMPLOYEE_ID, ORG2_ID, ORG9_ID, C.BATCH_ID, COALESCE(WO_No, 'B' +  C.BATCH_ID), TEST_DATE, LEVEL_ID, SOURCE_TYPE, Requested_HCP_Contact_Call
		FROM dbo.EXM_Clearance C
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = C.BATCH_ID
		WHERE ORG2_ID = '102457'
			AND (ORG9_ID = @PARM_FACILITYID OR @PARM_FACILITYID IS NULL)
			AND (WO_No = @PARM_EVENTID OR B.BATCH_ID = REPLACE(@PARM_EVENTID, 'B', ''))
			AND LEVEL_ID IS NOT NULL
			AND REVIEW_CATEGORY_ID = '2'
END
ELSE
IF @PARM_BATCHID IS NOT NULL
BEGIN
	INSERT INTO @VAR_BATCHID 
		SELECT C.EMPLOYEE_ID, ORG2_ID, ORG9_ID, C.BATCH_ID, COALESCE(WO_No, 'B' +  C.BATCH_ID), TEST_DATE, LEVEL_ID, SOURCE_TYPE, Requested_HCP_Contact_Call
		FROM dbo.EXM_Clearance C
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = C.BATCH_ID
		WHERE ORG2_ID = '102457'
			AND (ORG9_ID = @PARM_FACILITYID OR @PARM_FACILITYID IS NULL)
			AND C.BATCH_ID = @PARM_BATCHID 
			AND LEVEL_ID IS NOT NULL
			AND REVIEW_CATEGORY_ID = '2'
END
ELSE
BEGIN
	INSERT INTO @VAR_BATCHID 
		SELECT C.EMPLOYEE_ID, ORG2_ID, ORG9_ID, C.BATCH_ID, COALESCE(WO_No, 'B' +  C.BATCH_ID), TEST_DATE, LEVEL_ID, SOURCE_TYPE, Requested_HCP_Contact_Call
		FROM dbo.EXM_Clearance C
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = C.BATCH_ID
		WHERE ORG2_ID = '102457'
			AND (ORG9_ID = @PARM_FACILITYID OR @PARM_FACILITYID IS NULL)
			AND TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
			AND LEVEL_ID IS NOT NULL
			AND REVIEW_CATEGORY_ID = '2'
END

	SELECT	P.EMPLOYEE_ID
			, USE_ID
			, CASE WHEN USE_ID = 'EID' THEN SECOND_ID
				WHEN USE_ID = 'GID' THEN SOCIAL_ID	
				WHEN USE_ID = 'NONE' THEN ''
				ELSE P.EMPLOYEE_ID END AS USE_ID_VALUE
			, LAST_NAME + ', ' + FIRST_NAME + COALESCE(' ' + NICKNAME, '') AS LNF_NAME
			, FIRST_NAME + ' ' + LAST_NAME + COALESCE(' ' + NICKNAME, '') AS FNL_NAME
			, P.ORG2_ID AS CLIENT_ID
			, O2.ORG_NAME AS CLIENT_NAME
			, P.ORG9_ID AS FACILITY_ID
			, O9.ORG_NAME AS FACILITY_NAME
			, EVENT_ID
			, BATCH_ID
			, V.TEST_DATE
			, LEVEL_ID AS CLEARLEVEL
			, CASE WHEN SOURCE_TYPE = '3RD_PARTY' THEN '3rd Party'
				WHEN SOURCE_TYPE = 'CLIENT' THEN 'Client'
				WHEN SOURCE_TYPE = 'CLINIC' THEN 'Clinic'
				ELSE 'Internal' END AS SOURCE_NAME
			, CASE WHEN LEVEL_ID IN (4,5) THEN 
					'RESPIRATOR USE CLEARANCE NOTIFICATION TO BNSF EMPLOYEE'
				ELSE 
					'NON CLEARANCE NOTIFICATION TO BNSF EMPLOYEE' 
				END AS CLEARHEADER
			, CASE WHEN LEVEL_ID IN (4,5) THEN
					'Thank you for completing the OSHA Respirator Medical Questionnaire which is part of the respirator-use medical clearance process.'
				ELSE
					'Thank you for participating in the BNSF Respirator-Use Clearance Process.'
				END AS P1
			, CASE WHEN LEVEL_ID IN (4,5) THEN
					'Based on a review of this questionnaire, no medical reasons for disallowing your using a respirator were noted.'
				ELSE
					'It has been determined that it would be unsafe for you to wear a half-faced or full-faced negative pressure respirator.'
				END AS P2
			, CASE WHEN LEVEL_ID IN (4,5) THEN
					'You are cleared to wear the following types of respirators:'
				ELSE
					'You are not currently medically cleared to wear such a respirator.'
				END AS P3
			, CASE WHEN LEVEL_ID IN (4,5) THEN
					'> Half-face negative pressure respirator' + CHAR(13) + CHAR(10) +
					'> Full-face negative pressure respirator'
				END AS P4
			, CASE WHEN LEVEL_ID IN (4,5) THEN
				'Please note that the other part of the respirator-use medical clearance process is a fit test to determine if you can physically wear a respirator.  Such fit testing is performed at on site testing vans or in designated evaluation sites.'
				END AS P5
			, CASE WHEN LEVEL_ID IN (4,5) THEN
				'The specific brand(s)/model(s) of respirator(s) to be worn will be determined by BNSF.  BNSF Engineering Department has been informed of this clearance status.  If you have any questions as to what to do next, please contact your Supervisor.'
				END AS P6
			, CASE WHEN LEVEL_ID IN (4,5) THEN
					'Should your health status change or should you be observed having problems using the respirator approved for you, re-evaluation of your ability to wear a respirator may be needed.'
					+ CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) +
					'If you have any questions about your respirator-use clearance, please call the Medical Clearance Review Nurse at 1-913-748-2128.'
				ELSE
					'Should you have any questions about this decision, please call the Examinetics’ Medical Clearance Review Nurse at 1-913-748-2128.'
					+ CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) +
					'BNSF Engineering Department has been informed of this status.'
					+ CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) +
					'Since you are not cleared to wear the standard issue negative pressure type respirator, you may not be able to perform your job duties.  This is an employer decision.  However, an accommodation may be available for you.  A Powered Air Purifying Respirator (PAPR) may afford you the same protection.'
					+ CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) +
					'You will be contacted by the BNSF Medical and Environmental Health Department regarding the possibility of such an accommodation.'
				END AS P7
			, CASE WHEN Requested_HCP = 'True'
				THEN '(On your medical questionnaire, you indicated that you wanted to speak with a health care professional. If you still would like to do so, you can reach us at 1-913-278-2128.)'
				 END AS P8
	FROM	@VAR_BATCHID V
		INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = V.EMPLOYEE_ID
		INNER JOIN dbo.ORGINFO O2 ON O2.ORG_INFO_ID = P.ORG2_ID
		LEFT OUTER JOIN dbo.ORGINFO O9 ON O9.ORG_INFO_ID = P.ORG9_ID
		CROSS JOIN 
			(
				SELECT	MIS_REPORTS.dbo.uf_NAV_ContactEmployeeID('102457', NULL) AS USE_ID
			) U
	ORDER BY LAST_NAME, FIRST_NAME
