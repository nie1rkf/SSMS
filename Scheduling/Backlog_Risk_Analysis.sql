DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME
DECLARE	@PARM_STATUS		VARCHAR(20)
DECLARE @PARM_WARNING		VARCHAR(20)
DECLARE @PARM_EXISTING_NEW	VARCHAR(20)

SET @PARM_START	= '1/2/2022'
SET @PARM_STOP	= '12/31/2022'
--SET @PARM_STATUS = 'OPEN'
--SET @PARM_WARNING = 'CLIENT DELAYING'
--SET @PARM_EXISTING_NEW = 'NEW'

SELECT	 Customer_No
		, Customer_Name
		, Company_Name
		, WO_No
		, WO_Status
		, Detailed_Status
		, WO_Source
		, Period
		, Yr
		, Service_Date
		, WOL_OHS_Days
		, RSE_OHS_Days
		, New_Customer
		, Warning_Reason
		, Revenue
		, Prior_WO_Date
		, LY.AccountingPeriodNumber	AS Prior_Period
		, LY.AccountingPeriodYear	AS Prior_Year
		, CSC
		, Service_Type
		, Created_Date
		, Contact_Name
		, Contact_Email
		, Contact_Phone
FROM
(
	SELECT	WOH.[Customer No_]			AS Customer_No
			, WOH.[Customer Name]		AS Customer_Name
			, COMP.[Company Name]		AS Company_Name
			, WOH.No_					AS WO_No
			, CASE	WHEN S.WO_Status IN ('OPEN', 'REQUESTED', 'VERBAL') THEN 'OPEN' 
					WHEN S.WO_Status = 'CANCELLED' THEN 'CANCELLED'
					WHEN S.WO_Status = 'LOST' THEN 'LOST'
					ELSE 'BOOKED' END AS WO_Status
			, S.WO_Status				AS Detailed_Status
			, WOH.Source				AS WO_Source
			, D.AccountingPeriodNumber	AS Period
			, D.AccountingPeriodYear	AS Yr
			, S.Service_Date			AS Service_Date
			, COALESCE(WO.WOL_OHS_Days,0)	AS WOL_OHS_Days
			, COALESCE(WO.RSE_OHS_Days,0)	AS RSE_OHS_Days
			, WOH.[New Customer]		AS New_Customer
			, NULLIF(WOH.warning_reason, '') AS Warning_Reason
			, WO.RPR_revenue AS Revenue
			, COALESCE((SELECT CASE WHEN SP.WO_No IS NULL THEN NULL ELSE Service_Date END FROM EXM_NAVISION.dbo.uv_WO_Status WHERE WO_No = WOH.[Prior Work Order No_] COLLATE Latin1_General_100_CI_AS)
						, (	SELECT	TOP 1 S1.Service_Date
							FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] A 
								INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S1 ON S1.WO_No = A.No_
							WHERE S1.WO_Status = 'CLOSED'
								AND A.[Customer No_] = WOH.[Customer No_]
								AND A.[Service Start Date] < WOH.[Service Start Date]
								--AND (YEAR(A.[Service Start Date]) = YEAR( WOH.[Service Start Date]) - 1
								--	OR YEAR(A.[Service Start Date]) = YEAR( WOH.[Service Start Date]))
								AND A.variance <> 'MAKEUP'
								AND A.service_type IN ('AUDIO', 'COTTON DUST')
							ORDER BY A.[Service Start Date] DESC)) AS Prior_WO_Date
			, ''			AS LY_Period
			, ''			AS LY_Year
			, WOH.[Account Administrator]	AS CSC
			, WOH.service_type		AS Service_Type
			, WOH.[Creation Date]	AS Created_Date
			, C.Name				AS Contact_Name
			, C.[E-Mail]			AS Contact_Email
			, C.[Phone No_]			AS Contact_Phone
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact COMP ON COMP.No_ = WOH.[Customer No_]
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = WOH.[Service Start Date]
		LEFT OUTER JOIN MIS_Reports.dbo.Tableau_NAV_RPR_WOs WO ON WO.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
		LEFT OUTER JOIN EXM_NAVISION.dbo.uv_WO_Status SP ON SP.WO_No = WOH.[Prior Work Order No_]
													AND SP.WO_Status NOT IN ('LOST', 'CANCELLED')
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Customer CUS
				LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = CUS.[Site Contact No_]
			ON CUS.No_ = WOH.[Customer No_]
	WHERE WOH.[Service Start Date] BETWEEN @PARM_START AND @PARM_STOP
		AND WOH.service_type = 'AUDIO'
		AND WOH.[Customer No_] NOT IN ('100001', '256420')
) X
	LEFT OUTER JOIN MIS_Reports.dbo.Tableau_DimDate LY ON LY.FullDate = X.Prior_WO_Date
WHERE (X.WO_Status = @PARM_STATUS
	OR (X.WO_Status NOT IN ('CANCELLED', 'LOST') AND @PARM_STATUS IS NULL))
	AND (X.Warning_Reason IN (@PARM_WARNING) OR @PARM_WARNING IS NULL)
	AND (X.New_Customer = @PARM_EXISTING_NEW OR @PARM_EXISTING_NEW IS NULL)