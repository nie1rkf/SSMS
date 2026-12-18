DECLARE @PARM_OHS_TYPE	VARCHAR(20)
SET @PARM_OHS_TYPE = 'AUDIO'

SELECT	R.No_					AS OHS_ID
		, R.Name				AS OHS_NAME
		, R.[Job Title]			AS JOB_TITLE
		, CASE WHEN R.[Resource Group No_] LIKE 'OHS_AUDIO%' THEN 'AUDIO'
				WHEN R.[Resource Group No_] LIKE '%COVID%' THEN 'COVID'
				WHEN R.[Resource Group No_] = 'OHS_TEMP' OR R.[Resource Group No_] = '' THEN 'OTHER' ELSE 'MMP' END AS OHS_TYPE
		, R.[Resource Group No_]	AS RES_GROUP
		, E.[Employment Date]	AS Employment_Date
		, R.Education			AS Education
		, R.[rank]			AS Tech_Rank
		, LTRIM(RTRIM(R.Address)) + ' ' + LTRIM(RTRIM(R.[Address 2]))	AS ADDRESS
		, R.City				AS CITY
		, R.County				AS STATE
		, R.[Post Code]			AS ZIP_CODE
		, E.[Home Phone No_]		AS Home_Phone
		, E.[Phone No_]			AS Main_Phone
		, E.[Mobile Phone No_]		AS Mobile_Phone
		, E.[Company E-Mail]		AS EMAIL
		, MGR.[Last Name] + ', ' + MGR.[First Name] AS Manager
		, SUP.[Last Name] + ', ' + SUP.[First Name] AS Supervisor
		, REG.Region_Name			AS REGION_NAME
		, R.[Last Date Modified]	AS R_Last_Date_Modified
		, E.[Last Date Modified]	AS E_Last_Date_Modified
		, CASE WHEN R.[Last Date Modified] BETWEEN DATEADD(DAY, -35, GETDATE()) AND GETDATE() OR E.[Last Date Modified] BETWEEN DATEADD(DAY, -35, GETDATE()) AND GETDATE()
				THEN 1 ELSE 0 END AS Last_Date_Modified
FROM dbo.Examinetics$Resource R
	LEFT OUTER JOIN dbo.Examinetics$Employee E
	LEFT OUTER JOIN dbo.Examinetics$Employee SUP ON SUP.No_ = E.[Supervisor ID]
	LEFT OUTER JOIN dbo.Examinetics$Employee MGR ON MGR.No_ = E.[Manager No_]
			ON E.No_ = R.No_
	LEFT OUTER JOIN
		(
			SELECT	DISTINCT RR.target AS OHS_ID
					, STUFF(
							(	SELECT DISTINCT ', ' + REPLACE(REPLACE(RM1.name, '.HA', ''), '.HH', '')
								FROM dbo.Examinetics$region_rule RR1
									INNER JOIN dbo.Examinetics$region_mgmt RM1 ON RM1.region_no = RR1.region_no
								WHERE RR1.target = RR.target
									AND RM1.date_start <= GETDATE()
									AND (NULLIF(RM1.date_stop, '1/1/1753') IS NULL OR RM1.date_stop > GETDATE())
									AND RM1.type IN ('HUB_HOME', 'HUB_AWAY', 'SPECIAL')
								FOR XML PATH('')),1,1,''
							) AS Region_Name
			FROM dbo.Examinetics$region_rule RR
				INNER JOIN dbo.Examinetics$region_mgmt RM ON RM.region_no = RR.region_no
			WHERE RR.type = 'PERSON'
				AND RM.date_start <= GETDATE()
				AND (NULLIF(RM.date_stop, '1/1/1753') IS NULL OR RM.date_stop > GETDATE())
				AND RR.target <> ''
				AND RM.type IN ('HUB_HOME', 'HUB_AWAY', 'SPECIAL')
		) REG ON REG.OHS_ID = R.No_
WHERE R.Blocked = 0
	AND R.placeholder = 0
	AND R.[Resource Group No_] NOT IN ('OHS_NURSE', 'OHS_MD', 'OHS_EXTRA', 'CORP_TECH')
	AND CASE WHEN R.[Resource Group No_] LIKE 'OHS_AUDIO%' THEN 'AUDIO' 
			WHEN R.[Resource Group No_] LIKE '%COVID%' THEN 'COVID' 
			WHEN R.[Resource Group No_] = 'OHS_TEMP' OR R.[Resource Group No_] = '' THEN 'OTHER' ELSE 'MMP' END = @PARM_OHS_TYPE
	--AND R.[Resource Group No_] LIKE 'OHS_AUDIO%'
ORDER BY R.Name

select * from dbo.Examinetics$Employee where No_ = '102360'