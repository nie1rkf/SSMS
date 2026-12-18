--==================================================================================================================
-- 8MAN CUST - NON-8Man WO
-- These are NOT an error - Retesting AND such might NOT require an 8-man unit.
--==================================================================================================================
SELECT	'8MAN CUST - NON-8Man WO'	AS Error
		, CON.[Company No_]			AS Company_No
		, CON.[Company Name]		AS Company_Name
		, CON.no_					AS Customer_No
		, CON.name					AS Customer_Name
		, WOH.No_					AS WO_NO
		, WOH.[Service Start Date]	AS Service_Start_Date
		, WOH.[Service END Date]	AS Service_End_Date
		, WOH.service_type			AS Service_Type
		, S.WO_Status				AS WO_Status
FROM dbo.[Examinetics$Work Order Header] WOH 
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN dbo.[Examinetics$Contact] CON ON CON.NO_ = WOH.[Customer No_]
	LEFT OUTER JOIN 
		(
			SELECT	DISTINCT [Work Order No_]
					, Description
					, 'Y' AS '8Man'
			FROM dbo.[Examinetics$Work Order Line] 
			WHERE Description LIKE '%8%MAN%' 
		) Eight ON Eight.[Work ORder No_] = WOH.[NO_]
	INNER JOIN 
		(
			SELECT	RM.[region_no]	AS RM_Region_No
					, RM.[no_series]		AS RM_No_Series
					, RM.[name]				AS RM_Name
					, RM.[type]				AS RM_Type
					, RM.[priority]			AS RM_Priority
					, RM.[productivity]		AS RM_Productivity
					, RM.[date_start]		AS RM_Date_Start
					, RM.[date_stop]		AS RM_Date_Stop
					, RM.[owner]			AS RM_Owner
					, RR.[type]				AS RR_Type
					, RR.[target]			AS RR_Target
					, RR.[rule]				AS RR_Rule
					, RR.[target_priority]  AS RR_Target_Priority
					, CRRSVC.RM_SERVICE		AS RM_SERVICE
			FROM dbo.Examinetics$region_mgmt RM 
				INNER JOIN dbo.Examinetics$region_rule RR ON RR.region_no = RM.region_no
				LEFT OUTER JOIN
					(
						SELECT	RR.region_no
								, RR.Target	AS RM_Service
						FROM dbo.Examinetics$region_mgmt RM 
							INNER JOIN dbo.Examinetics$region_rule RR on RR.region_no = RM.region_no
						WHERE GETDATE() BETWEEN COALESCE(NULLIF(date_start, '17530101'), '19000101') AND COALESCE(NULLIF(date_stop, '17530101'), '99991231')
							AND RR.type = 'SERVICE'
					) CRRSVC ON CRRSVC.region_no = RM.region_no
			WHERE GETDATE() BETWEEN COALESCE(NULLIF(date_start, '17530101'), '19000101') AND COALESCE(NULLIF(date_stop, '17530101'), '99991231')
				AND RR.type IN ('STATE', 'ZIPCODE', 'COMPANY', 'CUSTOMER')
				AND RM.name LIKE '%8%MAN%'
		-- CurrentRegionRules
		) CRR ON (CRR.RM_SERVICE = WOH.service_type OR CRR.RM_SERVICE IS NULL)
			AND ((CRR.RR_TYPE = 'STATE' AND WOH.[Service State] = RR_target)
				OR (CRR.RR_TYPE = 'ZIPCODE' AND left(WOH.[Service Post Code], 5) = RR_target)
				OR (CRR.RR_TYPE = 'COMPANY' AND CON.[Company No_] = RR_target)
				OR (CRR.RR_TYPE = 'CUSTOMER' AND WOH.[Customer No_] = RR_target))
