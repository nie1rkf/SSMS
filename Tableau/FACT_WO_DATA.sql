USE [EXM_DW001]
GO

/****** Object:  StoredProcedure [dbo].[DIM_UPDATE_001]    Script Date: 5/6/2020 8:36:43 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE PROC [dbo].[sp_FACT_WO_DATA] 
AS 
BEGIN 

	DECLARE @PARM_START	DATETIME
	DECLARE @PARM_STOP	DATETIME

	SET @PARM_START	= (SELECT FullDate FROM dbo.DIM_DATES WHERE FullDate = DATEADD(DAY, -210, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))))
	SET @PARM_STOP	= (SELECT FullDate FROM dbo.DIM_DATES WHERE FullDate = (SELECT MAX(FullDate) FROM dbo.DIM_DATES))

	--SELECT @PARM_START, @PARM_STOP	

	DECLARE @PARM_BACKLOG_START	DATETIME
	DECLARE @PARM_BACKLOG_STOP	DATETIME
	SET @PARM_BACKLOG_START		= DATEADD(MONTH, -12, @PARM_START)
	SET @PARM_BACKLOG_STOP		= (SELECT MIS_Reports.dbo.uf_NAV_AccountingPeriodStop(GETDATE()))

	--======================================================================================================================================================
	-- Delete any WO's that have been deleted from EXM_NAVISION.dbo.[Examinetics$Work Order Header]
	PRINT 'Delete any WOs that have been deleted from EXM_NAVISION.dbo.[Examinetics$Work Order Header]:  ' + CONVERT(VARCHAR, GETDATE(), 22)
	DELETE
	FROM dbo.FACT_WO_DATA
	WHERE WO_No NOT IN (SELECT No_ COLLATE Latin1_General_100_CI_AS FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header])

	--======================================================================================================================================================
	-- Delete any WO's that have their Service Data greater than the MAX date in the dbo.DIM_DATES table
	PRINT 'Delete any WOs that have their Service Data greater than the MAX date in the dbo.DIM_DATES table:  ' + CONVERT(VARCHAR, GETDATE(), 22)
	-- Delete any OHS Resources first before deleting the WO
	DELETE
	FROM [dbo].[FACT_RSE_OHS_DATA]
	WHERE WO_ID IN (
	SELECT ID --, WO_No
	FROM dbo.FACT_WO_DATA
	WHERE WO_No IN (SELECT No_ COLLATE Latin1_General_100_CI_AS
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
						INNER JOIN dbo.FACT_WO_DATA WO ON WO.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
						INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
						INNER JOIN dbo.DIM_DATES D
							INNER JOIN
								(
									SELECT	MAX(FullDate) AS MAX_FullDate
									FROM dbo.DIM_DATES
								) DTE ON DTE.MAX_FullDate = D.FullDate
							ON D.FullDate < S.Service_Date))

	DELETE
	FROM dbo.FACT_WO_DATA
	WHERE WO_No IN (SELECT No_ COLLATE Latin1_General_100_CI_AS
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
						INNER JOIN dbo.FACT_WO_DATA WO ON WO.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
						INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
						INNER JOIN dbo.DIM_DATES D
							INNER JOIN
								(
									SELECT	MAX(FullDate) AS MAX_FullDate
									FROM dbo.DIM_DATES
								) DTE ON DTE.MAX_FullDate = D.FullDate
							ON D.FullDate < S.Service_Date)

	--======================================================================================================================================================
	-- UPDATE WO information in the dbo.FACT_WO_DATA table
	PRINT 'UPDATE WO information in the dbo.FACT_WO_DATA table:  ' + CONVERT(VARCHAR, GETDATE(), 22)
	UPDATE DIM
	SET DIM.WOStatus_ID				= N.WOStatus_ID
		, DIM.ReasonCode_ID			= N.ReasonCode_ID
		, DIM.DateKey				= N.DateKey
		, DIM.Service_Start_Date	= N.Service_Start_Date
		, DIM.Service_End_Date		= N.Service_End_Date
		, DIM.Customer_ID			= N.Customer_ID
		, DIM.CSC_ID				= N.CSC_ID
		, DIM.ServiceType_ID		= N.ServiceType_ID
		, DIM.SourceType_ID			= N.SourceType_ID
		, DIM.DeptCode_ID			= N.DeptCode_ID
		, DIM.Region_ID				= N.Region_ID
		, DIM.New_Customer			= N.New_Customer
		, DIM.PriorWO_ID			= N.PriorWO_ID
		, DIM.NUT_program			= N.NUT_program
		, DIM.Months_To_Reschedule	= N.Months_To_Reschedule
		, DIM.RPR_Revenue			= N.RPR_Revenue
		, DIM.RPR_Clearance_Revenue	= N.RPR_Clearance_Revenue
		, DIM.RPR_Revenue_Invoiced	= N.RPR_Revenue_Invoiced
		, DIM.RPR_Revenue_NonInvoiced	= N.RPR_Revenue_NonInvoiced
		, DIM.RSE_OHS_Days			= N.RSE_OHS_Days	
		, DIM.RSE_UNIT_Days			= N.RSE_UNIT_Days
		, DIM.WOL_OHS_Days			= N.WOL_OHS_Days	
		, DIM.WOL_UNIT_Days			= N.WOL_UNIT_Days
	FROM dbo.FACT_WO_DATA DIM
		INNER JOIN
			(
				SELECT	WO_No
						, COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR, WOStatus_ID)))),'') + '~'
							+ COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR, ReasonCode_ID)))),'') + '~'
							+ COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR, DateKey)))),'') + '~'
							+ COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR(27), Service_Start_Date)))),'') + '~'
							+ COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR(27), Service_End_Date)))),'') + '~'
							+ COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR, Customer_ID)))),'') + '~'
							+ COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR, CSC_ID)))),'') + '~'
							+ COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR, ServiceType_ID)))),'') + '~'
							+ COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR, SourceType_ID)))),'') + '~'
							+ COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR, DeptCode_ID)))),'') + '~'
							+ COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR, Region_ID)))),'') + '~'
							+ COALESCE(UPPER(LTRIM(RTRIM(New_Customer))),'') + '~'
							+ COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR, PriorWO_ID)))),'') + '~'
							+ COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR, NUT_program)))),'') + '~'
							+ COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR, Months_To_Reschedule)))),'') + '~'
							+ COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR, RPR_Revenue)))),'') + '~'
							+ COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR, RPR_Clearance_Revenue)))),'') + '~'
							+ COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR, RPR_Revenue_Invoiced)))),'') + '~'
							+ COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR, RPR_Revenue_NonInvoiced)))),'') + '~'
							+ COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR, RSE_OHS_Days)))),'') + '~'
							+ COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR, RSE_UNIT_Days)))),'') + '~'
							+ COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR, WOL_OHS_Days)))),'') + '~'
							+ COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR, WOL_UNIT_Days)))),'') AS Current_CompSTR
				FROM dbo.FACT_WO_DATA
			) C ON C.WO_No = DIM.WO_No
		INNER JOIN
			(
				SELECT	WOH.No_							COLLATE Latin1_General_100_CI_AS AS WO_No
						, WOSTATUS.ID					AS WOStatus_ID
						, RC.ID							AS ReasonCode_ID
						, DTE.DateKey					AS DateKey
						, S.Service_Start_Date			AS Service_Start_Date
						, S.Service_End_Date			AS Service_End_Date
						, CUS.ID						AS Customer_ID
						, COALESCE(CSC.ID, 38)			AS CSC_ID -- 38 = Unknown CSC
						, COALESCE(ST.ID, 1)			AS ServiceType_ID
						, COALESCE(SO.ID, CSO.ID, 1)	AS SourceType_ID
						, CUS.SourceType				AS CUS_SourceType
						, DEPT.ID						AS DeptCode_ID
						, REG.ID						AS Region_ID
						, WOH.[New Customer]			COLLATE Latin1_General_100_CI_AS AS New_Customer
						, PWO.ID						AS PriorWO_ID
						, WOH.NUT_program				AS NUT_program
						, WOH.[Months to Reschedule]	AS Months_To_Reschedule
						, COALESCE(REV.RPR_Revenue, 0)				AS RPR_Revenue
						, COALESCE(REV.RPR_Clearance_Revenue, 0)	AS RPR_Clearance_Revenue
						, COALESCE(REV.RPR_Revenue_Invoiced, 0)		AS RPR_Revenue_Invoiced
						, COALESCE(REV.RPR_Revenue_NonInvoiced, 0)	AS RPR_Revenue_NonInvoiced
						, COALESCE(RSE.RSE_UNIT_Days, 0)			AS RSE_UNIT_Days
						, COALESCE(RSE.RSE_OHS_Days, 0)				AS RSE_OHS_Days
						, COALESCE(WOL.WOL_UNIT_Days, 0)			AS WOL_UNIT_Days
						, COALESCE(WOL.WOL_OHS_Days, 0)				AS WOL_OHS_Days
						, COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR, WOSTATUS.ID)))),'') + '~'
							+ COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR, RC.ID	)))),'') + '~'
							+ COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR, DTE.DateKey)))),'') + '~'
							+ COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR(27), S.Service_Start_Date)))),'') + '~'
							+ COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR(27), S.Service_End_Date)))),'') + '~'
							+ COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR, CUS.ID)))),'') + '~'
							+ COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR, COALESCE(CSC.ID, 38))))),'') + '~'		-- 38 = Unknown CSC
							+ COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR, COALESCE(ST.ID, 1))))),'') + '~'			-- 1 = Unknown Service Type
							+ COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR, COALESCE(SO.ID, CSO.ID, 1))))),'') + '~'	-- Customer or WO from unknown source
							+ COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR, DEPT.ID)))),'') + '~'
							+ COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR, REG.ID)))),'') + '~'
							+ COALESCE(UPPER(LTRIM(RTRIM(WOH.[New Customer]))),'') + '~'
							+ COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR, PWO.ID)))),'') + '~'
							+ COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR, WOH.NUT_program)))),'') + '~'
							+ COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR, WOH.[Months to Reschedule])))),'') + '~'
							+ COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR, COALESCE(REV.RPR_Revenue, 0))))),'') + '~'
							+ COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR, COALESCE(REV.RPR_Clearance_Revenue, 0))))),'') + '~'
							+ COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR, COALESCE(REV.RPR_Revenue_Invoiced, 0))))),'') + '~'
							+ COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR, COALESCE(REV.RPR_Revenue_NonInvoiced, 0))))),'') + '~'
							+ COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR, COALESCE(RSE.RSE_OHS_Days, 0))))),'') + '~'
							+ COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR, COALESCE(RSE.RSE_UNIT_Days, 0))))),'') + '~'
							+ COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR, COALESCE(WOL.WOL_OHS_Days, 0))))),'') + '~'
							+ COALESCE(UPPER(LTRIM(RTRIM(CONVERT(VARCHAR, COALESCE(WOL.WOL_UNIT_Days, 0))))),'') AS NEW_CompSTR
			FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
				INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S 
						LEFT OUTER JOIN [dbo].[DIM_WOSTATUS] WOSTATUS ON WOSTATUS.WO_Status = S.WO_Status COLLATE Latin1_General_100_CI_AS
					ON S.WO_No = WOH.No_
				INNER JOIN dbo.FACT_WO_DATA WO ON WO.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
				INNER JOIN dbo.DIM_DATES DTE ON DTE.FullDate = S.Service_Date
				LEFT OUTER JOIN dbo.DIM_ACCTADMIN CSC ON CSC.UserID = WOH.[Account Administrator] COLLATE Latin1_General_100_CI_AS
				LEFT OUTER JOIN dbo.DIM_SERVICETYPE ST ON ST.Service_Type = WOH.Service_Type COLLATE Latin1_General_100_CI_AS
				LEFT OUTER JOIN dbo.DIM_SOURCETYPE SO ON SO.Source_Type = WOH.Source COLLATE Latin1_General_100_CI_AS
				LEFT OUTER JOIN dbo.DIM_REASONCODES RC ON RC.Reason_Code = WOH.[Reason Code] COLLATE Latin1_General_100_CI_AS
				LEFT OUTER JOIN dbo.DIM_DEPARTMENT DEPT ON DEPT.CODE = WOH.department_code COLLATE Latin1_General_100_CI_AS
				LEFT OUTER JOIN dbo.DIM_REGION REG ON REG.REGION_NO = WOH.region_no COLLATE Latin1_General_100_CI_AS
				INNER JOIN dbo.DIM_CUSTOMERS CUS 
						LEFT OUTER JOIN dbo.DIM_SOURCETYPE CSO ON CSO.Source_Type = CUS.SourceType
						--INNER JOIN dbo.DIM_CUSTOMERS CUS1 ON CUS1.Company_No = CUS.Company_No
					ON CUS.Customer_No = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS
				LEFT OUTER JOIN dbo.FACT_WO_DATA PWO ON PWO.WO_No = WOH.[Prior Work Order No_] COLLATE Latin1_General_100_CI_AS
				-- RPR_Revenue
				LEFT OUTER JOIN
					(
						SELECT	B.WO_No
								, CONVERT(DEC(10,2), ROUND(SUM(B.RPR_Revenue_Invoiced), 2))		AS RPR_Revenue_Invoiced
								, CONVERT(DEC(10,2), ROUND(SUM(B.RPR_Revenue_NonInvoiced), 2))	AS RPR_Revenue_NonInvoiced
								, CONVERT(DEC(10,2), ROUND(SUM(B.RPR_Clearance_Revenue), 2))	AS RPR_Clearance_Revenue
								, CONVERT(DEC(10,2), ROUND(SUM(B.RPR_Revenue), 2))				AS RPR_Revenue
						FROM
						(
							SELECT	WO_No
									, CASE	WHEN WOL_Billing_Option = 'BILLABLE' AND WOL_Invoice = 1 
											THEN WOL_BestLineItemTotal * WOL_Price ELSE 0 END AS RPR_Revenue_Invoiced
									, CASE	WHEN WOL_Billing_Option = 'BILLABLE' AND WOL_Invoice = 0 
											THEN WOL_BestLineItemTotal * WOL_Price ELSE 0 END AS RPR_Revenue_NonInvoiced
									, CASE	WHEN WOL_Billing_Option = 'BILLABLE' 
											THEN WOL_BestLineItemTotal * RPR_Clearance_Revenue ELSE 0 END AS RPR_Clearance_Revenue
									, CASE	WHEN WOL_Billing_Option = 'BILLABLE' 
											THEN WOL_BestLineItemTotal * WOL_Price ELSE 0 END AS RPR_Revenue
							FROM
							(
								SELECT	WOH.No_ AS WO_No
										, S.WO_Status
										, ISNULL(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
														CASE	WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
															WHEN WOL.[No_ Invoiced] > 0 THEN WOL.[No_ Invoiced] 
															ELSE WOL.[No_ Completed] END 
													, CASE	WHEN (WOL.[No_ Completed] > 0) THEN WOL.[No_ Completed]
															WHEN (WOL.[No_ Invoiced] > 0) THEN WOL.[No_ Invoiced]
															WHEN (WOL.invoice_ready > 0) THEN WOL.invoice_ready
															WHEN (WOL.[No_ Serviced] > 0) THEN WOL.[No_ Serviced]
															WHEN (WOL.[No_ Scheduled] > 0) THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END) AS WOL_BestLineItemTotal
										, WOL.Price AS WOL_Price
										, WOL.[Billing Option]	AS WOL_Billing_Option
										, CASE WHEN WOL.[Invoice No_] <> '' THEN 1 ELSE 0 END AS WOL_Invoice
										, CASE WHEN WOH.service_type NOT IN ('AUDIO','NESS','DATASVCS','PROSVCS','OTHER') THEN 0 ELSE
												CASE WHEN WOL.[Type] = 'PANEL' AND WOL.[No_] IN (SELECT clearance_item FROM MIS_Reports.dbo.uv_NAV_CON_Clearance WHERE compare = 'PANEL')
														OR WOL.[Type] = 'TEST' AND WOL.[No_] IN (SELECT clearance_item FROM MIS_Reports.dbo.uv_NAV_CON_Clearance WHERE compare = 'TEST') THEN WOL.Price ELSE 0 END END AS RPR_Clearance_Revenue
								FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
									INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
									INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
							) T
						) B	
						GROUP BY B.WO_No
					) REV ON REV.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
				-- RSE_OHS_Days & RSE_UNIT_Days
				LEFT OUTER JOIN
					(
						SELECT 	WO_No
								, CONVERT(DEC(10,1), SUM(RSE_OHS_Days)) AS RSE_OHS_Days
								, CONVERT(DEC(10,1), SUM(RSE_UNIT_Days)) AS RSE_UNIT_Days
						FROM
						(
							SELECT	WO_No
									, CASE WHEN RSE_Type = 1 THEN SUM(CASE WHEN Shift_Duration <= Contract_Day THEN 0.5 ELSE 1.0 END) ELSE 0 END AS RSE_OHS_Days
									, CASE WHEN RSE_Type = 2 THEN SUM(CASE WHEN Shift_Duration <= Contract_Day THEN 0.5 ELSE 1.0 END) ELSE 0 END AS RSE_UNIT_Days
							FROM
							(
								SELECT	RSE.[Work Order No_] AS WO_No
										, RSE.Type AS RSE_Type
										, RSE.No_ AS RSE_No
										, CASE WHEN YEAR(RSE.Date) <> 1753 THEN DATEADD(DAY, 0, DATEDIFF(DAY, 0, RSE.Date)) ELSE NULL END AS Shift_Day
										--, MIS_Reports.dbo.uf_NAV_Contract_DayHours(0.5, WOH.[Customer No_], WOH.[Service Start Date], 1) AS Contract_Day
										, CC.HDAY_Hrs AS Contract_Day
										, SUM(COALESCE(MIS_Reports.dbo.uf_NAV_TimeDuration(RSE.[screening_start], RSE.[screening_stop]), 0)) AS Shift_Duration
								FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
									INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
										INNER JOIN EXM_DW001.dbo.DIM_CUSTOMERS C ON C.Customer_No = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS
										INNER JOIN EXM_DW001.dbo.DIM_CONTRACTS CC ON CC.Customer_ID = C.ID
											ON WOH.No_ = RSE.[Work Order No_]
								WHERE RSE.Purpose = 'SHIFT'
									AND RSE.No_ <> ''
								GROUP BY RSE.[Work Order No_]
									, RSE.Type
									, RSE.No_
									--, WOH.[Customer No_]
									--, WOH.[Service Start Date]
									, CASE WHEN YEAR(RSE.Date) <> 1753 THEN DATEADD(DAY, 0, DATEDIFF(DAY, 0, RSE.Date)) ELSE NULL END
									, CC.HDAY_Hrs
							) A
							GROUP BY WO_No
									, RSE_Type
						) B
						GROUP BY B.WO_No
					) RSE ON RSE.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
				-- WOL_OHS_Days & WOL_Unit_Days
				LEFT OUTER JOIN
					(
						SELECT	WO_No
								, CONVERT(DEC(10,1), SUM(WOL_Unit_Days))	AS WOL_Unit_Days
								, CONVERT(DEC(10,1), SUM(WOL_OHS_Days))		AS WOL_OHS_Days
						FROM
						(
							SELECT	WO_No
									, CASE	WHEN WO_Status NOT IN ('CANCELLED', 'LOST') AND WOL_Type = 'CHARGE' AND (WOL_Item LIKE '%DAY-%' OR WOL_Item = 'XRAY MOBILE' OR WOL_Item LIKE 'COVID SCR%') 
											THEN CASE WHEN WOL_Item LIKE 'HDAY-%' THEN WOL_BestLineItemTotal * .5 ELSE WOL_BestLineItemTotal END ELSE 0 END AS WOL_Unit_Days
									, CASE	WHEN WO_Status NOT IN ('CANCELLED', 'LOST') AND WOL_Type = 'CHARGE' AND (WOL_Item LIKE '%DAY-%' OR WOL_Item IN ('XRAY MOBILE', 'TECH FEE') OR WOL_Item LIKE 'COVID TECH%') 
											THEN CASE WHEN WOL_Item LIKE 'HDAY-%' THEN (WOL_BestLineItemTotal * Charge_OHS_day) * .5 ELSE WOL_BestLineItemTotal * Charge_OHS_day END ELSE 0 END AS WOL_OHS_Days
							FROM
							(
								SELECT	WOH.No_ AS WO_No
										, S.WO_Status
										, WOL.Type AS WOL_Type
										, WOL.No_ AS WOL_Item
										, ISNULL(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
														CASE	WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
															WHEN WOL.[No_ Invoiced] > 0 THEN WOL.[No_ Invoiced] 
															ELSE WOL.[No_ Completed] END 
													, CASE	WHEN (WOL.[No_ Completed] > 0) THEN WOL.[No_ Completed]
															WHEN (WOL.[No_ Invoiced] > 0) THEN WOL.[No_ Invoiced]
															WHEN (WOL.invoice_ready > 0) THEN WOL.invoice_ready
															WHEN (WOL.[No_ Serviced] > 0) THEN WOL.[No_ Serviced]
															WHEN (WOL.[No_ Scheduled] > 0) THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END) AS WOL_BestLineItemTotal
										, CHARGE.OHS_day AS Charge_OHS_day
								FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
									INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
									INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
									LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Charge Code] CHARGE ON CHARGE.Code = WOL.No_
							) T
						) B	
						GROUP BY B.WO_No
					) WOL ON WOL.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS		
			) N ON N.WO_No = DIM.WO_No
	WHERE C.Current_CompSTR <> N.New_CompSTR COLLATE Latin1_General_100_CI_AS
	--======================================================================================================================================================
	-- INSERT new WO's into dbo.FACT_WO_DATA table
	PRINT 'INSERT new WOs into dbo.FACT_WO_DATA table:  ' + CONVERT(VARCHAR, GETDATE(), 22)
	INSERT INTO dbo.FACT_WO_DATA (WO_No, WOStatus_ID, ReasonCode_ID, DateKey, Service_Start_Date, Service_End_Date, Customer_ID, CSC_ID
										, ServiceType_ID, SourceType_ID, DeptCode_ID, Region_ID, New_Customer, PriorWO_ID, NUT_program, Months_To_Reschedule
										, RPR_Revenue, RPR_Clearance_Revenue, RPR_Revenue_Invoiced, RPR_Revenue_NonInvoiced, RSE_UNIT_Days, RSE_OHS_Days, WOL_UNIT_Days, WOL_OHS_Days)
		SELECT	WOH.No_ AS WO_No
				, WOSTATUS.ID AS WOStatus_ID
				, RC.ID AS ReasonCode_ID
				, DTE.DateKey
				, S.Service_Start_Date
				, S.Service_End_Date
				, CUS.ID AS Customer_ID
				, COALESCE(CSC.ID, 38) AS CSC_ID -- 38 = Unknown CSC
				, ST.ID AS ServiceType_ID
				, SO.ID AS SourceType_ID
				, DEPT.ID AS DeptCode_ID
				, REG.ID AS Region_ID
				, WOH.[New Customer] AS New_Customer
				, PWO.ID AS PriorWO_ID
				, WOH.NUT_program
				, WOH.[Months to Reschedule] AS Months_To_Reschedule
				, COALESCE(REV.RPR_Revenue, 0)				AS RPR_Revenue
				, COALESCE(REV.RPR_Clearance_Revenue, 0)	AS RPR_Clearance_Revenue
				, COALESCE(REV.RPR_Revenue_Invoiced, 0)		AS RPR_Revenue_Invoiced
				, COALESCE(REV.RPR_Revenue_NonInvoiced, 0)	AS RPR_Revenue_NonInvoiced
				, COALESCE(RSE.RSE_UNIT_Days, 0)			AS RSE_UNIT_Days
				, COALESCE(RSE.RSE_OHS_Days, 0)				AS RSE_OHS_Days
				, COALESCE(WOL.WOL_UNIT_Days, 0)			AS WOL_UNIT_Days
				, COALESCE(WOL.WOL_OHS_Days, 0)				AS WOL_OHS_Days
		FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S 
					LEFT OUTER JOIN [dbo].[DIM_WOSTATUS] WOSTATUS ON WOSTATUS.WO_Status = S.WO_Status COLLATE Latin1_General_100_CI_AS
				ON S.WO_No = WOH.No_
			INNER JOIN dbo.DIM_DATES DTE ON DTE.FullDate = S.Service_Date
			LEFT OUTER JOIN dbo.DIM_ACCTADMIN CSC ON CSC.UserID = WOH.[Account Administrator] COLLATE Latin1_General_100_CI_AS
			LEFT OUTER JOIN dbo.DIM_SERVICETYPE ST ON ST.Service_Type = WOH.Service_Type COLLATE Latin1_General_100_CI_AS
			LEFT OUTER JOIN dbo.DIM_SOURCETYPE SO ON SO.Source_Type = WOH.Source COLLATE Latin1_General_100_CI_AS
			LEFT OUTER JOIN dbo.DIM_REASONCODES RC ON RC.Reason_Code = WOH.[Reason Code] COLLATE Latin1_General_100_CI_AS
			LEFT OUTER JOIN dbo.DIM_DEPARTMENT DEPT ON DEPT.CODE = WOH.department_code COLLATE Latin1_General_100_CI_AS
			LEFT OUTER JOIN dbo.DIM_REGION REG ON REG.REGION_NO = WOH.region_no COLLATE Latin1_General_100_CI_AS
			INNER JOIN dbo.DIM_CUSTOMERS CUS ON CUS.Customer_No = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS
			LEFT OUTER JOIN dbo.FACT_WO_DATA PWO ON PWO.WO_No = WOH.[Prior Work Order No_] COLLATE Latin1_General_100_CI_AS
			LEFT OUTER JOIN dbo.FACT_WO_DATA DIM ON DIM.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
			LEFT OUTER JOIN
				(
					SELECT	B.WO_No
							, CONVERT(DEC(10,2), ROUND(SUM(B.RPR_Revenue), 2))				AS RPR_Revenue
							, CONVERT(DEC(10,2), ROUND(SUM(B.RPR_Clearance_Revenue), 2))	AS RPR_Clearance_Revenue
							, CONVERT(DEC(10,2), ROUND(SUM(B.RPR_Revenue_Invoiced), 2))		AS RPR_Revenue_Invoiced
							, CONVERT(DEC(10,2), ROUND(SUM(B.RPR_Revenue_NonInvoiced), 2))	AS RPR_Revenue_NonInvoiced
					FROM
					(
						SELECT	WO_No
								, CASE	WHEN WOL_Billing_Option = 'BILLABLE' 
										THEN WOL_BestLineItemTotal * WOL_Price ELSE 0 END AS RPR_Revenue
								, CASE	WHEN WOL_Billing_Option = 'BILLABLE' 
										THEN WOL_BestLineItemTotal * RPR_Clearance_Revenue ELSE 0 END AS RPR_Clearance_Revenue
								, CASE	WHEN WOL_Billing_Option = 'BILLABLE' AND WOL_Invoice = 1 
										THEN WOL_BestLineItemTotal * WOL_Price ELSE 0 END AS RPR_Revenue_Invoiced
								, CASE	WHEN WOL_Billing_Option = 'BILLABLE' AND WOL_Invoice = 0 
										THEN WOL_BestLineItemTotal * WOL_Price ELSE 0 END AS RPR_Revenue_NonInvoiced
						FROM
						(
							SELECT	WOH.No_ AS WO_No
									, S.WO_Status
									, ISNULL(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
												CASE	WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
														WHEN WOL.[No_ Invoiced] > 0 THEN WOL.[No_ Invoiced] 
														ELSE WOL.[No_ Completed] END 
												, CASE	WHEN (WOL.[No_ Completed] > 0) THEN WOL.[No_ Completed]
														WHEN (WOL.[No_ Invoiced] > 0) THEN WOL.[No_ Invoiced]
														WHEN (WOL.invoice_ready > 0) THEN WOL.invoice_ready
														WHEN (WOL.[No_ Serviced] > 0) THEN WOL.[No_ Serviced]
														WHEN (WOL.[No_ Scheduled] > 0) THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END) AS WOL_BestLineItemTotal
									, WOL.Price AS WOL_Price
									, WOL.[Billing Option]	AS WOL_Billing_Option
									, CASE WHEN WOL.[Invoice No_] <> '' THEN 1 ELSE 0 END AS WOL_Invoice
									, CASE WHEN WOH.service_type NOT IN ('AUDIO','NESS','DATASVCS','PROSVCS','OTHER') THEN 0 ELSE
											CASE WHEN WOL.[Type] = 'PANEL' AND WOL.[No_] IN (SELECT clearance_item FROM MIS_Reports.dbo.uv_NAV_CON_Clearance WHERE compare = 'PANEL')
													OR WOL.[Type] = 'TEST' AND WOL.[No_] IN (SELECT clearance_item FROM MIS_Reports.dbo.uv_NAV_CON_Clearance WHERE compare = 'TEST') THEN WOL.Price ELSE 0 END END AS RPR_Clearance_Revenue
							FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
								INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
								INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
						) T
					) B	
					GROUP BY B.WO_No
				) REV ON REV.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
			-- RSE_OHS_Days & RSE_UNIT_Days
			LEFT OUTER JOIN
				(
					SELECT 	WO_No
							, SUM(RSE_OHS_Days) AS RSE_OHS_Days
							, SUM(RSE_UNIT_Days) AS RSE_UNIT_Days
					FROM
					(
						SELECT	WO_No
								, CASE WHEN RSE_Type = 1 THEN SUM(CASE WHEN Shift_Duration <= Contract_Day THEN 0.5 ELSE 1.0 END) ELSE 0 END AS RSE_OHS_Days
								, CASE WHEN RSE_Type = 2 THEN SUM(CASE WHEN Shift_Duration <= Contract_Day THEN 0.5 ELSE 1.0 END) ELSE 0 END AS RSE_UNIT_Days
						FROM
						(
							SELECT	RSE.[Work Order No_] AS WO_No
									, RSE.Type AS RSE_Type
									, RSE.No_ AS RSE_No
									, CASE WHEN YEAR(RSE.Date) <> 1753 THEN DATEADD(DAY, 0, DATEDIFF(DAY, 0, RSE.Date)) ELSE NULL END AS Shift_Day
									, CC.HDAY_Hrs AS Contract_Day
									, SUM(COALESCE(MIS_Reports.dbo.uf_NAV_TimeDuration(RSE.[screening_start], RSE.[screening_stop]), 0)) AS Shift_Duration
							FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
								INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
									INNER JOIN EXM_DW001.dbo.DIM_CUSTOMERS C ON C.Customer_No = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS
									INNER JOIN EXM_DW001.dbo.DIM_CONTRACTS CC ON CC.Customer_ID = C.ID
										ON WOH.No_ = RSE.[Work Order No_]
							WHERE RSE.Purpose = 'SHIFT'
								AND RSE.No_ <> ''
							GROUP BY RSE.[Work Order No_]
								, RSE.Type
								, RSE.No_
								, CASE WHEN YEAR(RSE.Date) <> 1753 THEN DATEADD(DAY, 0, DATEDIFF(DAY, 0, RSE.Date)) ELSE NULL END
								, CC.HDAY_Hrs
						) A
						GROUP BY WO_No
								, RSE_Type
					) B
					GROUP BY B.WO_No
				) RSE ON RSE.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
			-- WOL_OHS_Days & WOL_Unit_Days
			LEFT OUTER JOIN
				(
					SELECT	WO_No
							, CONVERT(DEC(10,1), SUM(WOL_Unit_Days))	AS WOL_Unit_Days
							, CONVERT(DEC(10,1), SUM(WOL_OHS_Days))		AS WOL_OHS_Days
					FROM
					(
						SELECT	WO_No
								, CASE	WHEN WO_Status NOT IN ('CANCELLED', 'LOST') AND WOL_Type = 'CHARGE' AND (WOL_Item LIKE '%DAY-%' OR WOL_Item = 'XRAY MOBILE' OR WOL_Item LIKE 'COVID SCR%') 
										THEN CASE WHEN WOL_Item LIKE 'HDAY-%' THEN WOL_BestLineItemTotal * .5 ELSE WOL_BestLineItemTotal END ELSE 0 END AS WOL_Unit_Days
								, CASE	WHEN WO_Status NOT IN ('CANCELLED', 'LOST') AND WOL_Type = 'CHARGE' AND (WOL_Item LIKE '%DAY-%' OR WOL_Item IN ('XRAY MOBILE', 'TECH FEE') OR WOL_Item LIKE 'COVID TECH%') 
										THEN CASE WHEN WOL_Item LIKE 'HDAY-%' THEN (WOL_BestLineItemTotal * Charge_OHS_day) * .5 ELSE WOL_BestLineItemTotal * Charge_OHS_day END ELSE 0 END AS WOL_OHS_Days
						FROM
						(
							SELECT	WOH.No_ AS WO_No
									, S.WO_Status
									, WOL.Type AS WOL_Type
									, WOL.No_ AS WOL_Item
									, ISNULL(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
													CASE	WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
														WHEN WOL.[No_ Invoiced] > 0 THEN WOL.[No_ Invoiced] 
														ELSE WOL.[No_ Completed] END 
												, CASE	WHEN (WOL.[No_ Completed] > 0) THEN WOL.[No_ Completed]
														WHEN (WOL.[No_ Invoiced] > 0) THEN WOL.[No_ Invoiced]
														WHEN (WOL.invoice_ready > 0) THEN WOL.invoice_ready
														WHEN (WOL.[No_ Serviced] > 0) THEN WOL.[No_ Serviced]
														WHEN (WOL.[No_ Scheduled] > 0) THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END) AS WOL_BestLineItemTotal
									, CHARGE.OHS_day AS Charge_OHS_day
							FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
								INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
								INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
								LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Charge Code] CHARGE ON CHARGE.Code = WOL.No_
						) T
					) B	
					GROUP BY B.WO_No
				) WOL ON WOL.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
		WHERE (S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
			OR (S.Service_Date BETWEEN @PARM_BACKLOG_START AND @PARM_BACKLOG_STOP AND S.WO_Status IN ('OPEN', 'REQUESTED', 'VERBAL')))
			AND WOH.[Customer No_] NOT IN ('100000', '100001', '100010', '100012')
			AND DIM.ID IS NULL
END 



GO


