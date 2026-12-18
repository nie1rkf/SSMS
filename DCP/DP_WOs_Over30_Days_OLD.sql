
DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME

SET @PARM_START = '1/1/2019'
SET @PARM_STOP	= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))

IF OBJECT_ID('tempdb..#TBL_REASONCODES') IS NOT NULL
	DROP TABLE #TBL_REASONCODES

CREATE TABLE #TBL_REASONCODES
(
	REASON_CODE		INT
	, DESCRIPTION	VARCHAR(128)
	, AREA			VARCHAR(50)
	, OWNER			VARCHAR(50)
)


IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
	DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	WO_No					VARCHAR(20)
	, Customer_No			VARCHAR(20)
	, Customer_Name			VARCHAR(30)
	, Service_type			VARCHAR(20)
	, WO_Status				VARCHAR(20)
	, CSC					VARCHAR(65)
	, Invoice_Ready			INT
	, Invoiced				INT
	, Completed				INT
	, Date_Serviced			DATETIME
	, Service_Start_Date	DATETIME
	, Service_End_Date		DATETIME
	, Follow_Up_Note		NVARCHAR(800)
	, RPR_Revenue			DEC(10,2)
	, Invoiced_RPR_Revenue	DEC(10,2)
	, Total_NotInvoiced_RPR_Revenue		DEC(10,2)
	, NonClearance_NotInvoiced_RPR_Revenue	DEC(10,2)
	, Clearance_NotInvoiced_RPR_Revenue	DEC(10,2)
	, Report_RPR_revenue	DEC(10,2)
	, AGING					INT
	, BATCH_CT				INT
	, RECEIVED_CT			INT
	, Date_Received_DCP		DATETIME
	, DATAPACK_STATUS		VARCHAR(50)
	, OHS_Name				VARCHAR(50)
	, UNIT_No				VARCHAR(20)
	, WRE_AND_SUCH			INT
	, XRAY					INT
)

IF OBJECT_ID('tempdb..#TBL_HYDRA_STATE') IS NOT NULL
	DROP TABLE #TBL_HYDRA_STATE

CREATE TABLE #TBL_HYDRA_STATE
(
	WO_No						VARCHAR(20)
	, MIN_CurrentFlowStateID	INT
)

INSERT INTO #TBL_REASONCODES
	VALUES 
	 (1, 'Missing Data from Field', 'Operations', NULL)
	, (2, 'Pending DCP assignment', 'DCP', NULL)
	, (3, 'DCP QA/QC', 'DCP', 'Zach')
	, (4, 'DCP In Process', 'DCP', 'Chad')
	, (5, 'Incorrect Field Data', 'Operations', NULL)
	, (6, 'Pending Invoicing', 'Finance', NULL)
	, (7, 'Pending Professional Review', 'Professional Services	Deatra', NULL)
	, (8, 'Missing data from Clients', 'Client', NULL)
	, (9, 'Retest required', 'Operations', 'Tim')
	, (10, 'Pending Tech response', 'Operations', NULL)
	, (11, 'Pending Operations Approval', 'Operations', NULL)
	, (12, 'Mailroom', 'Admin', NULL)
	, (13, 'Operations Follow-up', 'Operations', NULL)
	, (14, 'Other', 'Other', NULL)
	, (15, 'Pending work queue', 'Audiology', 'Genelle Isabell')