WHERE WOH.serviced = 0 
	AND WOH.reported = 0 
	AND WOH.invoiced = 0 
	AND WOH.cancelled = 0 
	AND WOH.closed = 0 
	AND WOH.lost = 0 
	AND WOH.[Service Start Date] BETWEEN COALESCE(NULLIF(crr.RM_date_start, '17530101'),'19000101') AND COALESCE(NULLIF(crr.RM_date_stop, '17530101'),'99991231') 
	AND CON.[Company No_] <> '100001' 
	AND CON.Inactive = 0 
	AND NOT COALESCE(Eight.[8Man], 'N') = 'Y'
	AND NOT WOH.service_type IN ('DATASVCS','PROSVCS')

--==================================================================================================================
-- END 8MAN CUST - NON-8Man WO
--==================================================================================================================
--==================================================================================================================
-- REGION Region Config Errors
--==================================================================================================================
SELECT	'REGION CONFIG' AS Error
		, 'A'			AS SRC
		, CASE WHEN (RR_type = 'Company'		AND NOT RM_TYPE = 'SPECIAL' )		THEN 'COT ' ELSE '' END 
			+ CASE WHEN (RR_type = 'Customer'	AND NOT RM_TYPE = 'SPECIAL' )	THEN 'CUT ' ELSE '' END 
			+ CASE WHEN (RR_type = 'Company'	AND NOT RM_productivity = .8)	THEN 'CODU' ELSE '' END 
			+ CASE WHEN (RR_type = 'Customer'	AND NOT RM_productivity = .8)	THEN 'CUDU' ELSE '' END AS ErrorCode
		, COALESCE([RM_SERVICE], 'ALL') AS RM_Service
		, RM_region_no
		, RM_name
		, RM_type
		, RM_priority
		, RM_productivity
		, RM_date_start
		, RM_date_stop
		, RM_owner
		, '' AS RR_type
		, '' AS RR_target
		, '' AS RR_rule
		, '' AS RR_target_priority
FROM 
(
	SELECT	RM.[region_no]	AS RM_Region_No
			, RM.[no_series]		AS RM_No_Series
			, RM.[name]				AS RM_Name
			, RM.[type]				AS RM_Type
			, RM.[priority]			AS RM_Priority
			, RM.[productivity]		AS RM_Productivity
			, RM.[date_start]		AS RM_Date_Start
			, RM.[date_stop]		AS RM_Date_Stop
			, RM.[owner]			AS RM_Owner
			, RR.[type]				AS RR_Type
			, CRRSVC.RM_SERVICE		AS RM_SERVICE
	FROM dbo.Examinetics$region_mgmt RM 
		INNER JOIN dbo.Examinetics$region_rule RR on RM.region_no = RR.region_no
		LEFT OUTER JOIN 
			(
				SELECT	RR.region_no
						, RR.Target	AS RM_Service
				FROM dbo.Examinetics$region_mgmt RM 
					INNER JOIN dbo.Examinetics$region_rule RR on RR.region_no = RM.region_no
				WHERE GETDATE() BETWEEN COALESCE(NULLIF(date_start, '17530101'), '19000101') AND COALESCE(NULLIF(date_stop, '17530101'), '99991231')
					AND RR.type = 'SERVICE'
			) CRRSVC ON CRRSVC.region_no = RM.region_no
	WHERE GETDATE() BETWEEN COALESCE(NULLIF(date_start, '17530101'), '19000101') AND COALESCE(NULLIF(date_stop, '17530101'), '99991231')
		AND RR.type IN ('STATE', 'ZIPCODE', 'COMPANY', 'CUSTOMER')
	-- CurrentRegionRules
	) CRR 
WHERE (RR_type = 'Company' AND NOT RM_TYPE = 'SPECIAL')
	OR (RR_type = 'Customer' AND NOT RM_TYPE = 'SPECIAL')
	OR (RR_type = 'Company' AND NOT RM_productivity = .8)
	OR (RR_type = 'Customer' AND NOT RM_productivity = .8)

