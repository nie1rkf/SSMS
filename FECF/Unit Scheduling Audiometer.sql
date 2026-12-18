IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TEMP_AL'))
DROP TABLE #TEMP_AL;

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TEMP_CRS'))
DROP TABLE #TEMP_CRS;


SELECT *
INTO #TEMP_AL 
FROM dbo.AssigneeList
WHERE Category = 'UNIT'

SELECT *
INTO #TEMP_CRS
FROM dbo.CalibrationsReportSummary 
WHERE EquipType = 'AUD' 


SELECT	FAA.[Unit_no] AS Unit_No
		, AL.[Description]
		, REPLACE(REPLACE(FAA.[UnitTypeDescription], '-', ''), 'UNIT', '') AS UnitType
		, COALESCE(RS.[Count], 0)	AS [Count]
		, COALESCE(RS.[GOOD], 0)	AS [Good]
		, RS.[NextExp]				AS Next_Expire
		, COALESCE(RS.[Expired], 0) AS [Expired]
		, RS.[1st_Exp]				AS [1st_Expired]
		, COALESCE(RS.[Due], 0)		AS [Due (14 days)]
		, RS.[1st_Due]				AS [1st_Due]
		, COALESCE(RS.[Plan], 0)	AS [Plan (30 days)]
		, RS.[1st_Plan]				AS [1st_Plan]
		, FAA.[Default_Service_Type] AS Service_Type
		, FAA.[Blocked]				AS NAV_Blocked
		, CASE WHEN CONVERT(INT, AL.[Inactive]) = 1 THEN 'Y' END AS FECF_Inactive
		, CASE WHEN FAA.[Inactive] = 1 THEN 'Y' END 	AS NAV_Inactive
FROM #TEMP_AL AL
	LEFT OUTER JOIN #TEMP_CRS RS ON RS.AssigneeID = AL.ID
	LEFT OUTER JOIN
		(
			SELECT	No_ AS Unit_no
					, Description AS RSE_NAME
					, CASE	WHEN CHARINDEX('MMP', [Resource Group No_]) > 0 THEN 'MMP' 
							WHEN CHARINDEX('XRAY', [Resource Group No_]) > 0 THEN 'XRAY'
							ELSE 'Audio' END AS Default_Service_Type
					, [Resource Group No_] AS UnitTypeDescription 
					, [Resource Type] 
					, 'Unit' AS RSE_Type
					, Blocked
					, Inactive
			FROM EXM_NAVISION.dbo.[Examinetics$Fixed Asset]
			WHERE [Resource Type] = 2
		) FAA ON FAA.Unit_no = 'UN10' + AL.Name COLLATE Latin1_General_100_CI_AS 
			OR (AL.Name LIKE 'OTG%' AND FAA.Unit_no LIKE 'OTG%' COLLATE Latin1_General_100_CI_AS AND AL.Name = REPLACE(FAA.Unit_no, ' ', '') COLLATE Latin1_General_100_CI_AS )
			OR (FAA.Unit_no = 'OTG-1' AND AL.name = 'OTG' COLLATE Latin1_General_100_CI_AS)
WHERE AL.Inactive = 0 
ORDER BY AL.ID
		, RS.AssigneeID
		, RS.EquipType
