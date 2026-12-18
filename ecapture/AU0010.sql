	--USE ecapture
--select * from dbo.PATIENT_DATA where InternalID = '19312017'
--select * from dbo.EXAM_HEARING order by TestDT desc
--select * from dbo.HEARING_AMBIENT_NOISE_CERTIFICATION

DECLARE @PARM_PATIENTID		INT
DECLARE @PARM_TESTDATETIME	DATETIME
DECLARE @PARM_LANGUAGE		VARCHAR(5)
DECLARE @PARM_AGESHOW		VARCHAR(6)

set @PARM_PATIENTID = 607
set @PARM_PATIENTID = 384

SET @PARM_TESTDATETIME = '2024-02-01 10:52:00'
SET @PARM_TESTDATETIME = '02/01/2024 12:35:00'

SET @PARM_LANGUAGE = 'eng'
SET @PARM_AGESHOW = 'HIDE'


	--SELECT * FROM dbo.PATIENT_DATA where InternalID = '2261652'
 --SELECT TestType, LeftSTS, RightSTS, * fROM dbo.EXAM_HEARING WHERE PatientID = 7 order by PatientID, TestDT desc
--==================================================================================================================================================
-- AU0010
--==================================================================================================================================================
IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	EMPLOYEE_ID					INT
	, ORG2_ID					INT
	, ORG9_ID					INT
	, EVENT_ID					VARCHAR(30)
	, TEST_DATE					DATETIME
	, TEST_DATE_TIME			DATETIME
	, TEST_TYPE					VARCHAR(10)
	, GENDER					VARCHAR(1)
	, BIRTH_DATE				DATETIME
	, AGE						INT
	, NOISE_EXPOSURE			DEC(5,1)
	, INSTRUMENT_ID				VARCHAR(255)
	, PROVIDER_ID				VARCHAR(20)
	, ACTIVE_MAKE				VARCHAR(100)
	, ACTIVE_MODEL				VARCHAR(50)
	, ACTIVE_SERIAL				VARCHAR(50)
	, ACTIVE_CALIBRATION		DATETIME
	, ACTIVE_OHS				VARCHAR(255)
	, HANC_CertificationDT		DATETIME
	, MeasuredLevel500Hz		DEC(5,2)
	, MeasuredLevel1Khz			DEC(5,2)
	, MeasuredLevel2Khz			DEC(5,2)
	, MeasuredLevel4Khz			DEC(5,2)
	, MeasuredLevel8Khz			DEC(5,2)
	, LeftSTS					INT
	, RightSTS					INT
	, FINAL_LEFT_STS			VARCHAR(20)
	, FINAL_RIGHT_STS			VARCHAR(20)
	, FINAL_LEFT_RECORDABLE		VARCHAR(20)
	, FINAL_RIGHT_RECORDABLE	VARCHAR(20)
	, Age_Correction_Applied	INT
	, Left_10dB_Change			VARCHAR(20)
	, Right_10dB_Change			VARCHAR(20)
	, LEFT_LOW_LOSS				VARCHAR(20)
	, RIGHT_LOW_LOSS			VARCHAR(20)
	, LEFT_HIGH_LOSS			VARCHAR(20)
	, RIGHT_HIGH_LOSS			VARCHAR(20)
	, LEFT_OSCOPE				VARCHAR(20)
	, RIGHT_OSCOPE				VARCHAR(20)
	, LEFT_OSCOPE_TRANS			VARCHAR(20)
	, RIGHT_OSCOPE_TRANS		VARCHAR(20)
	, MRI_PatientID				INT
)

