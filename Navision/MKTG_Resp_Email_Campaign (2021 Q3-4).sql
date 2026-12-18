DECLARE @PARM_CSC			VARCHAR(65)
DECLARE @PARM_WO_Status		VARCHAR(20)
DECLARE	@PARM_START			DATETIME
DECLARE @PARM_DAYS			INT

SET @PARM_CSC			= 'ALYSIA.MOORE'
SET @PARM_WO_Status		= 'OPEN'
SET @PARM_START			= '1/1/2021'
SET @PARM_DAYS			= 360

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	Customer_No		VARCHAR(30)
	, WO_No			VARCHAR(20)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_FINAL'))
DROP TABLE #TBL_FINAL;

CREATE TABLE #TBL_FINAL
(
	CSC_LNF_Name				VARCHAR(65)
	, Region_Name				VARCHAR(30)
	, Regulatory_Agency			VARCHAR(20)
	, WO_Source					VARCHAR(20)
	, Company_No				VARCHAR(20)
	, Company_Name				VARCHAR(50)
	, Customer_No				VARCHAR(20)
	, Customer_Name				VARCHAR(50)
	, Customer_City				VARCHAR(30)
	, Customer_State			VARCHAR(30)
	, Customer_ZipCode			VARCHAR(20)
	, WO_Status					VARCHAR(20)
	, WO_No						VARCHAR(20)
	, Service_Start_Date		DATETIME
	, WOL_OHS_Days				DEC(10,1)
	, WOL_Unit_Days				DEC(10,1)
	, IsAudioPanel				INT
	, Multi_Tech				INT
	, NUT						INT
	, Revenue_Per_Day			DEC(10,2)
	, RPR_Revenue				DEC(10,2)
	, Prev_WO_No				VARCHAR(20)
	, Prev_Service_Start_Date	DATETIME
	, PREV_OHS_Days				DEC(10,1)
	, PREV_Screening_Times		VARCHAR(800)
	, PREV_Hours_Day			VARCHAR(800)
	, PREV_Wk_Days				VARCHAR(800)
	, Site_Contact_No			VARCHAR(20)
	, SiteCoord_Name			VARCHAR(50)
	, SiteCoord_Address			VARCHAR(50)
	, SiteCoord_CSZ				VARCHAR(100)
	, SiteCoord_Phone			VARCHAR(30)
	, SiteCoord_Email			VARCHAR(80)
	, Contract_No				VARCHAR(20)
	, Expired_Date				DATETIME
)

INSERT INTO #TBL_TEMP
	SELECT	WOH.[Customer No_]	AS Customer_No
			, WOH.No_ AS WO_No
	FROM dbo.[Examinetics$Work Order Header] WOH																	
		INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]																
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_																
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = S.Service_Date																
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
									, COALESCE(CASE	WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL				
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
				) WO ON WO.WO_No = WOH.No_														
	WHERE WOH.service_type IN ('AUDIO', 'COTTON DUST')																	
		AND S.WO_Status IN ('OPEN', 'REQUESTED', 'VERBAL')																
		AND D.AccountingPeriodYear = 2021																
		AND D.AccountingPeriodQuarter IN (3, 4)																
																		
