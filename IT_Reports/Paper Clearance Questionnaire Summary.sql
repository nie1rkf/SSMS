SELECT	CASE WHEN YEAR(C.Test_Date) < 1999 THEN 1999 ELSE YEAR(C.Test_Date) END AS Yr
		, EO.description AS Quest_Type
		, C.Review_Category_ID
		, COUNT(*) AS CT
FROM dbo.EXM_Clearance C
	INNER JOIN dbo.EXM_Options EO ON EO.option_id = CONVERT(VARCHAR(20), C.Review_Category_ID)
								AND EO.option_type = 'MED_RVW_CATEGORIES'
	LEFT OUTER JOIN dbo.EXM_Options EO1 ON EO1.option_id = CONVERT(VARCHAR(20), c.Questionnaire_ID)
									AND EO1.option_type = 'CLEAR_QUESTIONNAIRE'
WHERE (EO1.use_owner = 0
	OR C.Questionnaire_ID IS NULL)
GROUP BY CASE WHEN YEAR(C.Test_Date) < 1999 THEN 1999 ELSE YEAR(C.Test_Date) END
		, C.Review_Category_ID
		, EO.description
ORDER BY CASE WHEN YEAR(C.Test_Date) < 1999 THEN 1999 ELSE YEAR(C.Test_Date) END
		, EO.description

--SELECT *FROM dbo.EXM_ClearanceProtocols

--	select * from dbo.EXM_Options where option_type = 'MED_RVW_CATEGORIES'