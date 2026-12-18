SELECT *
FROM
(
	SELECT	'Service Type Is Missing' AS Error
			, WO_No
			, Service_Start_Date
	FROM dbo.FACT_WO_DATA
	WHERE ServiceType_ID IS NULL
		AND WOStatus_ID NOT IN (12, 13)	-- LOST, CANCELLED

	UNION ALL
	SELECT	'Region No Is Missing' AS Error
			, WO_No
			, Service_Start_Date
	FROM dbo.FACT_WO_DATA
	WHERE Region_ID IS NULL
		AND WOStatus_ID NOT IN (12, 13)	-- LOST, CANCELLED
		AND ServiceType_ID in (2, 4, 8)	-- AUDIO, MMP, XRAY

	UNION ALL
	SELECT	'CSC Is Missing' AS Error
			, WO_No
			, Service_Start_Date
	FROM dbo.FACT_WO_DATA
	WHERE CSC_ID IS NULL
		AND WOStatus_ID NOT IN (12, 13)	-- LOST, CANCELLED
		AND ServiceType_ID in (2, 4, 8)	-- AUDIO, MMP, XRAY

) X
ORDER BY Error 
		, Service_Start_Date	

