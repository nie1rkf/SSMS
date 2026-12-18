IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	Prior_WO		VARCHAR(20)
	, WO_No			VARCHAR(20)
	, Service_Type	VARCHAR(20)
	, Service_Yr	INT
	, Customer_No	VARCHAR(30)
	, Customer_Name	VARCHAR(50)
	, WO_Service	VARCHAR(50)
)

INSERT INTO #TBL_TEMP
	SELECT	WOH.[Prior Work Order No_] AS Prior_WO
			, WOH.No_ AS WO_No
			, WOH.service_type AS Service_Type
			, YEAR(S.Service_Date) AS Service_Yr
			, WOC.[Customer No_] AS Customer_No
			, WOC.[Customer Name]	AS Customer_name
			, WO_No + ' (' + Service_Type + ')' AS WO_Service
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		INNER JOIN dbo.[Examinetics$Work Order Customers] WOC ON WOC.[Work Order No_] = WOH.No_
														--AND WOC.[Customer No_] = WOH.[Customer No_]
	WHERE C.[Company No_] = '100813'
		AND YEAR(S.Service_Date) >= 2017
		AND WOH.service_type IN ('AUDIO', 'MMP', 'XRAY')
		AND S.WO_Status NOT IN ('CANCELLED', 'LOST')

--select * from #TBL_TEMP

SELECT	Customer_No
		, Customer_Name
		, MAX([2017]) AS [2017]
		, MAX([2018]) AS [2018]
		, MAX([2019]) AS [2019]
		, MAX([2020]) AS [2020]
		, MAX([2021]) AS [2021]
		, MAX([2022]) AS [2022]
FROM
(
SELECT	T.Customer_No
		, C.Name AS Customer_Name
		, T.Service_Yr
		, T.WO_Service

FROM #TBL_TEMP T
	INNER JOIN dbo.Examinetics$Contact C ON C.No_ = T.Customer_No COLLATE Latin1_General_100_CI_AS
--where t.WO_No = '514797'
) X
PIVOT (MIN(WO_Service) FOR Service_Yr IN ([2017], [2018], [2019], [2020], [2021], [2022])) P
GROUP BY Customer_No
		, Customer_Name
