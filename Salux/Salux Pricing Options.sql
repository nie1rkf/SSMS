DECLARE @PARM_WO	VARCHAR(20)
DECLARE @PCT_INC	DEC(10,2)

SET @PARM_WO	= '632668'
SET @PARM_WO	= '675518'
SET @PCT_INC	= .03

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
	, FlowRate				INT
	, FlowPerHour			INT
	, FlowPerDay			INT
	, Testing_Hours			INT
	, Testing_Days			DEC(10,1)
	, Price					INT
	, PriceIndividual		DEC(10,1)
	, WO_RTD				VARCHAR(20)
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
				--WHEN 'HDAY- 4M / 1 OHS'	THEN 75
				WHEN 'DAY- 4M / 1 OHS'	THEN 100
				WHEN 'DAY- 4SALUX / CONF'	THEN 110
				WHEN 'DAY- 6SALUX / CONF'	THEN 110
				WHEN 'DAY- 8SALUX / CONF'	THEN 110
				WHEN 'OT RATE'			THEN 150
				WHEN 'SAFETY SANI FUEL' THEN 200 
				WHEN 'SURCHARGE ROUTED' THEN 250 END AS Product_Sort
			, CASE P.product_no
				--WHEN 'HDAY- 4M / 1 OHS'	THEN 'Half Daily Rate'
				WHEN 'DAY- 4M / 1 OHS'	THEN 'Daily Rate'
				WHEN 'DAY- 4SALUX / CONF'	THEN 'SALUX Conf 4 Daily Rate'
				WHEN 'DAY- 6SALUX / CONF'	THEN 'SALUX Conf 6 Daily Rate'
				WHEN 'DAY- 8SALUX / CONF'	THEN 'SALUX Conf 8 Daily Rate'
				WHEN 'OT RATE'			THEN 'OT / Hr'
				WHEN 'SAFETY SANI FUEL' THEN 'SSF / Day'
				WHEN 'SURCHARGE ROUTED' THEN 'RTD' END AS Product_No
			, CASE WHEN P.product_no IN ('OT RATE', 'SAFETY SANI FUEL', 'SURCHARGE ROUTED') THEN 4 ELSE FR.PersonFlow END AS PersonFlow
			, CASE WHEN P.product_no IN ('OT RATE', 'SAFETY SANI FUEL', 'SURCHARGE ROUTED') THEN 0 ELSE FR.FlowRate END AS FlowRate
			, CASE WHEN P.product_no IN ('OT RATE', 'SAFETY SANI FUEL', 'SURCHARGE ROUTED') THEN 0 ELSE FR.PersonFlowPerHour END AS FlowPerHour
			, CASE WHEN P.product_no IN ('OT RATE', 'SAFETY SANI FUEL', 'SURCHARGE ROUTED') THEN 0 ELSE FR.PersonFlowPer8Day END AS FlowPerDay
			, CASE WHEN P.product_no IN ('OT RATE', 'SAFETY SANI FUEL', 'SURCHARGE ROUTED') THEN 0 
					ELSE CONVERT(INT, CEILING(ROUND(((((WOL.[No_ Scheduled] * 1.0) / FR.PersonFlow) * FR.FlowRate) / 60), 1))) END AS Testing_Hours
			, CASE WHEN P.product_no IN ('OT RATE', 'SAFETY SANI FUEL', 'SURCHARGE ROUTED') THEN 0 
					ELSE CONVERT(INT, CEILING(ROUND((((((WOL.[No_ Scheduled] * 1.0) / FR.PersonFlow) * FR.FlowRate) / 60) / 8), 1))) END AS Testing_Days
			, CONVERT(INT, P.price) AS Price
			, CASE WHEN P.product_no IN (/*'HDAY- 4M / 1 OHS',*/ 'DAY- 4M / 1 OHS', 'DAY- 4SALUX / CONF', 'DAY- 6SALUX / CONF', 'DAY- 8SALUX / CONF') THEN ROUND(P.price / FR.PersonFlowPer8Day, 1) ELSE 0 END AS PriceIndividual
			, RTD.[Work Order No_] AS WO_RTD
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
															AND WOL.Type = 'PANEL'
															AND CHARINDEX('Audio', WOL.Description) > 0
		LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] RTD ON RTD.[Work Order No_] = WOH.No_
															AND RTD.Type = 'CHARGE'
															AND RTD.No_ = 'SURCHARGE ROUTED'
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contract CTR 
				INNER JOIN EXM_NAVISION.dbo.Examinetics$Pricing P ON P.contract_no = CTR.contract_no
															AND P.type = 'CHARGE'
															AND P.product_no in (/*'HDAY- 4M / 1 OHS',*/ 'DAY- 4M / 1 OHS', 'OT RATE', 'SAFETY SANI FUEL', 'SURCHARGE ROUTED'
																				, 'DAY- 4SALUX / CONF', 'DAY- 6SALUX / CONF', 'DAY- 8SALUX / CONF')
			ON CTR.contract_no = MIS_Reports.dbo.uf_NAV_Contract_ForDate(WOH.[Customer No_], WOH.[Service Start Date])
		INNER JOIN MIS_Reports.dbo.uv_NAV_Salux_FlowRates FR ON FR.Panel = WOL.No_ COLLATE Latin1_General_100_CI_AS
													AND ((FR.PersonFlow = 4 AND P.product_no = 'DAY- 4SALUX / CONF')
														OR (FR.PersonFlow = 6 AND P.product_no = 'DAY- 6SALUX / CONF')
														OR (FR.PersonFlow = 8 AND P.product_no = 'DAY- 8SALUX / CONF')
														OR FR.PersonFlow = 4 AND P.product_no NOT LIKE '%SALUX%')


	WHERE S.WO_Status NOT IN ('LOST', 'CANCELLED')
		AND WOH.No_ = @PARM_WO