UNION ALL
SELECT	'REGION CONFIG' AS Error
		, 'B' SRC
		, CASE WHEN (RM_Type		= 'HUB_HOME'	AND NOT RM_name LIKE '%HH')			THEN 'HHNM' ELSE '' END 
			+ CASE WHEN (RM_Type	= 'HUB_AWAY'	AND NOT RM_name LIKE '%HA')			THEN 'HANM' ELSE '' END 
			+ CASE WHEN (RM_Type	= 'HUB_HOME'	AND NOT RM_productivity = .85)		THEN 'HHDU' ELSE '' END 
			+ CASE WHEN (RM_Type	= 'HUB_AWAY'	AND NOT RM_productivity = .75)		THEN 'HADU' ELSE '' END 
			+ CASE WHEN (RM_Type	= 'ROUTED'		AND NOT RM_productivity = .70)		THEN 'RTDU' ELSE '' END 
			+ CASE WHEN (RM_Type	= 'ROUTED'		AND NOT RM_priority IN (300, 10))	THEN 'RTRI' ELSE '' END 
			+ CASE WHEN (RM_Type	= 'HUB_HOME'	AND NOT RM_priority = 150)			THEN 'HHRI' ELSE '' END 
			+ CASE WHEN (RM_Type	= 'HUB_AWAY'	AND NOT RM_priority = 200)			THEN 'HARI' ELSE '' END AS ErrorCode
			, COALESCE(RM_SERVICE, 'ALL') RM_SERVICE
			, RM_region_no
			, RM_name
			, RM_type
			, RM_priority
			, RM_productivity
			, RM_date_start
			, RM_date_stop
			, RM_owner
			, '' RR_type
			, '' RR_target
			, '' RR_rule
			, '' RR_target_priority
FROM 
(
	SELECT	RM.[region_no]	AS RM_Region_No
			, RM.[no_series]		AS RM_No_Series
			, RM.[name]				AS RM_Name
			, RM.[type]				AS RM_Type
			, RM.[priority]			AS RM_Priority
			, RM.[productivity]		AS RM_Productivity
			, RM.[date_start]		AS RM_Date_Start
			, RM.[date_stop]		AS RM_Date_Stop
			, RM.[owner]			AS RM_Owner
			, RM.[type]				AS RR_Type
			, CRRSVC.RM_SERVICE		AS RM_SERVICE
	FROM dbo.Examinetics$region_mgmt RM 
		LEFT OUTER JOIN 
			(
				SELECT	RR.region_no
						, RR.Target	AS RM_Service
				FROM dbo.Examinetics$region_mgmt RM 
					INNER JOIN dbo.Examinetics$region_rule RR on RR.region_no = RM.region_no
				WHERE GETDATE() BETWEEN COALESCE(NULLIF(date_start, '17530101'), '19000101') AND COALESCE(NULLIF(date_stop, '17530101'), '99991231')
					AND RR.type = 'SERVICE'
			) CRRSVC ON CRRSVC.region_no = RM.region_no
	WHERE GETDATE() BETWEEN COALESCE(NULLIF(date_start, '17530101'), '19000101') AND COALESCE(NULLIF(date_stop, '17530101'), '99991231')
-- CurrentRegionRules
) CRR 
WHERE (RM_Type = 'HUB_HOME' AND NOT RM_name like '%HH')
	OR (RM_Type = 'HUB_AWAY' AND NOT RM_name like '%HA')
	OR (RM_Type = 'HUB_HOME' AND NOT RM_productivity = .85)
	OR (RM_Type = 'HUB_AWAY' AND NOT RM_productivity = .75)
	OR (RM_Type = 'HUB_HOME' AND NOT RM_priority = 150)
	OR (RM_Type = 'HUB_AWAY' AND NOT RM_priority = 200)
	OR (RM_Type = 'ROUTED' AND NOT RM_productivity = .70)
	OR (RM_Type = 'ROUTED' AND NOT RM_priority in (300, 50, 10))
--==================================================================================================================
-- END Region Config Errors
--==================================================================================================================

--==================================================================================================================
-- Company In Region Mgmt But Not In Contacts or Customer In Region Mgmt But Not In Customer
--==================================================================================================================
SELECT	'Company In Region Mgmt But Not In Contacts'
		, RM.region_no	AS Region_No
		, RM.name		AS Region_Name
		, RR.Type  		AS Region_Type
