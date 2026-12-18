USE [EXM_NAVISION]
GO

/****** Object:  View [dbo].[uv_OnDemand_WO_Header]    Script Date: 6/2/2022 9:19:19 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO






alter VIEW [dbo].[uv_OnDemand_WO_Header]
AS

	SELECT	SCP.No_					AS Salux_Customer_Program_No
			, C.[Company No_]		AS Company_No
			, C.[Company Name]		AS Company_Name
			, SCP.Customer_No		AS Customer_No
			, C.Name				AS Customer_Name
			, CTR.Contract_No		AS Contract_No
			--, CASE WHEN NULLIF(CTR.Contract_No, '') IS NOT NULL THEN 'Y' ELSE 'N' END	AS Contract_Flag
			--, CASE WHEN NULLIF(CTR.Contract_No, '') = 'DEFAULT' THEN 'Y' END	AS Contract_Flag
			, CON.facility_po
			, CON.global_po_no
			, WOC.Customer_PO
			--, CASE WHEN CON.facility_po = 1 THEN 'Yes' ELSE 'No' END	AS PO_Required
			--, CASE WHEN CON.facility_po = 1 AND COALESCE(NULLIF(WOC.Customer_PO, ''), NULLIF(CON.global_po_no, ''))	IS NOT NULL THEN 'Yes' END AS PO_OnFile
			, S.WO_Status			AS WO_Status
			, SCP.[Work Order No_]	AS WO_No
			, NULLIF(SCP.[Start Date], '17530101')	AS Program_Start_Date
			, NULLIF(SCP.[End Date], '17530101')		AS Program_End_Date
			, NULLIF(S.Service_Start_Date, '17530101')	AS Service_Start_Date
			, NULLIF(S.Service_End_Date, '17530101')	AS Service_End_Date
			, NULL					AS OnDemand_Tier_Type
			, SCP.[Tier Level]		AS OnDemand_Tier
			, SCP.[Included Hearing Test Count]	AS Included_Tests
			--, D.Tests_Count			AS Tests_Received
			--, TEL.Tests_Count		AS Tele_Tech_Tests_Received
			, CASE WHEN SCP.[Tele Tech Enabled] = 1 THEN 'Y' ELSE NULL END AS Tele_Tech_Enabled
			, CASE WHEN SCP.[Proceed Authorized] = 1 THEN 'Y' ELSE NULL END AS Proceed_Authorized
			, NULL AS Tele_Tech_Sessions
			, CONVERT(DEC(10,2), MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(SCP.[Work Order No_], 1, 0)) AS RPR_Revenue
			, NULLIF(WOH.date_shipped, '17530101')	AS Date_Shipped
			, NULLIF(WOH.date_returned, '17530101')	AS Date_Returned

			, C.[Salesperson Code]		AS Sales_Manager
			, NULLIF(SCP.[Ship-to Contact No_], '') AS Ship_To_ContactNo
			, SHIP.Name			AS Ship_To_ContactName
			, SHIP.[E-Mail]		AS ShipToContactEmail
			, SHIP.[Phone No_]	AS ShipToContactPhone
			, SHIP.Address		AS ShipToContactAddress
			, SHIP.City			AS ShipToContactCity
			, SHIP.County		AS ShipToContactState
			, SHIP.[Post Code]	AS ShipToContactZipCode


			--, CASE	WHEN NULLIF(SHIP.Address, '') IS NULL OR NULLIF(SHIP.City, '') IS NULL OR NULLIF(SHIP.County, '') IS NULL 
			--		THEN NULL 
			--		ELSE SHIP.Address + ' ' + SHIP.City + ', ' + SHIP.County + ' ' + SHIP.[Post Code] END AS ShipToContactFullAddress
			, BILL.Name	AS Bill_To_ContactName
			, BILL.[E-Mail]	AS Bill_To_ContactEmail
			, BILL.[Phone No_]	AS Bill_To_ContactPhone
	FROM dbo.Examinetics$EXM_SaluxCustomerProgram SCP
		INNER JOIN dbo.[Examinetics$Work Order Header] WOH 
				INNER JOIN dbo.[Examinetics$Work Order Customers] WOC ON WOC.[Work Order No_] = WOH.No_
																			AND WOC.[Customer No_] = WOH.[Customer No_]
			ON WOH.No_ = SCP.[Work Order No_]

		INNER JOIN dbo.Examinetics$Contact C ON C.No_ = SCP.Customer_No
		INNER JOIN dbo.Examinetics$Customer CUS 
				--LEFT OUTER JOIN dbo.Examinetics$Contact SITE ON SITE.No_ = CUS.[Site Contact No_]
				LEFT OUTER JOIN dbo.Examinetics$Contact BILL ON BILL.No_ = CUS.[Billing Contact No_]
				--LEFT OUTER JOIN dbo.Examinetics$Contact RPT ON RPT.No_ = CUS.[Report-To Contact No_]
			ON CUS.No_ = SCP.Customer_No
		LEFT OUTER JOIN dbo.Examinetics$Contact SHIP ON SHIP.No_ = SCP.[Ship-to Contact No_]
		LEFT OUTER JOIN MIS_Reports.dbo.Tableau_DimContracts CTR 
				INNER JOIN dbo.Examinetics$Contract CON ON CON.contract_no = CTR.Contract_No COLLATE Latin1_General_100_CI_AS
			ON CTR.Customer_No = SCP.Customer_No COLLATE Latin1_General_100_CI_AS
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = SCP.[Work Order No_]

GO


