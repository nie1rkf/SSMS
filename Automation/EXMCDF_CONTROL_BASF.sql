--====================================================================================================================================
-- AudTest
--====================================================================================================================================
/*
SELECT	T.CO_Employee_ID AS EMPLOYEE_ID
		, T.LAST_NAME		AS LastName
		, T.FIRST_NAME	AS FirstName
		, T.TEST_ID		AS Test_ID
		, O2.ClientCode	AS TestCompanyCode
		, REPLACE(O9.ClientCode, 'BAS', '')	AS TestPlantCode
		, T.DEPT		AS TestDepartment
		, T.POSITION	AS TestJobTitle
		, ''			AS TestShift
		, T.TEST_DATE	AS TestDate
		, T.TEST_TIME	AS TestTime
		, T.TEST_TYPE	AS TestType
		, T.PROTECTION_USED AS EarProtectionUsed
		, T.NOISE_EXPOSURE	AS RecentNoiseExposure
		, ''				AS RecentCold
		, ''				AS RecentPhysicianVisit
		, T.RIGHT_1KHZRT	AS RE1kR
		, T.RIGHT_500HZ		AS RE500Hz
		, T.RIGHT_1KHZ		AS RE1kHz
		, T.RIGHT_2KHZ		AS RE2kHz
		, T.RIGHT_3KHZ		AS RE3kHz
		, T.RIGHT_4KHZ		AS RE4kHz
		, T.RIGHT_6KHZ		AS RE6kHz
		, T.RIGHT_8KHZ		AS RE8kHz
		, T.LEFT_500HZ		AS LE500Hz
		, T.LEFT_1KHZ		AS LE1kHz
		, T.LEFT_2KHZ		AS LE2kHz
		, T.LEFT_3KHZ		AS LE3kHz
		, T.LEFT_4KHZ		AS LE4kHz
		, T.LEFT_6KHZ		AS LE6kHz
		, T.LEFT_8KHZ		AS LE8kHz
		, ''				AS TimeWeightedAverage
		, T.REVIEWCOMMENTS	AS AdditionalComments
		, CASE WHEN NULLIF(T.TEST_NOTES, '') IS NULL THEN '' ELSE T.TEST_NOTES END
			+ CASE WHEN NULLIF(T.TESTER, '') IS NULL THEN '' ELSE 
				CASE WHEN NULLIF(T.TEST_NOTES, '') IS NULL THEN T.TESTER ELSE '|' + T.TESTER END END
			+ CASE WHEN NULLIF(T.Cert, '') IS NULL THEN '' ELSE '|' + T.Cert END AS Comment2
		, T.AUDMAKE			AS AudiometerMake
		, T.AUDMODEL		AS AudiometerModel
		, T.AUDSN			AS AudiometerSerialNumber
		, T.AUDCALDATE		AS AudiometerCalibrationDate
		, ''				AS EntryDate
		, COALESCE(NULLIF(T.LEFT_OSCOPE, ''), '0')	AS LEOtoscopics
		, COALESCE(NULLIF(T.RIGHT_OSCOPE, ''), '0')	AS REOtoscopics
		, ''				AS RconsBase
		, ''				AS LconsBase

FROM dbo.EXMCDF_Generic_Audio T
	INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = T.TEST_ORG2_ID
	LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = T.TEST_ORG9_ID
WHERE PERS_ORG2_ID = '103207'
	AND YEAR(TEST_DATE) = 2018
ORDER BY T.LAST_NAME
		, T.FIRST_NAME
*/

--====================================================================================================================================
-- AudReview
--====================================================================================================================================
/*
32 - Not Recordable/Reportable based on Examinetics determination
34 - Not recordable/reportable based on outside determination
39 - Workplace Noise Exposure Insufficient to Cause Shift
47 - Not Recordable/Reportable due to audiogram configuration
48 - Work relatedness cannot be ruled out
49 - Recordable/reportable pending additional information
53 - Work relatedness was not ruled out (outside source) 
54 - Recordable Shift Repealed by Baseline Revision
55 - Standard Threshold Shift (STS) Repealed by Baseline Revision
57 - Recordable/reportable pending receipt of retest
58 - Recordable/reportable pending receipt of valid retest
59 - Recordable/reportable pending receipt of workplace noise exposure levels for this employee
60 - Recordable/reportable pending earwax removal and retest for this employee
61 - Recordable/reportable pending receipt of historical hearing test data for this employee
*/