INSERT INTO #TBL_TEMP
	SELECT	DISTINCT H.PatientID AS EMPLOYEE_ID
			, P.ClientID	AS ORG2_ID
			, P.FacilityID	AS ORG9_ID
			, WO.WorkOrderNo AS EVENT_ID
			, CONVERT(DATETIME, CONVERT(DATE, H.TestDT)) AS TEST_DATE
			, H.TestDT		AS TEST_DATE_TIME
			, H.TestType	AS TEST_TYPE
			, P.Gender		AS GENDER
			, P.BirthDate
			, CASE	WHEN P.BirthDate BETWEEN '17530101' AND '99991231' AND H.TestDT  BETWEEN '17530101' AND '99991231'
					THEN CASE WHEN DATEADD(YEAR, DATEPART(YEAR, CONVERT(DATETIME, H.TestDT) - CONVERT(DATETIME, P.BirthDate)) - 1900, CONVERT(DATETIME, P.BirthDate)) > CONVERT(DATETIME, H.TestDT)
							THEN DATEPART(YEAR, CONVERT(DATETIME, H.TestDT) - CONVERT(DATETIME, P.BirthDate)) - 1901
							ELSE DATEPART(YEAR, CONVERT(DATETIME, H.TestDT) - CONVERT(DATETIME, P.BirthDate)) - 1900 END 
					ELSE NULL END AS AGE
			, H.NoiseExposureTWA AS NOISE_EXPOSURE
			, H.AudioMeterID AS INSTRUMENT_ID
			, H.CAOHCCertificationNo	AS PROVIDER_ID
			, E.Manufacturer AS ACTIVE_MAKE
			, E.ModelNo AS ACTIVE_MODEL		
			, E.SerialNo AS ACTIVE_SERIAL
			, E.CalibrationDate AS ACTIVE_CALIBRATION
			, H.TechName AS ACTIVE_OHS

			, HANC.CertificationDT AS HANC_CertificationDT
			, HANC.MeasuredLevel500Hz
			, HANC.MeasuredLevel1Khz
			, HANC.MeasuredLevel2Khz
			, HANC.MeasuredLevel4Khz
			, HANC.MeasuredLevel8Khz

			, H.LeftSTS
			, H.RightSTS
			, CASE WHEN COALESCE(H.LeftSTS, 0) <> 0 THEN 'Yes' ELSE 'No' END FINAL_LEFT_STS
			, CASE WHEN COALESCE(H.RightSTS, 0) <> 0 THEN 'Yes' ELSE 'No' END AS FINAL_RIGHT_STS
			, CASE WHEN COALESCE(H.LeftPR, 0) <> 0		THEN 'Yes'	ELSE 'No' END AS FINAL_LEFT_RECORDABLE
			, CASE WHEN COALESCE(H.RightPR, 0) <> 0		THEN 'Yes'	ELSE 'No' END AS FINAL_RIGHT_RECORDABLE
			, H.AgeCorrectionApplied AS Age_Correction_Applied
			, CONVERT(VARCHAR(5), CONVERT(DEC(10,1), CASE WHEN H.AgeCorrectionApplied = 0 THEN H.Left10dBChange		ELSE H.Left10dBChangeAgeCorrected	END)) + ' dB' AS Left_10dB_Change
			, CONVERT(VARCHAR(5), CONVERT(DEC(10,1), CASE WHEN H.AgeCorrectionApplied = 0 THEN H.Right10dBChange	ELSE H.Right10dBChangeAgeCorrected	END)) + ' dB' AS Right_10dB_Change
			, CASE	WHEN (COALESCE(H.Left500Hz, 0) + COALESCE(H.Left1kHz, 0) + COALESCE(H.Left2kHz, 0) + COALESCE(H.Left3kHz, 0)) / 4 < 27
						AND ((COALESCE(H.Left500Hz, 0) >= 40) OR (COALESCE(H.Left1kHz, 0) >= 40) OR (COALESCE(H.Left2kHz, 0) >= 40) OR (COALESCE(H.Left3kHz, 0) >= 40)) THEN 'SLIGHT'
					WHEN (COALESCE(H.Left500Hz, 0) + COALESCE(H.Left1kHz, 0) + COALESCE(H.Left2kHz, 0) + COALESCE(H.Left3kHz, 0)) / 4 < 27	THEN 'NORMAL'
					WHEN (COALESCE(H.Left500Hz, 0) + COALESCE(H.Left1kHz, 0) + COALESCE(H.Left2kHz, 0) + COALESCE(H.Left3kHz, 0)) / 4 < 41	THEN 'MILD'
					WHEN (COALESCE(H.Left500Hz, 0) + COALESCE(H.Left1kHz, 0) + COALESCE(H.Left2kHz, 0) + COALESCE(H.Left3kHz, 0)) / 4 < 71	THEN 'MODERATE'
					WHEN (COALESCE(H.Left500Hz, 0) + COALESCE(H.Left1kHz, 0) + COALESCE(H.Left2kHz, 0) + COALESCE(H.Left3kHz, 0)) / 4 <= 90 THEN 'SEVERE'
					ELSE 'PROFOUND' END AS LEFT_LOW_LOSS
			, CASE	WHEN (COALESCE(H.Right500Hz, 0) + COALESCE(H.Right1kHz, 0) + COALESCE(H.Right2kHz, 0) + COALESCE(H.Right3kHz, 0)) / 4 < 27
						AND ((COALESCE(H.Right500Hz, 0) >= 40) OR (COALESCE(H.Right1kHz, 0) >= 40) OR (COALESCE(H.Right2kHz, 0) >= 40) OR (COALESCE(H.Right3kHz, 0) >= 40)) THEN 'SLIGHT'
					WHEN (COALESCE(H.Right500Hz, 0) + COALESCE(H.Right1kHz, 0) + COALESCE(H.Right2kHz, 0) + COALESCE(H.Right3kHz, 0)) / 4 < 27	THEN 'NORMAL'
					WHEN (COALESCE(H.Right500Hz, 0) + COALESCE(H.Right1kHz, 0) + COALESCE(H.Right2kHz, 0) + COALESCE(H.Right3kHz, 0)) / 4 < 41  THEN 'MILD'
					WHEN (COALESCE(H.Right500Hz, 0) + COALESCE(H.Right1kHz, 0) + COALESCE(H.Right2kHz, 0) + COALESCE(H.Right3kHz, 0)) / 4 < 71  THEN 'MODERATE'
					WHEN (COALESCE(H.Right500Hz, 0) + COALESCE(H.Right1kHz, 0) + COALESCE(H.Right2kHz, 0) + COALESCE(H.Right3kHz, 0)) / 4 <= 90 THEN 'SEVERE'
					ELSE 'PROFOUND' END AS RIGHT_LOW_LOSS

			, CASE	WHEN (COALESCE(H.Left3kHz, 0) + COALESCE(H.Left4kHz, 0) + COALESCE(H.Left6kHz, 0)) / 3 < 27
						AND ((COALESCE(H.Left3kHz, 0) >= 40) OR (COALESCE(H.Left4kHz, 0) >= 40) OR (COALESCE(H.Left6kHz, 0) >= 40)) THEN 'SLIGHT'
					WHEN (COALESCE(H.Left3kHz, 0) + COALESCE(H.Left4kHz, 0) + COALESCE(H.Left6kHz, 0)) / 3 < 27	 THEN 'NORMAL'
					WHEN (COALESCE(H.Left3kHz, 0) + COALESCE(H.Left4kHz, 0) + COALESCE(H.Left6kHz, 0)) / 3 < 41  THEN 'MILD'
					WHEN (COALESCE(H.Left3kHz, 0) + COALESCE(H.Left4kHz, 0) + COALESCE(H.Left6kHz, 0)) / 3 < 71  THEN 'MODERATE'
					WHEN (COALESCE(H.Left3kHz, 0) + COALESCE(H.Left4kHz, 0) + COALESCE(H.Left6kHz, 0)) / 3 <= 90 THEN 'SEVERE'
					ELSE 'PROFOUND' END AS LEFT_HIGH_LOSS
			, CASE	WHEN (COALESCE(H.Right3kHz, 0) + COALESCE(H.Right4kHz, 0) + COALESCE(H.Right6kHz, 0)) / 3 < 27
						AND ((COALESCE(H.Right3kHz, 0) >= 40) OR (COALESCE(H.Right4kHz, 0) >= 40) OR (COALESCE(H.Right6kHz, 0) >= 40)) THEN 'SLIGHT'
					WHEN (COALESCE(H.Right3kHz, 0) + COALESCE(H.Right4kHz, 0) + COALESCE(H.Right6kHz, 0)) / 3 < 27	THEN 'NORMAL'
					WHEN (COALESCE(H.Right3kHz, 0) + COALESCE(H.Right4kHz, 0) + COALESCE(H.Right6kHz, 0)) / 3 < 41  THEN 'MILD'
					WHEN (COALESCE(H.Right3kHz, 0) + COALESCE(H.Right4kHz, 0) + COALESCE(H.Right6kHz, 0)) / 3 < 71  THEN 'MODERATE'
					WHEN (COALESCE(H.Right3kHz, 0) + COALESCE(H.Right4kHz, 0) + COALESCE(H.Right6kHz, 0)) / 3 <= 90 THEN 'SEVERE'
					ELSE 'PROFOUND' END AS RIGHT_HIGH_LOSS
			, H.LeftOscope	AS LEFT_OSCOPE
			, H.RightOscope AS RIGHT_OSCOPE
			, LOSCOPE.Text1 AS LEFT_OSCOPE_TRANS
			, ROSCOPE.Text1	AS RIGHT_OSCOPE_TRANS
			, MRI.PatientID AS MRI_PatientID
	FROM dbo.EXAM_HEARING H
		LEFT OUTER JOIN dbo.PATIENT_WORKORDER PWO
				INNER JOIN dbo.WORKORDER WO ON WO.ID = PWO.WorkOrderID
			ON PWO.ID = H.PatientWorkOrderID
		INNER JOIN dbo.PATIENT_DATA P ON P.ID = H.PatientID
		LEFT OUTER JOIN dbo.EQUIPMENT_DATA E ON E.EquipID = H.AudioMeterID
		LEFT OUTER JOIN dbo.HEARING_AMBIENT_NOISE_CERTIFICATION HANC 
				INNER JOIN
					(
						SELECT	CONVERT(DATETIME, CONVERT(DATE, ModifiedDT)) AS DTE
								, MAX(ModifiedDT) AS MAX_ModifiedDT
						FROM dbo.HEARING_AMBIENT_NOISE_CERTIFICATION
						GROUP BY CONVERT(DATETIME, CONVERT(DATE, ModifiedDT))
					) M ON M.DTE = CONVERT(DATETIME, CONVERT(DATE, HANC.ModifiedDT))
			ON HANC.ModifiedDT BETWEEN DATEADD(DAY, -1, H.TestDT) AND H.TestDT
		LEFT OUTER JOIN dbo.HEARING_CALIBRATION C ON C.AudioMeterID = H.AudioMeterID
												AND C.WorkOrderID = H.PatientWorkOrderID
		LEFT OUTER JOIN dbo.LANGUAGE_TRANSLATION LOSCOPE ON LOSCOPE.KEY1 = H.LeftOscope
													AND LOSCOPE.TableName = 'OTOSCOPE_RESULT'
													AND LOSCOPE.LanguageID = COALESCE(@PARM_LANGUAGE, 'eng')
		LEFT OUTER JOIN dbo.LANGUAGE_TRANSLATION ROSCOPE ON ROSCOPE.KEY1 = H.RightOscope
													AND ROSCOPE.TableName = 'OTOSCOPE_RESULT'
													AND ROSCOPE.LanguageID = COALESCE(@PARM_LANGUAGE, 'eng')
		LEFT OUTER JOIN dbo.EXAM_HEARING_REVIEWISSUES MRI ON MRI.PatientID = H.PatientID
													AND MRI.TestDT = H.TestDT
													AND MRI.IssueTypeID IN (1,2,3,4,36,46,50)
	WHERE H.PatientID = @PARM_PATIENTID
		AND H.TestDT = @PARM_TESTDATETIME