--select * from #TBL_TEMP where Product_Sort in (110) ORDER BY PersonFlow
/*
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
			, FR.FlowRate
			, FR.PersonFlowPerHour AS FlowPerHour
			, FR.PersonFlowPer8Day	AS FlowPerDay
			, CONVERT(INT, CEILING(ROUND(((((T.No_Scheduled * 1.0) / FR.PersonFlow) * FR.FlowRate) / 60), 1))) AS Testing_Days
			, CONVERT(INT, CEILING(ROUND((((((T.No_Scheduled * 1.0) / FR.PersonFlow) * FR.FlowRate) / 60) / 8), 1))) AS Testing_Days
			, CONVERT(INT, ROUND(CEILING((T.PriceIndividual * (1 + @PCT_INC)) * FR.PersonFlowPer8Day) / 5, 0) * 5) AS Price
			, ROUND(T.PriceIndividual * (1 + @PCT_INC), 1) AS PriceIndividual
	FROM #TBL_TEMP T
		INNER JOIN MIS_Reports.dbo.uv_NAV_Salux_FlowRates FR ON FR.Panel = T.WOL_No COLLATE Latin1_General_100_CI_AS
														AND FR.PersonFlow = 6
	WHERE T.PersonFlow = 4
		AND T.Product_Sort IN (75, 100)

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
			, FR.FlowRate
			, FR.PersonFlowPerHour AS FlowPerHour
			, FR.PersonFlowPer8Day	AS FlowPerDay
			, CONVERT(INT, CEILING(ROUND(((((T.No_Scheduled * 1.0) / FR.PersonFlow) * FR.FlowRate) / 60), 1))) AS Testing_Days
			, CONVERT(INT, CEILING(ROUND((((((T.No_Scheduled * 1.0) / FR.PersonFlow) * FR.FlowRate) / 60) / 8), 1))) AS Testing_Days
			, CONVERT(INT, ROUND(CEILING((T.PriceIndividual * (1 + @PCT_INC)) * FR.PersonFlowPer8Day) / 5, 0) * 5) AS Price
			, ROUND(T.PriceIndividual * (1 + @PCT_INC), 1) AS PriceIndividual
	FROM #TBL_TEMP T
		INNER JOIN MIS_Reports.dbo.uv_NAV_Salux_FlowRates FR ON FR.Panel = T.WOL_No COLLATE Latin1_General_100_CI_AS
														AND FR.PersonFlow = 8
	WHERE T.PersonFlow = 6
		AND T.Product_Sort IN (75, 100)
*/

