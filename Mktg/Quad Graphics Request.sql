
DECLARE @PARM_CLIENTID		VARCHAR(12)
DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME
DECLARE @PARM_Service_Type	VARCHAR(20)

SET @PARM_CLIENTID		= '110630'
SET @PARM_START			= '1/1/2015'
SET @PARM_STOP			= '12/31/2015'
SET @PARM_Service_Type	= 'ALL'

	SELECT	TYear
			, Customer_No
			, Customer_Name
			, Service_City
			, Service_State
			, WO_No
			, Service_Type
			, Truck_Size
			, MIS_Reports.dbo.uf_NAV_WOL_TotalDayRates(WO_No) AS UNIT_Days
			, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WO_No, 1, 0) AS Invoice_Amt
			, COALESCE(OT_Charge, 0) AS OT_Charge
	FROM
	(
		SELECT	DISTINCT YEAR(S.Service_Date) AS TYear
				, WOH.[Customer No_]	AS Customer_No
				, CO.Name				AS [Customer_Name]
				, WOH.[Service City]	AS Service_City
				, WOH.[Service State]	AS Service_State
				, WOH.No_				as WO_No
				, T.Service_Type		AS Service_Type
				, WOL_TRK.Truck_Size	AS Truck_Size
				, WOL_OT.OT_Charge		AS OT_Charge
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			LEFT OUTER JOIN 
				(
					SELECT	WO_No
							, Truck_Size
					FROM
					(
						SELECT	[Work Order No_] AS WO_No
							, CASE WHEN Type = 'CHARGE' AND CHARINDEX('8M', No_) > 0 then '8M'
								WHEN Type = 'CHARGE' AND CHARINDEX('4M', No_) > 0 THEN '4M' END AS Truck_Size
						FROM dbo.[Examinetics$Work Order Line]
					) A
					WHERE Truck_Size IS NOT NULL
				) WOL_TRK ON WOL_TRK.WO_No = WOH.[No_]

			LEFT OUTER JOIN 
				(
					SELECT	WO_No
							, SUM(OT_Charge) AS OT_Charge
					FROM
					(
						SELECT	[Work Order No_] AS WO_No
								, CONVERT(DEC(10,2), CASE WHEN Type = 'CHARGE' AND No_ = 'OT RATE' THEN Amount ELSE 0 END) AS OT_Charge
						FROM dbo.[Examinetics$Work Order Line]
					) A
					GROUP BY WO_No
					HAVING SUM(OT_Charge) > 0
				) WOL_OT ON WOL_OT.WO_No = WOH.[No_]

			INNER JOIN dbo.[Examinetics$Contact] CO ON CO.No_= WOH.[Customer No_]
			INNER JOIN
				(
					SELECT	DISTINCT WOH1.No_ AS WO_No
							, CASE	WHEN WOH1.service_type = 'AUDIO'	-- AUDIO Only
											AND WOL1.TEST_TYPE = 'HEARING' THEN 'AUDIO'
									WHEN WOH1.service_type = 'AUDIO' 	-- RESPFIT Only
											AND WOL1.TEST_TYPE = 'RESPFIT'  THEN 'RESPFIT'
									WHEN WOH1.service_type = 'DATASVCS'	THEN 'DATASVCS'
									WHEN WOH1.service_type = 'MMP'		THEN 'MMP'		
									WHEN WOH1.service_type = 'NESS'		THEN 'NESS'	
									WHEN WOH1.service_type = 'OTHER'	THEN 'OTHER'
									WHEN WOH1.service_type = 'PROSVCS'	THEN 'PROSVCS' END AS Service_Type
					FROM dbo.[Examinetics$Work Order Header] WOH1
							LEFT OUTER JOIN 
								(
									SELECT WO_No
											, TEST_TYPE
									FROM
									(
										SELECT	W.[Work Order No_] AS WO_No
												, T.dp_table		AS TEST_TYPE
										FROM EXAM_PROD.dbo.[Examinetics$Work Order Line] W
											INNER JOIN EXAM_PROD.dbo.Examinetics$panel P ON P.panel_no = W.No_
											INNER JOIN EXAM_PROD.dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
											INNER JOIN EXAM_PROD.dbo.Examinetics$test T ON T.test_no = PL.test_no
										WHERE W.[Billing Option] <> 'CANCELLED'
											AND TYPE = 'PANEL'
											AND T.dp_table IN ('HEARING', 'RESPFIT')

										UNION ALL
										SELECT	W.[Work Order No_] AS WO_No
												, T.dp_table		AS TEST_TYPE
										FROM EXAM_PROD.dbo.[Examinetics$Work Order Line] W
											INNER JOIN EXAM_PROD.dbo.Examinetics$test T ON T.test_no = W.No_
										WHERE W.[Billing Option] <> 'CANCELLED'
											AND TYPE = 'TEST'
											AND T.dp_table IN ('HEARING', 'RESPFIT')
								) A
							) WOL1 ON WOL1.WO_No = WOH1.No_
					) T ON T.WO_No = WOH.NO_
		WHERE CO.[Company No_] = @PARM_CLIENTID
			AND S.WO_Status NOT IN ('LOST', 'CANCELLED')
			AND YEAR(S.Service_Date) BETWEEN 2013 AND 2015
	) T1
--WHERE (T1.Service_Type = 'AUDIO' )
	--AND (T1.Truck_Size IS NOT NULL OR T1.OT_RATE > 0))
--GROUP BY TYear
--		, Customer_No
--		, Customer_Name
--		, Service_City
--		, Service_State
--		, WO_No
--		, Service_Type
--		, Truck_Size

ORDER BY TYear
		, Customer_Name
		, WO_No