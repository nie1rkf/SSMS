SELECT WO_Status
		, Description
		, CONVERT(INT, ROUND(SUM(Revenue), 0)) AS Revenue
FROM
(
	SELECT	WO_No
			, WO_Status
			, Description
			, Price * WOL_BestLineItemTotal AS Revenue
	FROM
	(
		SELECT	WOH.No_ AS WO_No
				, S.WO_Status
				, WOL.Type
				, WOL.No_
				--, WOL.Description
				, CASE WOL.No_
					WHEN '00200' THEN 'AudioTest:CustSubmitData'
					WHEN '5030' THEN 'Service: Historical Data Keyed'
					WHEN '4100' THEN 'Mailing Fee'
					WHEN '2410' THEN 'X-Ray:Chest (PA) with "B" Read'
					ELSE WOL.Description END AS Description
				, COALESCE(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
									CASE	WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
										ELSE CASE WHEN WOL.[Billing Option] = 'BILLABLE' THEN 
												CASE WHEN WOL.[No_ Invoiced] > 0 THEN WOL.[No_ Invoiced] 
													ELSE WOL.[No_ Completed] END END END
								, CASE	WHEN (WOL.[No_ Completed] > 0) THEN WOL.[No_ Completed]
										WHEN (WOL.[No_ Invoiced] > 0) THEN WOL.[No_ Invoiced]
										WHEN (WOL.invoice_ready > 0) THEN WOL.invoice_ready
										WHEN (WOL.[No_ Serviced] > 0) THEN WOL.[No_ Serviced]
										WHEN (WOL.[No_ Scheduled] > 0) THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END) AS WOL_BestLineItemTotal									
				, WOL.Price
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		WHERE WOH.[Service Start Date] BETWEEN '11/26/2023' AND '12/31/2023'
			AND WOH.service_type = 'DATASVCS'
	) X
	WHERE Price * WOL_BestLineItemTotal > 0
) T
GROUP BY WO_Status
		, Description
--HAVING CONVERT(INT, ROUND(SUM(Revenue), 0))  > 0
--ORDER BY CASE WOL.No_
--			WHEN '00200' THEN 'AudioTest:CustSubmitData'
--			WHEN '5030' THEN 'Service: Historical Data Keyed'
--			WHEN '2410' THEN 'X-Ray:Chest (PA) with "B" Read'
--			ELSE WOL.Description END
--		, WO_Status