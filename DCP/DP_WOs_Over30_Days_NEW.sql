
DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME
DECLARE @PARM_DAYS	INT
DECLARE @PARM_REASONCODE	INT

SET @PARM_START = DATEADD(YEAR, -1, CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
SET @PARM_STOP	= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
SET @PARM_DAYS	= 21
--SET @PARM_REASONCODE = 5

	--(1, 'Missing Data from Field', 'Operations Field', '#b1a0c7', 'Rick')
	--, (3, 'DCP QA/QC', 'QAQC Analyst Team', '#e317be', NULL)
	--, (4, 'DCP In Process', 'DCP Over 21 Days', '#ffff00', 'Chad')
	--, (5, 'DCP In Process', 'DCP', NULL, 'Chad')
	--, (7, 'Pending Professional Review', 'Professional Review', '#00b0f0', NULL)
	--, (10, 'Credit Hold', 'Finance', '#ff0000', NULL)
	--, (12, 'Mailroom', 'Mailroom', '#92d050', NULL)
	--, (13, 'Operations Follow-up', 'Operations Office', '#ffc000', NULL)
	--, (15, 'Pending work queue', 'Audiology', '#9cdba2', NULL)


IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
	DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	WO_No					VARCHAR(20)
	, Company_No			VARCHAR(20)
	, Company_Name			VARCHAR(30)
	, Customer_No			VARCHAR(20)
	, Customer_Name			VARCHAR(30)
	, Service_type			VARCHAR(20)
	, WO_Status				VARCHAR(20)
	, CSC					VARCHAR(65)
	, Invoice_Ready			INT
	, Completed				INT
	, Invoiced				INT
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
	, Credit_Limit			INT
	, Processed_WO_Paperwork	INT
)

IF OBJECT_ID('tempdb..#TBL_HYDRA_STATE') IS NOT NULL
	DROP TABLE #TBL_HYDRA_STATE

CREATE TABLE #TBL_HYDRA_STATE
(
	WO_No						VARCHAR(20)
	, MIN_CurrentFlowStateID	INT
)

IF OBJECT_ID('tempdb..#TBL_REASONCODES') IS NOT NULL
	DROP TABLE #TBL_REASONCODES

CREATE TABLE #TBL_REASONCODES
(
	Reason_Code			INT
	, Description		VARCHAR(128)
	, Department		VARCHAR(50)
	, BackgroundColor	VARCHAR(10)
	, EMail				VARCHAR(256)
)

INSERT INTO #TBL_REASONCODES
	VALUES 
	(1, 'Missing Data from Field', 'Operations Field', '#b1a0c7', 'Rick')
	, (3, 'DCP QA/QC', 'QAQC Analyst Team', '#42f5e9', NULL)
	, (4, 'DCP In Process', 'DCP Over 21 Days', '#ffff00', 'Chad')
	, (5, 'DCP In Process', 'DCP', NULL, 'Chad')
	, (7, 'Pending Professional Review', 'Professional Review', '#00b0f0', NULL)
	, (10, 'Credit Hold', 'Finance', '#ff0000', NULL)
	, (12, 'Mailroom', 'Mailroom', '#92d050', NULL)
	, (13, 'Operations Follow-up', 'Operations Office', '#ffc000', NULL)
	, (15, 'Pending work queue', 'Audiology', '#9cdba2', NULL)


