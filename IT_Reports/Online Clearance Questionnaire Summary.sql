SELECT	YEAR(C.Test_Date) AS Yr
		, C.Questionnaire_ID
		, EO.description AS Quest_Type
		, C.Review_Category_ID
		, 'Standard Respirator' AS Description
		, COUNT(*) AS CT
FROM dbo.EXM_Clearance C
	INNER JOIN dbo.EXM_ClearanceProtocols CP ON CP.Review_Category_ID = C.Review_Category_ID
										AND CP.Protocol_ID = C.Protocol_ID
	INNER JOIN dbo.EXM_Options EO ON EO.option_type = 'CLEAR_QUESTIONNAIRE'
							AND EO.option_id = C.Questionnaire_ID
WHERE Batch_ID IN (
SELECT  BATCH_ID
FROM dbo.BATCH
WHERE CHARINDEX('ONCLEAR', Source_Detail) > 0)
	AND Questionnaire_ID IS NOT NULL
GROUP BY YEAR(C.Test_Date)
		, C.Questionnaire_ID
		, C.Review_Category_ID
		, EO.description
--ORDER BY Date_Created DESC

--SELECT *FROM dbo.EXM_ClearanceProtocols