/*
DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_RUNDATE	VARCHAR(20)
DECLARE @PARM_CANCEL_FEE VARCHAR(20)
DECLARE @PARM_SERVICES	VARCHAR(20)

SET @PARM_START		= '3/23/2025'
SET @PARM_STOP		= '4/26/2025'
SET @PARM_RUNDATE	= 'SERVICED'
SET @PARM_CANCEL_FEE = 'CANCELLED'
--==================================================================================================================
--EXAM_WO_Cancellation Cancellation Detail
--==================================================================================================================
IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	WO_No				VARCHAR(20)
	, CSC				VARCHAR(65)
	, CSC_FIRST_NAME	VARCHAR(65)
	, Service_Type		VARCHAR(20)
	, Customer_Name		VARCHAR(50)
	, WO_Status			VARCHAR(20)
	, Service_Wk_Label	VARCHAR(10)
	, Cancelled_Wk_Label	VARCHAR(10)
	, Service_Start_Date	DATETIME
	, Cancelled_Date	DATETIME
	, Reason_Code		VARCHAR(20)
	, Source			VARCHAR(20)
	, Unit_No			VARCHAR(20)
	, RPR_revenue		DEC(10,2)
	, Cancelled_Fee		DEC(10,2)
	, Cancelled_After	VARCHAR(2)
	, WOL_OHS_Days		DEC(10,1)
	, Document_Type		VARCHAR(20)
	, Invoice_No		VARCHAR(20)
	, Invoice_Date		DATETIME
	, Posting_Date		DATETIME
	, Posting_Amt		DEC(10,2)
	, Prior_WO_No		VARCHAR(20)
	, Prior_WO_Date		DATETIME
	, Test_Categories		VARCHAR(200)
)

INSERT INTO #TBL_TEMP
	SELECT	WOH.No_									AS WO_No
			, WOH.[Account Administrator]			AS CSC
			, CASE	WHEN CHARINDEX('.', WOH.[Account Administrator]) > 0 
					THEN LEFT(WOH.[Account Administrator], CHARINDEX('.', WOH.[Account Administrator]) - 1) + ' ' + SUBSTRING(WOH.[Account Administrator], CHARINDEX('.', WOH.[Account Administrator]) + 1, 1)
					ELSE WOH.[Account Administrator] END AS CSC_FIRST_NAME
			, WOH.Service_Type						AS Service_Type
			, WOH.[Customer Name]					AS Customer_Name
			, S.WO_Status
			, 'P'  + CONVERT(VARCHAR(2), D1.AccountingPeriodNumber) + '-Wk' + CONVERT(VARCHAR(4), D1.AccountingPeriodWeek - M1.MIN_AccountingPeriodWeek + 1) AS Service_Wk_Label
			, 'P'  + CONVERT(VARCHAR(2), D.AccountingPeriodNumber) + '-Wk' + CONVERT(VARCHAR(4), D.AccountingPeriodWeek - M.MIN_AccountingPeriodWeek + 1) AS Cancelled_Wk_Label
			, WOH.[Service Start Date]				AS Service_Start_Date
			, WOH.[date_cancelled]					AS Cancelled_Date
			, COALESCE(NULLIF(WOH.[reason code], ''), 'NO REASON')	AS Reason_Code
			, WOH.Source							AS Source
			, RSE.Unit_No							AS Unit_No
			, CONVERT(DEC(10,2), COALESCE(WOL.RPR_revenue, 0))	AS RPR_revenue
			, CONVERT(DEC(10,2), COALESCE(WOL.Cancelled_Fee, 0))	AS Cancelled_Fee
			, CASE WHEN DATEDIFF(DAY, WOH.[Service Start Date], WOH.[date_cancelled]) > 0 THEN 'Y' ELSE 'N' END AS Cancelled_After
			, OHS.WOL_OHS_Days
			, INV.Document_Type
			, INV.Invoice_No
			, INV.Invoice_Date
			, INV.Posting_Date
			, INV.Posting_Amt
			, COALESCE((SELECT No_ 
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] 
					WHERE No_ = WOH.[Prior Work Order No_] 
						AND service_type = WOH.service_type)
					, (	SELECT	TOP 1 A.No_ 
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] A 
							INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S1 ON S1.WO_No = A.No_
						WHERE (S1.WO_Status = 'CLOSED' OR A.Cancelled = 1)
							AND A.[Customer No_] = WOH.[Customer No_]
							AND A.service_type NOT IN ('DATASVCS', 'PROSVCS') --= WOH.service_type
							AND A.[Service Start Date] < WOH.[Service Start Date]
							AND A.variance <> 'MAKEUP'
						ORDER BY A.[Service Start Date] DESC)) AS Prior_WO_No
			, COALESCE((SELECT [Service Start Date] 
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] 
					WHERE No_ = WOH.[Prior Work Order No_] 
						AND service_type = WOH.service_type)
					, (	SELECT	TOP 1 S1.Service_Date
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] A 
							INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S1 ON S1.WO_No = A.No_
						WHERE (S1.WO_Status = 'CLOSED' OR A.Cancelled = 1)
							AND A.[Customer No_] = WOH.[Customer No_]
							AND A.service_type NOT IN ('DATASVCS', 'PROSVCS') --= WOH.service_type
							AND A.[Service Start Date] < WOH.[Service Start Date]
							AND A.variance <> 'MAKEUP'
						ORDER BY A.[Service Start Date] DESC)) AS Prior_WO_Date
			, WOL1.Description	AS Test_Categories
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL1 ON WOL1.[Work Order No_] = WOH.No_
								AND ((WOL1.Type IN ('PANEL', 'TEST') AND WOH.service_type <> 'ON DEMAND')
								OR  (WOL1.Type = 'CHARGE' AND WOH.service_type = 'ON DEMAND'))
		LEFT OUTER JOIN EXM_NAVISION.dbo.uv_WO_Prev_WOs WOP ON WOP.WO_No = WOH.No_
		-- Cancelled Date Pd-Wk
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D 
				INNER JOIN 
					(
						SELECT	AccountingPeriodYear
								, AccountingPeriodNumber
								, MIN(AccountingPeriodWeek) AS MIN_AccountingPeriodWeek
						FROM MIS_Reports.dbo.Tableau_DimDate
						GROUP BY AccountingPeriodYear
								, AccountingPeriodNumber
					) M ON M.AccountingPeriodYear = D.AccountingPeriodYear
						AND M.AccountingPeriodNumber = D.AccountingPeriodNumber
			ON D.FullDate = WOH.[date_cancelled]
		-- Service Date Pd-Wk
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D1 
				INNER JOIN 
					(
						SELECT	AccountingPeriodYear
								, AccountingPeriodNumber
								, MIN(AccountingPeriodWeek) AS MIN_AccountingPeriodWeek
						FROM MIS_Reports.dbo.Tableau_DimDate
						GROUP BY AccountingPeriodYear
								, AccountingPeriodNumber
					) M1 ON M1.AccountingPeriodYear = D1.AccountingPeriodYear
						AND M1.AccountingPeriodNumber = D1.AccountingPeriodNumber
			ON D1.FullDate = WOH.[Service Start Date]
		-- RPR Revenue
		LEFT OUTER JOIN
			(
				SELECT	[Work Order No_] AS WO_No
						, SUM(CASE WHEN No_ NOT LIKE '%CANCEL%' THEN Amount ELSE 0 END) AS RPR_revenue
						, SUM(CASE WHEN No_ LIKE '%CANCEL%' THEN Amount ELSE 0 END) AS Cancelled_Fee
				FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line]
				GROUP BY [Work Order No_]
			) WOL ON WOL.WO_No = WOH.No_
		-- WOL_OHS_Days & WOL_Unit_Days
		LEFT OUTER JOIN
			(
				SELECT	WO_No
						, CONVERT(DEC(10,1), SUM(WOL_OHS_Days))		AS WOL_OHS_Days
				FROM
				(
					SELECT	WO_No
							, CASE	WHEN (WOL_Item LIKE '%DAY-%' OR WOL_Item IN ('XRAY MOBILE', 'TECH FEE') OR WOL_Item LIKE 'COVID TECH%') 
									THEN CASE WHEN WOL_Item LIKE 'HDAY-%' THEN (WOL_BestLineItemTotal * Charge_OHS_day) * .5 ELSE WOL_BestLineItemTotal * Charge_OHS_day END ELSE 0 END AS WOL_OHS_Days
					FROM
					(
						SELECT	WOH.No_ AS WO_No
								, WOL.No_ AS WOL_Item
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
								, CHARGE.OHS_day AS Charge_OHS_day
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
							INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
							LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Charge Code] CHARGE ON CHARGE.Code = WOL.No_
						WHERE WOL.Type = 'CHARGE'
					) T
				) B	
				GROUP BY B.WO_No
			) OHS ON OHS.WO_No = WOH.No_
		LEFT OUTER JOIN
			(
				SELECT	DISTINCT [Work Order No_] AS WO_No
						, No_ AS Unit_No
				FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry]
				WHERE Type = 2
					AND Purpose = 'SHIFT'
			) RSE ON RSE.WO_No = WOH.NO_	

		LEFT OUTER JOIN
			(
				SELECT	I.WO_No
						, I.Customer_No
						, P.Document_Type
						, I.Invoice_No
						, I.Invoice_Date
						, P.Posting_Date
						, P.Posting_Amt
				FROM
				(
					SELECT	DISTINCT WOL.[Work Order No_] AS WO_No
							, SIH.[Bill-to Customer No_] AS Customer_No
							, WOL.[Invoice No_] AS Invoice_No
							, SIH.[Posting Date] AS Invoice_Date
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL
						INNER JOIN EXM_NAVISION.dbo.[Examinetics$Sales Invoice Header] SIH ON SIH.[No_] = WOL.[Invoice No_]
				) I
					LEFT OUTER JOIN
						(
							SELECT	 CLE.[Customer No_] AS Customer_No
									, CLE.[Document No_] AS Invoice_No
									, CASE CLE.[Document Type]
										WHEN 0 THEN ''
										WHEN 1 THEN 'Payment'
										WHEN 2 THEN 'Invoice'
										WHEN 3 THEN 'Credit Memo' END AS Document_Type
									, X.Posting_Date
									, X.Posting_Amt
							FROM EXM_NAVISION.dbo.[Examinetics$Cust_ Ledger Entry] CLE
								INNER JOIN
									(
										SELECT	B.[Customer No_]	AS Customer_No
												, B.[Cust_ Ledger Entry No_] AS CLEN
												, B.[Posting Date]	AS Posting_Date
												, CONVERT(DEC(10,2), B.Amount) AS Posting_Amt
										FROM EXM_NAVISION.dbo.[Examinetics$Detailed Cust_ Ledg_ Entry] B
										WHERE B.[Entry Type] = 1
											AND B.[Document Type] = 2
									) X ON X.Customer_No = CLE.[Customer No_]
										AND X.CLEN = CLE.[Entry No_]
						) P ON P.Invoice_No = I.Invoice_No
							AND P.Customer_No = I.Customer_No
				) INV ON INV.WO_No = WOH.No_
				AND INV.Customer_No = WOH.[Customer No_]
	WHERE ((WOH.date_cancelled BETWEEN @PARM_START AND @PARM_STOP AND @PARM_RUNDATE = 'CANCELLED')
			OR (WOH.[Service Start Date] BETWEEN @PARM_START AND @PARM_STOP AND @PARM_RUNDATE = 'SERVICED')
			OR ((WOH.date_cancelled BETWEEN @PARM_START AND @PARM_STOP OR WOH.[Service Start Date] BETWEEN @PARM_START AND @PARM_STOP) AND @PARM_RUNDATE = 'ALL'))
		AND ((COALESCE(WOL.Cancelled_Fee,0) > 100 AND @PARM_CANCEL_FEE = 'CANCELLED') OR @PARM_CANCEL_FEE = 'ALL')
		AND WOH.Cancelled = 1
		AND WOH.service_type IN ('AUDIO', 'AUDIO NT', 'SSO') -- (@PARM_SERVICES)

--select * from #TBL_TEMP

SELECT	DISTINCT T.WO_No
		, T.CSC
		, T.CSC_FIRST_NAME
		, T.Service_Type				
		, T.Customer_Name
		, T.WO_Status
		, T.Service_Wk_Label
		, T.Cancelled_Wk_Label
		, T.Service_Start_Date
		, T.Cancelled_Date	
		, T.Reason_Code
		, T.Source
		, T.Unit_No
		, T.RPR_revenue		
		, T.Cancelled_Fee		
		, T.Cancelled_After
		, T.Invoice_No
		, T.Document_Type
		, T.Posting_Amt
		, T.WOL_OHS_Days
		, WOH.No_ AS NEW_WO_No
		, WOH.[Service Start Date] AS NEW_Service_Start_Date
		, S.WO_Status AS NEW_WO_Status
		, 'P'  + CONVERT(VARCHAR(2), D.AccountingPeriodNumber) + '-Wk' + CONVERT(VARCHAR(4), D.AccountingPeriodWeek - M.MIN_AccountingPeriodWeek + 1) AS NEW_WO_Service_Wk_Label
		, T.Prior_WO_No
		, T.Prior_WO_Date

		, STUFF((SELECT DISTINCT '|' + Description
				FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE 
				WHERE RSE.[Work Order No_] = T.Prior_WO_No COLLATE Latin1_General_100_CI_AS
					AND Type = 1
					AND Purpose = 'SHIFT'
				FOR XML PATH('')),1,1,'' ) AS Tech_List
			   
		, REPLACE(STUFF((SELECT DISTINCT '|' + Test_Categories
				FROM #TBL_TEMP 
				WHERE WO_No = T.WO_No
				FOR XML PATH('')),1,1,'' ), '&amp;', '&') AS Test_Categories

		 --CRM WO Notes
		, (SELECT TOP 1 Code FROM EXM_NAVISION.dbo.[Examinetics$Work Order Comment] WHERE [Document No_] = T.WO_No COLLATE Latin1_General_100_CI_AS AND Code IN ('CRM', 'CANCEL', 'CANCELLATION') ORDER BY [Date] DESC) AS CRM_Role
		--, STUFF((	SELECT DISTINCT '|' + Code
		--			FROM EXM_NAVISION.dbo.[Examinetics$Work Order Comment]
		--			WHERE [Document No_] = T.WO_No COLLATE Latin1_General_100_CI_AS
		--				AND Code IN ('CRM', 'CANCELLATION')
		--			FOR XML PATH('')),1,1,'') AS CRM_Role
		
		, (SELECT TOP 1 Comment FROM EXM_NAVISION.dbo.[Examinetics$Work Order Comment] WHERE [Document No_] = T.WO_No COLLATE Latin1_General_100_CI_AS AND Code IN ('CRM', 'CANCEL', 'CANCELLATION') ORDER BY [Date] DESC) AS CRM_Comments
		--, STUFF((	SELECT DISTINCT CHAR(10) + Comment
		--			FROM EXM_NAVISION.dbo.[Examinetics$Work Order Comment]
		--			WHERE [Document No_] = T.WO_No COLLATE Latin1_General_100_CI_AS
		--				AND Code IN ('CRM', 'CANCELLATION')
		--			FOR XML PATH('')),1,1,'') AS CRM_Comments
FROM #TBL_TEMP T
	LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
			INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			-- NEW WO Service Date Pd-Wk
			INNER JOIN MIS_Reports.dbo.Tableau_DimDate D 
					INNER JOIN 
						(
							SELECT	AccountingPeriodYear
									, AccountingPeriodNumber
									, MIN(AccountingPeriodWeek) AS MIN_AccountingPeriodWeek
							FROM MIS_Reports.dbo.Tableau_DimDate
							GROUP BY AccountingPeriodYear
									, AccountingPeriodNumber
						) M ON M.AccountingPeriodYear = D.AccountingPeriodYear
							AND M.AccountingPeriodNumber = D.AccountingPeriodNumber
				ON D.FullDate = WOH.[Service Start Date]
		ON WOH.[Prior Work Order No_] = T.WO_No COLLATE Latin1_General_100_CI_AS
ORDER BY T.Cancelled_Date
*/