INSERT INTO #TBL_TEMP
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
			, 6 AS PersonFlow			
			, FlowRate				
			, FlowPerHour			
			, FlowPerDay
			, Testing_Hours
			, Testing_Days			
			, Price					
			, PriceIndividual
			, WO_RTD
	FROM #TBL_TEMP
	WHERE PersonFlow = 4
		AND Product_Sort IN (150, 200, 250)
	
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
			, Product_Sort			
			, Product_No			
			, 8 AS PersonFlow			
			, FlowRate				
			, FlowPerHour			
			, FlowPerDay			
			, Testing_Hours
			, Testing_Days			
			, Price					
			, PriceIndividual		
			, WO_RTD
	FROM #TBL_TEMP
	WHERE PersonFlow = 4
		AND Product_Sort IN (150, 200, 250)

	--SELECT * FROM #TBL_TEMP ORDER BY Product_Sort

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
			, Price AS DataValues
	FROM #TBL_TEMP
	WHERE ((Product_No <> 'RTD' AND WO_RTD IS NULL)
		OR WO_RTD IS NOT NULL)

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
				--WHEN 'FlowPerHour'		THEN 350									
				WHEN 'FlowPerDay'		THEN 400									
				WHEN 'Testing_Hours'	THEN 500										
				WHEN 'Testing_Days'		THEN 600									
				WHEN 'SSF_Surcharge'	THEN 700										
				END AS Product_Sort
			, CASE Product_No
				WHEN 'FlowRate'			THEN 'Test Time/Group (Min)'
				--WHEN 'FlowPerHour'		THEN 'Participants / Hr'										
				WHEN 'FlowPerDay'		THEN 'Participants / Day'										
				WHEN 'Testing_Hours'	THEN 'Hours Required'
				WHEN 'Testing_Days'		THEN 'Days Required'
				WHEN 'SSF_Surcharge'	THEN 'SS&F Surcharge'										
				END AS Product_No
			, PersonFlow
			, DataValues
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
					, X.PersonFlow
					, CONVERT(DEC(10,1), X.FlowRate)	AS FlowRate
					--, CONVERT(DEC(10,1), X.FlowPerHour)	AS FlowPerHour
					, CONVERT(DEC(10,1), X.FlowPerDay)	AS FlowPerDay
					, CONVERT(DEC(10,1), X.Testing_Hours) AS Testing_Hours
					, CONVERT(DEC(10,1), X.Testing_Days) AS Testing_Days
			FROM #TBL_TEMP X
				INNER JOIN MIS_Reports.dbo.uv_NAV_Salux_FlowRates FR ON FR.Panel = X.WOL_No
			--WHERE X.Product_Sort IN (75, 100, 110)
			WHERE X.Product_Sort = 110

		) X1
	UNPIVOT
	(
		DataValues FOR Product_No IN 
				(FlowRate
				--, FlowPerHour
				, FlowPerDay
				, Testing_Hours
				, Testing_Days)		
	) X1

--SELECT * FROM #TBL_FINAL ORDER BY PersonFlow, Product_Sort --WHERE Product_Sort = 75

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
			, 'Max Participants Tested Total' AS Product_No		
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
			, 'Additional Appts Available Retesting/Delays' AS Product_No		
			, T.PersonFlow
			, (T.DataValues * T1.DataValues) - T.No_Scheduled AS DataValues
	FROM #TBL_FINAL T
		INNER JOIN #TBL_FINAL T1 ON T1.WO_No = T.WO_No
							AND T1.PersonFlow = T.PersonFlow
							AND T1.Product_Sort = 600
	WHERE T.Product_Sort = 400

