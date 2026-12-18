SELECT	COALESCE(CONVERT(VARCHAR(10), MaintDate, 101), '') AS MntDate
		, CASE	WHEN E.EquipType NOT IN ('ABS', 'ANM', 'AUD', 'BBC', 'EAR', 'ECM', 'ECS', 'FTK', 'MIL', 'MISC', 'PCT', 'QCAL', 'QFT', 'SLC', 'SLM', 'SLO', 'ssi', 'XDM', 'XSM')
				THEN 'N/A'
				ELSE COALESCE(CONVERT(VARCHAR(10), CmpDate, 101), '') END AS LastCalibrationDate
		, COALESCE(CONVERT(VARCHAR(10), ExpDate, 101), '') AS ExpDate 
		, CASE	WHEN E.EquipType NOT IN ('ABS', 'ANM', 'AUD', 'BBC', 'EAR', 'ECM', 'ECS', 'FTK', 'MIL', 'MISC', 'PCT', 'QCAL', 'QFT', 'SLC', 'SLM', 'SLO', 'ssi', 'XDM', 'XSM')
				THEN ' -- -- --'
				WHEN E.EquipType in ('ABS', 'ANM', 'AUD', 'BBC', 'EAR', 'ECM', 'ECS', 'FTK', 'MIL', 'MISC', 'PCT', 'QCAL', 'QFT', 'SLC', 'SLM', 'SLO', 'ssi', 'XDM', 'XSM')
					AND COALESCE(me.CalibrationEventCount, 0) = 0  THEN 'NeverCalibrated' 
				ELSE CASE WHEN ME.ExpDate < GETDATE()					THEN 'Expired' 
						WHEN DATEADD(DAY, -14, ME.ExpDate ) < GETDATE()	THEN 'Due'
						WHEN DATEADD(DAY, -30, ME.ExpDate ) < GETDATE()	THEN 'Plan'
						ELSE '' END 
				END AS [Status]
		, CASE	WHEN E.EquipType NOT IN ('ABS', 'ANM', 'AUD', 'BBC', 'EAR', 'ECM', 'ECS', 'FTK', 'MIL', 'MISC', 'PCT', 'QCAL', 'QFT', 'SLC', 'SLM', 'SLO', 'ssi', 'XDM', 'XSM')
				THEN ' -- -- --'
				WHEN E.EquipType in ('ABS', 'ANM', 'AUD', 'BBC', 'EAR', 'ECM', 'ECS', 'FTK', 'MIL', 'MISC', 'PCT', 'QCAL', 'QFT', 'SLC', 'SLM', 'SLO', 'ssi', 'XDM', 'XSM')
					AND COALESCE(me.CalibrationEventCount, 0) = 0		THEN '#FFC305'	-- Orange
				ELSE CASE WHEN ME.ExpDate < GETDATE()					THEN '#FF0000'	-- Red	
						WHEN DATEADD(DAY, -14, ME.ExpDate ) < GETDATE()	THEN '#00FF00'	-- Green
						WHEN DATEADD(DAY, -30, ME.ExpDate ) < GETDATE()	THEN '#1F497D'	-- Blue
						ELSE '' END 
				END AS [Status]
		, COALESCE(AE.AssigneeName, '*Not Assigned*')	AS AssigneeName
		, COALESCE(AE.AssigneeCategory , '')			AS AssigneeCategory
		, E.EquipType 
		, ET.EquipTypeDescription
		, E.EquipID
		, ET.Category AS EquipmentCategory
		, E.Model
		, E.Serial
FROM dbo.Equipment E
	LEFT OUTER JOIN dbo.EquipmentType ET ON ET.EquipType = E.EquipType
	LEFT OUTER JOIN dbo.MaintenanceEvent ME ON ME.EquipID = E.EquipID
										AND ME.isLatest = 1 
										AND ME.RepairType = 'calibration'
	LEFT OUTER JOIN dbo.AssignmentEvent AE ON AE.EquipID = E.EquipID 
										AND AE.isLatest = 1
WHERE E.EquipType IN ('ABS', 'ANM', 'AUD', 'BBC', 'EAR', 'ECM', 'ECS', 'FTK', 'MIL', 'MISC', 'PCT', 'QCAL', 'QFT', 'SLC', 'SLM', 'SLO', 'ssi', 'XDM', 'XSM')
	AND E.Inactive = 0 
ORDER BY AE.AssigneeName
		, ET.Category
		, E.EquipType
		, ME.MaintDate
		, ME.EquipID