SELECT	H.EMPLOYEE_ID				
		, H.ORG2_ID				
		, H.ORG9_ID				
		, H.EVENT_ID				
		, H.TEST_DATE				
		, H.TEST_DATE_TIME		
		, H.TEST_TYPE				
		, H.GENDER				
		, H.BIRTH_DATE			
		, H.AGE					
		, H.NOISE_EXPOSURE		
		, H.INSTRUMENT_ID			
		, H.PROVIDER_ID			
		, H.ACTIVE_MAKE			
		, H.ACTIVE_MODEL			
		, H.ACTIVE_SERIAL			
		, H.ACTIVE_CALIBRATION	
		, H.ACTIVE_OHS			
		, H.HANC_CertificationDT	
		, H.MeasuredLevel500Hz	
		, H.MeasuredLevel1Khz		
		, H.MeasuredLevel2Khz		
		, H.MeasuredLevel4Khz		
		, H.MeasuredLevel8Khz		
		, H.LeftSTS
		, H.RightSTS
		, H.FINAL_LEFT_STS		
		, CASE WHEN H.FINAL_LEFT_STS = 'Yes' THEN CASE WHEN @PARM_LANGUAGE = 'spa' THEN 'Si' ELSE FINAL_LEFT_STS END
				+ CASE H.TEST_TYPE
						WHEN 'A' THEN CASE WHEN @PARM_LANGUAGE = 'spa' THEN '-Inicial' ELSE '-Initial' END
						WHEN 'V' THEN CASE WHEN @PARM_LANGUAGE = 'spa' THEN '-Validado por el mismo día' ELSE '-Validated By Same Day Recheck' END
						WHEN 'R' THEN CASE WHEN @PARM_LANGUAGE = 'spa' THEN '-Confirmado por de prueba' ELSE '-Confirmed By Retest' END
						ELSE '' END 
				WHEN H.FINAL_LEFT_STS = 'No' AND H.TEST_TYPE = 'A' THEN H.FINAL_LEFT_STS 
				ELSE H.FINAL_LEFT_STS + CASE WHEN EH.LeftSTS = 1 THEN CASE WHEN @PARM_LANGUAGE = 'spa' THEN '-Derogado' ELSE '-Repealed (' + H.TEST_TYPE + ')' END ELSE '' END END AS FINAL_LEFT_STS_VERBIAGE
		, H. FINAL_RIGHT_STS
		, CASE WHEN H.FINAL_RIGHT_STS = 'Yes' THEN CASE WHEN @PARM_LANGUAGE = 'spa' THEN 'Si' ELSE FINAL_RIGHT_STS END
				+ CASE H.TEST_TYPE
						WHEN 'A' THEN CASE WHEN @PARM_LANGUAGE = 'spa' THEN '-Inicial' ELSE '-Initial' END
						WHEN 'V' THEN CASE WHEN @PARM_LANGUAGE = 'spa' THEN '-Validado por el mismo día' ELSE '-Validated By Same Day Recheck' END
						WHEN 'R' THEN CASE WHEN @PARM_LANGUAGE = 'spa' THEN '-Confirmado por de prueba' ELSE '-Confirmed By Retest' END
						ELSE '' END 
				WHEN H.FINAL_RIGHT_STS = 'No' AND H.TEST_TYPE = 'A' THEN H.FINAL_RIGHT_STS 
				ELSE H.FINAL_RIGHT_STS + CASE WHEN EH.RightSTS = 1 THEN CASE WHEN @PARM_LANGUAGE = 'spa' THEN '-Derogado' ELSE '-Repealed (' + H.TEST_TYPE + ')' END ELSE '' END	END AS FINAL_RIGHT_STS_VERBIAGE
		, H.FINAL_LEFT_RECORDABLE	
		, H.FINAL_RIGHT_RECORDABLE
		, H.Age_Correction_Applied
		, H.Left_10dB_Change		
		, H.Right_10dB_Change		
		, H.LEFT_LOW_LOSS			
		, H.RIGHT_LOW_LOSS		
		, H.LEFT_HIGH_LOSS		
		, H.RIGHT_HIGH_LOSS		
		, H.LEFT_OSCOPE			
		, H.RIGHT_OSCOPE			
		, H.LEFT_OSCOPE_TRANS		
		, H.RIGHT_OSCOPE_TRANS	

		, H.PREV_TEST_DATE_TIME
		, EH.LeftSTS AS PREV_Left_STS
		, EH.RightSTS AS PREV_Right_STS
		, MRI_PatientID
