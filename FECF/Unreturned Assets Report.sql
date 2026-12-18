

SELECT	A.AssignDO			AS DateOut
		, A.AssignEq		AS EquipID
		, A.RefDate			AS ExpectedReturn 
		, A.AssignDI		AS DateIn
		, AE.AssigneeName	AS AssignedTo
		, E.Equipnotes		AS Tech_Asset_Notes
		, M.MaintDate		AS LastMaintenanceDate
		, DATEADD(DAY, 364, M.CmpDate)	AS CalibrationDueDate
		, A.Mover			AS AssignedBy
FROM FECF_AssetTracking.dbo.Assign A
	INNER JOIN
		(
			SELECT	AssignEq
					, MAX(AssignDO) AS MAX_AssignDO
			FROM FECF_AssetTracking.dbo.Assign
			GROUP BY AssignEq
		) A1 ON A1.AssignEq = A.AssignEq
			AND A1.MAX_AssignDO = A.AssignDO
	INNER JOIN FECF_AssetTracking.dbo.Assignees AE ON AE.AssigneeID = A.AssignTO
												AND AE.AssigneeName <> 'Unknown'
	LEFT OUTER JOIN FECF_AssetTracking.dbo.Equipment E ON E.EquipID = A.AssignEq
	LEFT OUTER JOIN FECF_AssetTracking.dbo.MaintenanceEvent M ON M.EquipID = E.EquipID
														AND M.RepairType = 'Calibration'
														AND M.isLatest = 1
WHERE (A.AssignEq LIKE 'PCT%' 
		OR A.AssignEq LIKE 'VIS%')
	AND A.AssignDI IS NULL
	--AND A.AssignEq = 'PCT0031'
ORDER BY A.AssignEq


	--SELECT *
	--FROM FECF_AssetTracking.dbo.MaintenanceEvent M 
	--		INNER JOIN
	--			(
	--				SELECT	EquipID
	--						, MAX(CmpDate) AS MAX_CmpDate
	--				FROM FECF_AssetTracking.dbo.MaintenanceEvent
	--				where RepairType = 'Calibration'
	--				GROUP BY EquipID
	--			) M1 ON M1.EquipID = M.EquipID
	--				AND M1.MAX_CmpDate = M.CmpDate
	--WHERE M.EquipID = 'PCT0031'
	--AND M.RepairType = 'Calibration'
