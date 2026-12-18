DECLARE @PARM_WO	VARCHAR(20)
DECLARE @PARM_OT_HRS	INT
DECLARE @PCT_INC	DEC(10, 2)

SET @PARM_WO = 	'455400'
SET @PARM_WO = 	'544301'
SET @PARM_OT_HRS = 1
SET @PCT_INC	= .03
/*
IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	Customer_No				VARCHAR(20)
	, Customer_Name			VARCHAR(50)
	, WO_No					VARCHAR(25)
	, Service_Start_Date	DATETIME
	, Service_End_Date		DATETIME
	, Test_Days				INT
	, WOL_No				VARCHAR(5)
	, Audio_Test_Type		VARCHAR(200)
	, No_Scheduled			INT
	, Contract_No			VARCHAR(20)
	, Product_Sort			INT
	, Product_No			VARCHAR(100)
	, PersonFlow			INT
	, DataValues			INT
	, TotalDay				INT
	, PriceIndividual		DEC(10,1)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_FINAL'))
DROP TABLE #TBL_FINAL;

CREATE TABLE #TBL_FINAL
(
	Customer_No				VARCHAR(20)
	, Customer_Name			VARCHAR(50)
	, WO_No					VARCHAR(25)
	, Service_Start_Date	DATETIME
	, Service_End_Date		DATETIME
	, Test_Days				INT
	, WOL_No				VARCHAR(5)
	, Audio_Test_Type		VARCHAR(200)
	, No_Scheduled			INT
	, Contract_No			VARCHAR(20)
	, Product_Sort			INT
	, Product_No			VARCHAR(100)
	, PersonFlow			INT
	, DataValues			DEC(10,1)
)

INSERT INTO #TBL_TEMP
	SELECT	WOH.[Customer No_]		AS Customer_No
			, WOH.[Customer Name]	AS Customer_Name
			, WOH.No_				AS WO_No
			, S.Service_Start_Date	AS Service_Start_Date
			, S.Service_End_Date	AS Service_End_Date
			, DATEDIFF(DAY, S.Service_Start_Date, S.Service_End_Date) + 1 AS Test_Days
			, WOL.No_				AS WOL_No
			, WOL.Description		AS Audio_Test_Type
			, CONVERT(INT, WOL.[No_ Scheduled])	AS No_Scheduled
			, CTR.contract_no		AS Contract_No
			, CASE P.product_no
				WHEN 'HDAY- 4M / 1 OHS'	THEN 75
				WHEN 'DAY- 4M / 1 OHS'	THEN 100
				WHEN 'OT RATE'			THEN 150
				WHEN 'SAFETY SANI FUEL' THEN 200 END AS Product_Sort
			, CASE P.product_no
				WHEN 'HDAY- 4M / 1 OHS'	THEN 'Half Daily Rate'
				WHEN 'DAY- 4M / 1 OHS'	THEN 'Daily Rate'
				WHEN 'OT RATE'			THEN 'OT / Hr'
				WHEN 'SAFETY SANI FUEL' THEN 'SSF / Day' END AS Product_No
			, 4						AS PersonFlow
			, CONVERT(INT, P.price) AS DataValues
			, FR.PersonFlowPer8Day	AS TotalDay
			, CASE WHEN P.product_no IN ('HDAY- 4M / 1 OHS', 'DAY- 4M / 1 OHS') THEN ROUND(P.price / FR.PersonFlowPer8Day, 1) ELSE 0 END AS PriceIndividual
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
															AND WOL.Type = 'PANEL'
															AND CHARINDEX('Audio', WOL.Description) > 0
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contract CTR 
				INNER JOIN EXM_NAVISION.dbo.Examinetics$Pricing P ON P.contract_no = CTR.contract_no
															AND P.type = 'CHARGE'
															AND (P.product_no = 'HDAY- 4M / 1 OHS' OR P.product_no = 'DAY- 4M / 1 OHS' OR p.product_no = 'OT RATE' OR P.product_no = 'SAFETY SANI FUEL')
			ON CTR.contract_no = MIS_Reports.dbo.uf_NAV_Contract_ForDate(WOH.[Customer No_], WOH.[Service Start Date])
	INNER JOIN MIS_Reports.dbo.uv_NAV_Salux_FlowRates FR ON FR.Panel = WOL.No_ COLLATE Latin1_General_100_CI_AS
														AND FR.PersonFlow = 4
	WHERE S.WO_Status NOT IN ('LOST', 'CANCELLED')
		AND WOH.No_ = @PARM_WO

INSERT INTO #TBL_TEMP
	SELECT	T.Customer_No				
			, T.Customer_Name
			, T.WO_No
			, T.Service_Start_Date	
			, T.Service_End_Date		
			, T.Test_Days				
			, T.WOL_No				
			, T.Audio_Test_Type		
			, T.No_Scheduled			
			, T.Contract_No			
			, T.Product_Sort			
			, T.Product_No			
			, FR.PersonFlow			
			, CONVERT(INT, CASE	WHEN T.product_no IN ('Half Daily Rate', 'Daily Rate') THEN ROUND(CEILING((PriceIndividual * (1 + @PCT_INC)) * FR.PersonFlowPer8Day) / 5, 0) * 5 ELSE T.DataValues END) AS DataValues
			, T.TotalDay
			, CASE	WHEN T.product_no in ('Half Daily Rate', 'Daily Rate') THEN ROUND(T.PriceIndividual * (1 + @PCT_INC), 1) ELSE 0 END AS PriceIndividual
	FROM #TBL_TEMP T
		INNER JOIN MIS_Reports.dbo.uv_NAV_Salux_FlowRates FR ON FR.Panel = T.WOL_No COLLATE Latin1_General_100_CI_AS
														AND FR.PersonFlow = 6
	WHERE T.PersonFlow = 4

INSERT INTO #TBL_TEMP
	SELECT	T.Customer_No				
			, T.Customer_Name			
			, T.WO_No
			, T.Service_Start_Date	
			, T.Service_End_Date		
			, T.Test_Days				
			, T.WOL_No				
			, T.Audio_Test_Type		
			, T.No_Scheduled			
			, T.Contract_No			
			, T.Product_Sort			
			, T.Product_No			
			, FR.PersonFlow			
			, CONVERT(INT, CASE	WHEN T.product_no IN ('Half Daily Rate', 'Daily Rate') THEN ROUND(CEILING((PriceIndividual * (1 + @PCT_INC)) * FR.PersonFlowPer8Day) / 5, 0) * 5 ELSE T.DataValues END) AS DataValues
			, T.TotalDay
			, CASE	WHEN T.product_no IN ('Half Daily Rate', 'Daily Rate') THEN ROUND(T.PriceIndividual * (1 + @PCT_INC), 1) ELSE 0 END AS PriceIndividual
	FROM #TBL_TEMP T
		INNER JOIN MIS_Reports.dbo.uv_NAV_Salux_FlowRates FR ON FR.Panel = T.WOL_No COLLATE Latin1_General_100_CI_AS
														AND FR.PersonFlow = 8
	WHERE T.PersonFlow = 6

--SELECT * FROM #TBL_TEMP

INSERT INTO #TBL_FINAL
	SELECT	Customer_No			
			, Customer_Name		
			, WO_No
			, Service_Start_Date
			, Service_End_Date	
			, Test_Days			
			, WOL_No			
			, Audio_Test_Type	
			, No_Scheduled		
			, Contract_No		
			, Product_Sort		
			, Product_No		
			, PersonFlow		
			, DataValues	
	FROM #TBL_TEMP

	UNION ALL
	SELECT	Customer_No
			, Customer_Name
			, WO_No
			, Service_Start_Date
			, Service_End_Date
			, Test_Days
			, WOL_No
			, Audio_Test_Type
			, No_Scheduled
			, Contract_No
			, CASE Product_No
				WHEN 'FlowRate'			THEN 300
				WHEN 'FlowPerHour'		THEN 350									
				WHEN 'FlowPerDay'		THEN 400									
				WHEN 'Testing_Hours'	THEN 500										
				WHEN 'Testing_Days'		THEN 600									
				WHEN 'SSF_Surcharge'	THEN 700										
				END AS Product_Sort
			, CASE Product_No
				WHEN 'FlowRate'			THEN 'Test Time/Group (Min)'
				WHEN 'FlowPerHour'		THEN 'Participants / Hr'										
				WHEN 'FlowPerDay'		THEN 'Participants / Day'										
				WHEN 'Testing_Hours'	THEN 'Hours Required'
				WHEN 'Testing_Days'		THEN 'Days Required'
				WHEN 'SSF_Surcharge'	THEN 'SS&F Surcharge'										
				END AS Product_No
			, PersonFlow
			, DataValues
	FROM
	(
		SELECT	Customer_No
				, Customer_Name
				, WO_No
				, Service_Start_Date
				, Service_End_Date
				, Test_Days
				, WOL_No
				, Audio_Test_Type
				, No_Scheduled
				, Contract_No
				, PersonFlow
				, CONVERT(DEC(10,1), FlowRate)		AS FlowRate
				, CONVERT(DEC(10,1), FlowPerHour)	AS FlowPerHour
				, CONVERT(DEC(10,1), FlowPerDay)	AS FlowPerDay
				, CONVERT(DEC(10,1), Testing_Hours) AS Testing_Hours
				, CONVERT(DEC(10,1), CASE WHEN HDAY = 1 THEN FLOOR(Testing_Days) 
																+ CASE WHEN Testing_Days - FLOOR(Testing_Days) = 0 THEN 0	WHEN Testing_Days - FLOOR(Testing_Days) <= .5 THEN .5 ELSE 1 END
										ELSE CEILING(Testing_Days) END) AS Testing_Days
				, CONVERT(DEC(10,1), SSF_Surcharge) AS SSF_Surcharge
		FROM
		(
			SELECT	DISTINCT X.Customer_No
					, X.Customer_Name
					, X.WO_No
					, X.Service_Start_Date
					, X.Service_End_Date
					, X.Test_Days
					, X.WOL_No
					, X.Audio_Test_Type
					, X.No_Scheduled
					, X.Contract_No
					, T1.HDAY
					, FR.PersonFlow
					, CONVERT(DEC(10,1), FR.FlowRate) AS FlowRate
					, CONVERT(DEC(10,1), FR.PersonFlowPerHour) AS FlowPerHour
					, CONVERT(DEC(10,1), FR.PersonFlowPer8Day) AS FlowPerDay
					, CONVERT(DEC(10,1), CEILING((((X.No_Scheduled * 1.0) / FR.PersonFlow) * FR.FlowRate) / 60)) AS Testing_Hours
					, CONVERT(DEC(10,1), ROUND((((((X.No_Scheduled * 1.0) / FR.PersonFlow) * FR.FlowRate) / 60) / 8), 1)) AS Testing_Days
					, CONVERT(DEC(10,1), CEILING(((((X.No_Scheduled * 1.0) / FR.PersonFlow) * FR.FlowRate) / 60) / 8) * X.DataValues) AS SSF_Surcharge
			FROM #TBL_TEMP X
				INNER JOIN MIS_Reports.dbo.uv_NAV_Salux_FlowRates FR ON FR.Panel = X.WOL_No COLLATE Latin1_General_100_CI_AS
				LEFT OUTER JOIN 
					(
						SELECT DISTINCT WO_No
								, 1 AS HDAY
						FROM #TBL_TEMP 
						WHERE Product_Sort = 75
					) T1 ON T1.WO_No = X.WO_No
			WHERE X.Product_Sort = 200
		) X1
	) T
	UNPIVOT
	(
		DataValues FOR Product_No IN 
				(FlowRate
				, FlowPerHour
				, FlowPerDay
				, Testing_Hours
				, Testing_Days			
				, SSF_Surcharge)
	) X1

--SELECT * FROM #TBL_FINAL WHERE Product_Sort = 75

--select * from MIS_Reports.dbo.uv_NAV_Salux_FlowRates

INSERT INTO #TBL_FINAL
	SELECT	T.Customer_No			
			, T.Customer_Name		
			, T.WO_No				
			, T.Service_Start_Date
			, T.Service_End_Date	
			, T.Test_Days			
			, T.WOL_No			
			, T.Audio_Test_Type	
			, T.No_Scheduled		
			, T.Contract_No		
			, 610 AS Product_Sort		
			, 'Participants Plan' AS Product_No		
			, T.PersonFlow
			, (T.DataValues * T1.DataValues) AS DataValues
	FROM #TBL_FINAL T
		INNER JOIN #TBL_FINAL T1 ON T1.WO_No = T.WO_No
							AND T1.PersonFlow = T.PersonFlow
							AND T1.Product_Sort = 600
	WHERE T.Product_Sort = 400

	UNION ALL
	SELECT	T.Customer_No			
			, T.Customer_Name		
			, T.WO_No				
			, T.Service_Start_Date
			, T.Service_End_Date	
			, T.Test_Days			
			, T.WOL_No			
			, T.Audio_Test_Type	
			, T.No_Scheduled		
			, T.Contract_No		
			, 620 AS Product_Sort		
			, 'Cushion' AS Product_No		
			, T.PersonFlow
			, (T.DataValues * T1.DataValues) - T.No_Scheduled AS DataValues
	FROM #TBL_FINAL T
		INNER JOIN #TBL_FINAL T1 ON T1.WO_No = T.WO_No
							AND T1.PersonFlow = T.PersonFlow
							AND T1.Product_Sort = 600
	WHERE T.Product_Sort = 400

	UNION ALL
	-- Half Days
	SELECT	T.Customer_No			
			, T.Customer_Name		
			, T.WO_No				
			, T.Service_Start_Date
			, T.Service_End_Date	
			, T.Test_Days			
			, T.WOL_No			
			, T.Audio_Test_Type	
			, T.No_Scheduled		
			, T.Contract_No		
			, 650 AS Product_Sort		
			, 'Half Day' AS Product_No		
			, T.PersonFlow
			, T.DataValues * CASE WHEN T1.DataValues - FLOOR(T1.DataValues) > 0 THEN T1.DataValues - FLOOR(T1.DataValues) ELSE 0 END AS DataValues
	FROM #TBL_FINAL T
		INNER JOIN #TBL_FINAL T1 ON T1.WO_No = T.WO_No
							AND T1.PersonFlow = T.PersonFlow
							AND T1.Product_Sort = 600
	WHERE T.Product_Sort = 75

	UNION ALL
	-- Full Days
	SELECT	T.Customer_No			
			, T.Customer_Name		
			, T.WO_No				
			, T.Service_Start_Date
			, T.Service_End_Date	
			, T.Test_Days			
			, T.WOL_No			
			, T.Audio_Test_Type	
			, T.No_Scheduled		
			, T.Contract_No		
			, 675 AS Product_Sort		
			, 'Full Day' AS Product_No		
			, T.PersonFlow
			, T.DataValues * FLOOR(T1.DataValues) AS DataValues
	FROM #TBL_FINAL T
		INNER JOIN #TBL_FINAL T1 ON T1.WO_No = T.WO_No
							AND T1.PersonFlow = T.PersonFlow
							AND T1.Product_Sort = 600
	WHERE T.Product_Sort = 100

	UNION ALL
	-- Half Day
	SELECT	Customer_No			
			, Customer_Name		
			, WO_No				
			, Service_Start_Date
			, Service_End_Date	
			, Test_Days			
			, WOL_No			
			, Audio_Test_Type	
			, No_Scheduled		
			, Contract_No		
			, 1000 AS Product_Sort		
			, 'Total Cost' AS Product_No		
			, PersonFlow
			, SUM(DataValues) AS DataValues
	FROM
	(
		SELECT	T.Customer_No			
				, T.Customer_Name		
				, T.WO_No				
				, T.Service_Start_Date
				, T.Service_End_Date	
				, T.Test_Days			
				, T.WOL_No			
				, T.Audio_Test_Type	
				, T.No_Scheduled		
				, T.Contract_No		
				, T.PersonFlow
				, CEILING(T.DataValues * CASE WHEN T1.DataValues - FLOOR(T1.DataValues) > 0 THEN T1.DataValues - FLOOR(T1.DataValues) ELSE 0 END) AS DataValues
		FROM #TBL_FINAL T
			INNER JOIN #TBL_FINAL T1 ON T1.WO_No = T.WO_No
								AND T1.PersonFlow = T.PersonFlow
								AND T1.Product_Sort = 600
		WHERE T.Product_Sort = 75

		UNION ALL
		-- Full Day
		SELECT	T.Customer_No			
				, T.Customer_Name		
				, T.WO_No				
				, T.Service_Start_Date
				, T.Service_End_Date	
				, T.Test_Days			
				, T.WOL_No			
				, T.Audio_Test_Type	
				, T.No_Scheduled		
				, T.Contract_No		
				, T.PersonFlow
				, T.DataValues * FLOOR(T1.DataValues) AS DataValues
		FROM #TBL_FINAL T
			INNER JOIN #TBL_FINAL T1 ON T1.WO_No = T.WO_No
								AND T1.PersonFlow = T.PersonFlow
								AND T1.Product_Sort = 600
		WHERE T.Product_Sort = 100

		UNION ALL
		-- SS&F Surcharge
		SELECT	T.Customer_No			
				, T.Customer_Name		
				, T.WO_No				
				, T.Service_Start_Date
				, T.Service_End_Date	
				, T.Test_Days			
				, T.WOL_No			
				, T.Audio_Test_Type	
				, T.No_Scheduled		
				, T.Contract_No		
				, T.PersonFlow
				, T.DataValues AS DataValues
		FROM #TBL_FINAL T
		WHERE T.Product_Sort = 700
	) X
	GROUP BY Customer_No			
			, Customer_Name		
			, WO_No				
			, Service_Start_Date
			, Service_End_Date	
			, Test_Days			
			, WOL_No			
			, Audio_Test_Type	
			, No_Scheduled		
			, Contract_No		
			, PersonFlow

SELECT *
		, CASE	WHEN Product_Sort IN (75, 100, 150, 200, 650, 675, 700, 1000) THEN '''$''#,0;(''$''#,0)' 
				WHEN Product_Sort = 600 THEN  '#,0.0;(#,0.0)'
				ELSE '#,0;(#,0)' END AS Number_Format
FROM #TBL_FINAL
ORDER BY PersonFlow
		, Product_Sort
*/

