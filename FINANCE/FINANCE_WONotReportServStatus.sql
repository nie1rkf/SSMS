
DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME
DECLARE @PARM_Service_Type	VARCHAR(20)
DECLARE @PARM_Cancelled		INT
DECLARE @PARM_Invoiced		INT
DECLARE @PARM_Invoiced_Ready INT

SET @PARM_START = '1/1/2018'
SET @PARM_STOP = '12/18/2018'
SET @PARM_Service_Type = 'AUDIO'
SET @PARM_Cancelled = 1 -- 0=Include; 1=Exclude; 2=CANCELLED Only
SET @PARM_Invoiced_Ready = 0
SET @PARM_Invoiced = 0


SELECT *
FROM
(
	SELECT	2 AS Sort
			, WO_No
			, Customer_No
			, Customer_Name
			, Service_type
			, WO_Status
			, AE
			, Invoice_Ready
			, Invoiced
			, CASE WHEN Serviced = 0 THEN NULL ELSE date_serviced END AS date_serviced
			, Service_Start_Date
			, Service_End_Date
			, CONVERT(DEC(10,2), RPR_revenue) AS RPR_Revenue
			, CONVERT(DEC(10,2), Invoiced_RPR_revenue) AS Invoiced_RPR_Revenue
			, CONVERT(DEC(10,2), RPR_revenue - Invoiced_RPR_revenue) AS Total_NotInvoiced_RPR_Revenue
			, CONVERT(DEC(10,2), (RPR_revenue - RPR_Clearance_Revenue) - (Invoiced_RPR_revenue - Invoiced_RPR_Clearance_Revenue)) AS NonClearance_NotInvoiced_RPR_Revenue
			, CONVERT(DEC(10,2), RPR_Clearance_Revenue - Invoiced_RPR_Clearance_Revenue) AS Clearance_NotInvoiced_RPR_Revenue
			, CASE	WHEN @PARM_Invoiced = 1 THEN CONVERT(DEC(10,2), Invoiced_RPR_revenue)
					WHEN @PARM_Invoiced = 0 THEN CONVERT(DEC(10,2), RPR_revenue - Invoiced_RPR_revenue)
					ELSE CONVERT(DEC(10,2), RPR_revenue) END AS Report_RPR_revenue
			, CASE WHEN AGING <= 0 THEN 0 ELSE AGING END AS AGING
			, BATCH_CT
			, RECEIVED_CT
			, Date_Received_DCP
			, CASE	WHEN Service_type = 'DATASVCS' OR Service_type = 'PROSVCS' THEN 'N/A'
					WHEN BATCH_CT = 0 OR RECEIVED_CT = 0 THEN 'Not Received'
					WHEN BATCH_CT <> RECEIVED_CT THEN 'Partial (' + CONVERT(VARCHAR(5), RECEIVED_CT) + ' of ' + CONVERT(VARCHAR(5), BATCH_CT) + ')'
					WHEN BATCH_CT = RECEIVED_CT AND BATCH_CT > 0 THEN 'Received' END AS DATAPACK_STATUS
			, OHS_Name
			, UNIT_No
	FROM 
	(
		SELECT	WOH.[No_] AS WO_No
				, WOH.[customer no_]	AS Customer_No
				, WOH.[customer name]	AS Customer_Name
				, CASE WHEN COALESCE(WRE.Test_No, 0) > 0 THEN 'AUDIO' ELSE WOH.service_type END	AS Service_Type
				, S.WO_Status			AS WO_Status
				, WOH.[account administrator] AS AE
				, WOL.Invoice_Ready
				, WOH.invoiced
				, WOH.Serviced
				, WOH.date_serviced
				, S.Service_Start_Date
				, S.Service_End_Date
				, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.[No_], 'OPEN', NULL, 'ALL') AS RPR_Revenue 
				, COALESCE(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'CLEAR'), 0) AS RPR_Clearance_Revenue
				, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.[No_], 'OPEN', 'INVOICEONLY', 'ALL') AS Invoiced_RPR_Revenue
				, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.[No_], 'OPEN', 'INVOICEONLY', 'CLEAR') AS Invoiced_RPR_Clearance_Revenue
				, DATEDIFF(d, S.Service_Date, GETDATE()) AS AGING
				, COALESCE(B.BATCH_CT, 0) AS BATCH_CT
				, COALESCE(B.RECEIVED_CT, 0) AS RECEIVED_CT
				, B.Date_Received_DCP
				, OHS.OHS_Name
				, REPLACE(RSE.UNIT_No, 'UN', '') AS UNIT_No
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN 
				(	
					SELECT	[Work Order No_] AS WO_No
							, CASE	WHEN (SUM(CASE WHEN Amount > 0 THEN 1 ELSE 0 END) > SUM(CASE WHEN Amount > 0 AND CASE WHEN 'MMP' IN (@PARM_Service_Type) THEN [No_ Completed] ELSE invoice_ready END > 0 THEN 1 ELSE 0 END))
									  OR (SUM(CASE WHEN Amount > 0 THEN 1 ELSE 0 END) = 0 AND SUM(CASE WHEN Amount > 0 AND CASE WHEN 'MMP' IN (@PARM_Service_Type) THEN [No_ Completed] ELSE invoice_ready END > 0 THEN 1 ELSE 0 END) = 0) 
									THEN 0 ELSE 1 END AS Invoice_Ready
					FROM dbo.[Examinetics$Work Order Line]
					WHERE [Billing Option] = 'BILLABLE'
					GROUP BY [Work Order No_]
				) WOL ON WOL.WO_No = WOH.No_
			LEFT OUTER JOIN 
				(	
					SELECT	[Work Order No_] AS WO_No
							, COUNT(No_) AS Test_No
					FROM dbo.[Examinetics$Work Order Line]
					WHERE No_ BETWEEN '5070' AND '5076'
					GROUP BY [Work Order No_] 
				) WRE ON WRE.WO_No = WOH.No_
			LEFT OUTER JOIN
				(
					SELECT DISTINCT [Work Order No_] AS WO_No
							,  No_ AS UNIT_No
					FROM dbo.[Examinetics$Resource Schedule Entry]
					WHERE Type = 2
				) RSE ON RSE.WO_No = WOH.No_
			LEFT OUTER JOIN
				(
					SELECT	[Work Order No_] AS WO_No
							, MIN(Description) AS OHS_Name
					FROM dbo.[Examinetics$Resource Schedule Entry]
					WHERE Type = 1
					GROUP BY [Work Order No_]
				) OHS ON OHS.WO_No = WOH.No_
			LEFT OUTER JOIN 
				(
					SELECT	WO_No
							, MAX(Date_Received_DCP) AS Date_Received_DCP
							, COUNT(BATCH_ID) AS BATCH_CT
							, SUM(RECEIVED_CT) AS RECEIVED_CT
					FROM
					(
						SELECT	WO_No
								, Date_Received_DCP
								, BATCH_ID
								, CASE WHEN Date_Received_DCP IS NOT NULL THEN 1 ELSE 0 END AS RECEIVED_CT
						FROM DataPipe_PROD.dbo.BATCH 
					) A
					GROUP BY WO_No
				) B ON B.WO_No = WOH.No_ COLLATE SQL_Latin1_General_CP1_CI_AS
		WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
			-- S.WO_Status = 'CANCELLED' - 0=Include; 1=Exclude; 2=CANCELLED Only
			AND ((S.WO_Status NOT IN ('OPEN', 'LOST', 'CLOSED') AND @PARM_Cancelled = 0)
				OR (S.WO_Status NOT IN ('OPEN', 'LOST', 'CLOSED', 'CANCELLED') AND @PARM_Cancelled = 1)
				OR (S.WO_Status = 'CANCELLED' AND @PARM_Cancelled = 2))
			AND WOH.[Service_type] In (@PARM_Service_Type)
		) A
	WHERE (Invoice_Ready = @PARM_Invoiced_Ready OR @PARM_Invoiced_Ready IS NULL)
		AND (Invoiced = @PARM_Invoiced OR @PARM_Invoiced IS NULL)
		AND RPR_Revenue > 0

	UNION ALL
	SELECT	1 AS Sort
			, WO_No
			, Customer_No
			, Customer_Name
			, Service_type
			, WO_Status
			, AE
			, Invoice_Ready
			, Invoiced
			, CASE WHEN Serviced = 0 THEN NULL ELSE date_serviced END AS date_serviced
			, Service_Start_Date
			, Service_End_Date
			, CONVERT(DEC(10,2), RPR_revenue) AS RPR_Revenue
			, CONVERT(DEC(10,2), Invoiced_RPR_revenue) AS Invoiced_RPR_Revenue
			, CONVERT(DEC(10,2), RPR_revenue - Invoiced_RPR_revenue) AS Total_NotInvoiced_RPR_Revenue
			, CONVERT(DEC(10,2), (RPR_revenue - RPR_Clearance_Revenue) - (Invoiced_RPR_revenue - Invoiced_RPR_Clearance_Revenue)) AS NonClearance_NotInvoiced_RPR_Revenue
			, CONVERT(DEC(10,2), RPR_Clearance_Revenue - Invoiced_RPR_Clearance_Revenue) AS Clearance_NotInvoiced_RPR_Revenue
			, CASE	WHEN @PARM_Invoiced = 1 THEN CONVERT(DEC(10,2), Invoiced_RPR_revenue)
					WHEN @PARM_Invoiced = 0 THEN CONVERT(DEC(10,2), RPR_revenue - Invoiced_RPR_revenue)
					ELSE CONVERT(DEC(10,2), RPR_revenue) END AS Report_RPR_revenue
			, CASE WHEN AGING <= 0 THEN 0 ELSE AGING END AS AGING
			, BATCH_CT
			, RECEIVED_CT
			, Date_Received_DCP
			, CASE	WHEN Service_type = 'DATASVCS' OR Service_type = 'PROSVCS' THEN 'N/A'
					WHEN BATCH_CT = 0 OR RECEIVED_CT = 0 THEN 'Not Received'
					WHEN BATCH_CT <> RECEIVED_CT THEN 'Partial (' + CONVERT(VARCHAR(5), RECEIVED_CT) + ' of ' + CONVERT(VARCHAR(5), BATCH_CT) + ')'
					WHEN BATCH_CT = RECEIVED_CT AND BATCH_CT > 0 THEN 'Received' END AS DATAPACK_STATUS
			, OHS_Name
			, UNIT_No
	FROM 
	(
		SELECT	WOH.[No_] AS WO_No
				, WOH.[customer no_]	AS Customer_No
				, WOH.[customer name]	AS Customer_Name
				, CASE WHEN COALESCE(WRE.Test_No, 0) > 0 THEN 'AUDIO' ELSE WOH.service_type END	AS Service_Type
				, S.WO_Status			AS WO_Status
				, WOH.[account administrator] AS AE
				, WOL.Invoice_Ready
				, WOH.invoiced
				, WOH.Serviced
				, WOH.date_serviced
				, S.Service_Start_Date
				, S.Service_End_Date
				, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.[No_], 'OPEN', NULL, 'ALL') AS RPR_Revenue 
				, COALESCE(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'CLEAR'), 0) AS RPR_Clearance_Revenue
				, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.[No_], 'OPEN', 'INVOICEONLY', 'ALL') AS Invoiced_RPR_Revenue
				, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.[No_], 'OPEN', 'INVOICEONLY', 'CLEAR') AS Invoiced_RPR_Clearance_Revenue
				, DATEDIFF(d, S.Service_Date, GETDATE()) AS AGING
				, COALESCE(B.BATCH_CT, 0) AS BATCH_CT
				, COALESCE(B.RECEIVED_CT, 0) AS RECEIVED_CT
				, B.Date_Received_DCP
				, OHS.OHS_Name
				, REPLACE(RSE.UNIT_No, 'UN', '') AS UNIT_No
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN 
				(	
					SELECT	[Work Order No_] AS WO_No
							, CASE	WHEN (SUM(CASE WHEN Amount > 0 THEN 1 ELSE 0 END) > SUM(CASE WHEN Amount > 0 AND CASE WHEN 'MMP' IN (@PARM_Service_Type) THEN [No_ Completed] ELSE invoice_ready END > 0 THEN 1 ELSE 0 END))
									  OR (SUM(CASE WHEN Amount > 0 THEN 1 ELSE 0 END) = 0 AND SUM(CASE WHEN Amount > 0 AND CASE WHEN 'MMP' IN (@PARM_Service_Type) THEN [No_ Completed] ELSE invoice_ready END > 0 THEN 1 ELSE 0 END) = 0) 
									THEN 0 ELSE 1 END AS Invoice_Ready
					FROM dbo.[Examinetics$Work Order Line]
					WHERE [Billing Option] = 'BILLABLE'
					GROUP BY [Work Order No_]
				) WOL ON WOL.WO_No = WOH.No_
			LEFT OUTER JOIN 
				(	
					SELECT	[Work Order No_] AS WO_No
							, COUNT(No_) AS Test_No
					FROM dbo.[Examinetics$Work Order Line]
					WHERE No_ BETWEEN '5070' AND '5076'
					GROUP BY [Work Order No_] 
				) WRE ON WRE.WO_No = WOH.No_
			LEFT OUTER JOIN
				(
					SELECT DISTINCT [Work Order No_] AS WO_No
							,  No_ AS UNIT_No
					FROM dbo.[Examinetics$Resource Schedule Entry]
					WHERE Type = 2
				) RSE ON RSE.WO_No = WOH.No_
			LEFT OUTER JOIN
				(
					SELECT	[Work Order No_] AS WO_No
							, MIN(Description) AS OHS_Name
					FROM dbo.[Examinetics$Resource Schedule Entry]
					WHERE Type = 1
					GROUP BY [Work Order No_]
				) OHS ON OHS.WO_No = WOH.No_
			LEFT OUTER JOIN 
				(
					SELECT	WO_No
							, MAX(Date_Received_DCP) AS Date_Received_DCP
							, COUNT(BATCH_ID) AS BATCH_CT
							, SUM(RECEIVED_CT) AS RECEIVED_CT
					FROM
					(
						SELECT	WO_No
								, Date_Received_DCP
								, BATCH_ID
								, CASE WHEN Date_Received_DCP IS NOT NULL THEN 1 ELSE 0 END AS RECEIVED_CT
						FROM DataPipe_PROD.dbo.BATCH 
					) A
					GROUP BY WO_No
				) B ON B.WO_No = WOH.No_ COLLATE SQL_Latin1_General_CP1_CI_AS
		WHERE S.Service_Date BETWEEN '10/1/2017' AND @PARM_STOP
			AND S.WO_Status IN ('CLOSED')
			AND WOH.[Service_type] IN (@PARM_Service_Type)
		) A
	WHERE A.RPR_revenue - A.Invoiced_RPR_revenue > 0
) X
ORDER BY Sort
	, Aging DESC