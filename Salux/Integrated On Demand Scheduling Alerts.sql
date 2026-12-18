USE [EXM_NAVISION]
GO

/****** Object:  View [dbo].[uv_OnDemand_WO_Header]    Script Date: 7/24/2023 2:34:55 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


alter VIEW [dbo].[uv_OnDemand_Integrated_WOs]
AS

	SELECT	CASE WHEN NOT OD.[Service Start Date] BETWEEN WOH.[Service Start Date] AND DATEADD(DAY, 5, WOH.[Service Start Date]) THEN '[Warning - OD START DATE]' ELSE '' END 
				+ CASE WHEN OD.Region_No <> '101017' THEN '[REGION:' + OD.Region_Name + ']'	ELSE '' END 
				+ CASE WHEN isSTRCustomer.[Customer No_] IS NOT NULL AND OD.Customer_No  IS NULL THEN '[No Related WO Found]' ELSE '' END AS ScheduleAlert
			--, CASE WHEN WOH.[Customer No_] = WOC.[Customer No_] THEN 'P' ELSE 'A' END AS PrimaryCust
			, DATEDIFF(DAY, WOH.[Service Start Date], OD.[Service Start Date]) Span
			, C.[Company No_]		AS Company_No
			, C.[Company Name]		AS Company_Name
			, WOH.[Customer No_]	AS Customer_No
			, WOH.[Customer Name]	AS Customer_Name
			, CASE WHEN WOH.[Customer No_] <> WOC.[Customer No_] THEN WOC.[Customer No_] ELSE '' END AS AdditionalWoCust
			, WOH.no_				AS WO_No
			, WOH.[Account Administrator]  AS CSC
			, WOH.service_type		AS Service_Type
			, S.WO_Status			AS WO_Status
			, WOH.[Reason Code]		AS Reason_Code
			, WOH.[Service Start Date]	AS Service_Start_Date
			, WOH.[Service End Date]	AS Service_End_Date
			, RM.name				AS Region_Name 
			, WOH.Source			AS WO_Source
			, '~~~' sep
			, OD.WO_No				AS OD_WO_No
			, OD.CSC				AS OD_CSC
			, OD.Service_Type		AS OD_Service_Type
			, OD.WO_Status			AS OD_WO_Status
			, OD.[Service Start Date]	AS OD_Service_Start_Date
			, OD.[Service End Date]		AS OD_Service_End_Date
			, OD.Region_Name		AS OD_Region_Name
			, OD.Source				AS OD_WO_Source
			, OD.[Tier Level]		AS OD_TierLevel
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		INNER JOIN EXM_NAVISION.dbo.Examinetics$region_mgmt RM on RM.region_no = WOH.region_no
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Customers] WOC on WOC.[Work Order No_] = WOH.no_ 
		INNER JOIN	
			(
				SELECT DISTINCT WOC.[Customer No_]
				FROM  EXM_NAVISION.dbo.[Examinetics$Work Order Customers] WOC 
					INNER JOIN EXM_NAVISION.dbo.Examinetics$EXM_SaluxCustomerProgram SCP ON SCP.[Work Order No_] = WOC.[Work Order No_]
				WHERE SCP.[Tier Level] IN ('TIER 6','SALUX TIER RENTAL', 'TIER 0', 'SALUX TIER TRIAL' )
			) isSTRCustomer ON isSTRCustomer.[Customer No_] = WOC.[Customer No_]
		LEFT OUTER JOIN
			(
				select WOH.[Customer No_]		AS Customer_No
						, WOH.[Customer Name]	AS Customer_Name
						, WOC.[Customer No_]	AS WOC_Customer
						, WOH.No_				AS WO_No
						, WOH.Source			AS Source
						, WOH.service_type		AS Service_Type
						, S.WO_Status
						, WOH.[Service Start Date]
						, WOH.[Service End Date]
						, WOH.region_no AS Region_No
						, SCP.[Tier Level]
						, RM.name AS Region_Name
						, WOH.[Account Administrator]  AS CSC
						, CASE WHEN WOH.[Customer No_] <> WOC.[Customer No_] THEN 1 ELSE 0 end as AdditionalCustomer
				FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
					INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
					INNER JOIN EXM_NAVISION.dbo.Examinetics$region_mgmt RM ON RM.region_no = WOH.region_no
					INNER JOIN EXM_NAVISION.dbo.Examinetics$EXM_SaluxCustomerProgram SCP ON SCP.[Work Order No_] = WOH.no_
					INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Customers] WOC ON WOC.[Work Order No_] = WOH.no_ 
				WHERE SCP.[Tier Level] in ('TIER 6','SALUX TIER RENTAL', 'TIER 0', 'SALUX TIER TRIAL' )
					AND S.WO_Status NOT IN ('LOST', 'CLOSED', 'CANCELLED')
			) OD ON OD.WOC_Customer = WOC.[Customer No_]
				--AND OD.CSC = WOH.[Account Administrator]
				AND (WOH.[Service Start Date] BETWEEN DATEADD(MONTH, -12, OD.[Service Start Date]) AND DATEADD(MONTH, 12, od.[Service Start Date])
					OR OD.[Service Start Date] BETWEEN DATEADD(MONTH, -12, WOH.[Service Start Date]) AND DATEADD(MONTH, 12, WOH.[Service Start Date]))
	WHERE WOH.service_type in ('Audio','Audio NT','MMP','XRAY')
		AND WOH.[Service Start Date] >= '20220101'
		AND NOT(WOH.lost = 1 AND WOH.[Reason Code] = 'ON DEMAND')
		AND S.WO_Status NOT IN ('LOST', 'CLOSED', 'CANCELLED')
GO