--300, 350, 400, 500, 600, 610, 620

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	Customer_No				VARCHAR(20)
	, Customer_Name			VARCHAR(50)
	, WO_No					VARCHAR(25)
	, Service_Start_Date	DATETIME
	, Service_End_Date		DATETIME
	, Test_Days				INT
	, WOL_No				VARCHAR(5)
	, Audio_Test_Type		VARCHAR(200)
	, No_Scheduled			INT
	, Contract_No			VARCHAR(20)
	, Product_Sort			INT
	, Product_No			VARCHAR(100)
	, PersonFlow			INT
	, DataValues			INT
	, TotalDay				INT
	, PriceIndividual		DEC(10,1)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_FINAL'))
DROP TABLE #TBL_FINAL;

CREATE TABLE #TBL_FINAL
(
	Customer_No				VARCHAR(20)
	, Customer_Name			VARCHAR(50)
	, WO_No					VARCHAR(25)
	, Service_Start_Date	DATETIME
	, Service_End_Date		DATETIME
	, Test_Days				INT
	, WOL_No				VARCHAR(5)
	, Audio_Test_Type		VARCHAR(200)
	, No_Scheduled			INT
	, Contract_No			VARCHAR(20)
	, Product_Sort			INT
	, Product_No			VARCHAR(100)
	, PersonFlow			INT
	, DataValues			DEC(10,1)
)