INSERT INTO #TBL_TEMP
	SELECT	WO_No
			, Company_No
			, Company_Name
			, Customer_No
			, Customer_Name
			, Service_type
			, WO_Status
			, CSC
			, Invoice_Ready
			, Completed
			, Invoiced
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
			, Credit_Limit
			, Processed_WO_Paperwork
	FROM 
	(
		SELECT	WOH.[No_] AS WO_No
				, C.[Company No_]		AS Company_No
				, C.[Company Name]		AS Company_Name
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
				, CASE WHEN CUS.[Credit Limit (LCY)] <> 0 THEN 1 ELSE 0 END AS Credit_Limit
				, CASE WHEN WCOM.WO_No IS NOT NULL THEN 1 ELSE 0 END AS Processed_WO_Paperwork
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN EXM_NAVISION.dbo.Examinetics$Customer C ON C.No_ = WOH.[Customer No_]
			INNER JOIN EXM_NAVISION.dbo.Examinetics$Customer CUS ON CUS.No_ = WOH.[Customer No_]
			INNER JOIN 
				(	
					SELECT	A.[Work Order No_] AS WO_No
							, CASE WHEN B.service_type <> 'AUDIO'
									THEN (	SELECT TOP 1 Type + '|' + No_ + '|' + Description
											FROM dbo.[Examinetics$Work Order Line]
											WHERE [Work Order No_] = A.[Work Order No_]
												AND [Billing Option] <> 'CANCELLED'
												AND [No_ Scheduled] > 0
												--AND Invoice_Ready = 0 
												AND [No_ Completed] = 0 
												--AND Price > 0
												AND CHARINDEX('AUDIO', Description) > 0
											ORDER BY [Line No_]) 
										
									ELSE (	SELECT TOP 1 Type + '|' + No_ + '|' + Description
											FROM dbo.[Examinetics$Work Order Line]
											WHERE [Work Order No_] = A.[Work Order No_]
												AND [Billing Option] = 'BILLABLE'
												AND [No_ Scheduled] > 0
												--AND Invoice_Ready = 0 
												AND [No_ Completed] = 0 
												--AND Price > 0
											ORDER BY [Line No_]) 									
									END AS Follow_Up_Note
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
						--AND Price > 0
					GROUP BY A.[Work Order No_]
							, B.service_type 
							, CHARINDEX('Audio', A.No_)
				) WOL ON WOL.WO_No = WOH.No_
			LEFT OUTER JOIN 
				(	
					SELECT	[Work Order No_] AS WO_No
							, COUNT(No_) AS Test_No
					FROM dbo.[Examinetics$Work Order Line]
					WHERE No_ IN ('5033', '5070', '5071', '5072', '5073', '5074', '5075', '5076') 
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
					SELECT	[Document No_] AS WO_No
					FROM dbo.[Examinetics$Work Order Comment]
					WHERE Code = 'DATA_SERVICES'
						AND Comment LIKE 'Processed%'
				) WCOM ON WCOM.WO_No = WOH.No_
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
			AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CLOSED', 'CANCELLED', 'VERBAL', 'REQUESTED')
			AND WOH.[Service_type] IN ('AUDIO', 'MMP', 'XRAY', 'DATASVCS', 'PROSVCS', 'COTTON DUST')
			AND (WOH.invoiced = 0
				OR (WOH.Reported = 0 AND WOH.invoiced = 1))
			--AND WOH.[account administrator] <> 'RENO.BIANCO'
		--AND WOH.No_ = '574552'
		) A
	WHERE RPR_Revenue > 0
		AND AGING >= @PARM_DAYS


 --select * from #TBL_TEMP WHERE WO_No = '498020'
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
			WHEN  X.Processed_WO_Paperwork = 1 THEN C.DESCRIPTION
			WHEN CHARINDEX('TEST|2410', X.Follow_Up_Note) > 0 THEN C.DESCRIPTION
			WHEN  X.REASON_CODE IN (3, 7) OR (X.REASON_CODE = 4 AND StateName NOT IN ('Other', 'Other/No Batches', 'Credit Hold')) THEN COALESCE(X.Details_OLD, C.DESCRIPTION)
			WHEN X.REASON_CODE = 15 AND X.BaseStateID = 0 AND X.WRE_AND_SUCH > 0 THEN 'No Entities In Hydra'
			ELSE StateName END AS StateName_NEW

		-- BaseStateID 81 = Credit Hold
		, CASE	--WHEN  X.Processed_WO_Paperwork = 1 THEN C.DESCRIPTION
				WHEN X.REASON_CODE IN (3, 7) OR (X.REASON_CODE = 4 AND X.Credit_Limit = 0 AND X.Processed_WO_Paperwork = 0 AND StateName <> 'Other') THEN ''
				ELSE COALESCE(X.Details_OLD, C.DESCRIPTION) END AS Details

		, CASE	WHEN X.REASON_CODE = 3 THEN X.DCP_Processor
				WHEN X.REASON_CODE = 15 AND X.DCP_Processor IS NULL AND X.WRE_AND_SUCH > 0 THEN 'Audiology Review Team'
				WHEN X.REASON_CODE = 15 THEN X.DCP_Processor
				WHEN X.REASON_CODE = 4 THEN CASE WHEN X.BaseStateID IN (2, 28, 33) THEN 'DCP Management Team' 
												WHEN X.BaseStateID = 0 THEN X.CSC ELSE X.DCP_Processor END
				WHEN X.REASON_CODE = 12 THEN X.DCP_Processor
				WHEN X.REASON_CODE = 13 THEN X.CSC
				WHEN X.REASON_CODE = 7 THEN X.DCP_Processor END AS DCP_Processor_NEW
		, C.Department
		, C.BackgroundColor
		, X.*
