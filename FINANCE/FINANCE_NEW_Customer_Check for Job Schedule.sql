IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
    DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	Customer_No					VARCHAR(20)
	, Creation_Date				DATETIME
	, WO_No						VARCHAR(20)
	, Service_Type				VARCHAR(20)
	, Service_Start_Date		DATETIME
	, New_Customer				VARCHAR(20)
	, Prior_Customer_No			VARCHAR(20)
	, Prior_Creation_Date		DATETIME
	, Prior_WO_No				VARCHAR(20)
	, Prior_Service_Type		VARCHAR(20)
	, Prior_Service_Start_Date	DATETIME
	, Prior_New_Customer		VARCHAR(20)
	, Prior_Prior_WO_No			VARCHAR(20)
	, TOP_Customer_No			VARCHAR(20)
	, TOP_Creation_Date			DATETIME
	, TOP_Prior_WO				VARCHAR(20)
	, TOP_Service_Type			VARCHAR(20)
	, TOP_Service_Start_Date	DATETIME
	, TOP_New_Customer			VARCHAR(20)
	, TOP_Prior_WO_No			VARCHAR(20)
	, Exclude					INT
	, ChgToNew_Customer			VARCHAR(20)
)

INSERT INTO #TBL_TEMP
	SELECT	X.Customer_No
			, X.Creation_Date
			, X.WO_No
			, X.Service_Type
			, X.Service_Start_Date
			, X.New_Customer

			, X.Prior_Customer_No
			, X.Prior_Creation_Date
			, X.Prior_WO_No
			, X.Prior_Service_Type
			, X.Prior_Service_Start_Date
			, X.Prior_New_Customer
			, X.Prior_Prior_WO_No

			, W1.Customer_No		AS TOP_Customer_No
			, W1.Creation_Date		AS TOP_Creation_Date
			, X.TOP_Prior_WO		AS TOP_Prior_WO
			, W1.Service_Type		AS TOP_Service_Type
			, W1.Service_Start_Date	AS TOP_Service_Start_Date
			, W1.New_Customer		AS TOP_New_Customer
			, W1.Prior_WO_No		AS TOP_Prior_WO_No
			, Exclude				 
			, ChgToNew_Customer		
	FROM
	(
		SELECT	WOH.[Customer No_]				AS Customer_No
				, C.creation_date				AS Creation_Date
				, WOH.No_						AS WO_No
				, WOH.service_type				AS Service_Type
				, WOH.[Service Start Date]		AS Service_Start_Date
				, WOH.[New Customer]			AS New_Customer
				, W.Customer_No					AS Prior_Customer_No
				, W.Creation_Date				AS Prior_Creation_Date
				, WOH.[Prior Work Order No_]	AS Prior_WO_No
				, W.Service_Type				AS Prior_Service_Type
				, W.Service_Start_Date			AS Prior_Service_Start_Date
				, W.New_Customer				AS Prior_New_Customer
				, W.Prior_WO_No					AS Prior_Prior_WO_No
				, (	SELECT TOP 1 [Prior Work Order No_] 
					FROM dbo.[Examinetics$Work Order Header] 
					WHERE [Customer No_] = WOH.[Customer No_] 
						AND service_type IN ('AUDIO', 'MMP', 'NESS')
						AND [Service Start Date] BETWEEN DATEADD(yy, -3, WOH.[Service Start Date]) AND WOH.[Service Start Date]
					ORDER BY [Service Start Date]) AS TOP_Prior_WO

				, 0								AS Exclude
				, NULL							AS ChgToNew_Customer
		FROM dbo.[Examinetics$Work Order Header]  WOH
			INNER JOIN
				(
					SELECT	No_ AS Customer_No
							, creation_date
					FROM dbo.[Examinetics$Contact]
					WHERE Type = 2
						--AND Inactive = 0
				) C ON C.Customer_No = WOH.[Customer No_]
			LEFT OUTER JOIN
				(
					SELECT	WOH.[Customer No_]				AS Customer_No
							, WOH.No_						AS WO_No
							, woh.service_type				AS Service_Type
							, C.creation_date				AS Creation_Date
							, WOH.[Service Start Date]		AS Service_Start_Date
							, WOH.[New Customer]			AS New_Customer
							, WOH.[Prior Work Order No_]	AS Prior_WO_No
					FROM dbo.[Examinetics$Work Order Header]  WOH
						INNER JOIN
							(
								SELECT	No_ AS Customer_No
										, creation_date
								FROM dbo.[Examinetics$Contact]
								WHERE Type = 2
									--AND Inactive = 0
							) C ON C.Customer_No = WOH.[Customer No_]
				) W ON W.WO_No = WOH.[Prior Work Order No_]
		WHERE WOH.[Service Start Date] > '1/1/2015'
			AND WOH.[Service Start Date] BETWEEN C.creation_date AND DATEADD(d, 365, C.creation_date)
			AND WOH.service_type IN ('AUDIO', 'MMP', 'NESS')
	) X
		LEFT OUTER JOIN
			(
				SELECT	WOH.[Customer No_]				AS Customer_No
						, WOH.No_						AS WO_No
						, woh.service_type				AS Service_Type
						, C.creation_date				AS Creation_Date
						, WOH.[Service Start Date]		AS Service_Start_Date
						, WOH.[New Customer]			AS New_Customer
						, WOH.[Prior Work Order No_]	AS Prior_WO_No
				FROM dbo.[Examinetics$Work Order Header]  WOH
					INNER JOIN
						(
							SELECT	No_ AS Customer_No
									, creation_date
							FROM dbo.[Examinetics$Contact]
							WHERE Type = 2
								--AND Inactive = 0
						) C ON C.Customer_No = WOH.[Customer No_]
			) W1 ON W1.WO_No = X.TOP_Prior_WO