/*
DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_RUNDATE	VARCHAR(20)
DECLARE @PARM_CANCEL_FEE VARCHAR(20)
DECLARE @PARM_SERVICES	VARCHAR(20)

SET @PARM_START		= '3/23/2025'
SET @PARM_STOP		= '4/26/2025'

--==================================================================================================================
--EXAM_WO_Partial_Cancellations - Discounts Detail
--==================================================================================================================
IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	WO_No				VARCHAR(20)
	, CSC				VARCHAR(65)
	, CSC_FIRST_NAME	VARCHAR(65)
	, Service_Type		VARCHAR(20)
	, Customer_Name		VARCHAR(50)
	, WO_Status			VARCHAR(20)
	, Service_Wk_Label	VARCHAR(10)
	, Service_Start_Date	DATETIME
	, Source			VARCHAR(20)
	, RPR_revenue		DEC(10,2)
	, WOL_OHS_Days		DEC(10,1)
	, WOL_No			VARCHAR(20)
	, Description		VARCHAR(200)
	, Test_Categories	VARCHAR(200)
	, ChangeDateTime	DATETIME
	, Amount			DEC(10,2)
	, Invoice_No		VARCHAR(20)
	, Department_Code	VARCHAR(20)
	, Division_Code		VARCHAR(20)
	, Prior_WO_No		VARCHAR(20)
	, Prior_WO_Date		DATETIME
	, Comment			VARCHAR(800)
)
--==================================================================================================================
--EXAM_WO_Partial_Cancellations - Discounts Detail
--==================================================================================================================
INSERT INTO #TBL_TEMP
	SELECT	WOH.No_									AS WO_No
			, WOH.[Account Administrator]			AS CSC
			, CASE	WHEN CHARINDEX('.', WOH.[Account Administrator]) > 0 
					THEN LEFT(WOH.[Account Administrator], CHARINDEX('.', WOH.[Account Administrator]) - 1) + ' ' + SUBSTRING(WOH.[Account Administrator], CHARINDEX('.', WOH.[Account Administrator]) + 1, 1)
					ELSE WOH.[Account Administrator] END AS CSC_FIRST_NAME
			, WOH.Service_Type						AS Service_Type
			, WOH.[Customer Name]					AS Customer_Name
			, S.WO_Status
			, 'P'  + CONVERT(VARCHAR(2), D1.AccountingPeriodNumber) + '-Wk' + CONVERT(VARCHAR(4), D1.AccountingPeriodWeek - M1.MIN_AccountingPeriodWeek + 1) AS Service_Wk_Label
			, WOH.[Service Start Date]				AS Service_Start_Date
			, WOH.Source							AS Source
			, CONVERT(DEC(10,2), COALESCE(RPR.RPR_Revenue, 0))	AS RPR_revenue
			, OHS.WOL_OHS_Days
			, WOL.No_ AS WOL_No
			, WOL.Description
			, WOL1.Description AS Test_Categories
			, CE.ChangeDateTime
			, CONVERT(DEC(10,2), WOL.Amount) AS Amount
			, WOL.[Invoice No_] AS Invoice_No
			, WOL.department_code	AS Department_Code
			, WOL.division_code	AS Division_Code
			, COALESCE((SELECT No_ 
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] 
					WHERE No_ = WOH.[Prior Work Order No_] 
						AND service_type = WOH.service_type)
					, (	SELECT	TOP 1 A.No_ 
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] A 
							INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S1 ON S1.WO_No = A.No_
						WHERE (S1.WO_Status = 'CLOSED' OR A.Cancelled = 1)
							AND A.[Customer No_] = WOH.[Customer No_]
							AND A.service_type NOT IN ('DATASVCS', 'PROSVCS') --= WOH.service_type
							AND A.[Service Start Date] < WOH.[Service Start Date]
							AND A.variance <> 'MAKEUP'
						ORDER BY A.[Service Start Date] DESC)) AS Prior_WO_No
			, COALESCE((SELECT [Service Start Date] 
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] 
					WHERE No_ = WOH.[Prior Work Order No_] 
						AND service_type = WOH.service_type)
					, (	SELECT	TOP 1 S1.Service_Date
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] A 
							INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S1 ON S1.WO_No = A.No_
						WHERE (S1.WO_Status = 'CLOSED' OR A.Cancelled = 1)
							AND A.[Customer No_] = WOH.[Customer No_]
							AND A.service_type NOT IN ('DATASVCS', 'PROSVCS') --= WOH.service_type
							AND A.[Service Start Date] < WOH.[Service Start Date]
							AND A.variance <> 'MAKEUP'
						ORDER BY A.[Service Start Date] DESC)) AS Prior_WO_Date

			, (SELECT TOP 1 Comment FROM EXM_NAVISION.dbo.[Examinetics$Work Order Comment] WHERE [Document No_] = WOH.No_ AND Code IN ('CRM', 'CANCEL') ORDER BY [Date] DESC) AS Comment
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL1 ON WOL1.[Work Order No_] = WOH.No_
													AND ((WOL1.Type IN ('PANEL', 'TEST') AND WOH.service_type <> 'ON DEMAND')
														OR  (WOL1.Type = 'CHARGE' AND WOH.service_type = 'ON DEMAND'))
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
							AND WOL.Type = 'CHARGE'
							AND WOL.No_ IN ('DISCOUNT', 'CANCEL', 'DISC-CANCELLATION', 'DISC-INCENTIVES', 'DISC-PRICING', 'DISC-SHARED TECH', 'DISC-SERVICE ISSUE')
		-- Service Date Pd-Wk
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D1 
				INNER JOIN 
					(
						SELECT	AccountingPeriodYear
								, AccountingPeriodNumber
								, MIN(AccountingPeriodWeek) AS MIN_AccountingPeriodWeek
						FROM MIS_Reports.dbo.Tableau_DimDate
						GROUP BY AccountingPeriodYear
								, AccountingPeriodNumber
					) M1 ON M1.AccountingPeriodYear = D1.AccountingPeriodYear
						AND M1.AccountingPeriodNumber = D1.AccountingPeriodNumber
			ON D1.FullDate = WOH.[Service Start Date]
		-- RPR Revenue
		LEFT OUTER JOIN
			(
				SELECT	[Work Order No_] AS WO_No
						, SUM(CASE WHEN No_ NOT LIKE '%CANCEL%' THEN Amount ELSE 0 END) AS RPR_revenue
						, SUM(CASE WHEN No_ LIKE '%CANCEL%' THEN Amount ELSE 0 END) AS Cancelled_Fee
				FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line]
				GROUP BY [Work Order No_]
			) RPR ON RPR.WO_No = WOH.No_
		-- WOL_OHS_Days & WOL_Unit_Days
		LEFT OUTER JOIN
			(
				SELECT	WO_No
						, CONVERT(DEC(10,1), SUM(WOL_OHS_Days))		AS WOL_OHS_Days
				FROM
				(
					SELECT	WO_No
							, CASE	WHEN (WOL_Item LIKE '%DAY-%' OR WOL_Item IN ('XRAY MOBILE', 'TECH FEE') OR WOL_Item LIKE 'COVID TECH%') 
									THEN CASE WHEN WOL_Item LIKE 'HDAY-%' THEN (WOL_BestLineItemTotal * Charge_OHS_day) * .5 ELSE WOL_BestLineItemTotal * Charge_OHS_day END ELSE 0 END AS WOL_OHS_Days
					FROM
					(
						SELECT	WOH.No_ AS WO_No
								, WOL.No_ AS WOL_Item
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
								, CHARGE.OHS_day AS Charge_OHS_day
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
							INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
							LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Charge Code] CHARGE ON CHARGE.Code = WOL.No_
						WHERE WOL.Type = 'CHARGE'
					) T
				) B	
				GROUP BY B.WO_No
			) OHS ON OHS.WO_No = WOH.No_
		LEFT OUTER JOIN
			(
				SELECT	[Primary Key Field 1 Value] AS WO_No
						, MAX(CONVERT(DATETIME, CONVERT(DATE, DATEADD(HOUR, - 5, [Date and Time])))) AS ChangeDateTime
				FROM EXM_NAVISION.dbo.[Examinetics$Change Log Entry] 
				WHERE [Table No_] = '50012' -- WOL
					AND [New Value] IN ('DISCOUNT', 'CANCEL', 'DISC-CANCELLATION', 'DISC-INCENTIVES', 'DISC-PRICING', 'DISC-SHARED TECH', 'DISC-SERVICE ISSUE')
				GROUP BY [Primary Key Field 1 Value]
		) CE ON CE.WO_No = WOH.No_
	WHERE WOH.[Service Start Date] BETWEEN @PARM_START AND @PARM_STOP
		AND S.WO_Status NOT IN ('LOST', 'CANCELLED', 'OPEN', 'VERBAL', 'REQUESTED')
		AND WOH.service_type IN ('AUDIO', 'AUDIO NT', 'SSO') -- (@PARM_SERVICES)


SELECT DISTINCT WO_No				
	   , CSC				
	   , CSC_FIRST_NAME	
	   , Service_Type		
	   , Customer_Name		
	   , WO_Status			
	   , Service_Wk_Label	
	   , Service_Start_Date
	   , Source			
	   , RPR_revenue		
	   , WOL_OHS_Days		
	   , WOL_No			
	   , Description		
		, REPLACE(STUFF((SELECT DISTINCT '|' + Test_Categories
				FROM #TBL_TEMP 
				WHERE WO_No = T.WO_No
				FOR XML PATH('')),1,1,'' ), '&amp;', '&') AS Test_Categories
	   , ChangeDateTime	
	   , Amount			
	   , Invoice_No		
	   , Department_Code	
	   , Division_Code		
		, STUFF((SELECT DISTINCT '|' + Description
				FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE 
				WHERE RSE.[Work Order No_] = T.Prior_WO_No COLLATE Latin1_General_100_CI_AS
					AND Type = 1
					AND Purpose = 'SHIFT'
				FOR XML PATH('')),1,1,'' ) AS Tech_List
	   , Prior_WO_No		
	   , Prior_WO_Date		
	   , Comment			
FROM #TBL_TEMP  T
ORDER BY ChangeDateTime
*/

DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_RUNDATE	VARCHAR(20)
DECLARE @PARM_CANCEL_FEE VARCHAR(20)
DECLARE @PARM_SERVICES	VARCHAR(20)

SET @PARM_START		= '3/23/2025'
SET @PARM_STOP		= '4/26/2025'
SET @PARM_RUNDATE	= 'SERVICED'
SET @PARM_CANCEL_FEE = 'CANCELLED'

--==================================================================================================================
--EXAM_Reason_Summary
--==================================================================================================================
SELECT	CASE WHEN CHARINDEX('.', WOH.[Account Administrator]) > 0 
			THEN LEFT(WOH.[Account Administrator], CHARINDEX('.', WOH.[Account Administrator]) - 1) + ' ' + SUBSTRING(WOH.[Account Administrator], CHARINDEX('.', WOH.[Account Administrator]) + 1, 1)
			ELSE WOH.[Account Administrator] END AS CSC_FIRST_NAME
			, COALESCE(NULLIF(WOH.[reason code], ''), 'NO REASON')	AS Reason_Code
			, COUNT(WOH.No_)						AS WO_CT
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
		-- Cancelled_Fee
		LEFT OUTER JOIN
			(
				SELECT	[Work Order No_] AS WO_No
						, SUM(CASE WHEN No_ = 'CANCEL' THEN Amount ELSE 0 END) AS Cancelled_Fee
				FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line]
				GROUP BY [Work Order No_]
			) WOL ON WOL.WO_No = WOH.No_
	WHERE ((WOH.date_cancelled BETWEEN @PARM_START AND @PARM_STOP AND @PARM_RUNDATE = 'CANCELLED')
			OR (WOH.[Service Start Date] BETWEEN @PARM_START AND @PARM_STOP AND @PARM_RUNDATE = 'SERVICED')
			OR ((WOH.date_cancelled BETWEEN @PARM_START AND @PARM_STOP OR WOH.[Service Start Date] BETWEEN @PARM_START AND @PARM_STOP) AND @PARM_RUNDATE = 'ALL'))
		AND ((COALESCE(WOL.Cancelled_Fee, 0) > 100 AND @PARM_CANCEL_FEE = 'CANCELLED') OR @PARM_CANCEL_FEE = 'ALL')
		AND WOH.Cancelled = 1
		AND WOH.service_type IN ('AUDIO', 'AUDIO NT', 'SSO') -- (@PARM_SERVICES)
	GROUP BY CASE WHEN CHARINDEX('.', WOH.[Account Administrator]) > 0 
			THEN LEFT(WOH.[Account Administrator], CHARINDEX('.', WOH.[Account Administrator]) - 1) + ' ' + SUBSTRING(WOH.[Account Administrator], CHARINDEX('.', WOH.[Account Administrator]) + 1, 1)
			ELSE WOH.[Account Administrator] END
			, WOH.[reason code]