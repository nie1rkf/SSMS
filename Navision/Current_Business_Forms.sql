/*
DECLARE @PARM_YEAR		INT
DECLARE @PARM_SERVICE	VARCHAR(20)

SET @PARM_YEAR = 2014
SET @PARM_SERVICE =  'MMP'
*/

DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME

SET @PARM_START = (SELECT period_start
					FROM [MIS_Reports].[dbo].[uv_NAV_AccountingPeriods]
					WHERE RIGHT(period_name, 4) = @PARM_YEAR
					AND period_no = 1)

SET @PARM_STOP = (SELECT period_stop
					FROM [MIS_Reports].[dbo].[uv_NAV_AccountingPeriods]
					WHERE RIGHT(period_name, 4) = @PARM_YEAR
						AND period_no = 12)

SELECT	Company_No
		, Company_Name
		, Customer_No
		, Set_Code
		, Customer_Name
		, Address
		, City
		, ST
		, Zip
		, Site_Contact_No
		, SiteCoord_Name
		, SiteCoord_phone 
		, WO_No
		, WO_status
		, Service_Type
		, OHS_Days
		, RPR_revenue
		, Service_Start_Date
		, Service_End_Date
		, NAISC_Code
		, NAISC_Description
FROM
(
	SELECT	C.[Company No_]								AS Company_No
			, C.[Company Name]							AS Company_Name
			, C.[No_]									AS Customer_No
			, C.[set_code]								AS Set_Code
			, C.[Name]									AS Customer_Name
			, C.[Address]								AS Address
			, C.[City]									AS City
			, C.[County]								AS ST
			, C.[Post Code]								AS Zip
			, CustInfo.[Site Contact No_]				AS Site_Contact_No
			, COALESCE(C1.[Name], 'Facility Address')	AS SiteCoord_Name
			, C1.[Phone No_]							AS SiteCoord_phone 
			, WOH.No_									AS WO_No
			, WOH.[service_type]						AS Service_Type
			, MIS_Reports.dbo.uf_NAV_WOL_TotalOHSReq_Actual(WOH.No_) AS OHS_Days
			, CASE WHEN WOH.service_type IN ('AUDIO','NESS','DATASVCS','PROSVCS','OTHER') 
				THEN MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON') 
				ELSE MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) END AS RPR_revenue
			, WOH.[Service Start Date]					AS Service_Start_Date
			, WOH.[Service End Date]					AS Service_End_Date
			, COALESCE(NULLIF(WOH.[Service End Date], '1/1/1753'), WOH.[Service Start Date]) AS Service_Date
			, CO.NAISC_Code
			, N.Description	AS NAISC_Description
			, CASE WHEN WOH.Lost <> 0 THEN 'LOST'
				WHEN WOH.Closed <> 0 THEN 'CLOSED'
				WHEN WOH.Invoiced <> 0 THEN 'SERVICED'
				WHEN WOH.Cancelled <> 0 THEN 'CANCELLED'
				WHEN WOH.Requested <> 0 AND WOH.Booked = 0 THEN 'REQUESTED'
				WHEN WOH.Requested <> 0 AND WOH.Verbal <> 0 AND WOH.Booked = 0 THEN 'VERBAL'
				WHEN WOH.Verbal <> 0 AND WOH.Requested <> 0 AND WOH.Booked <> 0 THEN 'SCHEDULED'
			/*	WHEN WOH.Communicated <> 0 THEN 'COMMUNICATED' */
				WHEN WOH.Serviced <> 0 OR WOH.Reported <> 0 OR WOH.CDT_done <> 0 THEN 'SERVICED'
				ELSE 'OPEN' END AS WO_status

	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
		INNER JOIN
			(
				SELECT	DISTINCT [Company No_]	AS Company_No
						, NAISC_code			AS NAISC_code
				FROM dbo.[Examinetics$Contact]
				WHERE [Type] = '0'
				AND No_ NOT IN ('100000', '100001', '100007', '111307')
			) CO ON CO.Company_No = C.[Company No_]
		LEFT OUTER JOIN dbo.[Examinetics$Customer] CustInfo ON CustInfo.No_ = WOH.[Customer No_]
		LEFT OUTER JOIN dbo.[Examinetics$Contact] C1 ON C1.No_ = CustInfo.[Site Contact No_]
		LEFT OUTER JOIN dbo.Examinetics$NAICS_Codes N ON N.Code = CO.NAISC_Code
) T
WHERE Service_Date BETWEEN @PARM_START AND @PARM_STOP
	AND WO_status NOT IN ('CANCELLED', 'LOST')
	AND (Service_Type IN (@PARM_SERVICE) OR 'ALL' IN (@PARM_SERVICE))
ORDER BY Customer_Name