FROM dbo.Examinetics$region_mgmt RM 
	INNER JOIN dbo.Examinetics$region_rule RR on RM.region_no = RR.Region_NO 
	LEFT OUTER JOIN dbo.Examinetics$Contact CON on CON.no_ = RR.target 
WHERE RR.type IN ('COMPANY')
	AND CON.type <> 0 

-- CUS NOT CUS
SELECT	'Customer In Region Mgmt But Not In Customer'
		, RM.region_no	AS Region_No
		, RM.name		AS Region_Name
		, RR.Type  		AS Region_Type
FROM dbo.Examinetics$region_mgmt RM 
	INNER JOIN dbo.Examinetics$region_rule RR on RM.region_no = RR.Region_NO 
	LEFT OUTER JOIN dbo.Examinetics$Contact CON on CON.no_ = RR.target 
WHERE RR.type IN ('CUSTOMER')
	AND CON.type <> 2 

--==================================================================================================================
-- Customer Division Check
--==================================================================================================================
SELECT	'Customer Division Check' AS Error
		, RM.region_no	AS Region_No
		, RM.name		AS Region_Name
		, RR.Type		AS Region_Type
		, RR.target		AS Region_Target
		, DivCount.ChildRecs
		, (	SELECT '[' + ORG_ID + ']' AS "data()" 
			FROM DataPipe_PROD.dbo.EXM_CustomerHierarchy3 CH 
			WHERE CH.NAVISION_PARENT_ORG_ID = RR.target COLLATE Latin1_General_100_CI_AS 
			ORDER BY 1 FOR XML PATH('')) AS DivChildList
		, (	SELECT '[' + RR2.target + ']' AS "data()" 
			FROM dbo.Examinetics$region_mgmt RM2 
				INNER JOIN dbo.Examinetics$region_rule RR2 ON RM2.region_no = RR2.Region_NO 
			WHERE RM2.region_no = RM.Region_no 
				AND RR2.type = 'CUSTOMER' 
				AND GETDATE() BETWEEN COALESCE(NULLIF(RM2.date_start, '17530101'), '19000101') AND COALESCE(NULLIF(RM2.date_stop, '17530101'), '99991231')
			ORDER BY 1 FOR XML PATH('')) AS RegionTargetList
FROM dbo.Examinetics$region_mgmt RM 
	INNER JOIN dbo.Examinetics$region_rule RR ON RR.region_no = RM.Region_NO 
	INNER JOIN 
		(
			SELECT	NAVISION_PARENT_ORG_ID
					, COUNT(*) AS ChildRecs 
			FROM DataPipe_PROD.dbo.EXM_CustomerHierarchy3 
			GROUP BY NAVISION_PARENT_ORG_ID
		) DivCount ON DivCount.NAVISION_PARENT_ORG_ID = RR.target COLLATE Latin1_General_100_CI_AS
WHERE RR.type IN ('CUSTOMER')
	AND GETDATE() BETWEEN COALESCE(NULLIF(date_start, '17530101'), '19000101') AND COALESCE(NULLIF(date_stop, '17530101'), '99991231')
	AND DivCount.ChildRecs >= 1
--==================================================================================================================
-- END Customer Division Check
--==================================================================================================================

--==================================================================================================================
-- Missing Facilities for Division Targets
--==================================================================================================================
SELECT 'Missing Facilities for Division Targets' AS Error
		, DIVS.Region_No		AS Division_Region_No
		, DIVS.Region_Name		AS Division_Name
		, DIVS.Region_Target	AS Division_Target
		, 'CUSTOMER'			AS Missing_RuleType
		, '='					AS Missing_Rule
		, CASE WHEN RR_Target.target IS NULL THEN DIVCHILD.MissingTarget		ELSE '' END AS Missing_RuleTarget 
		, CASE WHEN RR_Target.target IS NULL THEN DIVCHILD.MissingTargetName	ELSE '' END AS Missing_RuleTargetName
		, CASE WHEN RR_Target.target IS NULL THEN DIVCHILD.COMPANY_NAME			ELSE '' END AS Company_Name
		, CASE WHEN RR_Target.target IS NULL AND DIVCHILD.INACTIVE = 0 THEN 'Y' ELSE 'N' END AS Missing_IsActive