--  2.  One record that the New_Customer is NEW and S/B EXISTING
--	And Customer_No <> Prior_Customer_No
UPDATE WOH
SET WOH.[New Customer] = 'EXISTING'
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN
		(
			SELECT	Customer_No
					, WO_No
			FROM  #TBL_TEMP
			WHERE Customer_No <> Prior_Customer_No
				AND Service_Start_Date > DATEADD(d, 365, Prior_Creation_Date)
				AND New_Customer = 'NEW'
				AND Service_Type = Prior_Service_Type
		) A ON A.Customer_No = WOH.[Customer No_] COLLATE SQL_Latin1_General_CP1_CI_AS
			AND A.WO_No = WOH.No_ COLLATE SQL_Latin1_General_CP1_CI_AS


--  3.  Zero records that the New_Customer is EXISTING and S/B NEW
--	And Customer_No <> Prior_Customer_No
UPDATE WOH
SET WOH.[New Customer] = 'NEW'
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN
		(
			SELECT	Customer_No
					, WO_No
			FROM #TBL_TEMP
			WHERE Customer_No <> Prior_Customer_No
				AND Service_Start_Date <= DATEADD(d, 365, Prior_Creation_Date)
				AND New_Customer = 'EXISTING'
				AND Service_Type = Prior_Service_Type
		) A ON A.Customer_No = WOH.[Customer No_] COLLATE SQL_Latin1_General_CP1_CI_AS
			AND A.WO_No = WOH.No_ COLLATE SQL_Latin1_General_CP1_CI_AS

--  4.  One records that the New_Customer is EXISTING and S/B NEW
--	And Customer_No = Prior_Customer_No
UPDATE WOH
SET WOH.[New Customer] = 'NEW'
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN
		(
			SELECT	Customer_No
					, WO_No
			FROM #TBL_TEMP
			WHERE Customer_No = Prior_Customer_No
				AND Service_Start_Date <= DATEADD(d, 365, Prior_Creation_Date)
				AND New_Customer = 'EXISTING'
				AND Service_Type = Prior_Service_Type
		) A ON A.Customer_No = WOH.[Customer No_] COLLATE SQL_Latin1_General_CP1_CI_AS
			AND A.WO_No = WOH.No_ COLLATE SQL_Latin1_General_CP1_CI_AS

/*
--  5.  One records that the New_Customer is EXISTING and Prior WO IS NULL but found a TOP WO and within a 2 year period
--  Leave as EXISTING
SELECT * 
FROM #TBL_TEMP
WHERE Prior_Customer_No IS NULL
	AND New_Customer = 'EXISTING'
	AND TOP_New_Customer = New_Customer
	AND TOP_Service_Type = Service_Type
	AND DATEADD(y, 2, TOP_Service_Start_Date) < Service_Start_Date
*/

--  6.  One records that the New_Customer is EXISTING and Prior WO IS NULL and TOP WO IS NULL
--  Change to NEW
UPDATE WOH
SET WOH.[New Customer] = 'NEW'
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN
		(
			SELECT	Customer_No
					, WO_No
			FROM #TBL_TEMP
			WHERE Prior_Customer_No IS NULL
				AND New_Customer = 'EXISTING'
				AND TOP_New_Customer IS NULL
		) A ON A.Customer_No = WOH.[Customer No_] COLLATE SQL_Latin1_General_CP1_CI_AS
			AND A.WO_No = WOH.No_ COLLATE SQL_Latin1_General_CP1_CI_AS

--  7.  Two records that the New_Customer is NEW and Prior WO IS NULL and a TOP WO exists and TOP_New_Customer is EXISTING
--  Change to EXISTING
UPDATE WOH
SET WOH.[New Customer] = 'EXISTING'
FROM dbo.[Examinetics$Work Order Header] WOH
INNER JOIN
	(
			SELECT	Customer_No
					, WO_No
			FROM #TBL_TEMP
			WHERE Prior_Customer_No IS NULL
				AND New_Customer = 'NEW'
				AND TOP_New_Customer IS NOT NULL
				AND New_Customer <> TOP_New_Customer
		) A ON A.Customer_No = WOH.[Customer No_] COLLATE SQL_Latin1_General_CP1_CI_AS
			AND A.WO_No = WOH.No_ COLLATE SQL_Latin1_General_CP1_CI_AS
/*
--  8.  Records that the New_Customer is NEW and Prior WO IS NULL and a TOP WO IS NULL
--  Should be NEW
SELECT *
FROM #TBL_TEMP
WHERE Prior_Customer_No IS NULL
	AND TOP_New_Customer IS NULL
*/

DROP TABLE #TBL_TEMP