FROM
(
	SELECT * 
			, (	SELECT TOP 1 TestDT
				FROM dbo.EXAM_HEARING 
				WHERE PatientID = T.EMPLOYEE_ID 
					AND TestDT < T.TEST_DATE_TIME 
					AND TestType IN ('A','T','H','O') 
				ORDER BY TestDT DESC) AS PREV_TEST_DATE_TIME
	FROM #TBL_TEMP T
) H
	LEFT OUTER JOIN dbo.EXAM_HEARING EH ON EH.PatientID = H.EMPLOYEE_ID
								AND EH.TestDT = H.PREV_TEST_DATE_TIME

--==================================================================================================================================================
-- Audiologist Review Messages
/*
IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_REVIEWISSUES'))
DROP TABLE #TBL_REVIEWISSUES;

CREATE TABLE #TBL_REVIEWISSUES
(
	Type_ID				INT
	, Reg_Agency		VARCHAR(10)
	, Report_Issue_Name	VARCHAR(100)
	, Review_Issue_Name	VARCHAR(100)
	, Review_Issue_Text	VARCHAR(MAX)
)

INSERT INTO #TBL_REVIEWISSUES
	VALUES (0, 'ALL'		, 'No Problems'				, 'No Problems'						, 'Your hearing test results require no follow-up at this time.' + CHAR(10) + 'Remember - Your hearing is valuable. It is what allows you to connect with those around you and enjoy life more fully. Please do everything in your power to protect your hearing every day.  You won’t regret it.')
			, (13,	'ALL'	, 'Standard Threshold Shift', 'Standard Threshold Shift'		, 'Your test results indicate that you had a standard threshold shift (STS).  This is an indication that there has been a greater than expected change in your hearing since your baseline test.' + CHAR(10) + 'There can be many reasons for changes in hearing.  In order to verify whether your hearing has really changed, Examinetics recommends that you be retested after being away from any significant noise for at least 14 hours.  Please follow-up with your supervisor regarding having your hearing retested')
			, (38,	'ALL'	, 'Confirmed Standard Threshold Shift', 'Confirmed Standard Threshold Shift (STS)', 'Your test results confirm the standard threshold shift (STS) that was identified on a previous test.  This is an indication that there has been a greater than expected change in your hearing since you baseline test.' + CHAR(10) + 'There can be many reasons for changes in hearing.  To prevent any further changes due to noise exposure, please ensure you are wearing your hearing protection correctly any time you are around to excessive noise.')
			, (1,	'OSHA'	, 'Possible Medical Issues'	, 'Medical Evaluation'				, 'A potential medical issue was seen in the (left/right/both) outer ear or ear canal when we inspected your ears with an earlight before the hearing test.  You should follow-up with your physician to have this issue evaluated.  Until you receive clearance from your physician, you should use earmuffs instead of earplugs.')
			, (2,	'OSHA'	, 'Possible Medical Issues'	, 'Asymmetrical Loss New'			, 'A potential medical issue was seen in the (left/right/both) outer ear or ear canal when we inspected your ears with an earlight before the hearing test.  You should follow-up with your physician to have this issue evaluated.  Until you receive clearance from your physician, you should use earmuffs instead of earplugs.')
			, (36,	'OSHA'	, 'Possible Medical Issues'	, 'Asymmetrical Loss Longstanding'	, 'A potential medical issue was seen in the (left/right/both) outer ear or ear canal when we inspected your ears with an earlight before the hearing test.  You should follow-up with your physician to have this issue evaluated.  Until you receive clearance from your physician, you should use earmuffs instead of earplugs.')
			, (1,	'MSHA'	, 'Other Issues'			, 'Medical Evaluation'				, 'Your current test results indicate you should see a clinical audiologist for a complete audiological evaluation. Scheduling of and payment for this follow-up is your responsibility.')
			, (2,	'MSHA'	, 'Other Issues'			, 'Asymmetrical Loss New'			, 'Your current test results indicate you should see a clinical audiologist for a complete audiological evaluation. Scheduling of and payment for this follow-up is your responsibility.')
			, (36,	'MSHA'	, 'Other Issues'			, 'Asymmetrical Loss Longstanding'	, 'Your current test results indicate you should see a clinical audiologist for a complete audiological evaluation. Scheduling of and payment for this follow-up is your responsibility.')
			, (6,	'ALL'	, 'Other Issues'			, 'Noise Notch'						, 'Your current test result shows a pattern often associated with unprotected noise exposure. Please be diligent in wearing hearing protection.')
			, (8,	'ALL'	, 'Other Issues'			, 'High Frequency Loss'				, 'Your current test results indicate a pattern of hearing loss that may cause difficulty hearing some speech or other signals, especially when in noise or while wearing hearing protection. If you experience difficulty hearing in noise, especially when wearing hearing protection, please consult your employer about the possibility if using different hearing protection.')
			, (14,	'ALL'	, 'Other Issues'			, 'Change at 2000Hz'				, 'Your current test results indicate a pattern of hearing loss that may cause difficulty hearing some speech or other signals, especially when in noise or while wearing hearing protection. If you experience difficulty hearing in noise, especially when wearing hearing protection, please consult your employer about the possibility if using different hearing protection.')
			, (17,	'ALL'	, 'Other Issues'			, 'Progressive Noise Notch'			, 'Your current test result shows a pattern often associated with unprotected noise exposure. Please be diligent in wearing hearing protection.')
			, (10,	'ALL'	, 'Possible Medical Issues'	, 'Otoscopic Blockage'				, 'A potential medical issue was seen in the (left/right/both) outer ear or ear canal when we inspected your ears with an earlight before the hearing test.  You should follow-up with your physician to have this issue evaluated.  Until you receive clearance from your physician, you should use earmuffs instead of earplugs')
			, (9,	'ALL'	, 'Possible Medical Issues'	, 'Otoscopic Problem'				, 'A potential medical issue was seen in the (left/right/both) outer ear or ear canal when we inspected your ears with an earlight before the hearing test.  You should follow-up with your physician to have this issue evaluated.  Until you receive clearance from your physician, you should use earmuffs instead of earplugs')
			, (27, 'MSHA'	, 'Other Issues'			, 'Audiology Referral'				, 'Your current test results indicate you should see a clinical audiologist for a complete audiological evaluation. Scheduling of and payment for this follow-up is your responsibility.')
			
			--, (11, 'ALL', 'Better Test', '')
*/
/*
IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	EMPLOYEE_ID			INT
	, Reg_Agency		VARCHAR(50)
	, TEST_DATE_TIME	DATETIME
	, LEFT_LOW_LOSS		VARCHAR(20)
	, RIGHT_LOW_LOSS	VARCHAR(20)
	, LEFT_HIGH_LOSS	VARCHAR(20)
	, RIGHT_HIGH_LOSS	VARCHAR(20)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_FINAL'))
DROP TABLE #TBL_FINAL;

CREATE TABLE #TBL_FINAL
(
	EMPLOYEE_ID			INT
	, Reg_Agency		VARCHAR(50)
	, TEST_DATE_TIME	DATETIME
	, EarsAffected		VARCHAR(5)
	, IssueTypeID		INT
)

INSERT INTO #TBL_TEMP
	SELECT	DISTINCT H.PatientID		AS EMPLOYEE_ID
			, COALESCE(NULLIF(O9.RegulatoryAgency, 'FRA'), 'OSHA') AS Reg_Agency
			, H.TestDT		AS TEST_DATE_TIME
			, CASE	WHEN (COALESCE(H.Left500Hz, 0) + COALESCE(H.Left1kHz, 0) + COALESCE(H.Left2kHz, 0) + COALESCE(H.Left3kHz, 0)) / 4 < 27
						AND ((COALESCE(H.Left500Hz, 0) >= 40) OR (COALESCE(H.Left1kHz, 0) >= 40) OR (COALESCE(H.Left2kHz, 0) >= 40) OR (COALESCE(H.Left3kHz, 0) >= 40)) THEN 'SLIGHT'
					WHEN (COALESCE(H.Left500Hz, 0) + COALESCE(H.Left1kHz, 0) + COALESCE(H.Left2kHz, 0) + COALESCE(H.Left3kHz, 0)) / 4 < 27	THEN 'NORMAL'
					WHEN (COALESCE(H.Left500Hz, 0) + COALESCE(H.Left1kHz, 0) + COALESCE(H.Left2kHz, 0) + COALESCE(H.Left3kHz, 0)) / 4 < 41	THEN 'MILD'
					WHEN (COALESCE(H.Left500Hz, 0) + COALESCE(H.Left1kHz, 0) + COALESCE(H.Left2kHz, 0) + COALESCE(H.Left3kHz, 0)) / 4 < 71	THEN 'MODERATE'
					WHEN (COALESCE(H.Left500Hz, 0) + COALESCE(H.Left1kHz, 0) + COALESCE(H.Left2kHz, 0) + COALESCE(H.Left3kHz, 0)) / 4 <= 90 THEN 'SEVERE'
					ELSE 'PROFOUND' END AS LEFT_LOW_LOSS
			, CASE	WHEN (COALESCE(H.Right500Hz, 0) + COALESCE(H.Right1kHz, 0) + COALESCE(H.Right2kHz, 0) + COALESCE(H.Right3kHz, 0)) / 4 < 27
						AND ((COALESCE(H.Right500Hz, 0) >= 40) OR (COALESCE(H.Right1kHz, 0) >= 40) OR (COALESCE(H.Right2kHz, 0) >= 40) OR (COALESCE(H.Right3kHz, 0) >= 40)) THEN 'SLIGHT'
					WHEN (COALESCE(H.Right500Hz, 0) + COALESCE(H.Right1kHz, 0) + COALESCE(H.Right2kHz, 0) + COALESCE(H.Right3kHz, 0)) / 4 < 27	THEN 'NORMAL'
					WHEN (COALESCE(H.Right500Hz, 0) + COALESCE(H.Right1kHz, 0) + COALESCE(H.Right2kHz, 0) + COALESCE(H.Right3kHz, 0)) / 4 < 41  THEN 'MILD'
					WHEN (COALESCE(H.Right500Hz, 0) + COALESCE(H.Right1kHz, 0) + COALESCE(H.Right2kHz, 0) + COALESCE(H.Right3kHz, 0)) / 4 < 71  THEN 'MODERATE'
					WHEN (COALESCE(H.Right500Hz, 0) + COALESCE(H.Right1kHz, 0) + COALESCE(H.Right2kHz, 0) + COALESCE(H.Right3kHz, 0)) / 4 <= 90 THEN 'SEVERE'
					ELSE 'PROFOUND' END AS RIGHT_LOW_LOSS

			, CASE	WHEN (COALESCE(H.Left3kHz, 0) + COALESCE(H.Left4kHz, 0) + COALESCE(H.Left6kHz, 0)) / 3 < 27
						AND ((COALESCE(H.Left3kHz, 0) >= 40) OR (COALESCE(H.Left4kHz, 0) >= 40) OR (COALESCE(H.Left6kHz, 0) >= 40)) THEN 'SLIGHT'
					WHEN (COALESCE(H.Left3kHz, 0) + COALESCE(H.Left4kHz, 0) + COALESCE(H.Left6kHz, 0)) / 3 < 27	 THEN 'NORMAL'
					WHEN (COALESCE(H.Left3kHz, 0) + COALESCE(H.Left4kHz, 0) + COALESCE(H.Left6kHz, 0)) / 3 < 41  THEN 'MILD'
					WHEN (COALESCE(H.Left3kHz, 0) + COALESCE(H.Left4kHz, 0) + COALESCE(H.Left6kHz, 0)) / 3 < 71  THEN 'MODERATE'
					WHEN (COALESCE(H.Left3kHz, 0) + COALESCE(H.Left4kHz, 0) + COALESCE(H.Left6kHz, 0)) / 3 <= 90 THEN 'SEVERE'
					ELSE 'PROFOUND' END AS LEFT_HIGH_LOSS
			, CASE	WHEN (COALESCE(H.Right3kHz, 0) + COALESCE(H.Right4kHz, 0) + COALESCE(H.Right6kHz, 0)) / 3 < 27
						AND ((COALESCE(H.Right3kHz, 0) >= 40) OR (COALESCE(H.Right4kHz, 0) >= 40) OR (COALESCE(H.Right6kHz, 0) >= 40)) THEN 'SLIGHT'
					WHEN (COALESCE(H.Right3kHz, 0) + COALESCE(H.Right4kHz, 0) + COALESCE(H.Right6kHz, 0)) / 3 < 27	THEN 'NORMAL'
					WHEN (COALESCE(H.Right3kHz, 0) + COALESCE(H.Right4kHz, 0) + COALESCE(H.Right6kHz, 0)) / 3 < 41  THEN 'MILD'
					WHEN (COALESCE(H.Right3kHz, 0) + COALESCE(H.Right4kHz, 0) + COALESCE(H.Right6kHz, 0)) / 3 < 71  THEN 'MODERATE'
					WHEN (COALESCE(H.Right3kHz, 0) + COALESCE(H.Right4kHz, 0) + COALESCE(H.Right6kHz, 0)) / 3 <= 90 THEN 'SEVERE'
					ELSE 'PROFOUND' END AS RIGHT_HIGH_LOSS			
	FROM dbo.EXAM_HEARING H
		INNER JOIN dbo.PATIENT_DATA P 
				INNER JOIN dbo.CLIENT_FACILITY O9 ON O9.ID = P.FacilityID
			ON P.ID = H.PatientID
	WHERE H.PatientID = @PARM_PATIENTID
		AND H.TestDT = @PARM_TESTDATETIME

--SELECT * FROM #TBL_TEMP

INSERT INTO #TBL_FINAL
	SELECT	T1.EMPLOYEE_ID
			, T1.Reg_Agency
			, T1.TEST_DATE_TIME
			, T1.EarsAffected
			, T1.IssueTypeID
	FROM
	(
		SELECT	EMPLOYEE_ID
				, Reg_Agency
				, TEST_DATE_TIME
				, EarsAffected
				, IssueTypeID
		FROM
		(
			SELECT	EMPLOYEE_ID
					, Reg_Agency
					, TEST_DATE_TIME
					, CASE	WHEN LEFT_LOW_LOSS IN ('MODERATE', 'SEVERE', 'PROFOUND') AND RIGHT_LOW_LOSS IN ('MODERATE', 'SEVERE', 'PROFOUND') THEN 'Both'
							WHEN LEFT_LOW_LOSS IN ('MODERATE', 'SEVERE', 'PROFOUND') THEN 'Left'
							WHEN RIGHT_LOW_LOSS IN ('MODERATE', 'SEVERE', 'PROFOUND') THEN 'Right' END AS EarsAffected
					, CASE WHEN LEFT_LOW_LOSS IN ('MODERATE', 'SEVERE', 'PROFOUND') OR RIGHT_LOW_LOSS IN ('MODERATE', 'SEVERE', 'PROFOUND') THEN 14 ELSE 0 END AS IssueTypeID --High Frequency Loss
			FROM #TBL_TEMP
		
			UNION
			SELECT	EMPLOYEE_ID
					, Reg_Agency
					, TEST_DATE_TIME
					, CASE	WHEN LEFT_HIGH_LOSS IN ('MODERATE', 'SEVERE', 'PROFOUND') AND RIGHT_HIGH_LOSS IN ('MODERATE', 'SEVERE', 'PROFOUND') THEN 'Both'
							WHEN LEFT_HIGH_LOSS IN ('MODERATE', 'SEVERE', 'PROFOUND') THEN 'Left'
							WHEN RIGHT_HIGH_LOSS IN ('MODERATE', 'SEVERE', 'PROFOUND') THEN 'Right' END AS EarsAffected
					, CASE WHEN LEFT_HIGH_LOSS IN ('MODERATE', 'SEVERE', 'PROFOUND') OR RIGHT_HIGH_LOSS IN ('MODERATE', 'SEVERE', 'PROFOUND') THEN 8 ELSE 0 END AS IssueTypeID --Change at 2000Hz
			FROM #TBL_TEMP
		) X
		WHERE IssueTypeID <> 0
					
		UNION 
		SELECT	T.EMPLOYEE_ID
				, T.Reg_Agency
				, T.TEST_DATE_TIME
				, CASE MRI.EarsAffected
					WHEN 'BOTH' THEN 'Both'
					WHEN 'LEFT' THEN 'Left'
					WHEN 'RIGHT' THEN 'Right' END AS EarsAffected
				, MRI.IssueTypeID
		FROM #TBL_TEMP T
			INNER JOIN dbo.EXAM_HEARING_REVIEWISSUES MRI ON MRI.PatientID = T.EMPLOYEE_ID
															AND MRI.TestDT = T.TEST_DATE_TIME
	) T1

--select * from dbo.EXAM_HEARING_REVIEWISSUES where PatientID = @PARM_PATIENTID
--select * from #TBL_FINAL

IF EXISTS (SELECT 1 FROM #TBL_FINAL WHERE EMPLOYEE_ID = @PARM_PATIENTID AND TEST_DATE_TIME = @PARM_TESTDATETIME AND IssueTypeID IN (13, 38))
BEGIN
	SELECT	DISTINCT T.EMPLOYEE_ID
			, T.Reg_Agency
			, T.TEST_DATE_TIME
			--, RI.Type_ID
			--, RI.Review_Issue_Name
			, RI.Report_Sort
			, RI.Review_Issue_Text AS Current_Text
	FROM #TBL_FINAL T
		INNER JOIN dbo.HEARING_REVIEW_ISSUE_TEXT RI ON RI.Type_ID = T.IssueTypeID
									AND (RI.Reg_Agency = T.Reg_Agency OR RI.Reg_Agency = 'ALL')
	WHERE IssueTypeID IN (13, 38)
END
ELSE
IF EXISTS (SELECT 1 FROM #TBL_FINAL WHERE EMPLOYEE_ID = @PARM_PATIENTID AND TEST_DATE_TIME = @PARM_TESTDATETIME AND IssueTypeID NOT IN (13, 38))
BEGIN
	SELECT DISTINCT T.EMPLOYEE_ID
			, T.Reg_Agency
			, T.TEST_DATE_TIME
			--, RI.Type_ID
			--, RI.Review_Issue_Name
			, RI.Report_Sort
			, CASE	WHEN EarsAffected  ='Both' 
					THEN REPLACE(RI.Review_Issue_Text, '(left/right/both) outer ear or ear canal', EarsAffected + ' outer ears or ear canals')
					ELSE REPLACE(RI.Review_Issue_Text, '(left/right/both)', EarsAffected) END AS Current_Text
	FROM #TBL_FINAL T
		INNER JOIN dbo.HEARING_REVIEW_ISSUE_TEXT RI ON RI.Type_ID = T.IssueTypeID
									AND (RI.Reg_Agency = T.Reg_Agency OR RI.Reg_Agency = 'ALL')
	WHERE IssueTypeID NOT IN (13, 38)
END
ELSE
BEGIN
IF NOT EXISTS (SELECT 1 FROM #TBL_FINAL WHERE EMPLOYEE_ID = @PARM_PATIENTID AND TEST_DATE_TIME = @PARM_TESTDATETIME )
	SELECT	DISTINCT H.PatientID		AS EMPLOYEE_ID
			, COALESCE(NULLIF(O9.RegulatoryAgency, 'FRA'), 'OSHA') AS Reg_Agency
			, H.TestDT		AS TEST_DATE_TIME
			--, (SELECT Type_ID FROM dbo.HEARING_REVIEW_ISSUE_TEXT WHERE Type_ID = 0) AS Review_Type_Name
			--, (SELECT Review_Issue_Name FROM dbo.HEARING_REVIEW_ISSUE_TEXT WHERE Type_ID = 0) AS Current_Text
			, (SELECT Report_Sort FROM dbo.HEARING_REVIEW_ISSUE_TEXT WHERE Type_ID = 0) AS Report_Sort
			, (SELECT Review_Issue_Text FROM dbo.HEARING_REVIEW_ISSUE_TEXT WHERE Type_ID = 0) AS Current_Text
	FROM dbo.EXAM_HEARING H
		INNER JOIN dbo.PATIENT_DATA P 
				INNER JOIN dbo.CLIENT_FACILITY O9 ON O9.ID = P.FacilityID
			ON P.ID = H.PatientID
	WHERE H.PatientID = @PARM_PATIENTID
		AND H.TestDT = @PARM_TESTDATETIME
END
*/
--select * from #TBL_TEMP
--select * from #TBL_FINAL