ORDER BY Customer_Name
/*

SELECT	A.* 
		, (SELECT Prior_WO FROM #TBL_TEMP  WHERE Prior_WO = A.WO_No AND Service_Yr = 2018) AS [2018_Prior_WO]
		, (SELECT WO_No FROM #TBL_TEMP  WHERE Prior_WO = A.WO_No AND Service_Yr = 2018) AS [2018_WO_No]
		, (SELECT Service_Yr FROM #TBL_TEMP  WHERE Prior_WO = A.WO_No AND Service_Yr = 2018) AS [2018_Service_Date]
FROM #TBL_TEMP A
WHERE A.Service_Yr = 2017
and wo_no = '425755'

SELECT	A.* 
		, (SELECT Prior_WO FROM #TBL_TEMP  WHERE Prior_WO = A.WO_No AND Service_Yr = 2019) AS [2019_Prior_WO]
		, (SELECT WO_No FROM #TBL_TEMP  WHERE Prior_WO = A.WO_No AND Service_Yr = 2019) AS [2019_WO_No]
		, (SELECT Service_Yr FROM #TBL_TEMP  WHERE Prior_WO = A.WO_No AND Service_Yr = 2019) AS [2019_Service_Date]
FROM #TBL_TEMP A
WHERE A.Service_Yr = 2018
and wo_no = '425755'

SELECT	A.* 
		, (SELECT Prior_WO FROM #TBL_TEMP  WHERE Prior_WO = A.WO_No AND Service_Yr = 2020) AS [2020_Prior_WO]
		, (SELECT WO_No FROM #TBL_TEMP  WHERE Prior_WO = A.WO_No AND Service_Yr = 2020) AS [2020_WO_No]
		, (SELECT Service_Yr FROM #TBL_TEMP  WHERE Prior_WO = A.WO_No AND Service_Yr = 2020) AS [2020_Service_Date]
FROM #TBL_TEMP A
WHERE A.Service_Yr = 2019
--AND Prior_WO = '367302'
and wo_no = '425755'


SELECT	A.* 
		, (SELECT Prior_WO FROM #TBL_TEMP  WHERE Prior_WO = A.WO_No AND Service_Yr = 2021) AS [2021_Prior_WO]
		, (SELECT WO_No FROM #TBL_TEMP  WHERE Prior_WO = A.WO_No AND Service_Yr = 2021) AS [2021_WO_No]
		, (SELECT Service_Yr FROM #TBL_TEMP  WHERE Prior_WO = A.WO_No AND Service_Yr = 2021) AS [2021_Service_Date]
FROM #TBL_TEMP A
WHERE A.Service_Yr = 2020
and wo_no = '425755'


SELECT	A.*
		, B.*
		, C.*
		, D.*
		, E.*
FROM #TBL_TEMP A
	LEFT OUTER JOIN #TBL_TEMP B ON B.Prior_WO = A.WO_No
	LEFT OUTER JOIN #TBL_TEMP C ON C.Prior_WO = B.WO_No
	LEFT OUTER JOIN #TBL_TEMP D ON D.Prior_WO = C.WO_No
	LEFT OUTER JOIN #TBL_TEMP E ON E.Prior_WO = D.WO_No

WHERE A.WO_No = '425755'


SELECT * FROM #TBL_TEMP WHERE WO_No = '422288'

*/
/*
; WITH CTE
AS
(
	SELECT	WOH.[Prior Work Order No_] AS Prior_WO
			, WOH.No_ AS WO_No
			, WOH.service_type AS Service_Type
			, YEAR(S.Service_Date) AS Service_Yr
			, WOH.[Customer No_] AS Customer_No
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
	WHERE C.[Company No_] = '100813'
		AND YEAR(S.Service_Date) = 2017
		AND WOH.service_type IN ('AUDIO')
		AND S.WO_Status NOT IN ('CANCELLED', 'LOST')
		--and woh.No_ = '422288'

	UNION ALL
	SELECT	WOH.[Prior Work Order No_] AS Prior_WO
			, WOH.No_ AS WO_No
			, WOH.service_type AS Service_Type
			, YEAR(S.Service_Date) AS Service_Yr
			, WOH.[Customer No_] AS Customer_No
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		--INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		INNER JOIN CTE ON CONVERT(VARCHAR(20), CTE.WO_No) = CONVERT(VARCHAR(20), WOH.[Prior Work Order No_])
	--WHERE C.[Company No_] = '100813'
		AND WOH.service_type IN ('AUDIO')
		AND S.WO_Status NOT IN ('CANCELLED', 'LOST')

)

INSERT INTO #TBL_TEMP
	SELECT	Prior_WO
			, WO_No
			, Service_Type
			, Service_Yr
			, Customer_No
			, WO_No + ' (' + Service_Type + ')' AS WO_Service
	FROM CTE

; WITH CTE
AS
(
	SELECT	WOH.[Prior Work Order No_] AS Prior_WO
			, WOH.No_ AS WO_No
			, WOH.service_type AS Service_Type
			, YEAR(S.Service_Date) AS Service_Yr
			, WOH.[Customer No_] AS Customer_No
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
	WHERE C.[Company No_] = '100813'
		AND YEAR(S.Service_Date) = 2017
		AND WOH.service_type IN ('MMP')
		AND S.WO_Status NOT IN ('CANCELLED', 'LOST')
		--and woh.No_ = '422288'

	UNION ALL
	SELECT	WOH.[Prior Work Order No_] AS Prior_WO
			, WOH.No_ AS WO_No
			, WOH.service_type AS Service_Type
			, YEAR(S.Service_Date) AS Service_Yr
			, WOH.[Customer No_] AS Customer_No
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		--INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		INNER JOIN CTE ON CONVERT(VARCHAR(20), CTE.WO_No) = CONVERT(VARCHAR(20), WOH.[Prior Work Order No_])
	--WHERE C.[Company No_] = '100813'
		AND WOH.service_type IN ('MMP')
		AND S.WO_Status NOT IN ('CANCELLED', 'LOST')
)

INSERT INTO #TBL_TEMP
	SELECT	Prior_WO
			, WO_No
			, Service_Type
			, Service_Yr
			, Customer_No
			, WO_No + ' (' + Service_Type + ')' AS WO_Service
	FROM CTE

; WITH CTE
AS
(
	SELECT	WOH.[Prior Work Order No_] AS Prior_WO
			, WOH.No_ AS WO_No
			, WOH.service_type AS Service_Type
			, YEAR(S.Service_Date) AS Service_Yr
			, WOH.[Customer No_] AS Customer_No
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
	WHERE C.[Company No_] = '100813'
		AND YEAR(S.Service_Date) = 2017
		AND WOH.service_type IN ('XRAY')
		AND S.WO_Status NOT IN ('CANCELLED', 'LOST')
		--and woh.No_ = '422288'

	UNION ALL
	SELECT	WOH.[Prior Work Order No_] AS Prior_WO
			, WOH.No_ AS WO_No
			, WOH.service_type AS Service_Type
			, YEAR(S.Service_Date) AS Service_Yr
			, WOH.[Customer No_] AS Customer_No
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		--INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		INNER JOIN CTE ON CONVERT(VARCHAR(20), CTE.WO_No) = CONVERT(VARCHAR(20), WOH.[Prior Work Order No_])
	--WHERE C.[Company No_] = '100813'
		AND WOH.service_type IN ('XRAY')
		AND S.WO_Status NOT IN ('CANCELLED', 'LOST')

)

INSERT INTO #TBL_TEMP
	SELECT	Prior_WO
			, WO_No
			, Service_Type
			, Service_Yr
			, Customer_No
			, WO_No + ' (' + Service_Type + ')' AS WO_Service
	FROM CTE

SELECT	* FROM #TBL_TEMP where Service_Type <> 'AUDIO'


--SELECT	Customer_No
--		, MAX([2017]) AS [2017]
--		, MAX([2018]) AS [2018]
--		, MAX([2019]) AS [2019]
--		, MAX([2020]) AS [2020]
--		, MAX([2021]) AS [2021]
--FROM #TBL_TEMP T
--PIVOT (MIN(WO_Service) FOR Service_Yr IN ([2017], [2018], [2019], [2020], [2021])) P
--GROUP BY Customer_No
*/