INSERT INTO #TBL_TEMP
	SELECT	WO_No
			, Customer_No
			, Customer_Name
			, Service_type
			, WO_Status
			, CSC
			, Invoiced
			, Invoice_Ready
			, Completed
			, CASE WHEN Serviced = 0 THEN NULL ELSE date_serviced END AS date_serviced
			, Service_Start_Date
			, Service_End_Date
			, Follow_Up_Note
			, CONVERT(DEC(10,2), RPR_revenue) AS RPR_Revenue
			, CONVERT(DEC(10,2), Invoiced_RPR_revenue) AS Invoiced_RPR_Revenue
			, CONVERT(DEC(10,2), RPR_revenue - Invoiced_RPR_revenue) AS Total_NotInvoiced_RPR_Revenue
			, CONVERT(DEC(10,2), (RPR_revenue - RPR_Clearance_Revenue) - (Invoiced_RPR_revenue - Invoiced_RPR_Clearance_Revenue)) AS NonClearance_NotInvoiced_RPR_Revenue
			, CONVERT(DEC(10,2), RPR_Clearance_Revenue - Invoiced_RPR_Clearance_Revenue) AS Clearance_NotInvoiced_RPR_Revenue
			, CONVERT(DEC(10,2), RPR_revenue) AS Report_RPR_revenue
			, CASE WHEN AGING <= 0 THEN 0 ELSE AGING END AS AGING
			, BATCH_CT
			, RECEIVED_CT
			, Date_Received_DCP
			, CASE	WHEN Service_type IN ('DATASVCS', 'PROSVCS') OR WRE_AND_SUCH > 0 THEN 'N/A'
					WHEN BATCH_CT = 0 OR RECEIVED_CT = 0 THEN 'Not Received'
					WHEN BATCH_CT <> RECEIVED_CT THEN 'Partial (' + CONVERT(VARCHAR(5), RECEIVED_CT) + ' of ' + CONVERT(VARCHAR(5), BATCH_CT) + ')'
					WHEN BATCH_CT = RECEIVED_CT AND BATCH_CT > 0 THEN 'Received' END AS DATAPACK_STATUS
			, OHS_Name
			, UNIT_No
			, WRE_AND_SUCH
			, XRAY
			--, CASE WHEN AGING > 30 THEN 'YELLOW' ELSE 'WHITE' END AS BACKGROUND_COLOR
	FROM 
	(
		SELECT	WOH.[No_] AS WO_No
				, WOH.[customer no_]	AS Customer_No
				, WOH.[customer name]	AS Customer_Name
				, CASE WHEN COALESCE(WRE.Test_No, 0) > 0 THEN 'AUDIO' ELSE WOH.service_type END	AS Service_Type
				, S.WO_Status			AS WO_Status
				, WOH.[account administrator] AS CSC
				, WOH.Serviced
				, WOH.Reported
				, WOH.Invoiced
				, WOL.Invoice_Ready
				, WOL.Completed
				, WOH.date_serviced
				, S.Service_Start_Date
				, S.Service_End_Date
				, WOL.FOLLOW_UP_NOTE AS Follow_Up_Note
				, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.[No_], 'OPEN', NULL, 'ALL') AS RPR_Revenue 
				, COALESCE(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'CLEAR'), 0) AS RPR_Clearance_Revenue
				, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.[No_], 'OPEN', 'INVOICEONLY', 'ALL') AS Invoiced_RPR_Revenue
				, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.[No_], 'OPEN', 'INVOICEONLY', 'CLEAR') AS Invoiced_RPR_Clearance_Revenue
				, DATEDIFF(DAY, S.Service_Date, GETDATE()) AS AGING
				, COALESCE(B.BATCH_CT, 0) AS BATCH_CT
				, COALESCE(B.RECEIVED_CT, 0) AS RECEIVED_CT
				, B.Date_Received_DCP
				, OHS.OHS_Name
				, REPLACE(RSE.UNIT_No, 'UN', 0) AS UNIT_No
				, COALESCE(WRE.Test_No, 0) AS WRE_AND_SUCH
				, COALESCE(XR.Test_No, 0) AS XRAY
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN 
				(	
					SELECT	A.[Work Order No_] AS WO_No
							, (	SELECT TOP 1 Type + '|' + No_ + '|' + Description
								FROM dbo.[Examinetics$Work Order Line]
								WHERE [Work Order No_] = A.[Work Order No_]
									AND [Billing Option] = 'BILLABLE'
									AND [No_ Scheduled] > 0
									AND Invoice_Ready = 0 
									AND [No_ Completed] = 0 
									AND Price > 0
								ORDER BY [Line No_]) AS Follow_Up_Note
							, CASE	WHEN (SUM(CASE WHEN A.[No_ Scheduled] > 0 THEN 1 ELSE 0 END) > SUM(CASE WHEN A.invoice_ready > 0 AND CASE WHEN B.[Service_type] = 'MMP' THEN A.[No_ Completed] ELSE A.invoice_ready END > 0 THEN 1 ELSE 0 END))
										OR (SUM(CASE WHEN A.[No_ Scheduled] > 0 THEN 1 ELSE 0 END) = 0 AND SUM(CASE WHEN A.invoice_ready > 0 AND CASE WHEN B.[Service_type] = 'MMP' THEN A.[No_ Completed] ELSE A.invoice_ready END > 0 THEN 1 ELSE 0 END) = 0) 
									THEN 0 ELSE 1 END AS Invoice_Ready
							, CASE WHEN SUM(CASE WHEN A.[No_ Completed] > 0 THEN 1 ELSE 0 END) = 0 THEN 0 ELSE 1 END AS Completed
					FROM dbo.[Examinetics$Work Order Line] A
						INNER JOIN dbo.[Examinetics$Work Order Header] B ON B.No_ = A.[Work Order No_]
					WHERE [Billing Option] = 'BILLABLE'
						AND A.[No_ Scheduled] > 0
						--AND A.Invoice_Ready = 0 
						AND A.[No_ Completed] = 0 
						AND Price > 0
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
							, COUNT(No_) AS Test_No
					FROM dbo.[Examinetics$Work Order Line]
					WHERE Type = 'TEST'
						AND No_ = '2410'
					GROUP BY [Work Order No_] 
				) XR ON XR.WO_No = WOH.No_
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
			AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CLOSED', 'CANCELLED')
			AND WOH.[Service_type] IN ('AUDIO', 'MMP', 'XRAY', 'DATASVCS', 'PROSVCS')
			AND (WOH.invoiced = 0
				OR (WOH.Reported = 0 AND WOH.invoiced = 1))
			AND WOH.[account administrator] <> 'RENO.BIANCO'
		) A
	WHERE RPR_Revenue > 0
		AND AGING >= 21
	ORDER BY WO_No