AND WOH.[Customer No_] NOT IN (																		
SELECT	LY.Customer_No																	
FROM																		
(																		
	SELECT	C.[Company No_]			AS Company_No													
			, C.[Company Name]		AS Company_Name													
			, WOH.[Customer No_]	AS Customer_No														
			, WOH.[Customer Name]	AS Customer_Name														
			, max(S.Service_Date) AS [2019 Q2 Service Date]															
	FROM dbo.[Examinetics$Work Order Header] WOH																	
		INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]																
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_																
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = S.Service_Date																
	WHERE WOH.service_type IN ('AUDIO', 'COTTON DUST')																	
		AND S.WO_Status NOT IN ('LOST', 'CANCELLED')																
		AND D.AccountingPeriodYear = 2019																
		AND D.AccountingPeriodQuarter = 2																
	GROUP BY C.[Company No_]																	
			 , C.[Company Name]															
			 , WOH.[Customer No_]															
			 , WOH.[Customer Name]															
) LY																		
	LEFT OUTER JOIN																	
		(																
			SELECT	WOH.[Customer No_] AS Customer_No														
					, WOH.[Customer Name]	AS Customer_Name												
					, MAX(s.Service_Date)		AS [2020 Q3-4 Service Date]											
			FROM dbo.[Examinetics$Work Order Header] WOH															
				INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_														
				INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = S.Service_Date														
			WHERE WOH.service_type IN ('AUDIO', 'COTTON DUST')															
				AND S.WO_Status NOT IN ('LOST', 'CANCELLED')														
				AND D.AccountingPeriodYear = 2020														
				AND D.AccountingPeriodQuarter IN (3, 4)														
			GROUP BY WOH.[Customer No_]															
					, WOH.[Customer Name]													
		) TY ON TY.Customer_No = LY.Customer_No																
	LEFT OUTER JOIN MIS_Reports.dbo.Tableau_NAV_RPR_WOs WO ON wo.Cust_No = TY.Customer_No COLLATE Latin1_General_100_CI_AS																	
													AND WO.Service_Date = TY.[2020 Q3-4 Service Date]					
													AND WO.Service_Type IN ('AUDIO', 'COTTON DUST')					
													AND WO.WO_Status NOT IN ('LOST', 'CANCELLED') 					
WHERE TY.Customer_No IS NOT NULL)	

	--SELECT * FROM #TBL_TEMP WHERE Customer_No = '239833' ORDER BY Customer_No