INSERT INTO #TBL_TEMP
	SELECT	WOH.[Customer No_]		AS Customer_No
			, WOH.[Customer Name]	AS Customer_Name
			, WOH.No_				AS WO_No
			, S.Service_Start_Date	AS Service_Start_Date
			, S.Service_End_Date	AS Service_End_Date
			, DATEDIFF(DAY, S.Service_Start_Date, S.Service_End_Date) + 1 AS Test_Days
			, WOL.No_				AS WOL_No
			, WOL.Description		AS Audio_Test_Type
			, CONVERT(INT, WOL.[No_ Scheduled])	AS No_Scheduled
			, CTR.contract_no		AS Contract_No
			, CASE P.product_no
				WHEN 'HDAY- 4M / 1 OHS'	THEN 75
				WHEN 'DAY- 4M / 1 OHS'	THEN 100
				WHEN 'OT RATE'			THEN 150
				WHEN 'SAFETY SANI FUEL' THEN 200 END AS Product_Sort
			, CASE P.product_no
				WHEN 'HDAY- 4M / 1 OHS'	THEN 'Half Daily Rate'
				WHEN 'DAY- 4M / 1 OHS'	THEN 'Daily Rate'
				WHEN 'OT RATE'			THEN 'OT / Hr'
				WHEN 'SAFETY SANI FUEL' THEN 'SSF / Day' END AS Product_No
			, 4						AS PersonFlow
			, CONVERT(INT, P.price) AS DataValues
			, FR.PersonFlowPer8Day	AS TotalDay
			, CASE WHEN P.product_no IN ('HDAY- 4M / 1 OHS', 'DAY- 4M / 1 OHS') THEN ROUND(P.price / FR.PersonFlowPer8Day, 1) ELSE 0 END AS PriceIndividual
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
															AND WOL.Type = 'PANEL'
															AND CHARINDEX('Audio', WOL.Description) > 0
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contract CTR 
				INNER JOIN EXM_NAVISION.dbo.Examinetics$Pricing P ON P.contract_no = CTR.contract_no
															AND P.type = 'CHARGE'
															AND (P.product_no = 'HDAY- 4M / 1 OHS' OR P.product_no = 'DAY- 4M / 1 OHS' OR p.product_no = 'OT RATE' OR P.product_no = 'SAFETY SANI FUEL')
			ON CTR.contract_no = MIS_Reports.dbo.uf_NAV_Contract_ForDate(WOH.[Customer No_], WOH.[Service Start Date])
	INNER JOIN MIS_Reports.dbo.uv_NAV_Salux_FlowRates FR ON FR.Panel = WOL.No_ COLLATE Latin1_General_100_CI_AS
														AND FR.PersonFlow = 4
	WHERE S.WO_Status NOT IN ('LOST', 'CANCELLED')
		AND WOH.No_ = @PARM_WO