-- select * from #TBL_TEMP WHERE WO_No = '505505'

INSERT INTO #TBL_HYDRA_STATE
	SELECT	B.WO_No
			, MIN(T1.CurrentFlowStateID) AS MIN_CurrentFlowStateID
	FROM DataPipe_PROD.dbo.BATCH B
		INNER JOIN
			(
				SELECT	E.Batch_ID
						, S.CurrentFlowStateID
				FROM DataPipe_PROD.dbo.EXMFLW_Entities E
					INNER JOIN	
						(
							SELECT	A.EntityID
									, A.CurrentFlowStateID
							FROM DataPipe_PROD.dbo.EXMFLW_EntityStateHistory A
								INNER JOIN
									(
										SELECT	EntityID
												, MAX(CreatedDateTime) AS MAX_CreatedDateTime
										FROM DataPipe_PROD.dbo.EXMFLW_EntityStateHistory
										GROUP BY EntityID
									) M ON M.EntityID = A.EntityID
										AND M.MAX_CreatedDateTime = A.CreatedDateTime
						) S ON S.EntityID = E.ID 
				WHERE E.Table_Ref = 'BATCH'
		) T1 ON T1.Batch_ID = B.BATCH_ID
	WHERE B.WO_No IN (SELECT DISTINCT WO_No FROM #TBL_TEMP)
	GROUP BY B.WO_No

IF OBJECT_ID('tempdb..#TBL_DCP_OWNER') IS NOT NULL
	DROP TABLE #TBL_DCP_OWNER

CREATE TABLE #TBL_DCP_OWNER
(
	WO_No					VARCHAR(25)
	, MAX_CreatedDateTime	DATETIME
	, DCP_Processor			VARCHAR(250)

)

INSERT INTO #TBL_DCP_OWNER
	SELECT	B.WO_No
			, MAX(M.MAX_CreatedDateTime) AS MAX_CreatedDateTime
			, UA.DisplayName
	FROM DataPipe_PROD.dbo.EXMFLW_Entities E
		INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = E.BATCH_ID	
		INNER JOIN
			(
				SELECT	EntityID
						, MAX(CreatedDateTime) AS MAX_CreatedDateTime
				FROM DataPipe_PROD.dbo.EXMFLW_EntityStateHistory
				GROUP BY EntityID
			) M ON M.EntityID = E.ID
		INNER JOIN
			(
				SELECT	EOH1.EntityID
						, UA1.DisplayName
				FROM DataPipe_PROD.dbo.EXMFLW_EntityOwnershipHistory EOH1
					INNER JOIN DataPipe_PROD.dbo.EXMFLW_UserAccounts UA1 ON UA1.ID = EOH1.OwnerUserAccountID
					INNER JOIN
						(
							SELECT	EntityID
									, MAX(CreatedDateTime) AS MAX_EOH_DateTime
							FROM DataPipe_PROD.dbo.EXMFLW_EntityOwnershipHistory 
							GROUP BY EntityID
						) EOH2 ON EOH2.EntityID = EOH1.EntityID
								AND EOH2.MAX_EOH_DateTime = EOH1.CreatedDateTime
			) UA ON UA.EntityID = E.ID
	WHERE E.Table_Ref = 'BATCH'
		AND B.WO_No IN (SELECT DISTINCT WO_No FROM #TBL_TEMP)
	GROUP BY B.WO_No
			, UA.DisplayName
/*
--======================================
-- DCP or Over 30 Days DCP
--======================================
 2	- Pending Initial Assignment (DCP)
 3	- Initially Assigned (DCP)
20	- Initially Assigned (Audio Review)
24	- Pending Initial Assignment (Clearance Review)
25	- Initially Assigned (Clearance Review)
40	- Routed to Production Scheduler (Clearance Review) 
33	- Completed
41	- Returned from Clearance Review
75	- Processing Started (DCP)
*/

SELECT	CASE	--WHEN X.REASON_CODE = 4 AND X.BaseStateID = 2 THEN C.DESCRIPTION
			WHEN  X.REASON_CODE IN (3, 7) OR (X.REASON_CODE = 4 AND StateName <> 'Other') THEN COALESCE(X.Details_OLD, C.DESCRIPTION) ELSE StateName END AS StateName_NEW

		, CASE WHEN X.REASON_CODE IN (3, 7) OR (X.REASON_CODE = 4 AND StateName <> 'Other') THEN '' ELSE COALESCE(X.Details_OLD, C.DESCRIPTION) END AS Details

		, CASE	WHEN X.REASON_CODE = 3 THEN C.OWNER 
				WHEN X.REASON_CODE = 15 THEN CASE WHEN X.BaseStateID = 33 THEN C.OWNER ELSE DCP_Processor END
				WHEN X.REASON_CODE = 4 THEN CASE WHEN X.BaseStateID = 2 THEN 'DCP Management Team' ELSE DCP_Processor END
				WHEN X.REASON_CODE = 7 THEN DCP_Processor END AS DCP_Processor_NEW

		, X.*
FROM
(
	SELECT	CASE WHEN T.WRE_AND_SUCH > 0 
					OR BS.ID = 20 
					OR (BS.ID = 33 AND Service_type = 'DATASVCS' AND CHARINDEX('2410', T.Follow_Up_Note) = 0 AND (T.Invoice_Ready = 0 OR T.Completed = 0)) THEN 15 -- Pending work queue
				WHEN T.DATAPACK_STATUS = 'Not Received' THEN 1  -- Missing Data from Field
				WHEN BS.ID = 33 AND Service_type <> 'DATASVCS' AND CHARINDEX('CHARGE', T.Follow_Up_Note) > 0 AND T.Invoice_Ready = 0 THEN 13 -- Operations Follow-up
				WHEN BS.ID IN (2, 3) THEN 4 -- DCP In Process
				WHEN BS.ID IN (24, 25, 40) THEN 7 -- Pending Professional Review
				WHEN BS.ID = 66 THEN 3 -- Pending QAQC Review
				ELSE 4 END AS REASON_CODE

			, CASE	WHEN T.WRE_AND_SUCH > 0 
						OR BS.ID IN (19, 20) 
						OR (BS.ID = 33 AND Service_type = 'DATASVCS' AND CHARINDEX('2410', T.Follow_Up_Note) = 0 AND (T.Invoice_Ready = 0 OR T.Completed = 0)) THEN '#00ff00'  -- Audiology
					WHEN T.DATAPACK_STATUS = 'Not Received' THEN '#b1a0c7' -- Operations Field
					WHEN BS.ID = 33 AND Service_type <> 'DATASVCS' AND CHARINDEX('CHARGE', T.Follow_Up_Note) > 0 AND T.Invoice_Ready = 0 THEN '#ffc000' -- Operations Office
					WHEN BS.ID IN (24, 25, 40) THEN '#00b0f0' -- Professional Review
					WHEN BS.ID IN (2, 3, 33, 41, 75) AND AGING > 30 THEN '#ffff00' -- Over 30 Days
					END AS BACKGROUND_COLOR

			, CASE WHEN T.WRE_AND_SUCH > 0 THEN 20
				WHEN BS.Name IS NULL THEN 0 ELSE BS.ID END AS BaseStateID

			, CASE	WHEN T.WRE_AND_SUCH > 0 THEN 'Initially Assigned (Audio Review)' 
					WHEN T.DATAPACK_STATUS = 'Not Received' THEN 'Missing Data from Field'
					WHEN T.WRE_AND_SUCH = 0 AND BS.Name IS NULL THEN 'Other' 
					ELSE BS.Name END AS StateName

			, CASE	WHEN T.WRE_AND_SUCH > 1 THEN 'WRE' 
				--WHEN T.XRAY > 0 THEN 'X-Rays'
				WHEN T.WRE_AND_SUCH = 0 AND BS.Name IS NULL AND T.DATAPACK_STATUS <> 'Not Received' THEN NULL
				WHEN BS.ID = 33 AND T.Invoice_Ready = 0 THEN 'Not Marked Invoice Ready' 
				END AS Details_OLD

			, A.DCP_Processor
			, T.WO_No									
			, T.Customer_No							
			, T.Customer_Name							
			, T.Service_type							
			, T.WO_Status								
			, T.CSC							
			, T.Invoice_Ready							
			, T.Invoiced
			, T.Completed								
			, T.Date_Serviced							
			, T.Service_Start_Date					
			, T.Service_End_Date						
			, T.Follow_Up_Note								
			, T.RPR_Revenue							
			, T.Invoiced_RPR_Revenue					
			, T.Total_NotInvoiced_RPR_Revenue			
			, T.NonClearance_NotInvoiced_RPR_Revenue	
			, T.Clearance_NotInvoiced_RPR_Revenue		
			, T.Report_RPR_revenue					
			, T.AGING									
			, T.BATCH_CT								
			, T.RECEIVED_CT							
			, T.Date_Received_DCP						
			, T.DATAPACK_STATUS						
			, T.OHS_Name								
			, T.UNIT_No
	FROM #TBL_TEMP T
		LEFT OUTER JOIN #TBL_HYDRA_STATE H 
				INNER JOIN DataPipe_PROD.dbo.EXMFLW_FlowStates FS
				INNER JOIN DataPipe_PROD.dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID
					ON FS.ID = H.MIN_CurrentFlowStateID
				INNER JOIN #TBL_DCP_OWNER A
					INNER JOIN
						(
							SELECT	WO_No
									, MAX(MAX_CreatedDateTime) AS MAX_CreatedDateTime
							FROM #TBL_DCP_OWNER
							GROUP BY WO_No
						) B ON B.WO_No = A.WO_No
							AND B.MAX_CreatedDateTime = A.MAX_CreatedDateTime
						ON A.WO_No = H.WO_No
			ON H.WO_No = T.WO_No
) X
	LEFT OUTER JOIN #TBL_REASONCODES C ON C.REASON_CODE = X.REASON_CODE
WHERE X.WO_No = '505785'
ORDER BY X.Service_type
		, X.AGING DESC