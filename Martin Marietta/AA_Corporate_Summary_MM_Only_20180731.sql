IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
	DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	E_Mail	VARCHAR(256)
)

INSERT INTO #TBL_TEMP
	SELECT	E_Mail
	FROM
	(
		SELECT	DISTINCT CON.No_		AS Contact_No
				, LTRIM(RTRIM(COALESCE(NULLIF(CON.[E-Mail], ''), '')))	AS E_Mail
		FROM dbo.Examinetics$Customer CUS
			INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact CON ON CON.No_ = CUS.[Report-To Contact No_]
																AND CON.Inactive = 0
																AND CON.[E-Mail] <> ''
		WHERE CUS.company_no = '100813'
			AND CUS.Inactive = 0
			AND CUS.[Report-To Contact No_] < > ''

		UNION ALL
		SELECT	DISTINCT CON.No_		AS Contact_No
				, LTRIM(RTRIM(COALESCE(NULLIF(CON.[E-Mail], ''), '')))	AS E_Mail
		FROM dbo.Examinetics$Customer CUS
			INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact CON ON CON.No_ = CUS.[Site Contact No_]
																AND CON.Inactive = 0
																AND CON.[E-Mail] <> ''
		WHERE CUS.company_no = '100813'
			AND CUS.Inactive = 0
			AND CUS.[Site Contact No_] < > ''
	) X
	ORDER BY E_Mail

SELECT 1 AS IsScheduled
		, STUFF((	SELECT DISTINCT ';' + E_Mail
						FROM #TBL_TEMP
						FOR XML PATH('')),1,1,''
					) AS EMAIL_LIST

-- Martin Marietta Monthly Corporate Summary