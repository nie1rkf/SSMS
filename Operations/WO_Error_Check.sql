
DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME
DECLARE @PARM_CSC			VARCHAR(65)
DECLARE @PARM_Error			VARCHAR(20)
DECLARE @PARM_Service_Type	VARCHAR(20)
DECLARE @PARM_Checked		BIT

--SET @PARM_WEEK			= '9/24/2023'
SET @PARM_CSC			= 'ALL'-- 'ANGELO.PAGANAFANADOR'
SET @PARM_Error			= 'BADUNIT'
SET @PARM_Service_Type	= 'AUDIO'
SET @PARM_Checked		= 0

SELECT	WO_No
		, WO_Status
		, Service_Type
		, WO_Source
		, Service_Start_Date
		, CSC
		, Company_No
		, Company_Name
		, Custumer_No
		, Customer_Name
		, Unit_No
		, OHS_Tech
		, RPR_revenue
		, WO_ERROR
FROM
	(
		SELECT	WOH.No_						AS WO_No
				, S.WO_Status				AS WO_Status
				, WOH.service_type			AS Service_Type
				, WOH.Source				AS WO_Source
				, WOH.[Service Start Date]			AS Service_Start_Date
				, WOH.[Account Administrator]			AS CSC
				, C.[Company No_]			AS Company_No
				, C.[Company Name]			AS Company_Name
				, WOH.[Customer No_]		AS Custumer_No
				, WOH.[Customer Name]		AS Customer_Name
				, STUFF((SELECT DISTINCT '|' + No_
						FROM dbo.[Examinetics$Resource Schedule Entry]
						WHERE [Work Order No_] = WOH.No_
						AND No_ <> ''
						AND Purpose = 'SHIFT'
						AND Type = 2 
						FOR XML PATH('')),1,1,'') AS Unit_No
				, STUFF((SELECT DISTINCT '|' + Description
						FROM dbo.[Examinetics$Resource Schedule Entry]
						WHERE [Work Order No_] = WOH.No_
						AND No_ <> ''
						AND Purpose = 'SHIFT'
						AND Type = 1 
						FOR XML PATH('')),1,1,'') AS OHS_Tech
				, CASE WHEN C.Source NOT IN ('EXAMINETICS', '') THEN '3rd Party' ELSE '$' + 
					CASE WHEN LEN(CONVERT(VARCHAR(20), CONVERT(INT, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0)))) > 3 
						THEN LEFT(CONVERT(VARCHAR(20), CONVERT(INT, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0))), LEN(CONVERT(VARCHAR(20), CONVERT(INT, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0)))) - 3)
							+ ',' + RIGHT(CONVERT(VARCHAR(20), CONVERT(INT, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0))), 3)
						ELSE CONVERT(VARCHAR(20), CONVERT(INT, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0))) END END AS RPR_revenue
				, MIS_Reports.dbo.uf_NAV_WO_ErrorCheck(WOH.No_, @PARM_Error, WOH.service_type)	AS WO_ERROR
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		--WHERE WOH.[Service Start Date] BETWEEN @PARM_START AND @PARM_STOP
		 	--WHERE ((WOH.mgr_error_override = 0 AND @PARM_Checked = 0) OR @PARM_Checked = 1)
			--WHERE (WOH.[Account Administrator] IN (@PARM_CSC) OR 'ALL' IN (@PARM_CSC))
			--AND WOH.service_type IN (@PARM_Service_Type)
			--AND S.WO_Status IN ('CLOSED', 'SCHEDULED', 'SERVICED', 'COMMUNICATED', 'BOOKED')
			WHERE WOH.NO_ = '675936'
	) WOS
--WHERE WO_ERROR IS NOT NULL
--select wol.*
--FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
--	INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
--where woh.service_type = 'audio nt'
--order by woh.No_, wol.[Line No_]

--606241	-- DAY- 4SALUX / CONF
--628462	-- DAY- 4SALUX / CONF
--630216	-- DAY- 4SALUX / CONF
--633110	-- DAY- 4SALUX / CONF
--636551	-- DAY- 4SALUX / CONF	
--664748	-- DAY- 4SALUX / CONF
--670570	-- DAY- 4SALUX / CONF
--639013	-- DAY- 4M / 1 OHS
--661383	-- DAY- 4M / 1 OHS
--661461	-- DAY- 4M / 1 OHS
--664303	-- DAY- 4M / 1 OHS