INSERT INTO #TBL_TEMP
	SELECT	T.Customer_No				
			, T.Customer_Name
			, T.WO_No
			, T.Service_Start_Date	
			, T.Service_End_Date		
			, T.Test_Days				
			, T.WOL_No				
			, T.Audio_Test_Type		
			, T.No_Scheduled			
			, T.Contract_No			
			, T.Product_Sort			
			, T.Product_No			
			, FR.PersonFlow			
			, CONVERT(INT, CASE	WHEN T.product_no IN ('Half Daily Rate', 'Daily Rate') THEN ROUND(CEILING((PriceIndividual * (1 + @PCT_INC)) * FR.PersonFlowPer8Day) / 5, 0) * 5 ELSE T.DataValues END) AS DataValues
			, T.TotalDay
			, CASE	WHEN T.product_no in ('Half Daily Rate', 'Daily Rate') THEN ROUND(T.PriceIndividual * (1 + @PCT_INC), 1) ELSE 0 END AS PriceIndividual
	FROM #TBL_TEMP T
		INNER JOIN MIS_Reports.dbo.uv_NAV_Salux_FlowRates FR ON FR.Panel = T.WOL_No COLLATE Latin1_General_100_CI_AS
														AND FR.PersonFlow = 6
	WHERE T.PersonFlow = 4