/*
SELECT	H.EMPLOYEE_ID
		, ID.ID				AS TEST_ID
		, MRI.Type_ID		AS Review_ID
		, MRF.Review_Date	AS ReviewedDate
		, MRF.Reviewer_Name	AS ReviewedBy
		, MRI.Hearing_Ears_Affected	AS Ears
		, CASE WHEN MRI.Type_ID IN (48, 53, 49, 57, 58, 59, 60, 61) THEN 'YES' ELSE 'NO' END AS Work_Related
		, MRT.Review_Type_Name AS Review_Code
FROM dbo.HEARING H
	INNER JOIN dbo.EXM_Hearing_Test_ID ID ON ID.Employee_id = H.EMPLOYEE_ID
											AND ID.Record_Date = H.TEST_DATE
											AND ID.Record_Time = H.TEST_TIME 
	INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = H.EMPLOYEE_ID
	INNER JOIN dbo.EXM_MedicalReviewIssues MRI 
		INNER JOIN dbo.EXM_MedicalReviewFindings MRF ON MRF.REVIEW_ISSUE_ID = MRI.ISSUE_ID
													AND MRF.Review_Category_ID = MRI.Review_Category_ID
													AND MRF.Review_Action = 2
													AND MRF.Review_Status = 2
		INNER JOIN dbo.EXM_MedicalReviewIssueTypes MRT ON MRT.Review_Type_ID = MRI.Type_ID
	ON MRI.Employee_ID = H.EMPLOYEE_ID
		AND MRI.Test_Date = H.TEST_DATE
		AND MRI.Test_Time = H.TEST_TIME
		AND MRI.Review_Category_ID = 15
WHERE H.ORG2_ID = '103207'
	AND YEAR(H.TEST_DATE) = 2018
	--AND MONTH(T.TEST_DATE) = 2018
ORDER BY H.EMPLOYEE_ID
*/

--====================================================================================================================================
-- AudHistory
--====================================================================================================================================
SELECT	P.SECOND_ID						AS EMPLOYEE_ID
		, ''							AS Test_ID
		, COALESCE(Q.APPLY_DATE, 'U')	AS History_Date
		, COALESCE(Q.APPLY_TIME, 'U')	AS History_Time
		, COALESCE(Q.AUDIO_0100, 'U')	AS Hearing_Loss       
		, COALESCE(Q.AUDIO_0200, 'U')	AS Hearing_Tested     
		, COALESCE(Q.AUDIO_0250, 'U')	AS Relative_Loss      
		, COALESCE(Q.AUDIO_0300, 'U')	AS Work_Noise         
		, COALESCE(Q.AUDIO_0400, 'U')	AS Dizziness_Balance  
		, COALESCE(Q.AUDIO_0500, 'U')	AS Ringing_Roaring    
		, COALESCE(Q.AUDIO_0600, 'U')	AS Excessive_Wax      
		, COALESCE(Q.AUDIO_0700, 'U')	AS Aches_Drainage     
		, COALESCE(Q.AUDIO_0800, 'U')	AS Firearms_Exposure  
		, COALESCE(Q.AUDIO_0900, 'U')	AS Head_Injury        
		, COALESCE(Q.AUDIO_1000, 'U')	AS Prescription_Drugs 
		, COALESCE(Q.AUDIO_1100, 'U')	AS Noisy_Hobbies      
		, COALESCE(Q.AUDIO_1200, 'U')	AS Military_Service   
		, ''							AS HowOften
FROM dbo.vw_AUDIO_ALL Q
	INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = Q.EMPLOYEE_ID
WHERE Q.ORG2_ID = '103207'
	AND YEAR(Q.APPLY_DATE) = 2017

