SELECT 
    c.Name AS ReportName,
    c.Path AS ReportPath,
    el.UserName,
    el.TimeStart,
    el.TimeEnd,
    el.Status,
    el.Parameters
FROM dbo.ExecutionLog el
INNER JOIN dbo.Catalog c 
    ON el.ReportID = c.ItemID
WHERE c.Name = 'FINANCE_Contract_Detail'
    --AND el.TimeStart >= DATEADD(DAY, -30, GETDATE())
	AND EL.Parameters NOT LIKE '%Not%20Applicable%'
ORDER BY el.TimeStart DESC;


--select min(TimeStart)
--FROM dbo.ExecutionLog 
