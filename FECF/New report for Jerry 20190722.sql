use FECF_AssetTracking

--======================================================================================================================================================
-- ONE
--======================================================================================================================================================
SELECT	COALESCE(CONVERT(VARCHAR(10), MaintDate, 101), '') AS MntDate
		, CASE	WHEN E.EquipType NOT IN ('ABS', 'ANM', 'AUD', 'BBC', 'EAR', 'ECM', 'ECS', 'FTK', 'MIL', 'MISC', 'PCT', 'QCAL', 'QFT', 'SLC', 'SLM', 'SLO', 'ssi', 'XDM', 'XSM')
				THEN 'N/A'
				ELSE COALESCE(CONVERT(VARCHAR(10), CmpDate, 101)  , '') END AS LastCalibrationDate
		, COALESCE(CONVERT(VARCHAR(10), ME.ExpDate, 101), '')		AS ExpDate 
		, COALESCE(CONVERT(VARCHAR(10), AE.AssignDO, 101)  , '')	AS AssignedDateOut
		, CASE	WHEN E.EquipType NOT IN ( 'ABS', 'ANM', 'AUD', 'BBC', 'EAR', 'ECM', 'ECS', 'FTK', 'MIL', 'MISC', 'PCT', 'QCAL', 'QFT', 'SLC', 'SLM', 'SLO', 'ssi', 'XDM', 'XSM')
				THEN ' -- -- --'
				WHEN E.EquipType IN ('ABS', 'ANM', 'AUD', 'BBC', 'EAR', 'ECM', 'ECS', 'FTK', 'MIL', 'MISC', 'PCT', 'QCAL', 'QFT', 'SLC', 'SLM', 'SLO', 'ssi', 'XDM', 'XSM')
					AND COALESCE(mE.CalibrationEventCount, 0) = 0  
				THEN 'NeverCalibrated' 
				ELSE CASE	WHEN ME.ExpDate < GETDATE() THEN 'Expired' 
							WHEN DATEADD(DAY, -14, ME.ExpDate ) < GETDATE() THEN Due
							WHEN DATEADD(DAY, -30, ME.ExpDate ) < GETDATE() THEN [Plan]
							ELSE '' END
				END	AS Status 
		, COALESCE(AE.AssigneeName, '*Not Assigned*')	AS AssigneeName
		, COALESCE(AE.AssigneeCategory , '')			AS AssigneeCategory
		, E.EquipType 
		, ET.EquipTypeDescription
		, E.EquipID
		, ET.Category EquipmentCategory
		, E.Model
		, E.Serial
FROM dbo.Equipment E
	LEFT OUTER JOIN  dbo.EquipmentType ET on ET.EquipType = E.EquipType
	LEFT OUTER JOIN dbo.MaintenanceEvent ME ON ME.EquipID = E.EquipID
											AND ME.isLatest = 1 
											AND ME.RepairType = 'calibration'
	LEFT OUTER JOIN dbo.AssignmentEvent AE ON AE.EquipID = E.EquipID
											AND AE.isLatest = 1
WHERE E.EquipType IN ('ABS', 'ANM', 'AUD', 'BBC', 'EAR', 'ECM', 'ECS', 'FTK', 'MIL', 'MISC', 'PCT', 'QCAL', 'QFT', 'SLC', 'SLM', 'SLO', 'ssi', 'XDM', 'XSM')
	AND E.inactive = 0 
ORDER BY AE.AssigneeName
		, ET.Category
		, E.EquipType
		, ME.MaintDate
		, ME.EquipID
--======================================================================================================================================================
--======================================================================================================================================================