FROM
(
	SELECT	DISTINCT CASE	WHEN T.DATAPACK_STATUS = 'Not Received' OR CHARINDEX('Partial', T.DATAPACK_STATUS) > 0 THEN 1  -- Operations Field
					WHEN COALESCE(BS.BaseStateID, 0) = 66			THEN 3 -- QAQC Analyst Team
					WHEN COALESCE(BS.BaseStateID, 0) IN (24, 25, 40) THEN 7 -- Professional Review
					WHEN T.Credit_Limit <> 0						THEN 10	-- Credit Hold
					WHEN COALESCE(BS.BaseStateID, 0) IN (28, 33)
							AND CHARINDEX('2410', T.Follow_Up_Note) = 0 
							AND CHARINDEX('PANEL|00201', T.Follow_Up_Note) = 0
							AND CHARINDEX('PANEL|00203', T.Follow_Up_Note) = 0 
							AND CHARINDEX('PANEL|00010', T.Follow_Up_Note) = 0
							AND CHARINDEX('CHARGE', T.Follow_Up_Note) = 0
							AND CHARINDEX('TEST|2391', T.Follow_Up_Note) = 0
							AND (T.Invoice_Ready = 0 OR T.Completed = 0)
							AND DCP_Processor = 'Mailroom Coordinator' THEN 12 -- Mailroom
					WHEN COALESCE(BS.BaseStateID, 0) IN (28, 33) AND T.Service_type <> 'DATASVCS' 
						AND (CHARINDEX('CHARGE', T.Follow_Up_Note) > 0 OR CHARINDEX('TEST|2391', T.Follow_Up_Note) > 0)
						AND (T.Invoice_Ready = 0 OR T.Completed = 0) THEN 13 -- Operations Office
					
					WHEN T.WRE_AND_SUCH > 0 
						OR COALESCE(BS.BaseStateID, 0) IN (19, 20, 23) 
						OR (COALESCE(BS.BaseStateID, 0) = 33 AND Service_type = 'DATASVCS' 
							AND (CHARINDEX('2410', T.Follow_Up_Note) = 0 AND CHARINDEX('PANEL|00201', T.Follow_Up_Note) = 0 
							AND CHARINDEX('PANEL|00203', T.Follow_Up_Note) = 0) AND (T.Invoice_Ready = 0 OR T.Completed = 0)) THEN 15 -- Audiology

					WHEN COALESCE(BS.BaseStateID, 0) IN (0, 2, 3, 7, 33, 37, 41, 75, 81) AND AGING >= 21	THEN 4 -- DCP In Process Over 21 Days
					WHEN COALESCE(BS.BaseStateID, 0) IN (0, 2, 3, 7, 33, 37, 41, 75, 81)				THEN 5 -- DCP In Process
					ELSE 4 END AS Reason_Code

			, T.WRE_AND_SUCH

			, CASE WHEN T.WRE_AND_SUCH > 0 AND BS.BaseStateID <> 33 THEN 20
				WHEN BS.BaseStateName IS NULL THEN 0 ELSE BS.BaseStateID END AS BaseStateID

			, CASE	WHEN Credit_Limit = 1 OR BS.BaseStateID = 81 THEN 'Credit Hold'
					WHEN T.WRE_AND_SUCH > 0 AND T.BATCH_CT > 0 AND BS.BaseStateID <> 33 THEN 'Initially Assigned (Audio Review)' 
					WHEN T.WRE_AND_SUCH > 0 AND T.BATCH_CT = 0 AND BS.BaseStateID <> 33 THEN 'Initially Assigned (Audio Review)/No Batches' 
					WHEN T.DATAPACK_STATUS = 'Not Received' AND T.BATCH_CT > 0 AND BS.BaseStateID <> 33 THEN 'Missing Data from Field'
					WHEN (T.DATAPACK_STATUS = 'Not Received' OR CHARINDEX('Partial', T.DATAPACK_STATUS) > 0) AND T.RECEIVED_CT <> T.BATCH_CT AND BS.BaseStateID <> 33 THEN 'Missing Data AND NO UPLOAD from Field'
					WHEN T.WRE_AND_SUCH = 0 AND BS.BaseStateName IS NULL AND T.BATCH_CT > 0 THEN 'Other' 
					WHEN T.WRE_AND_SUCH = 0 AND BS.BaseStateName IS NULL AND T.BATCH_CT = 0 THEN 'Other/No Batches'
					--WHEN T.Processed_WO_Paperwork = 1 THEN 'Processed Without Paperwork'
					ELSE BS.BaseStateName END AS StateName

			, CASE	WHEN T.WRE_AND_SUCH > 0 AND COALESCE(BS.BaseStateID, 0) <> 0 THEN 'WRE' 
					WHEN T.WRE_AND_SUCH = 0 AND BS.BaseStateID IS NULL AND T.DATAPACK_STATUS <> 'Not Received' THEN NULL
					WHEN (BS.BaseStateID = 33 AND T.Invoice_Ready = 0) OR (T.WRE_AND_SUCH > 0 AND COALESCE(BS.BaseStateID, 0) = 0) THEN 'Not Marked Invoice Ready In NAV' 
					WHEN BS.BaseStateID = 33 AND T.Invoice_Ready <> 0 and T.Completed = 0 THEN 'Not Marked Completed In NAV' 
					WHEN T.Processed_WO_Paperwork = 1 THEN 'Processed Without Paperwork'
					END AS Details_OLD

			, BS.DCP_Processor
			, T.WO_No									
			, T.Company_No
			, T.Company_Name								
			, T.Company_No + CHAR(10) + T.Customer_No AS Customer_No
			, T.Company_Name + CHAR(10) + T.Customer_Name AS Customer_Name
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
			, STUFF((SELECT ',' + UNIT_No
					FROM #TBL_TEMP 
					WHERE WO_No = T.WO_No 
					FOR XML PATH('')),1,1,'') AS UNIT_No
			, T.Credit_Limit
			, T.Processed_WO_Paperwork
			, ESH.Last7Days_No_Movement
			, CONVERT(DATETIME, CONVERT(DATE, ESH.CurrentFlowStateDateTime)) AS CurrentFlowStateDateTime
	FROM #TBL_TEMP T
		LEFT OUTER JOIN 
			(	
				SELECT	WO_No
						, CurrentBaseStateID AS BaseStateID
						, BaseStateName
						, DCP_Processor
				FROM
				(	
					SELECT DISTINCT B.WO_No
							, E.CurrentFlowStateID
							, E.CurrentBaseStateID
							, UA.DisplayName AS DCP_Processor
							, BS.Name AS BaseStateName
							, BS.State_Comparison_Weight
							, ROW_NUMBER() OVER (PARTITION BY B.WO_No ORDER BY BS.State_Comparison_Weight) AS ROWNO
					FROM DataPipe_PROD.dbo.BATCH B
						INNER JOIN DataPipe_PROD.dbo.EXMFLW_Entities E ON E.Batch_ID = B.BATCH_ID
																	AND E.Table_Ref = 'BATCH'
						INNER JOIN DataPipe_PROD.dbo.EXMFLW_BaseStates BS ON BS.ID = E.CurrentBaseStateID
						INNER JOIN DataPipe_PROD.dbo.EXMFLW_UserAccounts UA ON UA.ID = E.CurrentOwnerID
				) X
				WHERE ROWNO = 1
			) BS ON BS.WO_No = T.WO_No

		-- CurrentFlowStateDateTime
		LEFT OUTER JOIN 
			(	
				SELECT DISTINCT B.WO_No
						, E.CurrentFlowStateDateTime
						, CASE WHEN DATEDIFF(DAY, CONVERT(DATETIME, CONVERT(DATE, E.CurrentFlowStateDateTime)), GETDATE()) >= 7 THEN 1 ELSE 0 END AS Last7Days_No_Movement
				FROM DataPipe_PROD.dbo.EXMFLW_Entities E
					INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = E.Batch_ID
					INNER JOIN
						(
							SELECT	B.WO_No
									, MAX(E.CurrentEntityStateHistoryID) AS MIN_CurrentEntityStateHistoryID
							FROM DataPipe_PROD.dbo.EXMFLW_Entities E
								INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = E.Batch_ID
							WHERE E.Table_Ref = 'BATCH'
								AND E.CurrentBaseStateID <> 33
							GROUP BY B.WO_No
						) M ON M.WO_No = B.WO_No
							AND M.MIN_CurrentEntityStateHistoryID = E.CurrentEntityStateHistoryID
			) ESH ON ESH.WO_No = T.WO_No

) X
	LEFT OUTER JOIN #TBL_REASONCODES C ON C.REASON_CODE = X.REASON_CODE