INSERT INTO #TBL_TEMP
	SELECT	T.Customer_No				
			, T.Customer_Name			
			, T.WO_No
			, T.Service_Start_Date	
			, T.Service_End_Date		
			, T.Test_Days				
			, T.WOL_No				
			, T.Audio_Test_Type		
			, T.No_Scheduled			
			, T.Contract_No			
			, T.Product_Sort			
			, T.Product_No			
			, FR.PersonFlow			
			, CONVERT(INT, CASE	WHEN T.product_no IN ('Half Daily Rate', 'Daily Rate') THEN ROUND(CEILING((PriceIndividual * (1 + @PCT_INC)) * FR.PersonFlowPer8Day) / 5, 0) * 5 ELSE T.DataValues END) AS DataValues
			, T.TotalDay
			, CASE	WHEN T.product_no IN ('Half Daily Rate', 'Daily Rate') THEN ROUND(T.PriceIndividual * (1 + @PCT_INC), 1) ELSE 0 END AS PriceIndividual
	FROM #TBL_TEMP T
		INNER JOIN MIS_Reports.dbo.uv_NAV_Salux_FlowRates FR ON FR.Panel = T.WOL_No COLLATE Latin1_General_100_CI_AS
														AND FR.PersonFlow = 8
	WHERE T.PersonFlow = 6

