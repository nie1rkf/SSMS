
DECLARE @PARM_START AS DATETIME
DECLARE @PARM_STOP AS DATETIME

SET @PARM_START = '7/12/2022'
SET @PARM_STOP = '7/12/2023'


	SELECT	'P' + CONVERT(VARCHAR(2), D.AccountingPeriodNumber) + '-WK' + CONVERT(VARCHAR(2), DATEDIFF(WEEK, AccountingPeriodStartDate, WeekOf) + 1) AS PeriodWeek
			, WO_No
			, Customer_No
			, Customer_Name
			, Service_type AS Service_Type
			, CASE WHEN WOH_Status = 'REPORTED' AND Invoice_Ready = 1 THEN WOH_Status ELSE WO_Status END AS WO_Status
			, CSC
			, Invoice_Ready
			, Invoiced
			, CASE WHEN Serviced = 0 OR NULLIF(date_serviced, '17530101') IS NULL THEN NULL ELSE date_serviced END AS Date_Serviced
			, Service_Start_Date
			, Service_End_Date
			, CONVERT(DEC(10,2), RPR_revenue) AS Revenue
			, CONVERT(DEC(10,2), Invoiced_RPR_revenue) AS Invoiced_Revenue
			, CONVERT(DEC(10,2), RPR_revenue - Invoiced_RPR_revenue) AS Total_NotInvoiced_Revenue
			, CONVERT(DEC(10,2), (RPR_revenue - RPR_Clearance_Revenue) - (Invoiced_RPR_revenue - Invoiced_RPR_Clearance_Revenue)) AS NonClearance_NotInvoiced_Revenue
			, CONVERT(DEC(10,2), RPR_Clearance_Revenue - Invoiced_RPR_Clearance_Revenue) AS Clearance_NotInvoiced_Revenue
			, CONVERT(DEC(10,2), RPR_revenue - Invoiced_RPR_revenue) AS Report_revenue
			, CASE WHEN AGING <= 0 THEN 0 ELSE AGING END AS Aging
			, Date_Received_DCP
			, CASE	WHEN Service_type = 'DATASVCS' OR Service_type = 'PROSVCS' THEN ''
					WHEN BATCH_CT = 0 OR RECEIVED_CT = 0 THEN 'Not Received'
					WHEN BATCH_CT <> RECEIVED_CT THEN 'Partial (' + CONVERT(VARCHAR(5), RECEIVED_CT) + ' of ' + CONVERT(VARCHAR(5), BATCH_CT) + ')'
					WHEN BATCH_CT = RECEIVED_CT AND BATCH_CT > 0 THEN 'Received' END AS DataPack_Status
			, OHS_Name
			, CASE	WHEN Service_type = 'DATASVCS' OR Service_type = 'PROSVCS' THEN '' ELSE COALESCE(UNIT_No, 'NUT') END AS UNIT_No
			, Panel_Line
			, [Priority]
			, CurrentStateDate
			, REPLACE(BaseStateName, ' (DCP)', '') AS BaseStateName
			, CASE	WHEN BaseStateID NOT IN (1, 2, 19, 20, 21, 22, 23, 33, 28, 81) THEN 'DCP Processor'
					WHEN BaseStateID = 81 THEN 'Finance' ELSE DCP_Processor END DCP_Processor
	FROM 
	(
		SELECT	WOH.[No_] AS WO_No
				, WOH.[customer no_]	AS Customer_No
				, WOH.[customer name]	AS Customer_Name
				, WOH.service_type		AS Service_Type
				, S.WO_Status			AS WO_Status
				, WOH.Status			AS WOH_Status
				, WOH.[account administrator] AS CSC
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
				, DATEDIFF(DAY, S.Service_Date, GETDATE()) AS Aging
				, COALESCE(B.BATCH_CT, 0) AS BATCH_CT
				, COALESCE(B.RECEIVED_CT, 0) AS RECEIVED_CT
				, B.Date_Received_DCP
				, STUFF((	SELECT DISTINCT ';' + LEFT(Description, CHARINDEX(',', Description)  - 1)
							FROM dbo.[Examinetics$Resource Schedule Entry]
							WHERE [Work Order No_] = WOH.No_
								AND Type = 1
								AND CHARINDEX(',', Description) > 0
							FOR XML PATH('')),1,1,'') AS OHS_Name
				, STUFF((	SELECT DISTINCT ';' + REPLACE(No_, 'UN', '')
							FROM dbo.[Examinetics$Resource Schedule Entry]
							WHERE [Work Order No_] = WOH.No_
								AND Type = 2
								AND Description <> ''
					FOR XML PATH('')),1,1,'') AS UNIT_No
				, (SELECT TOP 1 Type + '|' + No_ + '|' + Description 
					FROM dbo.[Examinetics$Work Order Line] 
					WHERE [Work Order No_] = WOH.No_ 
						AND [No_ Scheduled] > 0
						AND [No_ Completed] = 0
					ORDER BY Amount DESC) AS Panel_Line
				, BS.PriorityName AS [Priority]
				, BS.CurrentStateDate
				, BS.BaseStateID
				, BS.BaseStateName
				, BS.DCP_Processor
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN 
				(	
					SELECT	[Work Order No_] AS WO_No
							, CASE	WHEN (SUM(CASE WHEN A.Amount > 0 THEN 1 ELSE 0 END) > SUM(CASE WHEN A.Amount > 0 AND CASE WHEN B.Service_type = 'MMP' THEN A.[No_ Completed] ELSE A.invoice_ready END > 0 THEN 1 ELSE 0 END))
									  OR (SUM(CASE WHEN A.Amount > 0 THEN 1 ELSE 0 END) = 0 AND SUM(CASE WHEN A.Amount > 0 AND CASE WHEN B.Service_type = 'MMP' THEN A.[No_ Completed] ELSE A.invoice_ready END > 0 THEN 1 ELSE 0 END) = 0) 
									THEN 0 ELSE 1 END AS Invoice_Ready
					FROM dbo.[Examinetics$Work Order Line] A
						INNER JOIN dbo.[Examinetics$Work Order Header] B ON B.No_ = A.[Work Order No_]
					WHERE [Billing Option] = 'BILLABLE'
					GROUP BY [Work Order No_]
				) WOL ON WOL.WO_No = WOH.No_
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
			LEFT OUTER JOIN 
				(	
					SELECT	WO_No
						, PriorityName
						, CurrentFlowStateDateTime AS CurrentStateDate
						, BaseStateID
						, BaseStateName
						, DCP_Processor
					FROM
					(	
						SELECT DISTINCT B.WO_No
								, P.Name AS PriorityName
								, CONVERT(DATETIME, CONVERT(DATE, E.CurrentFlowStateDateTime)) AS CurrentFlowStateDateTime
								, BS.ID AS BaseStateID
								, BS.Name AS BaseStateName
								, UA.DisplayName AS DCP_Processor
								, ROW_NUMBER() OVER (PARTITION BY B.WO_No /*, B.BATCH_ID*/ ORDER BY BS.State_Comparison_Weight) AS ROWNO
						FROM DataPipe_PROD.dbo.BATCH B
							INNER JOIN DataPipe_PROD.dbo.EXMFLW_Entities E
									INNER JOIN DataPipe_PROD.dbo.EXMFLW_BaseStates BS ON BS.ID = E.CurrentBaseStateID
									INNER JOIN DataPipe_PROD.dbo.EXMFLW_UserAccounts UA ON UA.ID = E.CurrentOwnerID
									INNER JOIN DataPipe_PROD.dbo.EXMFLW_EntityPriorities P ON P.ID = E.PriorityID
								ON E.Batch_ID = B.BATCH_ID
									AND E.Table_Ref = 'BATCH'
					) X
					WHERE ROWNO = 1
				) BS ON BS.WO_No = WOH.No_ COLLATE SQL_Latin1_General_CP1_CI_AS		
		WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
			AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CLOSED', 'CANCELLED','REQUESTED', 'VERBAL')	
				
		) A
		FULL OUTER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
	WHERE Invoiced = 0
		AND RPR_Revenue > 0