INSERT INTO #TBL_FINAL
	SELECT	-- General Info
			CSC_LNF_Name
			, Region_Name
			, Regulatory_Agency
			, WO_Source

			-- Facility Info
			, Company_No
			, Company_Name
			, Customer_No
			, Customer_Name
			, Customer_City
			, Customer_State
			, Customer_ZipCode

			-- Work Order Info
			, WO_Status
			, WO_No
			, Service_Start_Date
			, WOL_OHS_Days
			, WOL_Unit_Days
			, IsAudioPanel
			, Multi_Tech
			, NUT
			, CASE WHEN COALESCE(NULLIF(WOL_OHS_Days, 0.5), 1.0) = 0 THEN RPR_Revenue ELSE RPR_Revenue / COALESCE(NULLIF(WOL_OHS_Days, 0.5), 1.0) END AS Revenue_Per_Day
			, RPR_Revenue

			-- Previous Work Order Info
			, Prev_WO_No
			, Prev_Service_Start_Date
			, PREV_OHS_Days
			, STUFF((SELECT DISTINCT CHAR(10) + CONVERT(VARCHAR(1), DATEPART(WEEKDAY, Date)) + LEFT(DATENAME(WEEKDAY, Date), 3) + ' ' + CONVERT(VARCHAR(5), screening_start, 114) + '-' + CONVERT(VARCHAR(5), screening_stop, 114)
					FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] 
					WHERE [Work Order No_] = Prev_WO_No
						AND Type = 1
						AND Purpose = 'SHIFT'
						AND No_ <> ''
					ORDER BY CHAR(10) + CONVERT(VARCHAR(1), DATEPART(WEEKDAY, Date)) + LEFT(DATENAME(WEEKDAY, Date), 3) + ' ' + CONVERT(VARCHAR(5), screening_start, 114) + '-' + CONVERT(VARCHAR(5), screening_stop, 114)
					FOR XML PATH('')),1,1,'') AS PREV_Screening_Times
		
			, STUFF((SELECT DISTINCT CHAR(10) + CONVERT(VARCHAR(1), DATEPART(WEEKDAY, Date)) + LEFT(DATENAME(WEEKDAY, Date), 3) + ' ' + CONVERT(VARCHAR(5), CONVERT(DEC(10,1), SUM(MIS_Reports.dbo.uf_NAV_TimeDuration(screening_start, screening_stop) - MIS_Reports.dbo.uf_NAV_TimeDecimal(break_time)) ))
					FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] 
					WHERE [Work Order No_] = Prev_WO_No
						AND Type = 1
						AND Purpose = 'SHIFT'
						AND No_ <> ''
					GROUP BY Date
					ORDER BY CHAR(10) + CONVERT(VARCHAR(1), DATEPART(WEEKDAY, Date)) + LEFT(DATENAME(WEEKDAY, Date), 3) + ' ' + CONVERT(VARCHAR(5), CONVERT(DEC(10,1), SUM(MIS_Reports.dbo.uf_NAV_TimeDuration(screening_start, screening_stop) - MIS_Reports.dbo.uf_NAV_TimeDecimal(break_time))))
					FOR XML PATH('')),1,1,'') AS PREV_Hours_Day
		
			, STUFF((SELECT DISTINCT CHAR(10) + CONVERT(VARCHAR(1), DATEPART(WEEKDAY, Date)) + LEFT(DATENAME(WEEKDAY, Date), 3)
					FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] 
					WHERE [Work Order No_] = Prev_WO_No
						AND Type = 1
						AND Purpose = 'SHIFT'
						AND No_ <> ''
					ORDER BY CHAR(10) + CONVERT(VARCHAR(1), DATEPART(WEEKDAY, Date)) + LEFT(DATENAME(WEEKDAY, Date), 3)
					FOR XML PATH('')),1,1,'') AS PREV_Wk_Days

			-- Contact Info
			, Site_Contact_No
			, SiteCoord_Name
			, SiteCoord_Address
			, SiteCoord_CSZ
			, SiteCoord_Phone
			, SiteCoord_Email
			, Contract_No
			, Expired_Date
	FROM
	(
		SELECT DISTINCT WOH.[Account Administrator]		AS CSC_LNF_Name
				, RM.name						AS Region_Name
				, C.regulatory_agency			AS Regulatory_Agency
				, CASE WHEN WOH.Source = '' THEN 'EXAMINETICS' ELSE WOH.Source END AS WO_Source

				, C.[Company No_]				AS Company_No
				, C.[Company Name]				AS Company_Name
				, WOH.[Customer No_]			AS Customer_No
				, WOH.[Customer Name]			AS Customer_Name
				, C.City						AS Customer_City
				, C.County						AS Customer_State
				, C.[Post Code]					AS Customer_ZipCode

				, S.WO_Status					AS WO_Status
				, WOH.No_						AS WO_No
				, WOH.[Service Start Date]		AS Service_Start_Date
				, WOH.[Service End Date]		AS Service_End_Date
				, WOH.service_type				AS Service_Type
				, WOL1.WOL_OHS_Days				AS WOL_OHS_Days
				, WOL1.WOL_Unit_Days			AS WOL_Unit_Days
				, WOL.isAudioPanel				AS IsAudioPanel
				, COALESCE(RSE.Tech_CT, 0)		AS Multi_Tech
				, WOH.NUT_program				AS NUT
				, CASE	WHEN WOH.service_type IN ('AUDIO', 'COTTON DUST')
						THEN CONVERT(DEC(10,2), ROUND(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON'), 2))
						ELSE CONVERT(DEC(10,2), ROUND(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0), 2)) END AS RPR_Revenue

				, COALESCE(PRIOR_WO.WO_No, Prev_WOL.WO_No)	AS Prev_WO_No
				, COALESCE(PRIOR_WO.Service_Start_Date, Prev_WOL.Service_Start_Date)	AS Prev_Service_Start_Date
				, COALESCE(PRIOR_WO.PRIOR_OHS_Days, Prev_WOL.PREV_OHS_Days, 0) AS PREV_OHS_Days

				, CUST.[Site Contact No_]		AS Site_Contact_No
				, CON.SiteCoord_Name			AS SiteCoord_Name
				, CON.SiteCoord_Address			AS SiteCoord_Address
				, CON.SiteCoord_CSZ				AS SiteCoord_CSZ
				, CON.SiteCoord_phone			AS SiteCoord_phone
				, CON.SiteCoord_email			AS SiteCoord_email
				, CTR.contract_no				AS Contract_No
				, CTR.end_date					AS Expired_Date
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN #TBL_TEMP T ON T.Customer_No = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS
								AND T.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
			LEFT OUTER JOIN
				(
					SELECT	[Work Order No_] AS WO_No
							, SUM(CASE	WHEN ISNUMERIC([No_]) = 1 AND [No_] > 0 AND [No_] < 8 THEN 0 
										WHEN ISNUMERIC([No_]) = 1 AND [No_] > 7 THEN 1
										WHEN ISNULL([No_],'NO TEST') <> 'NO TEST' THEN 1 ELSE 1 END) AS isAudioPanel
					FROM dbo.[Examinetics$Work Order Line]
					WHERE Type IN ('Panel', 'Test')
					GROUP BY [Work Order No_]
				) WOL ON WOL.WO_No = WOH.No_
			--LEFT OUTER JOIN dbo.[Examinetics$Work Order Header] P_WOH ON P_WOH.No_ = WOH.[Prior Work Order No_]
			INNER JOIN dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
			INNER JOIN dbo.[Examinetics$Customer] CUST ON CUST.No_ = WOH.[Customer No_]
			INNER JOIN MIS_Reports.dbo.Tableau_DimContracts CC 
					INNER JOIN dbo.Examinetics$Contract CTR ON CTR.contract_no = CC.Contract_No COLLATE Latin1_General_100_CI_AS
				ON CC.Customer_No = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS
			LEFT OUTER JOIN dbo.[Examinetics$region_mgmt] RM ON RM.region_no = WOH.region_no
			LEFT OUTER JOIN
				(
					SELECT	C1.No_					AS Contact_No 
							, CASE	WHEN S.Description <> '' 
								THEN S.Description + ' ' + C1.[Name] 
								ELSE C1.[Name] END	AS SiteCoord_Name
							, C1.Address			AS SiteCoord_Address
							, COALESCE(C1.[City], '') + ', ' + COALESCE(C1.[County], '') + ' ' + COALESCE([Post Code], '') AS SiteCoord_CSZ 
							, C1.[Phone No_]		AS SiteCoord_phone
							, C1.[E-Mail]			AS SiteCoord_email
					FROM dbo.Examinetics$Contact C1
						LEFT OUTER JOIN dbo.Examinetics$Salutation S ON S.Code = C1.[Salutation Code]
				) CON ON CON.Contact_No = CUST.[Site Contact No_]
			-- WOL_OHS_Days & WOL_Unit_Days
			LEFT OUTER JOIN
				(
					SELECT	WO_No
							, CONVERT(DEC(10,1), SUM(WOL_Unit_Days))	AS WOL_Unit_Days
							, CONVERT(DEC(10,1), SUM(WOL_OHS_Days))		AS WOL_OHS_Days
					FROM
					(
						SELECT	WO_No
								, CASE	WHEN (WOL_Item LIKE '%DAY-%' OR WOL_Item = 'XRAY MOBILE' OR WOL_Item LIKE 'COVID SCR%') 
										THEN CASE WHEN WOL_Item LIKE 'HDAY-%' THEN WOL_BestLineItemTotal * .5 ELSE WOL_BestLineItemTotal END ELSE 0 END AS WOL_Unit_Days
								, CASE	WHEN (WOL_Item LIKE '%DAY-%' OR WOL_Item IN ('XRAY MOBILE', 'TECH FEE') OR WOL_Item LIKE 'COVID TECH%') 
										THEN CASE WHEN WOL_Item LIKE 'HDAY-%' THEN (WOL_BestLineItemTotal * Charge_OHS_day) * .5 ELSE WOL_BestLineItemTotal * Charge_OHS_day END ELSE 0 END AS WOL_OHS_Days
						FROM
						(
							SELECT	WOH.No_ AS WO_No
									, S.WO_Status
									, WOL.Type AS WOL_Type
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
				) WOL1 ON WOL1.WO_No = WOH.No_

				-- Prior Years WOL_OHS_Days
				LEFT OUTER JOIN
					(
						SELECT	Customer_No
								, WO_No
								, Service_Start_Date
								, CONVERT(DEC(10,1), SUM(PRIOR_OHS_Days))	AS PRIOR_OHS_Days
						FROM
						(
							SELECT	Customer_No
									, WO_No
									, Service_Start_Date
									, CASE	WHEN (WOL_Item LIKE '%DAY-%' OR WOL_Item IN ('XRAY MOBILE', 'TECH FEE') OR WOL_Item LIKE 'COVID TECH%') 
											THEN CASE WHEN WOL_Item LIKE 'HDAY-%' THEN (WOL_BestLineItemTotal * Charge_OHS_day) * .5 ELSE WOL_BestLineItemTotal * Charge_OHS_day END ELSE 0 END AS PRIOR_OHS_Days
							FROM
							(
								SELECT	WOH.[Customer No_] AS Customer_No
										, WOH.No_ AS WO_No
										, WOH.[Service Start Date] AS Service_Start_Date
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
									AND S.WO_Status NOT IN ('OPEN', 'REQUESTED', 'VERBAL', 'CANCELLED', 'LOST')
									AND WOH.service_type IN ('AUDIO', 'COTTON DUST')
							) T
						) B	
						GROUP BY B.Customer_No
								, B.WO_No
								, B.Service_Start_Date
					) PRIOR_WO ON PRIOR_WO.WO_No = WOH.[Prior Work Order No_]

				-- Previous Years WOL_OHS_Days
				LEFT OUTER JOIN
					(
						SELECT	Customer_No
								, WO_No
								, Service_Start_Date
								, CONVERT(DEC(10,1), SUM(PREV_OHS_Days))	AS PREV_OHS_Days
						FROM
						(
							SELECT	Customer_No
									, WO_No
									, Service_Start_Date
									, CASE	WHEN (WOL_Item LIKE '%DAY-%' OR WOL_Item IN ('XRAY MOBILE', 'TECH FEE') OR WOL_Item LIKE 'COVID TECH%') 
											THEN CASE WHEN WOL_Item LIKE 'HDAY-%' THEN (WOL_BestLineItemTotal * Charge_OHS_day) * .5 ELSE WOL_BestLineItemTotal * Charge_OHS_day END ELSE 0 END AS PREV_OHS_Days
							FROM
							(
								SELECT	WOH.[Customer No_] AS Customer_No
										, WOH.No_ AS WO_No
										, WOH.[Service Start Date] AS Service_Start_Date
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
									LEFT OUTER JOIN
										(
											SELECT WOH1.[Customer No_] AS Customer_No
													, MAX(WOH1.[Service Start Date]) AS MAX_Service_Start_Date
											FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH1
												INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S1 ON S1.WO_No = WOH1.No_
											WHERE WOH1.service_type IN ('AUDIO', 'COTTON DUST')
												AND S1.WO_Status = 'CLOSED'
											GROUP BY WOH1.[Customer No_]
										) M ON M.Customer_No = WOH.[Customer No_]
											AND M.MAX_Service_Start_Date = WOH.[Service Start Date]
								WHERE WOL.Type = 'CHARGE'
									AND S.WO_Status NOT IN ('OPEN', 'REQUESTED', 'VERBAL', 'CANCELLED', 'LOST')
									AND WOH.service_type IN ('AUDIO', 'COTTON DUST')
									AND M.Customer_No IS NOT NULL
							) T
						) B	
						GROUP BY B.Customer_No
								, B.WO_No
								, B.Service_Start_Date
					) Prev_WOL ON Prev_WOL.Customer_No = WOH.[Customer No_]
			LEFT OUTER JOIN
				(
					SELECT [Work Order No_] AS WO_No
							, COUNT(DISTINCT No_) AS Tech_CT
					FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] 
					WHERE Type = 1
						AND Purpose = 'SHIFT'
						AND No_ <> ''
					GROUP BY [Work Order No_]
				) RSE ON RSE.WO_No = WOH.No_
	) X

SELECT	T.*
		, CASE WHEN DATEDIFF(DAY, Service_Start_Date, Expired_Date) <= 30 THEN 'Red' ELSE 'Black' END AS Expired_Days
		, CUS_CT.Cust_CT
		, SITE_CT.Site_CT
FROM #TBL_FINAL T
	INNER JOIN
		(
			SELECT	Customer_No
					, COUNT(Customer_No) AS Cust_CT
			FROM #TBL_FINAL
			GROUP BY Customer_No
		) CUS_CT ON CUS_CT.Customer_No = T.Customer_No
	INNER JOIN
		(
			SELECT	Site_Contact_No
					, COUNT(Site_Contact_No) AS Site_CT
			FROM #TBL_FINAL
			GROUP BY Site_Contact_No
		) SITE_CT ON SITE_CT.Site_Contact_No = T.Site_Contact_No
ORDER BY  CSC_LNF_Name
		, Customer_Name
		, Service_Start_Date