--======================================================================================================================================================
-- TWO
--======================================================================================================================================================
; WITH CTE AS 
(
	SELECT	AL.ID	AS AssigneeID
			, ME.MaintDate	AS MntDate
			, CASE	 WHEN E.EquipType NOT IN ('ABS', 'ANM', 'AUD', 'BBC', 'EAR', 'ECM', 'ECS', 'FTK', 'MIL', 'MISC', 'PCT', 'QCAL', 'QFT', 'SLC', 'SLM', 'SLO', 'ssi', 'XDM', 'XSM')
					THEN 'N/A'
					ELSE COALESCE(COALESCE(VARCHAR(10), CmpDate, 101)  , '') 
					END AS LastCalibrationDate
			, ME.ExpDate
			, ET.AssignDO AS AssignedDateOut
			, CASE	WHEN E.EquipType NOT IN ('ABS', 'ANM', 'AUD', 'BBC', 'EAR', 'ECM', 'ECS', 'FTK', 'MIL', 'MISC', 'PCT', 'QCAL', 'QFT', 'SLC', 'SLM', 'SLO', 'ssi', 'XDM', 'XSM')
					THEN ' -- -- --'
					WHEN E.EquipType IN ('ABS', 'ANM', 'AUD', 'BBC', 'EAR', 'ECM', 'ECS', 'FTK', 'MIL', 'MISC', 'PCT', 'QCAL', 'QFT', 'SLC', 'SLM', 'SLO', 'ssi', 'XDM', 'XSM')
						AND COALESCE(ME.CalibrationEventCount, 0) = 0  THEN NeverCalibrated
					ELSE CASE	WHEN ExpDate < GETDATE() THEN 'Expired' 
								WHEN DATEADD(DAY, -14, ME.ExpDate ) < GETDATE() THEN Due
								WHEN DATEADD(DAY, -30, ME.ExpDate ) < GETDATE() THEN [Plan]
								ELSE '' END
						END AS Status 
			, COALESCE(AL.name, '*Not Assigned*')	AS AssigneeName
			, COALESCE(AL.category , '')			AS AssigneeCategory
			, AE.AssignDO
			, E.EquipType 
			, ET.EquipTypeDescription
			, E.EquipID
			, ET.Category EquipmentCategory
			, E.Model
			, E.Serial
	FROM dbo.AssigneeList AL
		LEFT OUTER JOIN dbo.AssignmentEvent AE ON AE.AssigneeID = AL.ID
											AND AE.isLatest = 1 
		LEFT OUTER JOIN dbo.MaintenanceEvent ME 
			INNER JOIN dbo.Equipment E
					INNER JOIN dbo.EquipmentType ET ON ET.Equiptype = E.EquipType
				ON E.EquipID = ME.EquipID 	
			ON ME.EquipID = AE.EquipID
			AND ME.isLatest = 1
			AND ME.RepairType = 'calibration'
	WHERE (E.EquipType IN ('ABS', 'ANM', 'AUD', 'BBC', 'EAR', 'ECM', 'ECS', 'FTK', 'MIL', 'MISC', 'PCT', 'QCAL', 'QFT', 'SLC', 'SLM', 'SLO', 'ssi', 'XDM', 'XSM') 
			AND E.Inactive = 0)
		OR (AL.id NOT IN (SELECT distinct  AssigneeID FROM AssignmentEvent  WHERE isLatest = 1))
		OR (E.EquipID NOT IN (SELECT distinct equipid FROM MaintenanceEvent WHERE isLatest = 1 AND RepairType = 'calibration')
			AND E.EquipType IN ('ABS', 'ANM', 'AUD', 'BBC', 'EAR', 'ECM', 'ECS', 'FTK', 'MIL', 'MISC', 'PCT', 'QCAL', 'QFT', 'SLC', 'SLM', 'SLO', 'ssi', 'XDM', 'XSM'))
)

SELECT 
  AssigneeID 
, COALESCE([AssigneeName], fa.Unit_no) AssigneeName 
, COALESCE(fa.Unit_no, '') Nav_Unit_no
, COALESCE([AssigneeCategory]    , '') as [AssigneeCategory]
, COALESCE([EquipType]			 , '') as [EquipType]
, COALESCE([EquipTypeDescription], '') as [EquipTypeDescription]
, COALESCE(COALESCE(VARCHAR(15), nullif(Count(EquipID), 0)), '') as 'Count'
, COALESCE(COALESCE(VARCHAR(15), nullif(sum( CASE WHEN equipid is not null AND Status = '' THEN 1 ELSE 0 end), 0))  , '')  as 'GOOD'
, COALESCE(COALESCE(VARCHAR(10), (SELECT min(ExpDate ) FROM CTE c2 WHERE c2.AssigneeID = c.AssigneeID AND c2.EquipType = c.EquipType AND c2.Status = ''), 101)  , '') as 'NextExp'
, COALESCE(COALESCE(VARCHAR(10), (SELECT min(AssignDO ) FROM CTE c2 WHERE c2.AssigneeID = c.AssigneeID AND c2.EquipType = c.EquipType AND c2.Status = ''), 101)  , '') as 'FirstAssignedp'

, COALESCE(COALESCE(VARCHAR(15), nullif(sum( CASE WHEN Status = 'Expired' THEN 1 ELSE 0 end), 0))  , '') as 'Expired'
, COALESCE(COALESCE(VARCHAR(10), (SELECT min(ExpDate ) FROM CTE c2 WHERE c2.AssigneeID = c.AssigneeID AND c2.EquipType = c.EquipType AND c2.Status = 'Expired'), 101)  , '') as '1st_Exp'

