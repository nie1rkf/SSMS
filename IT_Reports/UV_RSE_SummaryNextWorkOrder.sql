USE [EXM_NAVISION]
GO

SELECT * 
FROM
(
	SELECT	WOSEQ.RSE_No		AS Resource_Number
			, WOSEQ.RSE_Type	AS Resource_Type
			, COALESCE(R.name, 'UNIT: ' + FA.Description) AS Resource_Name
			, WOSEQ.WO_No
			, WOH.[Account Administrator]
			, LEAD(WOSEQ.WO_No, 1, NULL) OVER (PARTITION BY WOSEQ.RSE_Type, WOSEQ.RSE_No ORDER BY EntryStartDateTime) NextWO 
			, CASE WHEN LEAD(EntryStartDateTime, 1, NULL) OVER (PARTITION BY WOSEQ.RSE_Type, WOSEQ.RSE_No ORDER BY EntryStartDateTime) < EntryEndDateTime 
						OR LAG(EntryEndDateTime, 1, NULL) OVER (PARTITION BY WOSEQ.RSE_Type, WOSEQ.RSE_No ORDER BY EntryStartDateTime) > EntryStartDateTime 
					THEN 'OVERLAP' ELSE '' END AS [Overlap]
			, EntryStartDateTime
			, EntryEndDateTime
			, ShiftCount
			, DriveCount
			, OvernightCount 
			, CASE WHEN WOSEQ.WO_No <> 'NON-WO TIME' THEN  DATEDIFF(MINUTE, EntryStartDateTime, EntryEndDateTime) / 60.0  ELSE NULL END AS DurationHours 
			, DATEDIFF(MINUTE,  EntryEndDateTime, LEAD(EntryStartDateTime, 1, NULL) OVER (PARTITION BY WOSEQ.RSE_Type, WOSEQ.RSE_No ORDER BY EntryStartDateTime)  ) / 60.0 AS GapHours
			, WOH.[Service Post Code] AS ServiceZipCode
			, CONVERT(DEC(7,4), ZIP.LATITUDE )  AS LATITUDE
			, CONVERT(DEC(7,4), ZIP.LONGITUDE)	AS LONGITUDE
			, LEAD(CONVERT(DEC(7,4), ZIP.LATITUDE ), 1, NULL) OVER (PARTITION BY WOSEQ.RSE_Type, WOSEQ.RSE_No ORDER BY EntryStartDateTime) NextLat
			, LEAD(CONVERT(DEC(7,4), ZIP.LONGITUDE), 1, NULL) OVER (PARTITION BY WOSEQ.RSE_Type, WOSEQ.RSE_No ORDER BY EntryStartDateTime) NextLong
			, CASE	WHEN (NOT (WOSEQ.RSE_Type = 1 AND (R.name LIKE '%tech[0-9]%' OR R.name LIKE '%nurse[0-9]%' OR R.name LIKE '%xray[0-9]%' ))) OR WOSEQ.RSE_Type = 2 
					THEN CONVERT(DEC(15,2), 
							ACOS(CONVERT( DEC(11,10), 
							((SIN(RADIANS(CONVERT(DEC(7,4), ZIP.LATITUDE ))) * SIN(RADIANS(LEAD(CONVERT(DEC(7,4), ZIP.LATITUDE ), 1, NULL) OVER (PARTITION BY WOSEQ.RSE_Type, WOSEQ.RSE_No ORDER BY entrystartdatetime))))
								+ (COS(RADIANS( CONVERT(DEC(7,4), ZIP.LATITUDE))) * COS(RADIANS(LEAD(CONVERT(DEC(7,4), ZIP.LATITUDE ), 1, NULL) OVER (PARTITION BY WOSEQ.RSE_Type, WOSEQ.RSE_No ORDER BY entrystartdatetime))))) 
							* COS(RADIANS(LEAD(CONVERT(DEC(7,4), ZIP.LONGITUDE), 1, NULL) OVER (PARTITION BY WOSEQ.RSE_Type, WOSEQ.RSE_No ORDER BY entrystartdatetime))
								- RADIANS( CONVERT(DEC(7,4), ZIP.LONGITUDE))))) * 6371)	* 0.6213711922
					ELSE NULL END AS DistMi

			, CASE WHEN (R.name LIKE '%tech[0-9]%' OR R.name LIKE '%nurse[0-9]%' OR R.name LIKE '%xray[0-9]%') THEN 'PlaceHolder' ELSE '' END  AS PlaceHolder
	FROM 
	(
		SELECT	RSE.no_		AS RSE_No
				, RSE.type	AS RSE_Type
				, RSE.[Work Order No_] AS WO_No
				, MIN(CONVERT(DATETIME, CONVERT(DATE, NULLIF(RSE.[Date], '17530101'))) + CONVERT(DATETIME, CONVERT(TIME, NULLIF(RSE.[Start Time], '17530101')))) EntryStartDateTime
				, MAX(DATEADD(DAY, CASE WHEN RSE.[Stop Time] <= RSE.[Start Time] THEN 1 ELSE 0 END,
						CONVERT(DATETIME, CONVERT(DATE, NULLIF(RSE.[Date], '17530101'))) + CONVERT(DATETIME, CONVERT(TIME, NULLIF(RSE.[Stop Time], '17530101'))) )) EntryEndDateTime
				, SUM(CASE WHEN purpose = 'SHIFT' THEN 1 ELSE 0 END) AS ShiftCount
				, SUM(CASE WHEN purpose = 'DRIVE' THEN 1 ELSE 0 END) AS DriveCount
				, SUM(CASE WHEN RSE.[Stop Time] <= RSE.[Start Time] THEN 1 ELSE 0 END) AS OvernightCount
		FROM dbo.[Examinetics$Resource Schedule Entry] RSE
			INNER JOIN dbo.uv_WO_Header WOH ON WOH.WO_No = RSE.[Work Order No_]
		WHERE RSE.no_ <> ''
		GROUP BY RSE.no_
			, RSE.type
			, RSE.[Work Order No_]
	) WOSEQ
		LEFT OUTER JOIN dbo.Examinetics$Resource R ON R.no_ = WOSEQ.RSE_No
												AND R.type = 0
												AND WOSEQ.RSE_Type = 1  
		LEFT OUTER JOIN dbo.[Examinetics$Fixed Asset] FA ON FA.no_ = WOSEQ.RSE_No 
												AND WOSEQ.RSE_Type = 2
		LEFT OUTER JOIN dbo.[Examinetics$Work Order Header] WOH ON WOH.no_ = WOSEQ.WO_No
		LEFT OUTER JOIN dbo.EXM_ZipCode ZIP ON ZIP.ZIP_CODE = LEFT(WOH.[Service Post Code], 5)
	WHERE WOSEQ.WO_No <> 'NON-WO TIME'
) T1 
WHERE WO_No IN ('465395', '500262')
GO