WHERE (X.REASON_CODE IN (@PARM_REASONCODE) OR @PARM_REASONCODE IS NULL)

--and BaseStateID = 33 and Details_OLD = 'Not Marked Invoice Ready In NAV'
--ORDER BY X.REASON_CODE
--	, [StateName_NEW]
--	, X.Service_type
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

/*
IF OBJECT_ID('tempdb..#TBL_REASONCODES') IS NOT NULL
	DROP TABLE #TBL_REASONCODES

CREATE TABLE #TBL_REASONCODES
(
	Reason_Code			INT
	, Description		VARCHAR(128)
	, Department		VARCHAR(50)
	, BackgroundColor	VARCHAR(10)
	, EMail				VARCHAR(256)
)

INSERT INTO #TBL_REASONCODES
	VALUES 
	(1, 'Missing Data from Field', 'Operations Field', '#b1a0c7', 'Rick')
	, (3, 'DCP QA/QC', 'QAQC Analyst Team', '#42f5e9', NULL)
	, (4, 'DCP In Process', 'DCP Over 21 Days', '#ffff00', 'Chad')
	, (5, 'DCP In Process', 'DCP', NULL, 'Chad')
	, (7, 'Pending Professional Review', 'Professional Review', '#00b0f0', NULL)
	, (10, 'Credit Hold', 'Finance', '#ff0000', NULL)
	, (12, 'Mailroom', 'Mailroom', '#92d050', NULL)
	, (13, 'Operations Follow-up', 'Operations Office', '#ffc000', NULL)
	, (15, 'Pending work queue', 'Audiology', '#9cdba2', NULL)


SELECT	C.BackgroundColor
		, T.Reason_Code
		, C.Department
		, COUNT(WO_No) AS WO_CT
		, SUM(RPR_Revenue) AS Overall_Revenue
		, SUM(PeriodStartDays) AS PeriodStartDays
		, SUM(CASE WHEN PeriodStartDays > 0 THEN RPR_Revenue ELSE 0 END) AS PeriodStartDays_Revenue
		, SUM(Last7Days) AS Last7Days
		, SUM(CASE WHEN Last7Days > 0 THEN RPR_Revenue ELSE 0 END) AS Last7Days_Revenue
		, SUM(Last7Days_No_Movement) AS Last7Days_No_Movement
		, MIN(Closed_WO) AS Last7Days_Closed_WOs
		, MIN(Closed_Revenue) AS Last7Days_Closed_Revenue
		, SUM(LessThan14)		AS LessThan14
		, SUM(Between14And21)	AS Between14And21
		, SUM(GreaterThan21)	AS GreaterThan21
FROM
(
	SELECT	X.WO_No
			, X.Closed_WO
			, X.RPR_Revenue
			, X.Closed_Revenue
			, CASE WHEN PeriodStart_Aging >= 21 THEN 1 ELSE 0 END AS PeriodStartDays
			, CASE WHEN Overall_Aging - 7 <= 21 THEN 1 ELSE 0 END AS Last7Days
			, X.Last7Days_No_Movement
			, CASE WHEN Overall_Aging < 14 THEN 1 ELSE 0 END AS LessThan14
			, CASE WHEN Overall_Aging BETWEEN 14 AND 21 THEN 1 ELSE 0 END AS Between14And21
			, CASE WHEN Overall_Aging > 21 THEN 1 ELSE 0 END AS GreaterThan21
			, CASE	WHEN X.DATAPACK_STATUS = 'Not Received' OR CHARINDEX('Partial', X.DATAPACK_STATUS) > 0 THEN 1  -- Operations Field
					WHEN COALESCE(X.BaseStateID, 0) = 66			THEN 3 -- QAQC Analyst Team
					WHEN COALESCE(X.BaseStateID, 0) IN (24, 25, 40)	THEN 7 -- Professional Review
					WHEN X.Credit_Limit <> 0						THEN 10	-- Credit Hold
					WHEN (COALESCE(X.BaseStateID, 0) = 28 OR COALESCE(X.BaseStateID, 0) = 33)
							AND CHARINDEX('2410', X.Follow_Up_Note) = 0 
							AND CHARINDEX('PANEL|00201', X.Follow_Up_Note) = 0
							AND CHARINDEX('PANEL|00203', X.Follow_Up_Note) = 0 
							AND CHARINDEX('PANEL|00010', X.Follow_Up_Note) = 0
							AND CHARINDEX('CHARGE', X.Follow_Up_Note) = 0
							AND CHARINDEX('TEST|2391', X.Follow_Up_Note) = 0
							AND (X.Invoice_Ready = 0 OR X.Completed = 0)
							AND DCP_Processor = 'Mailroom Coordinator' THEN 12 -- Mailroom
					WHEN COALESCE(X.BaseStateID, 0) IN (28, 33) AND Service_type <> 'DATASVCS' 
						AND (CHARINDEX('CHARGE', X.Follow_Up_Note) > 0 OR CHARINDEX('TEST|2391', X.Follow_Up_Note) > 0)
						AND (X.Invoice_Ready = 0 OR X.Completed = 0) THEN 13 -- Operations Office
					WHEN X.WRE_AND_SUCH > 0 
						OR COALESCE(X.BaseStateID, 0) IN (19, 20, 23) 
						OR (COALESCE(X.BaseStateID, 0) = 33 AND Service_type = 'DATASVCS' 
							AND (CHARINDEX('2410', X.Follow_Up_Note) = 0 AND CHARINDEX('PANEL|00201', X.Follow_Up_Note) = 0 
							AND CHARINDEX('PANEL|00203', X.Follow_Up_Note) = 0) AND (X.Invoice_Ready = 0 OR X.Completed = 0)) THEN 15 -- Audiology
					WHEN COALESCE(X.BaseStateID, 0) IN (0, 2, 3, 7, 33, 37, 41, 75, 81) AND AGING > 21	THEN 4 -- DCP In Process Over 21 Days
					WHEN COALESCE(X.BaseStateID, 0) IN (0, 2, 3, 7, 33, 37, 41, 75, 81)					THEN 5 -- DCP In Process
					ELSE 4 END AS Reason_Code
		FROM
		(
			SELECT	WOH.No_ AS WO_No
					, WOH.service_type AS Service_Type
					, COALESCE(WRE.Test_No, 0) AS WRE_AND_SUCH
					, CONVERT(INT, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.[No_], 'OPEN', NULL, 'ALL')) AS RPR_Revenue 
					, DATEDIFF(DAY, S.Service_Date, GETDATE()) AS Overall_Aging
					, DATEDIFF(DAY, S.Service_Date, MIS_Reports.dbo.uf_NAV_AccountingPeriodStart(GETDATE())) AS PeriodStart_Aging
					, CASE WHEN CUS.[Credit Limit (LCY)] <> 0 THEN 1 ELSE 0 END AS Credit_Limit
					, BS.BaseStateID
					, CASE WHEN DATEDIFF(DAY, S.Service_Date, GETDATE()) <= 0 THEN 0 ELSE DATEDIFF(DAY, S.Service_Date, GETDATE()) END AS AGING
					, P.DCP_Processor
					, CASE	WHEN Service_type IN ('DATASVCS', 'PROSVCS') OR COALESCE(WRE.Test_No, 0) > 0 THEN 'N/A'
							WHEN COALESCE(BATCH_CT, 0) = 0 OR COALESCE(RECEIVED_CT, 0) = 0 THEN 'Not Received'
							WHEN COALESCE(BATCH_CT, 0) <> COALESCE(RECEIVED_CT, 0) THEN 'Partial (' + CONVERT(VARCHAR(5), COALESCE(RECEIVED_CT, 0)) + ' of ' + CONVERT(VARCHAR(5), COALESCE(BATCH_CT, 0)) + ')'
							WHEN COALESCE(BATCH_CT, 0) = COALESCE(RECEIVED_CT, 0) AND COALESCE(BATCH_CT, 0) > 0 THEN 'Received' END AS DATAPACK_STATUS
					, WOL.Follow_Up_Note
					, WOL.Invoice_Ready
					, WOL.Completed
					, C.Closed_WO
					, C.Closed_Revenue
					, CASE WHEN DATEDIFF(DAY, CONVERT(DATETIME, CONVERT(DATE, ESH.CurrentFlowStateDateTime)), GETDATE()) >= 7 THEN 1 ELSE 0 END AS Last7Days_No_Movement
			FROM dbo.[Examinetics$Work Order Header] WOH
				INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
				INNER JOIN EXM_NAVISION.dbo.Examinetics$Customer CUS ON CUS.No_ = WOH.[Customer No_]
				-- Total WO's -- Need Follow_Up_Note, Invoice_Ready, Completed
				INNER JOIN 
					(	
						SELECT	A.[Work Order No_] AS WO_No
								, (	SELECT TOP 1 Type + '|' + No_ + '|' + Description
									FROM dbo.[Examinetics$Work Order Line]
									WHERE [Work Order No_] = A.[Work Order No_]
										AND [Billing Option] = 'BILLABLE'
										AND [No_ Scheduled] > 0
										AND [No_ Completed] = 0 
									ORDER BY [Line No_]) AS Follow_Up_Note
								, CASE	WHEN (SUM(CASE WHEN A.[No_ Scheduled] > 0 THEN 1 ELSE 0 END) > SUM(CASE WHEN A.invoice_ready > 0 AND CASE WHEN B.[Service_type] = 'MMP' THEN A.[No_ Completed] ELSE A.invoice_ready END > 0 THEN 1 ELSE 0 END))
											OR (SUM(CASE WHEN A.[No_ Scheduled] > 0 THEN 1 ELSE 0 END) = 0 AND SUM(CASE WHEN A.invoice_ready > 0 AND CASE WHEN B.[Service_type] = 'MMP' THEN A.[No_ Completed] ELSE A.invoice_ready END > 0 THEN 1 ELSE 0 END) = 0) 
										THEN 0 ELSE 1 END AS Invoice_Ready
								, CASE WHEN SUM(CASE WHEN A.[No_ Completed] > 0 THEN 1 ELSE 0 END) = 0 THEN 0 ELSE 1 END AS Completed
						FROM dbo.[Examinetics$Work Order Line] A
							INNER JOIN dbo.[Examinetics$Work Order Header] B ON B.No_ = A.[Work Order No_]
						WHERE [Billing Option] = 'BILLABLE'
							AND A.[No_ Scheduled] > 0
							AND A.[No_ Completed] = 0 
							AND Price > 0
						GROUP BY [Work Order No_]
					) WOL ON WOL.WO_No = WOH.No_

				-- Closed WO's and Revenue
				CROSS JOIN
					(
						SELECT	COUNT(WOH.No_) AS Closed_WO
								, CONVERT(INT, SUM(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.[No_], 'OPEN', NULL, 'ALL'))) AS Closed_Revenue 
						FROM dbo.[Examinetics$Work Order Header] WOH
							INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
						WHERE S.WO_Status = 'CLOSED'
							AND COALESCE(NULLIF(WOH.date_closed, '17530101')
											, NULLIF(WOH.date_invoiced, '17530101')
											, NULLIF(WOH.date_reported, '17530101')
											, NULLIF(WOH.date_serviced, '17530101'))
									BETWEEN DATEADD(DAY, -7, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) AND CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
					) C 
				-- WRE_AND_SUCH
				LEFT OUTER JOIN 
					(	
						SELECT	[Work Order No_] AS WO_No
								, COUNT(No_) AS Test_No
						FROM dbo.[Examinetics$Work Order Line]
						WHERE No_ IN ('5033', '5070', '5071', '5072', '5073', '5074', '5075', '5076') 
						GROUP BY [Work Order No_] 
					) WRE ON WRE.WO_No = WOH.No_
				-- BaseStateID
				LEFT OUTER JOIN 
					(	
						SELECT	WO_No
								, CurrentBaseStateID AS BaseStateID
								, BaseStateName
						FROM
						(	
							SELECT DISTINCT B.WO_No
									, E.CurrentFlowStateID
									, E.CurrentBaseStateID
									, BS.Name AS BaseStateName
									, BS.State_Comparison_Weight
									, ROW_NUMBER() OVER (PARTITION BY B.WO_No ORDER BY BS.State_Comparison_Weight) AS ROWNO
							FROM DataPipe_PROD.dbo.BATCH B
								INNER JOIN DataPipe_PROD.dbo.EXMFLW_Entities E ON E.Batch_ID = B.BATCH_ID
																			AND E.Table_Ref = 'BATCH'
								INNER JOIN DataPipe_PROD.dbo.EXMFLW_BaseStates BS ON BS.ID = E.CurrentBaseStateID
						) X
						WHERE ROWNO = 1
					) BS ON BS.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
				LEFT OUTER JOIN 
					(	
						SELECT	WO_No
								, DCP_Processor
						FROM
						(	
							SELECT DISTINCT B.WO_No
									, UA.DisplayName AS DCP_Processor
									, ROW_NUMBER() OVER (PARTITION BY B.WO_No ORDER BY BS.State_Comparison_Weight) AS ROWNO
							FROM DataPipe_PROD.dbo.BATCH B
								INNER JOIN DataPipe_PROD.dbo.EXMFLW_Entities E ON E.Batch_ID = B.BATCH_ID
																			AND E.Table_Ref = 'BATCH'
								INNER JOIN DataPipe_PROD.dbo.EXMFLW_BaseStates BS ON BS.ID = E.CurrentBaseStateID
								INNER JOIN DataPipe_PROD.dbo.EXMFLW_UserAccounts UA ON UA.ID = E.CurrentOwnerID
						) X
						WHERE ROWNO = 1
					) P ON P.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
				-- Date_Received_DCP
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
				-- CurrentFlowStateDateTime
				LEFT OUTER JOIN 
					(	
						SELECT DISTINCT B.WO_No
								, E.CurrentFlowStateDateTime
						FROM DataPipe_PROD.dbo.EXMFLW_Entities E
							INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = E.Batch_ID
							INNER JOIN
								(
								SELECT	B.WO_No
										, MAX(E.CurrentEntityStateHistoryID) AS MIN_CurrentEntityStateHistoryID
								FROM DataPipe_PROD.dbo.EXMFLW_Entities E
									INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = E.Batch_ID
								WHERE E.Table_Ref = 'BATCH'
									AND E.CurrentBaseStateID <> 33
								GROUP BY B.WO_No
								) M ON M.WO_No = B.WO_No
									AND M.MIN_CurrentEntityStateHistoryID = E.CurrentEntityStateHistoryID
					) ESH ON ESH.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS

			WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
				AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CLOSED', 'CANCELLED', 'VERBAL', 'REQUESTED')
				AND WOH.[Service_type] IN ('AUDIO', 'MMP', 'XRAY', 'DATASVCS', 'PROSVCS', 'COTTON DUST')
				AND (WOH.invoiced = 0
					OR (WOH.Reported = 0 AND WOH.invoiced = 1))
				--AND WOH.[account administrator] <> 'RENO.BIANCO'
				--and woh.No_ in ('553147', '546201')
		) X
		WHERE RPR_Revenue > 0
			AND Overall_Aging >= @PARM_DAYS
) T
	INNER JOIN #TBL_REASONCODES C ON C.Reason_Code = T.Reason_Code
GROUP BY T.Reason_Code
		, BackgroundColor
		, C.Department
ORDER BY C.Department
*/
