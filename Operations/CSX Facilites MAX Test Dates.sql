
SELECT	C.No_			AS No
		, C.Name		AS Facility
		, C.set_code	AS SetCode
		, C.Address		AS Address
		, C.City		AS City
		, C.County		AS State
		, C.[Post Code]	AS Zip_Code
		, W.No_			AS MAX_WO_No
		, S.WO_Status	AS WO_Status
		, WOL.MAX_WO_Service_Date
		, DP.MAX_DP_TESTDATE
FROM EXM_NAVISION.dbo.Examinetics$Contact C
	LEFT OUTER JOIN 
		(
			SELECT	[Customer No_] AS No
					, MAX([Service End Date]) AS MAX_WO_Service_Date
			FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header]
			GROUP BY [Customer No_]
		) WOL ON WOL.No = C.No_
	LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] W 
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = W.No_
				ON W.[Customer No_] = WOL.No
					AND W.[Service End Date] = WOL.MAX_WO_Service_Date
	LEFT OUTER JOIN
		(
			SELECT ORG9_ID
				, MAX(TEST_DATE) AS MAX_DP_TESTDATE
			FROM dbo.HEARING
			WHERE ORG2_ID = '110390'
				AND ORG9_ID IS NOT NULL
			GROUP BY ORG9_ID
		) DP ON DP.ORG9_ID = C.No_ COLLATE Latin1_General_100_CI_AS
WHERE C.[Company No_] = '110390'
	AND C.Type = 2
	AND C.Inactive = 0
ORDER BY C.County
		, C.City
		, C.Name


--SELECT ORG9_ID
--		, MAX(TEST_DATE) AS MAX_TESTDATE
--FROM dbo.HEARING
--WHERE ORG2_ID = '110390'
--	AND ORG9_ID IS NOT NULL
--GROUP BY ORG9_ID