--SELECT * FROM #TBL_TEMP

INSERT INTO #TBL_FINAL
	SELECT	Customer_No			
			, Customer_Name		
			, WO_No
			, Service_Start_Date
			, Service_End_Date	
			, Test_Days			
			, WOL_No			
			, Audio_Test_Type	
			, No_Scheduled		
			, Contract_No		
			, Product_Sort		
			, Product_No		
			, PersonFlow		
			, DataValues	
	FROM #TBL_TEMP

	UNION ALL
	SELECT	Customer_No
			, Customer_Name
			, WO_No
			, Service_Start_Date
			, Service_End_Date
			, Test_Days
			, WOL_No
			, Audio_Test_Type
			, No_Scheduled
			, Contract_No
			, CASE Product_No
				WHEN 'FlowRate'			THEN 300
				WHEN 'FlowPerHour'		THEN 350									
				WHEN 'FlowPerDay'		THEN 400									
				WHEN 'Testing_Hours'	THEN 500										
				WHEN 'Testing_Days'		THEN 600									
				WHEN 'SSF_Surcharge'	THEN 700										
				END AS Product_Sort
			, CASE Product_No
				WHEN 'FlowRate'			THEN 'Test Time/Group (Min)'
				WHEN 'FlowPerHour'		THEN 'Participants / Hr'										
				WHEN 'FlowPerDay'		THEN 'Participants / Day'										
				WHEN 'Testing_Hours'	THEN 'Hours Required'
				WHEN 'Testing_Days'		THEN 'Days Required (OT ' + CONVERT(VARCHAR(1), @PARM_OT_HRS) + ' Hr)'
				WHEN 'SSF_Surcharge'	THEN 'SS&F Surcharge'										
				END AS Product_No
			, PersonFlow
			, DataValues
	FROM
	(
		SELECT	Customer_No
				, Customer_Name
				, WO_No
				, Service_Start_Date
				, Service_End_Date
				, Test_Days
				, WOL_No
				, Audio_Test_Type
				, No_Scheduled
				, Contract_No
				, PersonFlow
				, CONVERT(DEC(10,1), FlowRate)		AS FlowRate
				, CONVERT(DEC(10,1), FlowPerHour)	AS FlowPerHour
				, CONVERT(DEC(10,1), FlowPerDay)	AS FlowPerDay
				, CONVERT(DEC(10,1), Testing_Hours) AS Testing_Hours
				, CONVERT(DEC(10,1), CASE WHEN HDAY = 1 THEN FLOOR(Testing_Days) 
																+ CASE WHEN Testing_Days - FLOOR(Testing_Days) = 0 THEN 0	WHEN Testing_Days - FLOOR(Testing_Days) <= .5 THEN .5 ELSE 1 END
										ELSE CEILING(Testing_Days) END) AS Testing_Days
				, CONVERT(DEC(10,1), SSF_Surcharge) AS SSF_Surcharge
		FROM
		(
			SELECT	DISTINCT X.Customer_No
					, X.Customer_Name
					, X.WO_No
					, X.Service_Start_Date
					, X.Service_End_Date
					, X.Test_Days
					, X.WOL_No
					, X.Audio_Test_Type
					, X.No_Scheduled
					, X.Contract_No
					, T1.HDAY
					, FR.PersonFlow
					, CONVERT(DEC(10,1), FR.FlowRate) AS FlowRate
					, CONVERT(DEC(10,1), FR.PersonFlowPerHour) AS FlowPerHour
					, CONVERT(DEC(10,1), FR.PersonFlowPer8Day + (FR.PersonFlowPerHour * @PARM_OT_HRS)) AS FlowPerDay
					, CONVERT(DEC(10,1), CEILING((((X.No_Scheduled * 1.0) / FR.PersonFlow) * FR.FlowRate) / 60)) AS Testing_Hours
					, CONVERT(DEC(10,1), ROUND((((((X.No_Scheduled * 1.0) / FR.PersonFlow) * FR.FlowRate) / 60) / (8 + @PARM_OT_HRS)), 1)) AS Testing_Days
					, CONVERT(DEC(10,1), CEILING(((((X.No_Scheduled * 1.0) / FR.PersonFlow) * FR.FlowRate) / 60) / (8 + @PARM_OT_HRS)) * X.DataValues) AS SSF_Surcharge
			FROM #TBL_TEMP X
				INNER JOIN MIS_Reports.dbo.uv_NAV_Salux_FlowRates FR ON FR.Panel = X.WOL_No COLLATE Latin1_General_100_CI_AS
				LEFT OUTER JOIN 
					(
						SELECT DISTINCT WO_No
								, 1 AS HDAY
						FROM #TBL_TEMP 
						WHERE Product_Sort = 75
					) T1 ON T1.WO_No = X.WO_No
			WHERE X.Product_Sort = 200
		) X1
	) T
	UNPIVOT
	(
		DataValues FOR Product_No IN 
				(FlowRate
				, FlowPerHour
				, FlowPerDay
				, Testing_Hours
				, Testing_Days			
				, SSF_Surcharge)
	) X1

