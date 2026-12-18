IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	[Company_No]					VARCHAR(20)
	, [Contract_Customer_No]		VARCHAR(20)
	, [Customer_No]					VARCHAR(20)
	, [Contract_No]					VARCHAR(20)
	, Start_Date					DATETIME
	, End_Date						DATETIME
	, WO_No							VARCHAR(20)
	, [Contract_Regular_Hours]		DEC(5,1)
	, [Contract_Half_Day_Hours]		DEC(5,1)
)
	
INSERT INTO #TBL_TEMP
	SELECT	C.[Company No_] AS [Company_No]
			, CTR.customer_no AS [Contract_Customer_No]
			, WOH.[Customer No_] AS [Customer_No]
			, CTR.contract_no AS [Contract_No]
			, CTR.start_date AS Start_Date
			, CTR.end_date AS End_Date
			, WOH.No_ AS WO_No
			, CONVERT(DEC(5,1), regular_hrs) AS [Contract_Regular_Hours]
			, CONVERT(DEC(5,1), half_day) AS [Contract_Half_Day_Hours]
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contract CTR ON CTR.customer_no = WOH.[Customer No_]
														AND WOH.[Service Start Date] BETWEEN CTR.start_date AND CTR.end_date
		LEFT OUTER JOIN EXM_DW001.dbo.vw_BI_WO_Data DIM ON DIM.WO_No = WOH.No_
	WHERE CTR.customer_no = WOH.[Customer No_]
		AND DIM.WO_No IS NULL

INSERT INTO EXM_DW001.dbo.BI_Contracts
	SELECT	C.[Company No_] AS [Company_No]
			, CTR.customer_no AS [Contract_Customer_No]
			, WOH.[Customer No_] AS [Customer_No]
			, CTR.contract_no AS [Contract_No]
			, CTR.start_date AS Start_Date
			, CTR.end_date AS End_Date
			, WOH.No_ AS WO_No
			, CONVERT(DEC(5,1), regular_hrs) AS [Contract_Regular_Hours]
			, CONVERT(DEC(5,1), half_day) AS [Contract_Half_Day_Hours]
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contract CTR ON CHARINDEX(CTR.customer_no, C.hierarchy_parent COLLATE Latin1_General_100_CI_AS) > 0
														AND WOH.[Service Start Date] BETWEEN CTR.start_date AND CTR.end_date
		LEFT OUTER JOIN EXM_DW001.dbo.vw_BI_WO_Data DIM ON DIM.WO_No = WOH.No_
	WHERE CTR.customer_no <> WOH.[Customer No_]
		AND DIM.WO_No IS NULL

