DECLARE	@PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME

SET @PARM_START			= '1/1/2021'
SET @PARM_STOP			= '12/31/2021'

--SET @PARM_START			= '1/1/2021'
--SET @PARM_STOP			= '3/1/2021'

	SELECT WOH.[Account Administrator]			AS CSC
			, C.[Salesperson Code]				AS SalesPerson
			, C.[Company No_]					AS Company_No
			, C.[Company Name]					AS Company_Name
			, WOH.[Customer No_]				AS Customer_No
			, WOH.[Customer Name]				AS Customer_Name
			, C.City							AS Customer_City
			, C.County							AS Customer_State
			, C.[Post Code]						AS Customer_ZipCode
			, C.regulatory_agency				AS Regulatory_Agency
			, COALESCE(NULLIF(WOH.Source, ''), 'EXAMINETICS') AS WO_Source
			, WOH.No_							AS WO_No
			, STUFF((	SELECT CHAR(10) + LEFT(LTRIM(RTRIM(REPLACE(Description, '&', '/'))),30)
						FROM dbo.[Examinetics$Work Order Line]
						WHERE [Work Order No_] = WOH.No_
							AND Type IN ('PANEL', 'TEST', 'CHARGE')
							AND [No_ Scheduled] > 0
						ORDER BY [Line No_]
						FOR XML PATH('')),1,1,'') AS WOL_Description
			, STUFF((	SELECT CHAR(10) + CONVERT(VARCHAR, CONVERT(INT, [No_ Scheduled]))
						FROM dbo.[Examinetics$Work Order Line]
						WHERE [Work Order No_] = WOH.No_
							AND Type IN ('PANEL', 'TEST', 'CHARGE')
							AND [No_ Scheduled] > 0
						ORDER BY [Line No_]
						FOR XML PATH('')),1,1,'')	AS WOL_No_Scheduled
			, RM.name							AS Region_Name
			, S.WO_Status						AS WO_status
			, WOH.[Service Start Date]			AS Service_Start_Date
			, PREV.PREV_Service_Date			AS PREV_Service_Date
			, COALESCE(WOL.WOL_OHS_Days, 0)		AS WOL_OHS_Days
			, CON.[Name]						AS SiteCoord_Name
			, CON.[Phone No_]					AS SiteCoord_phone
			, CON.[E-Mail]						AS SiteCoord_email
			, COALESCE(CL.Client_OHS_Days, 0)	AS Client_LY_OHS_Days
			, COALESCE(CL.Client_OHS_HDays, 0)	AS Client_LY_OHS_HDays
			, COALESCE(CL1.Client_RPR_Revenue, 0)	AS Client_LY_RPR_Revenue
			, COALESCE(FAC.Facility_RPR_revenue, 0)	AS Facility_LY_RPR_revenue

			, CONT.contract_type				AS Contract_Type
			, CUST.[Payment Terms Code]			AS Payment_Terms
			, CONT.prior_contract_no			AS Prior_Contract_No
			, STUFF((	SELECT CHAR(10) + product_no
						FROM dbo.Examinetics$Pricing
						WHERE contract_no = CONT.prior_contract_no	
							AND type = 'CHARGE'
							AND CHARINDEX('HDAY', product_no) > 0
						ORDER BY product_no
						FOR XML PATH('')),1,1,'')	AS Prior_HDAY
			, STUFF((	SELECT CHAR(10) + '$' + CONVERT(VARCHAR, CONVERT(INT, price))
						FROM dbo.Examinetics$Pricing
						WHERE contract_no = CONT.prior_contract_no	
							AND type = 'CHARGE'
							AND CHARINDEX('HDAY', product_no) > 0
						ORDER BY product_no
						FOR XML PATH('')),1,1,'')	AS Prior_HDAY_Price
			, STUFF((	SELECT CHAR(10) + product_no
						FROM dbo.Examinetics$Pricing
						WHERE contract_no = CONT.prior_contract_no	
							AND type = 'CHARGE'
							AND product_no LIKE 'DAY- 4M%'
						ORDER BY product_no
						FOR XML PATH('')),1,1,'')	AS Prior_DAY_4M
			, STUFF((	SELECT CHAR(10) + '$' + CONVERT(VARCHAR, CONVERT(INT, price))
						FROM dbo.Examinetics$Pricing
						WHERE contract_no = CONT.prior_contract_no	
							AND type = 'CHARGE'
							AND product_no LIKE 'DAY- 4M%'
						ORDER BY product_no
						FOR XML PATH('')),1,1,'')	AS Prior_DAY_4M_Price
			, STUFF((	SELECT CHAR(10) + product_no
						FROM dbo.Examinetics$Pricing
						WHERE contract_no = CONT.prior_contract_no	
							AND type = 'CHARGE'
							AND product_no LIKE 'DAY- 8M%'
						ORDER BY product_no
						FOR XML PATH('')),1,1,'')	AS Prior_DAY_8M
			, STUFF((	SELECT CHAR(10) + '$' + CONVERT(VARCHAR, CONVERT(INT, price))
						FROM dbo.Examinetics$Pricing
						WHERE contract_no = CONT.prior_contract_no	
							AND type = 'CHARGE'
							AND product_no LIKE 'DAY- 8M%'
						ORDER BY product_no
						FOR XML PATH('')),1,1,'')	AS Prior_DAY_8M_Price
			, STUFF((	SELECT CHAR(10) + product_no
						FROM dbo.Examinetics$Pricing
						WHERE contract_no = CONT.prior_contract_no	
							AND type = 'CHARGE'
							AND CHARINDEX('XRAY', product_no) > 0
						ORDER BY product_no
						FOR XML PATH('')),1,1,'')	AS Prior_XRAY
			, STUFF((	SELECT CHAR(10) + '$' + CONVERT(VARCHAR, CONVERT(INT, price))
						FROM dbo.Examinetics$Pricing
						WHERE contract_no = CONT.prior_contract_no	
							AND type = 'CHARGE'
							AND CHARINDEX('XRAY', product_no) > 0
						ORDER BY product_no
						FOR XML PATH('')),1,1,'')	AS Prior_XRAY_Price
			, STUFF((	SELECT CHAR(10) + product_no
						FROM dbo.Examinetics$Pricing
						WHERE contract_no = CONT.prior_contract_no	
							AND type = 'CHARGE'
							AND CHARINDEX('TECH', product_no) > 0
						ORDER BY product_no
						FOR XML PATH('')),1,1,'')	AS Prior_TECH
			, STUFF((	SELECT CHAR(10) + '$' + CONVERT(VARCHAR, CONVERT(INT, price))
						FROM dbo.Examinetics$Pricing
						WHERE contract_no = CONT.prior_contract_no	
							AND type = 'CHARGE'
							AND CHARINDEX('TECH', product_no) > 0
						ORDER BY product_no
						FOR XML PATH('')),1,1,'')	AS Prior_TECH_Price

			, CONT.Contract_No					AS Current_Contract_No
			, STUFF((	SELECT CHAR(10) + product_no
						FROM dbo.Examinetics$Pricing
						WHERE contract_no = CONT.Contract_No	
							AND type = 'CHARGE'
							AND CHARINDEX('HDAY', product_no) > 0
						ORDER BY product_no
						FOR XML PATH('')),1,1,'')	AS Current_HDAY
			, STUFF((	SELECT CHAR(10) + '$' + CONVERT(VARCHAR, CONVERT(INT, price))
						FROM dbo.Examinetics$Pricing
						WHERE contract_no = CONT.Contract_No	
							AND type = 'CHARGE'
							AND CHARINDEX('HDAY', product_no) > 0
						ORDER BY product_no
						FOR XML PATH('')),1,1,'')	AS Current_HDAY_Price
			, STUFF((	SELECT CHAR(10) + product_no
						FROM dbo.Examinetics$Pricing
						WHERE contract_no = CONT.Contract_No	
							AND type = 'CHARGE'
							AND product_no LIKE 'DAY- 4M%'
						ORDER BY product_no
						FOR XML PATH('')),1,1,'')	AS Current_DAY_4M
			, STUFF((	SELECT CHAR(10) + '$' + CONVERT(VARCHAR, CONVERT(INT, price))
						FROM dbo.Examinetics$Pricing
						WHERE contract_no = CONT.Contract_No	
							AND type = 'CHARGE'
							AND product_no LIKE 'DAY- 4M%'
						ORDER BY product_no
						FOR XML PATH('')),1,1,'')	AS Current_DAY_4M_Price
			, STUFF((	SELECT CHAR(10) + product_no
						FROM dbo.Examinetics$Pricing
						WHERE contract_no = CONT.Contract_No	
							AND type = 'CHARGE'
							AND product_no LIKE 'DAY- 8M%'
						ORDER BY product_no
						FOR XML PATH('')),1,1,'')	AS Current_DAY_8M
			, STUFF((	SELECT CHAR(10) + '$' + CONVERT(VARCHAR, CONVERT(INT, price))
						FROM dbo.Examinetics$Pricing
						WHERE contract_no = CONT.Contract_No	
							AND type = 'CHARGE'
							AND product_no LIKE 'DAY- 8M%'
						ORDER BY product_no
						FOR XML PATH('')),1,1,'')	AS Current_DAY_8M_Price

			, STUFF((	SELECT CHAR(10) + product_no
						FROM dbo.Examinetics$Pricing
						WHERE contract_no = CONT.Contract_No	
							AND type = 'CHARGE'
							AND CHARINDEX('XRAY', product_no) > 0
						ORDER BY product_no
						FOR XML PATH('')),1,1,'')	AS Current_XRAY
			, STUFF((	SELECT CHAR(10) + '$' + CONVERT(VARCHAR, CONVERT(INT, price))
						FROM dbo.Examinetics$Pricing
						WHERE contract_no = CONT.Contract_No	
							AND type = 'CHARGE'
							AND CHARINDEX('XRAY', product_no) > 0
						ORDER BY product_no
						FOR XML PATH('')),1,1,'')	AS Current_XRAY_Price

			, STUFF((	SELECT CHAR(10) + product_no
						FROM dbo.Examinetics$Pricing
						WHERE contract_no = CONT.Contract_No	
							AND type = 'CHARGE'
							AND CHARINDEX('TECH', product_no) > 0
						ORDER BY product_no
						FOR XML PATH('')),1,1,'')	AS Current_TECH
			, STUFF((	SELECT CHAR(10) + '$' + CONVERT(VARCHAR, CONVERT(INT, price))
						FROM dbo.Examinetics$Pricing
						WHERE contract_no = CONT.Contract_No	
							AND type = 'CHARGE'
							AND CHARINDEX('TECH', product_no) > 0
						ORDER BY product_no
						FOR XML PATH('')),1,1,'')	AS Current_TECH_Price
			, STUFF((	SELECT CHAR(10) + product_no
						FROM dbo.Examinetics$Pricing
						WHERE contract_no = CONT.Contract_No	
							AND type = 'CHARGE'
							AND CHARINDEX('PHYS', product_no) > 0
						ORDER BY product_no
						FOR XML PATH('')),1,1,'')	AS Current_Physican
			, STUFF((	SELECT CHAR(10) + '$' + CONVERT(VARCHAR, CONVERT(INT, price))
						FROM dbo.Examinetics$Pricing
						WHERE contract_no = CONT.Contract_No	
							AND type = 'CHARGE'
							AND CHARINDEX('PHYS', product_no) > 0
						ORDER BY product_no
						FOR XML PATH('')),1,1,'')	AS Current_Physican_Price

			, FCONT.contract_no					AS Future_Contract_No
			--, CONVERT(DEC(10,2), (SELECT price FROM dbo.Examinetics$Pricing WHERE contract_no = FCONT.contract_no AND type = 'CHARGE' AND CHARINDEX('HDAY', product_no) > 0))	AS Future_HDAY 
			--, CONVERT(DEC(10,2), (SELECT price FROM dbo.Examinetics$Pricing WHERE contract_no = FCONT.contract_no AND type = 'CHARGE' AND product_no LIKE 'DAY- 4M%'))			AS Future_DAY_4M
			--, CONVERT(DEC(10,2), (SELECT price FROM dbo.Examinetics$Pricing WHERE contract_no = FCONT.contract_no AND type = 'CHARGE' AND product_no LIKE 'DAY- 8M%'))			AS Future_DAY_8M
			--, CONVERT(DEC(10,2), (SELECT price FROM dbo.Examinetics$Pricing WHERE contract_no = FCONT.contract_no AND type = 'CHARGE' AND CHARINDEX('TECH', product_no) > 0))	AS Future_TECH
			, STUFF((	SELECT CHAR(10) + product_no
						FROM dbo.Examinetics$Pricing
						WHERE contract_no = FCONT.Contract_No	
							AND type = 'CHARGE'
							AND CHARINDEX('HDAY', product_no) > 0
						ORDER BY product_no
						FOR XML PATH('')),1,1,'')	AS Future_HDAY
			, STUFF((	SELECT CHAR(10) + '$' + CONVERT(VARCHAR, CONVERT(INT, price))
						FROM dbo.Examinetics$Pricing
						WHERE contract_no = FCONT.Contract_No	
							AND type = 'CHARGE'
							AND CHARINDEX('HDAY', product_no) > 0
						ORDER BY product_no
						FOR XML PATH('')),1,1,'')	AS Future_HDAY_Price
			, STUFF((	SELECT CHAR(10) + product_no
						FROM dbo.Examinetics$Pricing
						WHERE contract_no = FCONT.Contract_No	
							AND type = 'CHARGE'
							AND product_no LIKE 'DAY- 4M%'
						ORDER BY product_no
						FOR XML PATH('')),1,1,'')	AS Future_DAY_4M
			, STUFF((	SELECT CHAR(10) + '$' + CONVERT(VARCHAR, CONVERT(INT, price))
						FROM dbo.Examinetics$Pricing
						WHERE contract_no = FCONT.Contract_No	
							AND type = 'CHARGE'
							AND product_no LIKE 'DAY- 4M%'
						ORDER BY product_no
						FOR XML PATH('')),1,1,'')	AS Future_DAY_4M_Price
			, STUFF((	SELECT CHAR(10) + product_no
						FROM dbo.Examinetics$Pricing
						WHERE contract_no = FCONT.Contract_No	
							AND type = 'CHARGE'
							AND product_no LIKE 'DAY- 8M%'
						ORDER BY product_no
						FOR XML PATH('')),1,1,'')	AS Future_DAY_8M
			, STUFF((	SELECT CHAR(10) + '$' + CONVERT(VARCHAR, CONVERT(INT, price))
						FROM dbo.Examinetics$Pricing
						WHERE contract_no = FCONT.Contract_No	
							AND type = 'CHARGE'
							AND product_no LIKE 'DAY- 8M%'
						ORDER BY product_no
						FOR XML PATH('')),1,1,'')	AS Future_DAY_8M_Price
			, STUFF((	SELECT CHAR(10) + product_no
						FROM dbo.Examinetics$Pricing
						WHERE contract_no = FCONT.Contract_No	
							AND type = 'CHARGE'
							AND CHARINDEX('XRAY', product_no) > 0
						ORDER BY product_no
						FOR XML PATH('')),1,1,'')	AS Future_XRAY
			, STUFF((	SELECT CHAR(10) + '$' + CONVERT(VARCHAR, CONVERT(INT, price))
						FROM dbo.Examinetics$Pricing
						WHERE contract_no = FCONT.Contract_No	
							AND type = 'CHARGE'
							AND CHARINDEX('XRAY', product_no) > 0
						ORDER BY product_no
						FOR XML PATH('')),1,1,'')	AS Future_XRAY_Price
			, STUFF((	SELECT CHAR(10) + product_no
						FROM dbo.Examinetics$Pricing
						WHERE contract_no = FCONT.Contract_No	
							AND type = 'CHARGE'
							AND CHARINDEX('TECH', product_no) > 0
						ORDER BY product_no
						FOR XML PATH('')),1,1,'')	AS Future_TECH
			, STUFF((	SELECT CHAR(10) + '$' + CONVERT(VARCHAR, CONVERT(INT, price))
						FROM dbo.Examinetics$Pricing
						WHERE contract_no = FCONT.Contract_No	
							AND type = 'CHARGE'
							AND CHARINDEX('TECH', product_no) > 0
						ORDER BY product_no
						FOR XML PATH('')),1,1,'')	AS Future_TECH_Price


	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN MIS_Reports.dbo.Tableau_DimContracts CC 
				INNER JOIN dbo.Examinetics$Contract CONT ON CONT.contract_no = CC.Contract_No COLLATE Latin1_General_100_CI_AS
					--INNER JOIN dbo.Examinetics$Pricing CP ON CP.contract_no = CONT.contract_no
					--							AND CP.type = 'CHARGE' AND CP.product_no LIKE 'HDAY%'
				LEFT OUTER JOIN dbo.Examinetics$Contract FCONT ON FCONT.prior_contract_no = CC.Contract_No COLLATE Latin1_General_100_CI_AS
			ON CC.Customer_No = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
		INNER JOIN dbo.[Examinetics$Customer] CUST
				LEFT OUTER JOIN dbo.Examinetics$Contact CON ON CON.No_ = CUST.[Site Contact No_]
			ON CUST.No_ = WOH.[Customer No_]
		LEFT OUTER JOIN dbo.[Examinetics$region_mgmt] RM ON RM.region_no = WOH.region_no
		LEFT OUTER JOIN 
			(	
				SELECT	WOH.[Customer No_]	AS Customer_No
						, S.Service_Date	AS PREV_Service_Date
				FROM dbo.[Examinetics$Work Order Header] WOH
					INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
					INNER JOIN
						(
							SELECT	WOH1.[Customer No_] AS Customer_No
									, MAX(S1.Service_Date) AS MAX_Service_Date
							FROM dbo.[Examinetics$Work Order Header] WOH1
								INNER JOIN dbo.uv_WO_Status S1 ON S1.WO_No = WOH1.No_
							WHERE S1.WO_Status NOT IN ('CANCELLED', 'LOST')
							GROUP BY WOH1.[Customer No_] 
						) M ON M.Customer_No = WOH.[Customer No_]
							AND M.MAX_Service_Date = S.Service_Date
			) PREV ON PREV.Customer_No = WOH.[Customer No_]

		-- WOL_OHS_Days & WOL_Unit_Days
		LEFT OUTER JOIN
			(
				SELECT	WO_No
						, CONVERT(DEC(10,1), SUM(WOL_OHS_Days))		AS WOL_OHS_Days
				FROM
				(
					SELECT	WO_No
							, CASE	WHEN WO_Status NOT IN ('CANCELLED', 'LOST') AND (WOL_Item LIKE '%DAY-%' OR WOL_Item IN ('XRAY MOBILE', 'TECH FEE') OR WOL_Item LIKE 'COVID TECH%') 
									THEN CASE WHEN WOL_Item LIKE 'HDAY-%' THEN (WOL_BestLineItemTotal * Charge_OHS_day) * .5 ELSE WOL_BestLineItemTotal * Charge_OHS_day END ELSE 0 END AS WOL_OHS_Days
					FROM
					(
						SELECT	WOH.No_ AS WO_No
								, S.WO_Status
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
							INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
							INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
							LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Charge Code] CHARGE ON CHARGE.Code = WOL.No_
						WHERE WOL.Type = 'CHARGE'
					) T
				) B	
				GROUP BY B.WO_No
			) WOL ON WOL.WO_No = WOH.No_

		-- Client RPR Revenue for last year
		LEFT OUTER JOIN
			(
				SELECT	Company_No
						, CONVERT(INT, ROUND(SUM(Client_RPR_revenue), 0))	AS Client_RPR_revenue
				FROM
				(
					SELECT	C.[Company No_] AS Company_No
							, WOH.No_ AS WO_No
							, CASE	WHEN Service_Type IN ('AUDIO', 'COTTON DUST') 
									THEN MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WO_No, 'OPEN', NULL, 'NON') 
									ELSE MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WO_No, 1, 0) END AS Client_RPR_revenue
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
						INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
						INNER JOIN dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
					WHERE YEAR(S.Service_Date) = YEAR('3/1/2021') - 1
						AND WOH.service_type IN ('AUDIO', 'COTTON DUST', 'MMP','XRAY') 
						AND S.WO_Status NOT IN ('CANCELLED', 'LOST')
				) T
				GROUP BY T.Company_No
			) CL1 ON CL1.Company_No = C.[Company No_]

		-- Facilty RPR Revenue for last year
		LEFT OUTER JOIN
			(
				SELECT	Customer_No
						, CONVERT(INT, ROUND(SUM(Facility_RPR_revenue), 0))	AS Facility_RPR_revenue
				FROM
				(
					SELECT	WOH.[Customer No_] AS Customer_No
							, WOH.No_ AS WO_No
							, CASE	WHEN Service_Type IN ('AUDIO', 'COTTON DUST') 
									THEN MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WO_No, 'OPEN', NULL, 'NON') 
									ELSE MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WO_No, 1, 0) END AS Facility_RPR_revenue
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
						INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
					WHERE YEAR(S.Service_Date) = YEAR('3/1/2021') - 1
						AND WOH.service_type IN ('AUDIO', 'COTTON DUST', 'MMP','XRAY') 
						AND S.WO_Status NOT IN ('CANCELLED', 'LOST')
				) T
				GROUP BY T.Customer_No
			) FAC ON FAC.Customer_No = WOH.[Customer No_]

		-- Client WOL_OHS_Days for last year
		LEFT OUTER JOIN
			(
				SELECT	Company_No
						, CONVERT(DEC(10,1), SUM(Client_OHS_Days))		AS Client_OHS_Days
						, CONVERT(DEC(10,1), SUM(Client_OHS_HDays))		AS Client_OHS_HDays
				FROM
				(
					SELECT	Company_No
							, WO_No
							, CASE	WHEN (WOL_Item LIKE '%DAY-%' OR WOL_Item IN ('XRAY MOBILE', 'TECH FEE') OR WOL_Item LIKE 'COVID TECH%') 
									THEN CASE WHEN WOL_Item NOT LIKE 'HDAY-%' THEN WOL_BestLineItemTotal * Charge_OHS_day END ELSE 0 END AS Client_OHS_Days
							, CASE	WHEN (WOL_Item LIKE '%DAY-%' OR WOL_Item IN ('XRAY MOBILE', 'TECH FEE') OR WOL_Item LIKE 'COVID TECH%') 
									THEN CASE WHEN WOL_Item LIKE 'HDAY-%' THEN (WOL_BestLineItemTotal * Charge_OHS_day) * .5 ELSE 0 END ELSE 0 END AS Client_OHS_HDays
					FROM
					(
						SELECT	C.[Company No_] AS Company_No
								, WOH.No_ AS WO_No
								, WOH.service_type AS Service_Type
								, S.WO_Status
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
							INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
							INNER JOIN dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
							INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
							LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Charge Code] CHARGE ON CHARGE.Code = WOL.No_
						WHERE YEAR(S.Service_Date) = YEAR(@PARM_STOP) - 1
						AND WOH.service_type IN ('AUDIO', 'COTTON DUST', 'MMP','XRAY') 
						AND S.WO_Status NOT IN ('CANCELLED', 'LOST')
							AND WOL.Type = 'CHARGE'
					) T
				) B	
				GROUP BY B.Company_No
			) CL ON CL.Company_No = C.[Company No_]
	WHERE WOH.[Service Start Date] BETWEEN @PARM_START AND @PARM_STOP
		AND S.WO_Status  NOT IN ('CANCELLED', 'LOST')
		AND CONT.contract_type <> 'CLIENT CONTRACT'
		--and c.[Company No_] = '111248'
	ORDER BY C.[Company Name]
			, WOH.[Customer Name]