--SELECT * FROM #TBL_FINAL ORDER BY Product_Sort, PersonFlow-- WHERE Product_Sort = 75

--select * from MIS_Reports.dbo.uv_NAV_Salux_FlowRates

INSERT INTO #TBL_FINAL
	SELECT	T.Customer_No			
			, T.Customer_Name		
			, T.WO_No				
			, T.Service_Start_Date
			, T.Service_End_Date	
			, T.Test_Days			
			, T.WOL_No			
			, T.Audio_Test_Type	
			, T.No_Scheduled		
			, T.Contract_No		
			, 610 AS Product_Sort		
			, 'Participants Plan' AS Product_No		
			, T.PersonFlow
			, FLOOR(T.DataValues * T1.DataValues) AS DataValues
	FROM #TBL_FINAL T
		INNER JOIN #TBL_FINAL T1 ON T1.WO_No = T.WO_No
							AND T1.PersonFlow = T.PersonFlow
							AND T1.Product_Sort = 600
	WHERE T.Product_Sort = 400

	UNION ALL
	SELECT	T.Customer_No			
			, T.Customer_Name		
			, T.WO_No				
			, T.Service_Start_Date
			, T.Service_End_Date	
			, T.Test_Days			
			, T.WOL_No			
			, T.Audio_Test_Type	
			, T.No_Scheduled		
			, T.Contract_No		
			, 620 AS Product_Sort		
			, 'Cushion' AS Product_No		
			, T.PersonFlow
			, FLOOR((T.DataValues * T1.DataValues) - T.No_Scheduled) AS DataValues
	FROM #TBL_FINAL T
		INNER JOIN #TBL_FINAL T1 ON T1.WO_No = T.WO_No
							AND T1.PersonFlow = T.PersonFlow
							AND T1.Product_Sort = 600
	WHERE T.Product_Sort = 400

	UNION ALL
	-- Half Days
	SELECT	T.Customer_No			
			, T.Customer_Name		
			, T.WO_No				
			, T.Service_Start_Date
			, T.Service_End_Date	
			, T.Test_Days			
			, T.WOL_No			
			, T.Audio_Test_Type	
			, T.No_Scheduled		
			, T.Contract_No		
			, 650 AS Product_Sort		
			, 'Half Day' AS Product_No		
			, T.PersonFlow
			, CEILING(T.DataValues * CASE WHEN T1.DataValues - FLOOR(T1.DataValues) > 0 THEN T1.DataValues - FLOOR(T1.DataValues) ELSE 0 END) AS DataValues
	FROM #TBL_FINAL T
		INNER JOIN #TBL_FINAL T1 ON T1.WO_No = T.WO_No
							AND T1.PersonFlow = T.PersonFlow
							AND T1.Product_Sort = 600
	WHERE T.Product_Sort = 75

	UNION ALL
	-- Full Days
	SELECT	T.Customer_No			
			, T.Customer_Name		
			, T.WO_No				
			, T.Service_Start_Date
			, T.Service_End_Date	
			, T.Test_Days			
			, T.WOL_No			
			, T.Audio_Test_Type	
			, T.No_Scheduled		
			, T.Contract_No		
			, 675 AS Product_Sort		
			, 'Full Day' AS Product_No		
			, T.PersonFlow
			, CEILING(T.DataValues * FLOOR(T1.DataValues)) AS DataValues
	FROM #TBL_FINAL T
		INNER JOIN #TBL_FINAL T1 ON T1.WO_No = T.WO_No
							AND T1.PersonFlow = T.PersonFlow
							AND T1.Product_Sort = 600
	WHERE T.Product_Sort = 100