FROM 
(
	SELECT RM.region_no	AS Region_No
			, RM.name	AS Region_Name
			, RR.Type	AS Region_Type
			, RR.target	AS Region_Target
			, ChildRecs
	FROM dbo.Examinetics$region_mgmt RM 
		INNER JOIN dbo.Examinetics$region_rule RR on RM.region_no = RR.Region_NO 
		INNER JOIN
			(
				SELECT	NAVISION_PARENT_ORG_ID
						, COUNT(*) ChildRecs 
				FROM DataPipe_PROD.dbo.EXM_CustomerHierarchy3 
				GROUP BY NAVISION_PARENT_ORG_ID
			) DivCount on DivCount.NAVISION_PARENT_ORG_ID = RR.target COLLATE Latin1_General_100_CI_AS
	WHERE RR.type IN ('CUSTOMER')
		AND GETDATE() BETWEEN COALESCE(NULLIF(date_start, '17530101'), '19000101') AND COALESCE(NULLIF(date_stop, '17530101'), '99991231')
		AND DivCount.ChildRecs >= 1
) DIVS
	INNER JOIN 
		(
			SELECT org_id 'MissingTarget', NAVISION_PARENT_ORG_ID, HIERARCHY, ORG_NAME 'MissingTargetName', COMPANY_NAME, INACTIVE 
			FROM DataPipe_PROD.dbo.EXM_CustomerHierarchy3 CH WHERE ORG_NUM = 9 AND INACTIVE = 0 
		) DIVCHILD ON DIVCHILD.NAVISION_PARENT_ORG_ID = DIVS.Region_Target COLLATE Latin1_General_100_CI_AS
	LEFT OUTER JOIN dbo.Examinetics$region_rule RR_Target ON RR_Target.region_no = DIVS.region_no 
														AND RR_Target.target = DIVCHILD.MissingTarget COLLATE Latin1_General_100_CI_AS
														AND RR_Target.type = 'Customer'
WHERE RR_Target.target IS NULL
ORDER BY DIVS.Region_Name
		, DIVS.Region_Target
		, RR_Target.target
--==================================================================================================================
-- END Missing Facilities for Division Targets
--==================================================================================================================

--==================================================================================================================
-- WOs whose ZIP is NOT in a Region
--==================================================================================================================
SELECT	'Zipcode is NOT in a Region'	AS Error
		, WOH.No_					AS WO_No
		, WOH.service_type			AS Service_Type
		, S.WO_Status				AS WO_Status
		, WOH.[Service State]		AS Service_State
		, WOH.[Service Post Code]	AS Service_Post_Code
		, WOH.[Service Start Date]	AS Service_Start_Date
		, WOH.[Service End Date]	AS Service_End_Date
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
WHERE (NULLIF(LEFT(WOH.[Service Post Code], 5), '') NOT IN (SELECT target 
															FROM dbo.Examinetics$region_mgmt RM
																INNER JOIN dbo.Examinetics$region_rule RR ON RR.region_no = RM.region_no
																WHERE GETDATE() BETWEEN COALESCE(NULLIF(date_start, '17530101'), '19000101') AND COALESCE(NULLIF(date_stop, '17530101'), '29991231')
																	AND RR.type = 'ZIPCODE'))
	AND COALESCE(NULLIF(WOH.[Service END date], '17530101'), '29991231') >= GETDATE()
	AND WOH.Serviced = 0 
	AND	WOH.Reported = 0 
	AND	WOH.Invoiced = 0 
	AND	WOH.Closed = 0 
	AND	WOH.Cancelled = 0 
	AND	WOH.Lost = 0
	AND WOH.service_type in ('Audio','MMP','NESS')
--==================================================================================================================
-- END WOs whose ZIP is NOT in a Region
--==================================================================================================================

