--/****** Script for SelectTopNRows command from SSMS  ******/
--SELECT TOP (1000) [Contract_No]
--      ,[Customer_No]
--      ,[Company_No]
--	  , MIS_Reports.dbo.uf_NAV_Contract_ForDate ([Customer_No], '1/1/2022')
--  FROM [MIS_Reports].[dbo].[Tableau_DimContracts2022]
--  where Customer_No = '286724'


--select * from EXM_NAVISION.dbo.Examinetics$Contract where contract_no = '127087'

TRUNCATE TABLE [MIS_Reports].[dbo].[Tableau_DimContracts2022]

INSERT INTO [MIS_Reports].[dbo].[Tableau_DimContracts2022]
	SELECT	MIS_Reports.dbo.uf_NAV_Contract_ForDate (WOH.[Customer No_], WOH.[Service Start Date]) AS [Contract_No]
			, WOH.[Customer No_]
			, C.[Company No_] AS [Company_No]
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
	WHERE WOH.service_type IN ('AUDIO', 'COTTON DUST', 'MMP', 'XRAY')
		AND YEAR(S.Service_Date) = 2022