--=================================
	UNION ALL
	-- OT Rate
	SELECT	T.Customer_No			
			, T.Customer_Name		
			, T.WO_No				
			, T.Service_Start_Date
			, T.Service_End_Date	
			, T.Test_Days			
			, T.WOL_No			
			, T.Audio_Test_Type	
			, T.No_Scheduled		
			, T.Contract_No		
			, 680 AS Product_Sort		
			, 'OT Rate (' + CONVERT(VARCHAR(1), @PARM_OT_HRS) + ' Hr Per Day)' AS Product_No		
			, T.PersonFlow
			, CEILING(T.DataValues * (T1.DataValues * @PARM_OT_HRS)) AS DataValues
	FROM #TBL_FINAL T
		INNER JOIN #TBL_FINAL T1 ON T1.WO_No = T.WO_No
							AND T1.PersonFlow = T.PersonFlow
							AND T1.Product_Sort = 600
	WHERE T.Product_Sort = 150
--=================================

	UNION ALL
	-- Half Day
	SELECT	Customer_No			
			, Customer_Name		
			, WO_No				
			, Service_Start_Date
			, Service_End_Date	
			, Test_Days			
			, WOL_No			
			, Audio_Test_Type	
			, No_Scheduled		
			, Contract_No		
			, 1000 AS Product_Sort		
			, 'Total Cost' AS Product_No		
			, PersonFlow
			, SUM(DataValues) AS DataValues
	FROM
	(
		SELECT	T.Customer_No			
				, T.Customer_Name		
				, T.WO_No				
				, T.Service_Start_Date
				, T.Service_End_Date	
				, T.Test_Days			
				, T.WOL_No			
				, T.Audio_Test_Type	
				, T.No_Scheduled		
				, T.Contract_No		
				, T.PersonFlow
				, CEILING(T.DataValues * CASE WHEN T1.DataValues - FLOOR(T1.DataValues) > 0 THEN T1.DataValues - FLOOR(T1.DataValues) ELSE 0 END) AS DataValues
		FROM #TBL_FINAL T
			INNER JOIN #TBL_FINAL T1 ON T1.WO_No = T.WO_No
								AND T1.PersonFlow = T.PersonFlow
								AND T1.Product_Sort = 600
		WHERE T.Product_Sort = 75

		UNION ALL
		-- Full Day
		SELECT	T.Customer_No			
				, T.Customer_Name		
				, T.WO_No				
				, T.Service_Start_Date
				, T.Service_End_Date	
				, T.Test_Days			
				, T.WOL_No			
				, T.Audio_Test_Type	
				, T.No_Scheduled		
				, T.Contract_No		
				, T.PersonFlow
				, CEILING(T.DataValues * FLOOR(T1.DataValues)) AS DataValues
		FROM #TBL_FINAL T
			INNER JOIN #TBL_FINAL T1 ON T1.WO_No = T.WO_No
								AND T1.PersonFlow = T.PersonFlow
								AND T1.Product_Sort = 600
		WHERE T.Product_Sort = 100

		UNION ALL
		-- SS&F Surcharge
		SELECT	T.Customer_No			
				, T.Customer_Name		
				, T.WO_No				
				, T.Service_Start_Date
				, T.Service_End_Date	
				, T.Test_Days			
				, T.WOL_No			
				, T.Audio_Test_Type	
				, T.No_Scheduled		
				, T.Contract_No		
				, T.PersonFlow
				, T.DataValues AS DataValues
		FROM #TBL_FINAL T
		WHERE T.Product_Sort = 700
	) X
	GROUP BY Customer_No			
			, Customer_Name		
			, WO_No				
			, Service_Start_Date
			, Service_End_Date	
			, Test_Days			
			, WOL_No			
			, Audio_Test_Type	
			, No_Scheduled		
			, Contract_No		
			, PersonFlow

SELECT *
		, CASE	WHEN Product_Sort IN (75, 100, 150, 200, 650, 675, 680, 700, 1000) THEN '''$''#,0;(''$''#,0)' 
				WHEN Product_Sort = 600 THEN  '#,0.0;(#,0.0)'
				ELSE '#,0;(#,0)' END AS Number_Format
FROM #TBL_FINAL
ORDER BY PersonFlow
		, Product_Sort
