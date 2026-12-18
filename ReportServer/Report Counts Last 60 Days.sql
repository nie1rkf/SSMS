SELECT	Path 
		, ReportName
		, MIN_TimeStart
		, MAX_TimeStart
		, CASE WHEN MIN_TimeStart IS NULL THEN 0 ELSE CT END AS CT
FROM
(
	SELECT	CP.Path  AS Path 
			, C.Name  AS ReportName
			, MIN(E.TimeStart) AS MIN_TimeStart
			, MAX(E.TimeStart) AS MAX_TimeStart
			, COUNT(*) AS CT
	FROM dbo.Catalog AS CP 
		INNER JOIN dbo.Catalog AS C ON CP.ItemID = C.ParentID
		LEFT OUTER JOIN ExecutionLog E ON E.ReportID = C.ItemID
	WHERE C.type = 2
	GROUP BY CP.Path
			, C.Name
) X
ORDER BY ct desc
