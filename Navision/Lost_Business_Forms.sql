
DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_SERVICE	VARCHAR(20)

SET @PARM_START = DATEADD(WEEK, -1, DATEADD(DAY, - DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) + 1,  CONVERT(DATETIME, CONVERT(DATE, GETDATE()))))
SET @PARM_STOP	= DATEADD(DAY, -1, CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
SET @PARM_SERVICE =  'ALL'
SET @PARM_START	= '5/1/2025'
SET @PARM_STOP	= '3/5/2026'
--select @PARM_START, @PARM_STOP
--===================================================================================================================================
-- Create a table with a list of Contacts and Alternate Contacts
--===================================================================================================================================
IF OBJECT_ID('tempdb..#TBL_CONTACTS') IS NOT NULL
	DROP TABLE #TBL_CONTACTS

CREATE TABLE #TBL_CONTACTS
(
	Customer_No			VARCHAR(20) COLLATE Latin1_General_100_CI_AS
	, SiteCoord_No		VARCHAR(20) COLLATE Latin1_General_100_CI_AS
	, SiteCoord_Name	VARCHAR(50) COLLATE Latin1_General_100_CI_AS
	, SiteCoord_Email	VARCHAR(80) COLLATE Latin1_General_100_CI_AS
	, SiteCoord_Phone	VARCHAR(30) COLLATE Latin1_General_100_CI_AS
	, Alternate			INT
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	WOH_Source					VARCHAR(20)
	, WO_Status_Type			VARCHAR(20)
	, CSC						VARCHAR(65)
	, Company_No				VARCHAR(20)
	, Company_Name				VARCHAR(50)
	, Customer_Status			VARCHAR(20)
	, Customer_No				VARCHAR(20)
	, Customer_Name				VARCHAR(50)
	, Set_Code					VARCHAR(20)
	, Address					VARCHAR(50)
	, City						VARCHAR(30)
	, ST						VARCHAR(30)
	, Zip						VARCHAR(20)
	, Sales_Mgr					VARCHAR(10)
	, SiteCoord_List			NVARCHAR(800)
	, WO_No						VARCHAR(20)
	, Service_Type				VARCHAR(20)
	, OHS_Days					DEC(10,1)
	, RPR_revenue				DEC(10,2)
	, Service_Start_Date		DATETIME
	, Service_End_Date			DATETIME
	, Service_Date				DATETIME
	, Lost						INT
	, Lost_Date					DATETIME
	, Reason_Code				VARCHAR(10)
	, PREV_WO_No				VARCHAR(20)
	, PREV__Service_Start_Date	DATETIME
	, PREV__Service_End_Date	DATETIME
	, NAISC_Code				VARCHAR(20)
	, NAISC_Description			VARCHAR(150)
	, WO_Status					VARCHAR(20)
	, Warning_Chkd_Date			DATETIME
	, Warning_Chkd_By			VARCHAR(65)
	, Warning_Flag				INT
	, Warning_Reason			VARCHAR(20)
)

INSERT INTO #TBL_CONTACTS	
	SELECT DISTINCT WOH.[Customer No_] AS Customer_No
			, CUS.[Site Contact No_]	AS SiteCoord_No
			, C.Name					AS SiteCoord_Name
			, COALESCE(NULLIF(C.[E-Mail], ''), 'No Email') AS SiteCoord_Email
			, COALESCE(NULLIF(C.[Phone No_], ''), 'No Phone')	AS SiteCoord_Phone
			, 0 AS Alternate
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.Examinetics$Customer CUS 
				INNER JOIN dbo.Examinetics$Contact C ON C.No_ = CUS.[Site Contact No_]
													AND C.inactive = 0
			ON CUS.No_ = WOH.[Customer No_]
WHERE ((NULLIF(WOH.[date_lost], '1/1/1753') BETWEEN @PARM_START AND @PARM_STOP AND WOH.Lost = 1 AND WOH.[Reason Code] <> 'VARIANCE')
	OR (NULLIF(WOH.warning_chkd_date, '1/1/1753') > @PARM_START	AND WOH.Lost = 0 AND NULLIF(WOH.warning_flag, 0) = 1)
		AND S.WO_Status NOT IN ('BOOKED', 'CLOSED', 'SCHEDULED', 'SERVICED'))
	AND (WOH.service_type IN (@PARM_SERVICE) OR 'ALL' IN (@PARM_SERVICE))

INSERT INTO #TBL_CONTACTS
	SELECT	DISTINCT WOH.[Customer No_]	AS Customer_No
			, A.contact_no				AS SiteCoord_No
			, C.Name					AS SiteCoord_Name
			, COALESCE(NULLIF(C.[E-Mail], ''), 'No Email') AS SiteCoord_Email
			, COALESCE(NULLIF(C.[Phone No_], ''), 'No Phone')	AS SiteCoord_Phone
			, 1 AS Alternate
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.[Examinetics$Additional Contacts] A 
					INNER JOIN dbo.Examinetics$Contact C ON C.No_ = A.contact_no
														AND C.inactive = 0
				ON A.customer_no = WOH.[Customer No_]
					AND A.type = 'SITE'
					AND A.contact_no <> ''
					AND A.contact_no NOT IN (SELECT SiteCoord_No FROM #TBL_CONTACTS)
	WHERE ((NULLIF(WOH.[date_lost], '1/1/1753') BETWEEN @PARM_START AND @PARM_STOP AND WOH.Lost = 1 AND WOH.[Reason Code] <> 'VARIANCE')
		OR (NULLIF(WOH.warning_chkd_date, '1/1/1753') > @PARM_START	AND WOH.Lost = 0 AND NULLIF(WOH.warning_flag, 0) = 1)
			AND S.WO_Status NOT IN ('BOOKED', 'CLOSED', 'SCHEDULED', 'SERVICED'))
		AND (WOH.service_type IN (@PARM_SERVICE) OR 'ALL' IN (@PARM_SERVICE))
--===================================================================================================================================
-- DONE Create a table with a list of Contacts and Alternate Contacts
--===================================================================================================================================

--===================================================================================================================================
-- Lost Business Forms
--===================================================================================================================================
INSERT INTO #TBL_TEMP
	SELECT	CASE WHEN WOH.[Source] = '' THEN 'SOURCE UNASSIGNED' ELSE WOH.[Source] END AS WOH_Source
			, CASE	WHEN WOH.Lost = 1 THEN 'LOST'
					WHEN WOH.Lost = 0 AND WOH.Warning_Flag = 1 THEN 'WARNING' END AS WO_Status_Type
			, WOH.[Account Administrator]								AS CSC
			, C.[Company No_]											AS Company_No
			, C.[Company Name]											AS Company_Name
			, C.Inactive												AS Customer_Status
			, C.[No_]													AS Customer_No
			, C.[Name]													AS Customer_Name
			, C.[set_code]												AS Set_Code
			, C.[Address]												AS Address
			, C.[City]													AS City
			, C.[County]												AS ST
			, C.[Post Code]												AS Zip
			, CustInfo.[Salesperson Code]								AS Sales_Mgr
			, COALESCE(CON.SiteCoord_List, 'Facility Address')			AS SiteCoord_List
			, WOH.No_													AS WO_No
			, WOH.[service_type]										AS Service_Type
			, MIS_Reports.dbo.uf_NAV_WOL_TotalOHSReq_Actual(WOH.No_)	AS OHS_Days
			, CASE WHEN WOH.service_type IN ('AUDIO','NESS','DATASVCS','PROSVCS','OTHER') 
				THEN MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON') 
				ELSE MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) END AS RPR_revenue
			, S.Service_Start_Date										AS Service_Start_Date
			, S.Service_End_Date										AS Service_End_Date
			, S.Service_Date											AS Service_Date
			, WOH.Lost													AS Lost
			, NULLIF(WOH.[date_lost], '1/1/1753')						AS Lost_Date
			, NULLIF(WOH.[Reason Code], '')								AS Reason_Code
			, PREV_WOH.No_												AS PREV_WO_No
			, PREV_WOH.[Service Start Date]								AS PREV__Service_Start_Date
			, PREV_WOH.[Service End Date]								AS PREV__Service_End_Date
			, C.NAISC_Code												AS NAISC_Code
			, N.Description												AS NAISC_Description
			, S.WO_Status												AS WO_Status
			, NULLIF(WOH.warning_chkd_date, '1/1/1753')					AS Warning_Chkd_Date
			, NULLIF(WOH.warning_chkd_by, '')							AS Warning_Chkd_By
			, NULLIF(WOH.warning_flag, 0)								AS Warning_Flag
			, NULLIF(WOH.warning_reason, '')							AS Warning_Reason
			--, NULLIF(CL.Date, '1/1/1753')								AS Customer_Date
			--, CL.Comment												AS Customer_Comment
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
		LEFT OUTER JOIN dbo.[Examinetics$Work Order Header] PREV_WOH ON PREV_WOH.No_ = WOH.[Prior Work Order No_]
		LEFT OUTER JOIN dbo.[Examinetics$Customer] CustInfo ON CustInfo.No_ = WOH.[Customer No_]
		LEFT OUTER JOIN
			(
				SELECT	DISTINCT Customer_No
						, STUFF(
								(	SELECT	CHAR(10) + CASE WHEN Alternate = 1 THEN '**' ELSE '' END + SiteCoord_Name + ' ' + SiteCoord_Phone 
											+ CHAR(10) + CASE WHEN Alternate = 1 THEN '   ' ELSE '' END + SiteCoord_Email
									FROM #TBL_CONTACTS 
									WHERE Customer_No = T.Customer_No 
									FOR XML PATH('')),1,1,''
								) AS SiteCoord_List
				FROM #TBL_CONTACTS T
			) CON ON CON.Customer_No = WOH.[Customer No_]
		LEFT OUTER JOIN dbo.Examinetics$NAICS_Codes N ON N.Code = C.NAISC_Code
		--LEFT OUTER JOIN dbo.[Examinetics$Comment Line] CL ON CL.No_ = C.No_
		--												AND CL.Role = 'CRM'
		--LEFT OUTER JOIN dbo.[Examinetics$Work Order Comment] WOC ON WOC.[Document No_] = WOH.No_
		--													AND WOC.Code = 'ALL'
WHERE ((NULLIF(WOH.[date_lost], '1/1/1753') BETWEEN @PARM_START AND @PARM_STOP AND WOH.Lost = 1 AND NULLIF(WOH.[Reason Code], '') <> 'VARIANCE')
	OR (NULLIF(WOH.warning_chkd_date, '1/1/1753') > @PARM_START	AND WOH.Lost = 0 AND NULLIF(WOH.warning_flag, 0) = 1)
		AND S.WO_Status NOT IN ('BOOKED', 'CLOSED', 'SCHEDULED', 'SERVICED'))
	AND (WOH.[service_type] IN (@PARM_SERVICE) OR 'ALL' IN (@PARM_SERVICE))

--select * from #TBL_TEMP

SELECT	T.WOH_Source
		, T.WO_Status_Type
		, T.CSC
		, T.Company_No
		, T.Company_Name
		, CASE WHEN T.Customer_Status = 1 THEN 'Inactive' ELSE 'Active' END AS Customer_Status
		, T.Customer_No
		, T.Set_Code
		, T.Customer_Name
		, T.Address
		, T.City
		, T.ST
		, T.Zip
		, T.Sales_Mgr
		, T.SiteCoord_List
		, T.WO_No
		, T.Service_Type
		, T.OHS_Days
		, CASE WHEN ROW_NUMBER() OVER (PARTITION BY T.Customer_No ORDER BY T.Service_Start_Date) = 1 THEN CONVERT(INT, T.RPR_revenue) END AS RPR_revenue
		, T.Service_Start_Date
		, T.Service_End_Date
		, T.Lost
		, T.Lost_Date
		, T.Reason_Code
		, T.PREV_WO_No
		, T.PREV__Service_Start_Date
		, T.PREV__Service_End_Date
		, T.NAISC_Code
		, T.NAISC_Description
		, T.WO_Status
		, T.Warning_Chkd_Date
		, T.Warning_Chkd_By
		, T.Warning_Flag
		, T.Warning_Reason
		, C.CSC AS Marked_As_LOST
		, C.ChangeDate AS Marked_LOST_Date
		, COM.Comment_Type
		, COM.Customer_Date	
		, COM.Customer_Comment		
FROM #TBL_TEMP T
	LEFT OUTER JOIN
		(
			SELECT	[Primary Key Field 1 Value] AS WO_No
					, CONVERT(DATETIME, CONVERT(DATE,[Date and Time])) AS ChangeDate
					, REPLACE([User ID], 'TPA\', '') AS CSC
					, CASE WHEN [Field No_] = 150 THEN 'Lost' END AS Description
					, [New Value]
			FROM dbo.[Examinetics$Change Log Entry]
			WHERE [Table No_] = 50006
				and [Field No_] = 150
				AND [New Value] = 'true'
		) C ON C.WO_No = T.WO_No COLLATE Latin1_General_100_CI_AS
	LEFT OUTER JOIN
		(
			SELECT	T.Customer_No
					, T.WO_No
					, 'Customer' AS Comment_Type
					, NULLIF(CL.Date, '1/1/1753') AS Customer_Date
					, CL.Comment AS Customer_Comment
			FROM #TBL_TEMP T
				INNER JOIN dbo.[Examinetics$Comment Line] CL ON CL.No_ = T.Customer_No COLLATE Latin1_General_100_CI_AS
								AND CL.Role IN ('CRM', 'LOST')
			UNION ALL
			SELECT	T.Customer_No
					, T.WO_No
					, 'WO' AS Comment_Type
					, NULLIF(WOC.Date, '1/1/1753') AS Customer_Date
					, WOC.Comment AS Customer_Comment
			FROM #TBL_TEMP T
				INNER JOIN dbo.[Examinetics$Work Order Comment] WOC ON WOC.[Document No_] = T.WO_No COLLATE Latin1_General_100_CI_AS
												AND WOC.Code IN ('ALL', 'CRM', 'LOST')
		) COM ON COM.Customer_No = T.Customer_No
			AND COM.WO_No = T.WO_No
--where t.WO_Status_Type = 'LOST'
ORDER BY WOH_Source
		, WO_Status_Type DESC
		, Customer_Name