, COALESCE(COALESCE(VARCHAR(15), nullif(sum( CASE WHEN Status = 'Due' THEN 1 ELSE 0 end), 0))  , '') as 'Due'
, COALESCE(COALESCE(VARCHAR(10), (SELECT min(ExpDate ) FROM CTE c2 WHERE c2.AssigneeID = c.AssigneeID AND c2.EquipType = c.EquipType AND c2.Status = 'Due'), 101)  , '') as '1st_Due'

, COALESCE(COALESCE(VARCHAR(15), nullif(sum( CASE WHEN Status = 'Plan' THEN 1 ELSE 0 end), 0))  , '') as 'Plan'
, COALESCE(COALESCE(VARCHAR(10), (SELECT min(ExpDate ) FROM CTE c2 WHERE c2.AssigneeID = c.AssigneeID AND c2.EquipType = c.EquipType AND c2.Status = 'Plan'), 101)  , '') as '1st_Plan'

, COALESCE(fa.UnitTypeDescription , '') as UnitTypeDescription
, COALESCE(fa.Default_Service_Type, '') as Default_Service_Type
, COALESCE(faa.Blocked , '') as Blocked
, COALESCE(faa.Inactive, '') as Inactive
FROM CTE C 
full outer join 
	(
		SELECT	FA.No_ AS Unit_no
				, FA.Description AS RSE_NAME
				, CASE	WHEN CHARINDEX('MMP', FA.[Resource Group No_]) > 0 THEN 'MMP' 
						WHEN CHARINDEX('XRAY', FA.[Resource Group No_]) > 0 THEN 'XRAY'
						ELSE 'Audio' END AS Default_Service_Type
				, FA.[Resource Group No_] AS UnitTypeDescription 
				, [Resource Type] 
				, 'Unit' AS RSE_Type
		FROM EXM_NAVISION.dbo.[Examinetics$Fixed Asset] FA
		WHERE FA.Blocked = 0
			AND FA.Inactive = 0
			AND FA.[Resource Type] = 2
	) fa on fa.Unit_no = 'UN10' + c.AssigneeName collate Latin1_General_100_CI_AS or (c.AssigneeName like 'OTG%' AND fa.Unit_no like 'OTG%' collate Latin1_General_100_CI_AS AND c.AssigneeName = replace(fa.Unit_no, ' ', '') collate Latin1_General_100_CI_AS or fa.Unit_no = 'OTG-1' AND c.AssigneeName = 'OTG' collate Latin1_General_100_CI_AS) 

left outer  join 
	(
		SELECT	FA.No_ AS Unit_no
				, FA.Description AS RSE_NAME
				, CASE	WHEN CHARINDEX('MMP', FA.[Resource Group No_]) > 0 THEN 'MMP' 
						WHEN CHARINDEX('XRAY', FA.[Resource Group No_]) > 0 THEN 'XRAY'
						ELSE 'Audio' END AS Default_Service_Type
				, FA.[Resource Group No_] AS UnitTypeDescription 
				, [Resource Type] 
				, 'Unit' AS RSE_Type
				, Blocked
				, Inactive
		FROM EXM_NAVISION.dbo.[Examinetics$Fixed Asset] FA
		WHERE 
		 --   FA.Blocked = 0
			--AND FA.Inactive = 0
			--AND 
			FA.[Resource Type] = 2
	) faa on faa.Unit_no = 'UN10' + c.AssigneeName collate Latin1_General_100_CI_AS or (c.AssigneeName like 'OTG%' AND faa.Unit_no like 'OTG%' collate Latin1_General_100_CI_AS AND c.AssigneeName = replace(faa.Unit_no, ' ', '') collate Latin1_General_100_CI_AS or faa.Unit_no = 'OTG-1' AND c.AssigneeName = 'OTG' collate Latin1_General_100_CI_AS) 


WHERE 
--(EquipType = 'aud' or EquipType is null) 
--AND 
(AssigneeCategory = 'unit' or equiptype is not null or (AssigneeCategory is null AND faa.Unit_no is not null))

group by AssigneeID , [AssigneeName], [AssigneeCategory], [EquipType], [EquipTypeDescription], fa.UnitTypeDescription, fa.Default_Service_Type, fa.Unit_no collate Latin1_General_100_CI_AS, faa.Blocked, faa.Inactive

order by [AssigneeName], [AssigneeCategory], [EquipType], [EquipTypeDescription], UnitTypeDescription, Default_Service_Type, fa.Unit_no collate Latin1_General_100_CI_AS







----------------------------------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------------------------------





--SELECT * FROM MaintenanceEvent WHERE equipid = 'SSI6760'

--SELECT * FROM Maintenance
--SELECT * FROM MaintenanceEvent












