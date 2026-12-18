SELECT	DATEADD(DAY, -DATEPART(WEEKDAY, S.Service_Date) + 1, S.Service_Date) AS WeekOf
		, COALESCE(RSE.Unit_No, 'NUT') AS Unit_No
		, CONVERT(INT, CASE WHEN COALESCE(RSE.Unit_No, 'NUT') = 'NUT' THEN SUM(P.PORTACOUNT) ELSE ROUND((SUM(P.PORTACOUNT) * 1.0) / COUNT(WOH.No_), 0) END) AS PORTACOUNT
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	LEFT OUTER JOIN 
		(
			SELECT	DISTINCT [Work Order No_] AS WO_No
					, No_ AS Unit_No
			FROM dbo.[Examinetics$Resource Schedule Entry] 
			WHERE Type = 2
				AND Purpose = 'SHIFT'
				AND No_ <> ''
		) RSE ON RSE.WO_No = WOH.No_
	INNER JOIN
		(
			SELECT	WO_No
					, SUM(PORTACOUNT) AS PORTACOUNT
			FROM
			(
				SELECT	[Document No_] AS WO_No
						, CASE	WHEN CHARINDEX('1', SUBSTRING(Comment, CHARINDEX('PORTACOUNT', Comment) - 10, 25)) > 0 THEN 1
								WHEN CHARINDEX('2', SUBSTRING(Comment, CHARINDEX('PORTACOUNT', Comment) - 10, 25)) > 0 THEN 2
								WHEN CHARINDEX('two', SUBSTRING(Comment, CHARINDEX('PORTACOUNT', Comment) - 10, 25)) > 0 THEN 2
								WHEN CHARINDEX('second', SUBSTRING(Comment, CHARINDEX('PORTACOUNT', Comment) - 10, 25)) > 0 THEN 2
								WHEN CHARINDEX('extra', Comment) > 0 THEN 2
								WHEN CHARINDEX('3', SUBSTRING(Comment, CHARINDEX('PORTACOUNT', Comment) - 10, 25)) > 0 THEN 3
								WHEN CHARINDEX('4', SUBSTRING(Comment, CHARINDEX('PORTACOUNT', Comment) - 10, 25)) > 0 THEN 4
								ELSE 1 END AS PORTACOUNT
				FROM EXM_NAVISION.dbo.[Examinetics$Work Order Comment] 
				WHERE Code = 'SSER' 
					AND CHARINDEX('PORTACOUNT', Comment) > 0

				UNION ALL
				SELECT	[Document No_] AS WO_No
						, CASE	--WHEN CHARINDEX('1', SUBSTRING(Comment, CHARINDEX('PCT', Comment) - 4, 10)) > 0 THEN 1
								WHEN CHARINDEX('2', SUBSTRING(Comment, CHARINDEX('PCT', Comment) - 4, 10)) > 0 THEN 2
								WHEN CHARINDEX('two', SUBSTRING(Comment, CHARINDEX('PCT', Comment) - 4, 10)) > 0 THEN 2
								WHEN CHARINDEX('second', SUBSTRING(Comment, CHARINDEX('PCT', Comment) - 4, 10)) > 0 THEN 2
								WHEN CHARINDEX('extra', Comment) > 0 THEN 2
								WHEN CHARINDEX('3', SUBSTRING(Comment, CHARINDEX('PCT', Comment) - 4, 10)) > 0 THEN 3
								WHEN CHARINDEX('4', SUBSTRING(Comment, CHARINDEX('PCT', Comment) - 4, 10)) > 0 THEN 4
								ELSE 1 END AS PORTACOUNT
				FROM EXM_NAVISION.dbo.[Examinetics$Work Order Comment] 
				WHERE Code = 'SSER' 
					AND CHARINDEX('PCT', Comment) > 0

				UNION ALL
				SELECT	[Document No_] AS WO_No
						, CASE	WHEN CHARINDEX('BNSF KIT', Comment) > 0 OR CHARINDEX('SWA KIT', Comment) > 0 THEN 4
								WHEN CHARINDEX('DUKE KIT', Comment) > 0 OR CHARINDEX('AMEREN KIT', Comment) > 0 THEN 2
								ELSE 1 END AS PORTACOUNT
				FROM EXM_NAVISION.dbo.[Examinetics$Work Order Comment] 
				WHERE Code = 'SSER' 
					AND (CHARINDEX('BNSF KIT', Comment) > 0 OR CHARINDEX('SWA KIT', Comment) > 0 OR CHARINDEX('DUKE KIT', Comment) > 0 OR CHARINDEX('AMEREN KIT', Comment) > 0)
			) T
			GROUP BY WO_No
		) P ON P.WO_No = WOH.No_
WHERE YEAR(S.Service_Date) = YEAR(GETDATE())
	AND S.WO_Status NOT IN ('LOST', 'CANCELLED', 'OPEN')
GROUP BY DATEADD(DAY, -DATEPART(WEEKDAY, S.Service_Date) + 1, S.Service_Date)
		, COALESCE(RSE.Unit_No, 'NUT')
ORDER BY COALESCE(RSE.Unit_No, 'NUT')
		, DATEADD(DAY, -DATEPART(WEEKDAY, S.Service_Date) + 1, S.Service_Date)