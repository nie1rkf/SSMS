--====================================================================================================================================
-- AudTest
--====================================================================================================================================
/*
SELECT	TEST_ID
		, EXM_Employee_ID
		, PERS_ORG2_ID
		, PERS_ORG9_ID
		, TEST_ORG2_ID
		, TEST_ORG9_ID
		, RECORD_DATE
		, RECORD_TIME
		, WO_NO
		, BATCH_ID
		, SOURCE_TYPE
		, CO_Employee_ID 
		, RIGHT('000000000' + COALESCE(RTRIM(CO_Employee_ID), ''), 9)						
			+ CONVERT(VARCHAR(50), COALESCE(LTRIM(RTRIM(LAST_NAME)), ''))
			+ CONVERT(VARCHAR(25), COALESCE(LEFT(LTRIM(RTRIM(FIRST_NAME)), 25), '')) 
			+ CONVERT(VARCHAR(11), RIGHT('00000000000' + CONVERT(VARCHAR(11), TEST_ID), 11))
			+ CONVERT(VARCHAR(6), LTRIM(RTRIM(COALESCE(FAC.CLIENTCODE, CO.CLIENTCODE, ''))))
			+ CONVERT(VARCHAR(6), COALESCE(LEFT(DEPT,6), ''))		-- DEPT (should be 8 for BASF, 50 is possible).
			+ CONVERT(VARCHAR(20), COALESCE(LEFT(POSITION,20), ''))	-- Job Title
			+ CONVERT(VARCHAR(2), '')		-- 'SHIFT' 
			+ CONVERT(VARCHAR(8), TEST_DATE, 112)
			+ CONVERT(VARCHAR(5), TEST_TIME, 114)
			+ CONVERT(VARCHAR(1), SUBSTRING(COALESCE(TEST_TYPE, ''), 1,1))
			+ CONVERT(VARCHAR(1), COALESCE(A1300, ''))						-- Protection Used Y/N
			+ CONVERT(VARCHAR(1), COALESCE(A1400, ''))						-- Unprotected 
			+ CONVERT(VARCHAR(1), COALESCE(A1500, ''))						-- COLD
			+ CONVERT(VARCHAR(1), COALESCE(A1600, ''))						-- Phys 
			+ CONVERT(VARCHAR(2), COALESCE(RIGHT('00' + RIGHT_1KHZRT, 2), ''))
			+ CONVERT(VARCHAR(2), COALESCE(RIGHT('00' + RIGHT_500HZ, 2), ''))
			+ CONVERT(VARCHAR(2), COALESCE(RIGHT('00' + RIGHT_1KHZ, 2), ''))
			+ CONVERT(VARCHAR(2), COALESCE(RIGHT('00' + RIGHT_2KHZ, 2), ''))
			+ CONVERT(VARCHAR(2), COALESCE(RIGHT('00' + RIGHT_3KHZ, 2), ''))
			+ CONVERT(VARCHAR(2), COALESCE(RIGHT('00' + RIGHT_4KHZ, 2), ''))
			+ CONVERT(VARCHAR(2), COALESCE(RIGHT('00' + RIGHT_6KHZ, 2), ''))
			+ CONVERT(VARCHAR(2), COALESCE(RIGHT('00' + RIGHT_8KHZ, 2), ''))
			+ CONVERT(VARCHAR(2), COALESCE(RIGHT('00' + LEFT_500HZ, 2), ''))
			+ CONVERT(VARCHAR(2), COALESCE(RIGHT('00' + LEFT_1KHZ, 2), ''))
			+ CONVERT(VARCHAR(2), COALESCE(RIGHT('00' + LEFT_2KHZ, 2), ''))
			+ CONVERT(VARCHAR(2), COALESCE(RIGHT('00' + LEFT_3KHZ, 2), ''))
			+ CONVERT(VARCHAR(2), COALESCE(RIGHT('00' + LEFT_4KHZ, 2), ''))
			+ CONVERT(VARCHAR(2), COALESCE(RIGHT('00' + LEFT_6KHZ, 2), ''))
			+ CONVERT(VARCHAR(2), COALESCE(RIGHT('00' + LEFT_8KHZ, 2), ''))
			+ CONVERT(VARCHAR(3), COALESCE(RIGHT('00' + CONVERT(INT, CONVERT(DEC(5,1), LTRIM(RTRIM(NULLIF(NOISE_EXPOSURE,''))))), 3) , ''))
			+ CONVERT(VARCHAR(60), '')	-- AdditionalComments from Aud_Tests.Comments (not migrated to Datapipe).
			+ CONVERT(VARCHAR(60), LEFT(Source_Type + ' / Tech: ' + COALESCE(TESTER, '') + ' / Cert: ' + COALESCE(CERT, ''), 60)) -- COMMENTS2
			+ CONVERT(VARCHAR(10), COALESCE(AUDMAKE, ''))
			+ CONVERT(VARCHAR(10), COALESCE(AUDMODEL, ''))
			+ CONVERT(VARCHAR(10), COALESCE(AUDSN, ''))
			+ CONVERT(VARCHAR(8), COALESCE(REPLACE(AUDCALDATE, '-', ''), ''))
			+ CONVERT(VARCHAR(8), COALESCE(NULL , ''))   -- ENTRY DATE  
			+ CONVERT(VARCHAR(1), COALESCE(NULLIF(LEFT_OSCOPE, ''), ' ') )	-- LEOTOSCOPICS		1 
			+ CONVERT(VARCHAR(1), COALESCE(NULLIF(RIGHT_OSCOPE, ''), ' ') )	-- REOTOSCOPICS		1 
			+ CONVERT(VARCHAR(1), RIGHT_Baseline_Eligible)-- RCONSBASE		1
			+ CONVERT(VARCHAR(1), LEFT_Baseline_Eligible)-- LCONSBASE		1
			AS 'LINE'
select a.*
FROM dbo.EXMCDF_Generic_Audio A
	INNER JOIN EXM_ORGINFO CO ON CO.ORG_ID = A.PERS_ORG2_ID
	LEFT OUTER join EXM_ORGINFO FAC ON FAC.ORG_ID = A.TEST_ORG9_ID
WHERE A.PERS_ORG2_ID = '103207'
  AND YEAR(RECORD_DATE) = 2015

--'Employee_ID,Test ID,History Date,History Time,Hearing_Loss,Hearing_Tested,Relative_Loss,Work_Noise,Dizziness_Balance,Ringing_Roaring,Excessive_Wax,Aches_Drainage,Firearms_Exposure,Head_Injury,Prescription_Drugs,Noisy_Hobbies,Military_Service,HowOften'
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
SELECT	ID.ID					AS TEST_ID
		, P.EMPLOYEE_ID			AS EXM_Employee_ID
		, H.TEST_DATE		AS RECORD_DATE
		, H.TEST_TIME		AS RECORD_TIME
		, COALESCE(P.SECOND_ID, '') AS CO_Employee_ID
		, ID.ID
		, MR.Issue_ID						AS Issue_ID
		, MF.Review_Date					AS Review_Date
		, MF.Reviewer_Name					AS Reviewer_Name
		, MR.Hearing_Ears_Affected			AS Hearing_Ears_Affected
		, MR.Type_ID						AS Type_ID
		, MRT.REVIEW_TYPE_NAME				AS REVIEW_TYPE_NAME
		, CONVERT(VARCHAR(9), RIGHT('000000000' + LTRIM(RTRIM(COALESCE(P.SECOND_ID, ''))), 9)) 
			+ CONVERT(VARCHAR(11), RIGHT('00000000000' + CONVERT(VARCHAR(11), ID.ID), 11)) 
			+ RIGHT('00000000000' + CONVERT(VARCHAR(11), MR.Issue_ID), 11)
			+ CONVERT(VARCHAR(8), MF.REVIEW_DATE, 112) 
			+ CONVERT(VARCHAR(30), LEFT(COALESCE(MF.REVIEWER_NAME,''), 30)) 
			+ CONVERT(VARCHAR(10), COALESCE(MR.HEARING_EARS_AFFECTED, '')) 
				--+ CONVERT(VARCHAR(15), CASE WHEN MR.Type_ID IN (48, 53, 49, 57, 58, 59, 60, 61) THEN 'Y' ELSE 'N' END ) 
				+ REPLICATE(' ', 15)
			+ CONVERT(VARCHAR(100), COALESCE(MRT.REVIEW_TYPE_NAME, '')) AS LINE 
FROM dbo.PERSONNEL P WITH (NOLOCK)
	INNER JOIN dbo.Hearing H WITH (NOLOCK) ON H.EMPLOYEE_ID = P.EMPLOYEE_ID
	INNER JOIN dbo.EXM_Hearing_TEST_ID ID WITH (NOLOCK) ON ID.EMPLOYEE_ID = H.EMPLOYEE_ID
													AND ID.RECORD_DATE = H.TEST_DATE
													AND ID.RECORD_TIME = H.TEST_TIME
	INNER JOIN dbo.EXM_MedicalReviewIssues MR WITH (NOLOCK) ON MR.EMPLOYEE_ID = H.EMPLOYEE_ID
														AND MR.TEST_DATE = H.TEST_DATE
														AND MR.TEST_TIME = H.TEST_TIME
														AND MR.Review_Category_ID = 15
	INNER JOIN dbo.EXM_MedicalReviewFindings MF WITH (NOLOCK) ON MF.EMPLOYEE_ID = MR.EMPLOYEE_ID
														AND MF.TEST_DATE = MR.TEST_DATE
														AND MF.TEST_TIME = MR.TEST_TIME
														AND MF.Review_Category_ID = MR.Review_Category_ID
														AND MF.Review_Issue_ID = MR.Issue_ID
														AND MF.Review_Action = 2 
														AND MF.Review_Status = 2
	INNER JOIN dbo.EXM_MedicalReviewIssueTypes MRT WITH (NOLOCK) ON MRT.Review_Type_ID = MR.Type_ID
WHERE P.ORG2_ID = '103207'
	AND YEAR(H.TEST_DATE) = 2015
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
		, '12'							AS HowOften
		, RIGHT('00000000000' + COALESCE(RTRIM(P.SECOND_ID	), ''), 11) 
			+ CONVERT(VARCHAR(11), RIGHT('00000000000' + CONVERT(VARCHAR(11),''), 11))
			+ CONVERT(VARCHAR(8), APPLY_DATE, 112)
			+ CONVERT(VARCHAR(5), APPLY_TIME, 114)
			+ CONVERT(VARCHAR(1), COALESCE(AUDIO_0100, ''))	-- Do you have a hearing loss (Yes, No, Unknown)?
			+ CONVERT(VARCHAR(1), COALESCE(AUDIO_0200, ''))	-- Have you had your hearing tested (Yes, No, Unknown)?
			+ CONVERT(VARCHAR(1), ' ')						-- 	Do you have a relative with hearing loss (Yes, No, Unknown)?
			+ CONVERT(VARCHAR(1), COALESCE(AUDIO_0300, ''))	-- Have you ever worked in noise (Yes, No, Unknown)?
			+ CONVERT(VARCHAR(1), COALESCE(AUDIO_0400, ''))	-- Do you have dizziness or balance problems (Yes, No, Unknown)?
			+ CONVERT(VARCHAR(1), COALESCE(AUDIO_0500, ''))	-- Do you have ringing or roaring in the ears (Yes, No, Unknown)?
			+ CONVERT(VARCHAR(1), COALESCE(AUDIO_0600, ''))	-- Do you have excessive ear wax (Yes, No, Unknown)?
			+ CONVERT(VARCHAR(1), COALESCE(AUDIO_0700, ''))	-- Do you have earaches/ear drainage (Yes, No, Unknown)?
			+ CONVERT(VARCHAR(1), COALESCE(AUDIO_0800, ''))	-- Have you ever had exposure to firearms (Yes, No, Unknown)?
			+ CONVERT(VARCHAR(1), COALESCE(AUDIO_0900, ''))	-- Have you ever had severe head injury (Yes, No, Unknown)?
			+ CONVERT(VARCHAR(1), COALESCE(AUDIO_1000, ''))	-- Do you take prescription drugs (Yes, No, Unknown)?
			+ CONVERT(VARCHAR(1), COALESCE(AUDIO_1100, ''))	-- Do you have noisy hobbies (Yes, No, Unknown)?
			+ CONVERT(VARCHAR(1), COALESCE(AUDIO_1200, ''))	-- Have you ever been in the military (Yes, No, Unknown)?
			+ '12'
			AS 'LINE'
FROM dbo.vw_AUDIO_ALL Q
	INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = Q.EMPLOYEE_ID
WHERE Q.ORG2_ID = '103207'
	AND YEAR(Q.APPLY_DATE) = 2015