/*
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
*/

	--======================================================================================================
	-- Salux Conference
	--======================================================================================================
	UNION ALL
	-- Salux Conf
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
			, 'Full Day Rate - Conf Room' AS Product_No		
			, T.PersonFlow
			, T.DataValues * FLOOR(T1.DataValues) AS DataValues
	FROM #TBL_FINAL T
		INNER JOIN #TBL_FINAL T1 ON T1.WO_No = T.WO_No
							AND T1.PersonFlow = T.PersonFlow
							AND T1.Product_Sort = 600
	WHERE T.Product_Sort = 110
	--======================================================================================================

	--======================================================================================================
	-- Surcharges
	--======================================================================================================
	UNION ALL
	-- OT / Hr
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
			, 685 AS Product_Sort		
			, 'Overtime' AS Product_No		
			, T.PersonFlow
			, T.DataValues * FLOOR(T1.DataValues) AS DataValues
	FROM #TBL_FINAL T
		INNER JOIN #TBL_FINAL T1 ON T1.WO_No = T.WO_No
							AND T1.PersonFlow = T.PersonFlow
							AND T1.Product_Sort = 600
	WHERE T.Product_Sort = 150

	UNION ALL
	-- SSF / Day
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
			, 690 AS Product_Sort		
			, 'Safety & Sanitation Surcharge' AS Product_No		
			, T.PersonFlow
			, T.DataValues * FLOOR(T1.DataValues) AS DataValues
	FROM #TBL_FINAL T
		INNER JOIN #TBL_FINAL T1 ON T1.WO_No = T.WO_No
							AND T1.PersonFlow = T.PersonFlow
							AND T1.Product_Sort = 600
	WHERE T.Product_Sort = 200

	UNION ALL
	-- RTD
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
			, 695 AS Product_Sort		
			, 'Routed Fee' AS Product_No		
			, T.PersonFlow
			, T.DataValues * FLOOR(T1.DataValues) AS DataValues
	FROM #TBL_FINAL T
		INNER JOIN #TBL_FINAL T1 ON T1.WO_No = T.WO_No
							AND T1.PersonFlow = T.PersonFlow
							AND T1.Product_Sort = 600
	WHERE T.Product_Sort = 250
	--======================================================================================================

	--======================================================================================================
	-- Totals
	--======================================================================================================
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
			, 1000 AS Product_Sort		
			, 'Full Days Total Cost' AS Product_No		
			, PersonFlow
			, SUM(DataValues) AS DataValues
	FROM
	(

/*
		-- Half Day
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
*/		-- Full Day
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
		WHERE T.Product_Sort IN (685, 690, 695)
			AND T.PersonFlow = 4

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
				, NULL AS DataValues
		FROM #TBL_FINAL T
		WHERE T.Product_Sort IN (685, 690, 695)
			AND T.PersonFlow in (6, 8)

/*
		-- Salux Conf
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
				, 'Full Days Total Cost' AS Product_No		
				, T.PersonFlow
				, T.DataValues * FLOOR(T1.DataValues) AS DataValues
		FROM #TBL_FINAL T
			INNER JOIN #TBL_FINAL T1 ON T1.WO_No = T.WO_No
								AND T1.PersonFlow = T.PersonFlow
								AND T1.Product_Sort = 600
		WHERE T.Product_Sort = 110
*/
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
			, 1100 AS Product_Sort		
			, 'Salux Total Cost' AS Product_No		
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
				, T.DataValues * FLOOR(T1.DataValues) AS DataValues
		FROM #TBL_FINAL T
			INNER JOIN #TBL_FINAL T1 ON T1.WO_No = T.WO_No
								AND T1.PersonFlow = T.PersonFlow
								AND T1.Product_Sort = 600
		WHERE T.Product_Sort = 110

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
		WHERE T.Product_Sort IN (685, 690, 695)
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
		, CASE	WHEN Product_Sort IN (75, 100, 150, 200, 250, 650, 675, 680, 685, 690, 695, 1000, 1100) THEN '''$''#,0;(''$''#,0)' 
				WHEN Product_Sort = 600 THEN  '#,0.0;(#,0.0)'
				ELSE '#,0;(#,0)' END AS Number_Format
FROM #TBL_FINAL
--where Product_Sort in (1000)
ORDER BY PersonFlow
		, Product_Sort