--==================================================================================================================
-- WOs whose STATE is NOT in a Region
--==================================================================================================================
SELECT	'State is NOT in a Region' AS Error
		, WOH.No_					AS WO_No
		, WOH.service_type			AS Service_Type
		, S.WO_Status				AS WO_Status
		, WOH.[Service State]		AS Service_State
		, WOH.[Service Post Code]	AS Service_Post_Code
		, WOH.[Service Start Date]	AS Service_Start_Date
		, WOH.[Service End Date]	AS Service_End_Date
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
WHERE (NULLIF(WOH.[Service State], '') NOT IN (	SELECT target 
												FROM dbo.Examinetics$region_mgmt RM
													INNER JOIN dbo.Examinetics$region_rule RR ON RR.region_no = RM.region_no
													WHERE GETDATE() BETWEEN COALESCE(NULLIF(date_start, '17530101'), '19000101') AND COALESCE(NULLIF(date_stop, '17530101'), '29991231')
														AND RR.type = 'STATE')) 
	AND COALESCE(NULLIF(WOH.[Service END date], '17530101'), '29991231') >= GETDATE()
	AND WOH.Serviced = 0 
	AND	WOH.Reported = 0 
	AND	WOH.Invoiced = 0 
	AND	WOH.Closed = 0 
	AND	WOH.Cancelled = 0 
	AND	WOH.Lost = 0
	AND WOH.service_type in ('Audio','MMP','NESS')
--==================================================================================================================
-- END WOs whose STATE is NOT in a Region
--==================================================================================================================

--==================================================================================================================
-- WOs with NO ZIP OR State OR No Customer for Work Order
--==================================================================================================================
SELECT	CASE WHEN WOH.[Customer No_] = '' THEN '[No Customer for Work Order]' 
			ELSE CASE WHEN WOH.[Service State] = '' THEN '[Missing State] ' ELSE '                ' END 
			+ CASE WHEN WOH.[Service Post Code] = '' THEN '[Missing ZIP]' ELSE '' END END AS Error 
		, WOH.NO_						AS WO_No
		, WOH.[Account Administrator]	AS CSC
		, WOH.service_type				AS Service_Type
		, S.WO_Status					AS WO_Status
		, COALESCE(CON.[Company Name], '') AS Company_Name
		, WOH.[Customer No_]			AS Customer_No
		, COALESCE(CON.Name, '')		AS Customer_Name
		, WOH.[Service State]			AS WO_Service_State
		, WOH.[Service Post Code]		AS WO_ZipCode
		, WOH.[Service Start Date]		AS Service_Start_Date
		, WOH.[Service END Date]		AS Service_End_Date
		, WOH.region_no					AS WO_Region_No
		, COALESCE(CON.County, '')		AS Customer_State
		, COALESCE(CON.City, '')		AS Customer_City
		, COALESCE(CON.[Post Code], '')	AS Customer_PostCode
		, COALESCE(RM.Name, '')         AS Current_Region_Name
		, RM.priority					AS Priority
FROM dbo.[Examinetics$Work Order Header] WOH 
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	LEFT OUTER JOIN dbo.Examinetics$Contact CON ON CON.no_ = WOH.[Customer No_]
	LEFT OUTER JOIN dbo.Examinetics$region_mgmt RM ON RM.region_no = WOH.region_no 
WHERE (WOH.[Service Post Code] = '' OR WOH.[Service State] = '') 
	AND COALESCE(NULLIF(S.Service_Date, '17530101'), '29991231') >= GETDATE() 
	AND WOH.Serviced = 0 
	AND WOH.Reported = 0 
	AND WOH.Invoiced = 0 
	AND WOH.Closed = 0 
	AND WOH.Cancelled = 0 
	AND WOH.Lost = 0 
	AND WOH.service_type IN ('Audio','MMP','NESS') 
ORDER BY Error
		, [Service Start Date] 

--==================================================================================================================
-- END WOs with NO ZIP OR State OR No Customer for Work Order
--==================================================================================================================
