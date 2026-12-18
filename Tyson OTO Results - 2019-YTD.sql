
--select	ORG9_ID
--		, ORG_NAME
--		, WO_No
--		, OSCOPE_TRANS
--		, Tech_Name
--		, CONVERT(INT, (SUM(TEST_CT) * 1.0) / 2) AS TEST_CT
--from
--(
SELECT	ORG9_ID
		, ORG_NAME
		, WO_No
		, OSCOPE_TRANS
		, Tech_Name
		, COUNT(EMPLOYEE_ID) AS TEST_CT

--SELECT	OSCOPE_TRANS
--		, COUNT(EMPLOYEE_ID) AS TEST_CT
FROM
(
	SELECT H.EMPLOYEE_ID
			, P.ORG9_ID
			, O.ORG_NAME
			, B.WO_No
			, H.LEFT_OSCOPE
			, H.RIGHT_OSCOPE
			, CASE WHEN H.LEFT_OSCOPE IS NULL OR H.RIGHT_OSCOPE IS NULL THEN 'No Results'
					WHEN H.LEFT_OSCOPE = 'U' OR H.RIGHT_OSCOPE = 'U' THEN 'No Screening'
					ELSE 'Test Conducted' END AS OSCOPE_TRANS

			--, CASE WHEN H.LEFT_OSCOPE	IN ('N', 'B', 'P') THEN 'Test Conducted' ELSE LOSCOPE.Text1 END AS LEFT_OSCOPE_TRANS
			--, CASE WHEN H.RIGHT_OSCOPE	IN ('N', 'B', 'P') THEN 'Test Conducted' ELSE ROSCOPE.Text1 END AS RIGHT_OSCOPE_TRANS
			, STUFF((SELECT ';' + Tech_Name
					FROM 
					(
						SELECT DISTINCT Description AS Tech_Name
						FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry]
						WHERE [Work Order No_] = B.WO_No COLLATE Latin1_General_100_CI_AS
							AND Type = 1
							AND Purpose = 'SHIFT'
					) Z	FOR XML PATH('')),1,1,'') AS Tech_Name
	FROM dbo.HEARING H
		INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
							AND B.Source_Type = 'UNIT'
		INNER JOIN dbo.PERSONNEL P 
				INNER JOIN dbo.EXM_ORGINFO O ON O.ORG_ID = P.ORG9_ID
			ON P.EMPLOYEE_ID = H.EMPLOYEE_ID
		LEFT OUTER JOIN dbo.EXM_LanguageTranslations LOSCOPE ON LOSCOPE.KEY1 = H.LEFT_OSCOPE
												AND LOSCOPE.TABLE_NAME = 'OTOSCOPE_RESULT'
												AND LOSCOPE.Language_ID = 'eng'
		LEFT OUTER JOIN dbo.EXM_LanguageTranslations ROSCOPE ON ROSCOPE.KEY1 = H.RIGHT_OSCOPE
												AND ROSCOPE.TABLE_NAME = 'OTOSCOPE_RESULT'
												AND ROSCOPE.Language_ID = 'eng'
	WHERE H.ORG2_ID = '103984'
		AND YEAR(H.TEST_DATE) >= 2019
		AND H.TEST_TYPE IN ('B', 'A', 'O')
) X
GROUP BY ORG9_ID
		, ORG_NAME
		, WO_No
		, OSCOPE_TRANS
		, Tech_Name
/*
UNION ALL
SELECT	ORG9_ID
		, ORG_NAME
		, WO_No
		, 'Right Ear' AS EAR
		, RIGHT_OSCOPE AS OSCOPE
		, COALESCE(RIGHT_OSCOPE_TRANS, 'No Results') AS OSCOPE_TRANS
		, Tech_Name
		, COUNT(EMPLOYEE_ID) AS TEST_CT
FROM
(
	SELECT H.EMPLOYEE_ID
			, P.ORG9_ID
			, O.ORG_NAME
			, B.WO_No
			, H.RIGHT_OSCOPE
			, ROSCOPE.Text1	AS RIGHT_OSCOPE_TRANS
			, STUFF((SELECT ';' + Tech_Name
					FROM 
					(
						SELECT DISTINCT Description AS Tech_Name
						FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry]
						WHERE [Work Order No_] = B.WO_No COLLATE Latin1_General_100_CI_AS
							AND Type = 1
							AND Purpose = 'SHIFT'
					) Z	FOR XML PATH('')),1,1,'') AS Tech_Name
	FROM dbo.HEARING H
		INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
							AND B.Source_Type = 'UNIT'
		INNER JOIN dbo.PERSONNEL P 
				INNER JOIN dbo.EXM_ORGINFO O ON O.ORG_ID = P.ORG9_ID
			ON P.EMPLOYEE_ID = H.EMPLOYEE_ID
		LEFT OUTER JOIN dbo.EXM_LanguageTranslations ROSCOPE ON ROSCOPE.KEY1 = H.RIGHT_OSCOPE
												AND ROSCOPE.TABLE_NAME = 'OTOSCOPE_RESULT'
												AND ROSCOPE.Language_ID = 'eng'
	WHERE H.ORG2_ID = '103984'
		AND YEAR(H.TEST_DATE) >= 2019
		AND H.TEST_TYPE IN ('B', 'A', 'O')
) X
GROUP BY ORG9_ID
		, ORG_NAME
		, WO_No
		, RIGHT_OSCOPE
		, RIGHT_OSCOPE_TRANS
		, Tech_Name
) t
where OSCOPE is null or OSCOPE = 'U'
GROUP BY ORG9_ID
		, ORG_NAME
		, WO_No
		, OSCOPE_TRANS
		, Tech_Name
*/