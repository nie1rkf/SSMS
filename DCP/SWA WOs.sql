DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME

SET @PARM_START = '1/1/2018'
SET @PARM_STOP	= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))

SELECT	WO_No
		--, Company_No
		--, Company_Name
		, Customer_No AS Cust_No
		, Customer_Name
		--, Service_type
		--, WO_Status
		, AE
		--, Reported
		--, Invoice_Ready
		, CASE WHEN Invoiced = 1 THEN 'Y' ELSE 'N' END AS Invoiced
		--, CASE WHEN Serviced = 0 THEN NULL ELSE date_serviced END AS date_serviced
		, Service_Start_Date AS Start_Date
		, Service_End_Date	AS End_Date
		, CONVERT(DEC(10,2), RPR_revenue) AS Revenue
		--, CONVERT(DEC(10,2), Invoiced_RPR_revenue) AS Invoiced_RPR_Revenue
		--, CONVERT(DEC(10,2), RPR_revenue - Invoiced_RPR_revenue) AS Total_NotInvoiced_RPR_Revenue
		--, CONVERT(DEC(10,2), (RPR_revenue - RPR_Clearance_Revenue) - (Invoiced_RPR_revenue - Invoiced_RPR_Clearance_Revenue)) AS NonClearance_NotInvoiced_RPR_Revenue
		--, CONVERT(DEC(10,2), RPR_Clearance_Revenue - Invoiced_RPR_Clearance_Revenue) AS Clearance_NotInvoiced_RPR_Revenue
		--, CONVERT(DEC(10,2), RPR_revenue) AS Report_RPR_revenue
		, EMP_CT
		, CASE WHEN AGING <= 0 THEN 0 ELSE AGING END AS AGING
		, BATCH_CT
		, RECEIVED_CT
		, Date_Received_DCP AS Received_DCP
		, CASE	WHEN Service_type = 'DATASVCS' OR Service_type = 'PROSVCS' THEN 'N/A'
				WHEN BATCH_CT = 0 OR RECEIVED_CT = 0 THEN 'Not Received'
				WHEN BATCH_CT <> RECEIVED_CT THEN 'Partial (' + CONVERT(VARCHAR(5), RECEIVED_CT) + ' of ' + CONVERT(VARCHAR(5), BATCH_CT) + ')'
				WHEN BATCH_CT = RECEIVED_CT AND BATCH_CT > 0 THEN 'Received' END AS DATAPACK_STATUS
		, OHS_Name
		--, CASE WHEN AGING > 30 THEN 'YELLOW' ELSE 'WHITE' END AS BACKGROUND_COLOR
FROM 
(
	SELECT	WOH.[No_] AS WO_No
			, C.[Company No_]		AS Company_No
			, c.[Company Name]		AS Company_Name
			, WOH.[customer no_]	AS Customer_No
			, WOH.[customer name]	AS Customer_Name
			, CASE WHEN COALESCE(WRE.Test_No, 0) > 0 THEN 'AUDIO' ELSE WOH.service_type END	AS Service_Type
			, S.WO_Status			AS WO_Status
			, WOH.[account administrator] AS AE
			, WOH.Reported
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
			, DATEDIFF(DAY, S.Service_Date, GETDATE()) AS AGING
			, COALESCE(B.BATCH_CT, 0) AS BATCH_CT
			, COALESCE(B.RECEIVED_CT, 0) AS RECEIVED_CT
			, B.Date_Received_DCP
			, RSE.OHS_Name
			, B.TTL_Parts AS EMP_CT
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.Examinetics$Customer C ON C.No_ = WOH.[Customer No_]
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN 
			(	
				SELECT	A.[Work Order No_] AS WO_No
						--, CASE	WHEN (SUM(CASE WHEN A.Amount > 0 THEN 1 ELSE 0 END) > SUM(CASE WHEN A.Amount > 0 AND CASE WHEN B.[Service_type] = 'MMP' THEN A.[No_ Completed] ELSE A.invoice_ready END > 0 THEN 1 ELSE 0 END))
						--			  OR (SUM(CASE WHEN A.Amount > 0 THEN 1 ELSE 0 END) = 0 AND SUM(CASE WHEN A.Amount > 0 AND CASE WHEN B.[Service_type] = 'MMP' THEN A.[No_ Completed] ELSE A.invoice_ready END > 0 THEN 1 ELSE 0 END) = 0) 
						--		THEN 0 ELSE 1 END AS Invoice_Ready
						, CASE	WHEN (SUM(CASE WHEN A.[No_ Scheduled] > 0 THEN 1 ELSE 0 END) > SUM(CASE WHEN A.invoice_ready > 0 AND CASE WHEN B.[Service_type] = 'MMP' THEN A.[No_ Completed] ELSE A.invoice_ready END > 0 THEN 1 ELSE 0 END))
									OR (SUM(CASE WHEN A.[No_ Scheduled] > 0 THEN 1 ELSE 0 END) = 0 AND SUM(CASE WHEN A.invoice_ready > 0 AND CASE WHEN B.[Service_type] = 'MMP' THEN A.[No_ Completed] ELSE A.invoice_ready END > 0 THEN 1 ELSE 0 END) = 0) 
								THEN 0 ELSE 1 END AS Invoice_Ready
				FROM dbo.[Examinetics$Work Order Line] A
					INNER JOIN dbo.[Examinetics$Work Order Header] B ON B.No_ = A.[Work Order No_]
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
				SELECT	[Work Order No_] AS WO_No
						, MIN(Description) AS OHS_Name
				FROM dbo.[Examinetics$Resource Schedule Entry]
				WHERE Type = 1
				GROUP BY [Work Order No_]
			) RSE ON RSE.WO_No = WOH.No_
		LEFT OUTER JOIN 
			(
				SELECT	WO_No
						, SUM(TTL_Parts) AS TTL_Parts
						, MAX(Date_Received_DCP) AS Date_Received_DCP
						, COUNT(BATCH_ID) AS BATCH_CT
						, SUM(RECEIVED_CT) AS RECEIVED_CT
				FROM
				(
					SELECT	WO_No
							, Date_Received_DCP
							, BATCH_ID
							, COALESCE(MMP_Total_Participants, 0) + COALESCE(Hearing_Total_Participants, 0) AS TTL_Parts
							, CASE WHEN Date_Received_DCP IS NOT NULL THEN 1 ELSE 0 END AS RECEIVED_CT
					FROM DataPipe_PROD.dbo.BATCH 
				) A
				GROUP BY WO_No
			) B ON B.WO_No = WOH.No_ COLLATE SQL_Latin1_General_CP1_CI_AS
	WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
		AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CLOSED', 'CANCELLED')
		AND WOH.[Service_type] IN ('AUDIO', 'MMP')
	) A
WHERE Invoice_Ready = 0
	AND (Invoiced = 0
				OR (Reported = 0 AND Invoiced = 1))
--	AND RPR_Revenue > 0
	AND Company_No = '111225'

ORDER BY AGING DESC
		, End_Date

