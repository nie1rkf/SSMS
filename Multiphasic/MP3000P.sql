
DECLARE @PARM_INTERNALID VARCHAR(25)
DECLARE @PARM_EVENTID VARCHAR(20)
DECLARE @PARM_TESTDATETIME	DATETIME

SET @PARM_INTERNALID = '19597056'
SET @PARM_EVENTID = '641587'
SET @PARM_TESTDATETIME = '2025-08-19 23:30:00.000'

DECLARE @PAM_INTERNALID		VARCHAR(25)
SET @PAM_INTERNALID		= @PARM_INTERNALID

SELECT	C.EMPLOYEE_ID
		, C.ORG2_ID
		, C.ORG9_ID
		, COALESCE(B.WO_No, 'B' +  C.BATCH_ID) AS EVENT_ID
		, C.BATCH_ID
		, C.TEST_DATE + C.TEST_TIME AS TEST_DATE_TIME
		, EO.description AS CATEGORY_DESCRIPTION
		, CASE WHEN C.Review_Category_ID = 2 THEN CS.MODIFIED_STATUS ELSE CL.Title END AS CLEARANCE_TITLE
		, CASE WHEN B.SOURCE_TYPE = '3RD_PARTY' THEN '3rd Party'
			WHEN B.SOURCE_TYPE = 'CLIENT' THEN 'Client'
			WHEN B.SOURCE_TYPE = 'CLINIC' THEN 'Clinic'
			WHEN B.SOURCE_TYPE IN ('LAB', 'OTHER', 'UNIT') THEN 'Internal' ELSE NULL END AS SOURCE_NAME
		, B.SOURCE_TYPE
		, B.SOURCE_DETAIL
		, CL.Clearance_Text
				-- ERT		
			+ CASE	WHEN C.Review_Category_ID = 6	AND COALESCE(Q1.HEARING_AID, 0) > 0 AND COALESCE(Q1.CORRECTIVE_LENS, 0) > 0	THEN CHAR(10) + 'Must wear/use assistive hearing devices while participating on ERT.' + CHAR(10) + 'Must wear corrective lenses while performing ERT duties.'
					WHEN C.Review_Category_ID = 6	 AND COALESCE(Q1.HEARING_AID, 0) > 0								THEN CHAR(10) + 'Must wear/use assistive hearing devices while participating on ERT.'
					WHEN C.Review_Category_ID = 6	AND COALESCE(Q1.CORRECTIVE_LENS, 0) > 0							THEN CHAR(10) + 'Must wear corrective lenses while performing ERT duties.'
					-- Fire Brigade
					WHEN C.Review_Category_ID = 11	AND COALESCE(Q1.HEARING_AID, 0) > 0 AND COALESCE(Q1.CORRECTIVE_LENS, 0) > 0	THEN CHAR(10) + 'Must wear/use assistive hearing devices while participating on Fire Brigade.' + CHAR(10) + 'Must wear corrective lenses while performing Fire Brigade duties.'
					WHEN C.Review_Category_ID = 11	AND COALESCE(Q1.HEARING_AID, 0) > 0								THEN CHAR(10) + 'Must wear/use assistive hearing devices while participating on Fire Brigade.'
					WHEN C.Review_Category_ID = 11	AND COALESCE(Q1.CORRECTIVE_LENS, 0) > 0							THEN CHAR(10) + 'Must wear corrective lenses while performing Fire Brigade duties.'
					ELSE '' END AS CLEARANCE_TEXT
		, C.Status
		, I.ImageData AS COBRAND_Logo
		, CON.[Country_Region Code] AS Country
FROM dbo.EXM_Clearance C
	INNER JOIN dbo.BATCH B ON B.BATCH_ID = C.BATCH_ID
	INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = B.WO_No COLLATE SQL_Latin1_General_CP1_CI_AS
	INNER JOIN EXM_NAVISION.dbo.[Examinetics$Customer] CON ON CON.No_ = WOH.[Customer No_]
	LEFT OUTER JOIN dbo.EXM_IMAGE I ON I.Source = WOH.Source COLLATE SQL_Latin1_General_CP1_CI_AS
	LEFT OUTER JOIN dbo.EXM_Options EO ON EO.option_type = 'MED_RVW_CATEGORIES' 
										AND EO.option_id = C.REVIEW_CATEGORY_ID
	LEFT OUTER JOIN dbo.EXM_ClearanceLevels CL ON CL.REVIEW_CATEGORY_ID = C.REVIEW_CATEGORY_ID 
											AND CL.LEVEL_ID = C.LEVEL_ID
	LEFT OUTER JOIN dbo.vw_EXM_ClearanceStatus CS ON CS.Employee_ID = C.Employee_ID
												AND CS.Test_Date = C.Test_Date
												AND CS.Test_Time = C.Test_Time
												AND CS.Review_Category_ID = C.Review_Category_ID
	LEFT OUTER JOIN
		(
			SELECT	EMPLOYEE_ID
					, TEST_DATE
					, TEST_TIME
					, SUM(HEARING_AID) AS HEARING_AID
					, SUM(CORRECTIVE_LENS) AS CORRECTIVE_LENS
			FROM
			(
				SELECT	C.EMPLOYEE_ID
						, C.TEST_DATE
						, C.TEST_TIME
						, CASE WHEN QQ.QUESTION_ID IN ('AUDIO_3000', 'AUDIO_3100') AND SUBSTRING(REVERSE(QA.ANSWER), CHARINDEX('|', REVERSE(QA.ANSWER)) + 1, 1) = 'T'
								THEN 1 ELSE 0 END AS HEARING_AID
						, CASE	WHEN QQ.QUESTION_ID = 'VIS_2100'  AND (LEFT(QA.ANSWER, 0) = 'T' OR SUBSTRING(QA.ANSWER, CHARINDEX('|', QA.ANSWER) + 1, 1) = 'T') THEN 1 
								WHEN QQ.QUESTION_ID IN ('VIS_1400', 'VIS_1500') AND QA.ANSWER = 'T' THEN 1 ELSE 0 END CORRECTIVE_LENS
				FROM dbo.EXM_Clearance C
					INNER JOIN  dbo.QUESTIONNAIRE Q 
							INNER JOIN dbo.QUESASK QA	ON QA.QUESTIONNAIRE_ID = Q.QUESTIONNAIRE_ID 
												AND QA.EMPLOYEE_ID = Q.EMPLOYEE_ID 
												AND QA.APPLY_DATE = Q.APPLY_DATE 
												AND QA.APPLY_TIME = Q.APPLY_TIME
							INNER JOIN dbo.QUESTION QQ ON QQ.QUESTION_ID = QA.QUESTION_ID
						ON Q.EMPLOYEE_ID = C.Employee_ID
							AND Q.APPLY_DATE + Q.APPLY_TIME = C.Questionnaire_Date_Time
				WHERE QQ.QUESTION_ID IN ('VIS_1400', 'VIS_1500', 'VIS_2100', 'AUDIO_3000', 'AUDIO_3100')
			) X
			GROUP BY EMPLOYEE_ID
					, TEST_DATE
					, TEST_TIME
		) Q1 ON Q1.EMPLOYEE_ID = C.EMPLOYEE_ID
			AND Q1.Test_Date = C.Test_Date
			AND Q1.Test_Time = C.Test_Time

WHERE C.EMPLOYEE_ID = @PAM_INTERNALID
	AND C.TEST_DATE + C.TEST_TIME = @PARM_TESTDATETIME
ORDER BY CATEGORY_DESCRIPTION