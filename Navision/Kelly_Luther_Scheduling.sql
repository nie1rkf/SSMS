
IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	ORG9_ID	VARCHAR(12)
)

INSERT INTO #TBL_TEMP
VALUES
 ('261813')
, ('261229')
, ('261832')
, ('261838')
, ('261844')
, ('280169')
, ('261891')
, ('261953')
, ('261958')
, ('269992')
, ('261966')
, ('262042')
, ('261431')
, ('261992')
, ('262091')
, ('262094')
, ('261657')
, ('262828')
, ('262830')
, ('262119')
, ('262111')
, ('262117')
, ('262115')
, ('262113')
, ('263264')
, ('280248')
, ('262142')
, ('262140')
, ('262135')
, ('262137')
, ('262138')
, ('262151')
, ('269506')
, ('283568')
, ('262269')
, ('262271')
, ('262351')
, ('104060')
, ('262353')
, ('262275')
, ('262669')
, ('262672')
, ('262674')
, ('262681')
, ('263277')
, ('267310')
, ('263844')
, ('267308')
, ('263275')
, ('267306')
, ('263281')
, ('267307')
, ('263273')
, ('267305')
, ('263279')
, ('263554')
, ('267309')
, ('262683')
, ('262716')
, ('262780')
, ('262778')
, ('262762')
, ('262782')
, ('268149')
, ('262786')
, ('262768')
, ('262771')
, ('262758')
, ('262738')
, ('262764')
, ('262784')
, ('262740')
, ('262756')
, ('262748')
, ('262775')
, ('262752')
, ('262745')
, ('262695')
, ('263677')
, ('263678')
, ('264043')
, ('264095')
, ('261239')
, ('262655')
, ('267297')
, ('262390')
, ('262392')
, ('262396')
, ('262404')
, ('262402')
, ('262417')
, ('262419')
, ('262213')
, ('262254')
, ('262457')
, ('263435')
, ('262291')
, ('262295')
, ('262161')
, ('262173')



SELECT	C.[Company No_]		AS Company_No
		, C.[Company Name]		AS Company_Name
		, WOH.[Customer No_]	AS Customer_No
		, WOH.[Customer Name]	AS Customer_Name
		, C.Address				AS Customer_Address
		, C.City				AS Customer_City
		, C.County				AS Customer_State
		, C.[Post Code]			AS Customer_ZipCode
		, C.regulatory_agency	AS Regulatory_Agency
		, WOH.No_				AS WO_No
		, WOH.service_type		AS Service_Type
		, STUFF((	SELECT CHAR(10) + CONVERT(VARCHAR(5), CONVERT(INT, COALESCE(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
													CASE	WHEN (B.Invoiced = 0 AND B.Closed = 0) OR (A.Price <= 0) THEN NULL
														ELSE CASE WHEN A.[Billing Option] = 'BILLABLE' THEN 
																CASE WHEN A.[No_ Invoiced] > 0 THEN A.[No_ Invoiced] 
																	ELSE A.[No_ Completed] END END END
												, CASE	WHEN (A.[No_ Completed] > 0)	THEN A.[No_ Completed]
														WHEN (A.[No_ Invoiced] > 0)		THEN A.[No_ Invoiced]
														WHEN (A.invoice_ready > 0)		THEN A.invoice_ready
														WHEN (A.[No_ Serviced] > 0)		THEN A.[No_ Serviced]
														WHEN (A.[No_ Scheduled] > 0)	THEN A.[No_ Scheduled] ELSE A.[No_ Sold]	END)))
			FROM dbo.[Examinetics$Work Order Line] A
				INNER JOIN dbo.[Examinetics$Work Order Header] B ON B.No_ = A.[Work Order No_]
			WHERE [Work Order No_] = WOH.No_
				AND Type IN ('PANEL', 'TEST', 'CHARGE')
			ORDER BY [Line No_]
			FOR XML PATH('')),1,1,'') AS WOL_No_Scheduled
		, STUFF((	SELECT CHAR(10) + LTRIM(RTRIM(Description))
			FROM dbo.[Examinetics$Work Order Line]
			WHERE [Work Order No_] = WOH.No_
				AND Type IN ('PANEL', 'TEST', 'CHARGE')
				AND [No_ Scheduled] > 0
			ORDER BY [Line No_]
			FOR XML PATH('')),1,1,'') 	AS WOL_Description
		, STUFF((	SELECT CHAR(10) + '$' + CONVERT(VARCHAR(5), CONVERT(INT, Price))
			FROM dbo.[Examinetics$Work Order Line]
			WHERE [Work Order No_] = WOH.No_
				AND Type IN ('PANEL', 'TEST', 'CHARGE')
				AND [No_ Scheduled] > 0
			ORDER BY [Line No_]
			FOR XML PATH('')),1,1,'') 	AS WOL_Price
		, INV_Amount				AS INV_Amount
		, RM.name					AS Region_Name
		, S.WO_Status				AS WO_status
		, WOH.[Service Start Date]	AS Service_Start_Date
		, WOL.WOL_OHS_Days			AS WO_days
		, CON.SiteCoord_Name		AS SiteCoord_Name
		, CON.SiteCoord_Address		AS SiteCoord_Address
		, CON.SiteCoord_CSZ			AS SiteCoord_CSZ
		, CON.SiteCoord_phone		AS SiteCoord_phone
		, CON.SiteCoord_email		AS SiteCoord_email
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN #TBL_TEMP T ON T.ORG9_ID = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
		INNER JOIN dbo.[Examinetics$Customer] CUST ON CUST.No_ = WOH.[Customer No_]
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
							, CONVERT(DEC(10,1), SUM(WOL_OHS_Days))		AS WOL_OHS_Days
					FROM
					(
						SELECT	WO_No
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
				) WOL ON WOL.WO_No = WOH.No_
		LEFT OUTER JOIN
			(
				SELECT	[Work Order No_]	AS WO_No
						, CONVERT(INT, SUM(Amount)) AS INV_Amount
				FROM dbo.[Examinetics$Work Order Line]
				WHERE [Billing Option] = 'BILLABLE'
					AND [Invoice No_] <> ''
				GROUP BY [Work Order No_]
			) INV ON INV.WO_No = WOH.No_
	WHERE WOH.[Service Start Date] BETWEEN '1/1/2018' AND '3/27/2021'
		AND S.WO_Status NOT IN ('LOST', 'CANCELLED')
