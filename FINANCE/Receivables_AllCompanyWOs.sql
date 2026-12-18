
DECLARE @PARM_CLIENTID		VARCHAR(12)
DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_Service_Type	VARCHAR(20)

SET @PARM_CLIENTID	= '102433'
SET @PARM_START		= '1/1/2026'
SET @PARM_STOP		= '12/31/2026'
SET @PARM_Service_Type	= 'AUDIO'


IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
	DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	TMonth					VARCHAR(20)
	, SetCode				VARCHAR(30)
	, Customer_No			VARCHAR(20)
	, Customer_Name			VARCHAR(50)
	, Service_City			VARCHAR(30)
	, Service_State			VARCHAR(10)
	, Service_Start_Date	DATETIME
	, Service_End_Date		DATETIME
	, WO_Status				VARCHAR(20)
	, Company_No			VARCHAR(20)
	, Company_Name			VARCHAR(50)
	, WO_No					VARCHAR(20)
	, Service_Type			VARCHAR(20)
	, Invoice_No			VARCHAR(20)
	, Invoice_Date			DATETIME
	, Invoice_Amount		DEC(10,2)
	, No_Completed			INT
)

INSERT INTO #TBL_TEMP
	SELECT	TMonth
			, SetCode	
			, Customer_No
			, Customer_Name
			, Service_City
			, Service_State
			, MAX(Service_Start_Date) AS Service_Start_Date
			, MAX(Service_End_Date) AS Service_End_Date
			, WO_Status
			, Company_No
			, Company_Name
			, WO_No
			, Service_Type
			, Invoice_No
			, Invoice_Date
			, CONVERT(DEC(38,2), SUM(Invoice_Amount))	AS Invoice_Amount
			, CONVERT(INT, SUM(No_Completed))			AS No_Completed
	FROM
	(
		SELECT	DATENAME(MONTH, SIH.[Posting Date]) AS TMonth
				, CO.[set_code]			AS SetCode	
				, WOH.[Customer No_]	AS Customer_No
				, CO.Name				AS [Customer_Name]
				, WOH.[Service City]	AS Service_City
				, WOH.[Service State]	AS Service_State
				, WOH.[Service Start Date] AS Service_Start_Date
				, NULLIF( WOH.[Service End Date], CONVERT(DATETIME, '1753-01-01')) AS Service_End_Date
				, S.WO_Status			AS WO_Status
				, CO.[Company No_]		AS Company_No
				, CO.[Company Name]		AS Company_Name
				, WOH.[No_]				AS WO_No
				, T.Service_Type		AS Service_Type
				, WOL.[Invoice No_]		AS Invoice_No
				, SIH.[Posting Date]	AS Invoice_Date
				, WOL.Amount			AS Invoice_Amount
				, [No_ Completed]		AS No_Completed
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.[No_]
															--AND WOL.Type  IN ('PANEL', 'TEST')
			INNER JOIN dbo.[Examinetics$Sales Invoice Header] SIH ON SIH.[No_] = WOL.[Invoice No_]
			INNER JOIN dbo.[Examinetics$Contact] CO ON CO.No_= WOH.[Customer No_]
			INNER JOIN
				(
					SELECT	DISTINCT WOH1.No_ AS WO_No
							, CASE	WHEN WOH1.service_type IN ('AUDIO', 'AUDIO NT')	-- AUDIO Only
										AND WOL1.TEST_TYPE = 'HEARING' THEN 'AUDIO'
								WHEN WOH1.service_type IN ('AUDIO', 'AUDIO NT', 'SSO') 	-- RESPFIT Only
										AND WOL1.TEST_TYPE = 'RESPFIT'  THEN 'RESPFIT'
								ELSE WOH1.service_type END AS Service_Type
					FROM dbo.[Examinetics$Work Order Header] WOH1
							LEFT OUTER JOIN 
								(
									SELECT WO_No
											, TEST_TYPE
									FROM
									(
										SELECT	W.[Work Order No_] AS WO_No
												, T.dp_table		AS TEST_TYPE
										FROM dbo.[Examinetics$Work Order Line] W
											INNER JOIN dbo.Examinetics$panel P ON P.panel_no = W.No_
											INNER JOIN dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
											INNER JOIN dbo.Examinetics$test T ON T.test_no = PL.test_no
										WHERE W.[Billing Option] <> 'CANCELLED'
											AND TYPE = 'PANEL'
											AND T.dp_table IN ('HEARING', 'RESPFIT')

										UNION ALL
										SELECT	W.[Work Order No_] AS WO_No
												, T.dp_table		AS TEST_TYPE
										FROM dbo.[Examinetics$Work Order Line] W
											INNER JOIN dbo.Examinetics$test T ON T.test_no = W.No_
										WHERE W.[Billing Option] <> 'CANCELLED'
											AND TYPE = 'TEST'
											AND T.dp_table IN ('HEARING', 'RESPFIT')
								) A
							) WOL1 ON WOL1.WO_No = WOH1.No_
					) T ON T.WO_No = WOH.NO_
		WHERE CO.[Company No_] = @PARM_CLIENTID
			AND S.WO_Status <> 'LOST'
			AND SIH.[Posting Date] BETWEEN @PARM_START AND @PARM_STOP
			--AND WOH.Service_Type IN (@PARM_Service_Type)

		--=============================================================================
		-- Client Services
		--=============================================================================
		UNION ALL
		SELECT	DATENAME(MONTH, SIH.[Posting Date]) AS TMonth
				, CO.[set_code]						AS SetCode	
				, SIH.[Sell-to Customer No_]		AS Customer_No
				, CO.Name							AS [Customer_Name]
				, CO.City							AS Service_City
				, CO.County							AS Service_State
				, SIL.[Service Date]				AS Service_Start_Date
				, SIL.[Service Date]				AS Service_End_Date
				, 'CLOSED'							AS WO_Status
				, CO.[Company No_]					AS Company_No
				, CO.[Company Name]					AS Company_Name
				, SIH.[Work Order No_]				AS WO_No
				, 'Client Services'					AS Service_Type
				, SIH.No_							AS Invoice_No
				, SIH.[Posting Date]				AS Invoice_Date
				, SIL.Amount						AS Invoice_Amount
				, SIL.Quantity						AS No_Completed
		FROM dbo.[Examinetics$Sales Invoice Header] SIH
			INNER JOIN dbo.Examinetics$Contact CO on CO.No_ = SIH.[Sell-to Customer No_]
			INNER JOIN dbo.[Examinetics$Sales Invoice Line] SIL ON SIL.[Document No_] = SIH.No_
		WHERE CO.[Company No_] = @PARM_CLIENTID
			AND SIH.[Posting Date] BETWEEN @PARM_START AND @PARM_STOP
			AND SIH.[SourceLink Order Ref_ No_] <> ''
	) T1
	GROUP BY TMonth
			, SetCode	
			, Customer_No
			, Customer_Name
			, Service_City
			, Service_State
			, WO_Status
			, Company_No
			, Company_Name
			, WO_No
			, Service_Type
			, Invoice_No
			, Invoice_Date

 --SELECT * FROM #TBL_TEMP WHERE WO_No = '767759'

SELECT	DISTINCT TMonth				
		, SetCode			
		, Customer_No		
		, Customer_Name		
		, Service_City		
		, Service_State		
		, Service_Start_Date
		, Service_End_Date	
		, WO_Status			
		, Company_No		
		, Company_Name		
		, WO_No				
		, STUFF(
			(	SELECT DISTINCT ', ' + Service_Type
				FROM #TBL_TEMP 
				WHERE WO_no = T.WO_no 
				FOR XML PATH('')),1,1,''
			) AS Service_Type
		, Invoice_No		
		, Invoice_Date		
		, Invoice_Amount	
		, No_Completed
		, CASE WHEN LEN(WO_No) = 6 THEN 'Hyperlink' ELSE '' END AS Hyperlink
FROM #TBL_TEMP T
ORDER BY Service_Start_Date