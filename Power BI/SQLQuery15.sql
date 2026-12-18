SELECT DISTINCT D.WeekOf
		, B.Date_Received_DCP
		, B.WO_No
		, E.CurrentBaseStateID
		, WOH.service_type AS Service_Type
		, CASE WHEN WOH.service_type IN ('AUDIO', 'COVID', 'NESS','DATASVCS','PROSVCS','OTHER') 
					THEN MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON') 
					ELSE MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) END AS RPR_Revenue
FROM DataPipe_PROD.dbo.BATCH B
	INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = B.WO_No COLLATE Latin1_General_100_CI_AS
	INNER JOIN dbo.Tableau_DimDate D ON D.FullDate = B.Date_Received_DCP
	INNER JOIN
		(
			SELECT	WO_No
					, MAX(Date_Received_DCP) AS MAX_Date_Received_DCP
			FROM DataPipe_PROD.dbo.BATCH
			GROUP BY WO_No
		) M ON M.WO_No = B.WO_No
			AND M.MAX_Date_Received_DCP = B.Date_Received_DCP
	LEFT OUTER JOIN DataPipe_PROD.dbo.EXMFLW_Entities E ON E.Batch_ID = B.BATCH_ID
														--Routed to DCP Mail Coordinator, Pending Mailing (Mailroom)
														--Mailing Started (Mailroom), Mailing Date Entered (Mailroom)
														--Shipment Preparation Complete, , Pending Shipment to Client, Completed
														AND E.CurrentBaseStateID IN (18, 28, 80, 29, 30, 31, 33)

	LEFT OUTER JOIN
		(
			SELECT	[Work Order No_] AS WO_No
					, SUM(dbo.uf_NAV_WOL_BestLineItemTotal([Work Order No_], [Line No_]) * Price) AS Total
			FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] AS WOL
			WHERE [Billing Option] = 'BILLABLE'
		) RPR ON RPR.WO_No = B.WO_No
												
WHERE YEAR(B.Date_Received_DCP) >= 2020

--SELECT *
--FROM DataPipe_PROD.dbo.EXMFLW_BaseStates
--ORDER BY State_Comparison_Weight