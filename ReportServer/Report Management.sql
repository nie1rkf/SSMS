USE [ReportServer$ALPHA]

SELECT	DISTINCT SUBSTRING(C.[Path], 2, CHARINDEX('/', C.[Path], 2) - 2) AS Folder
		, C.[Path]
		, C.[Name]
		--, C.[Description]
		, C.ItemID
		--, C.[Hidden]
		--, C.[ModifiedDate]
		, X.UserName
		, COALESCE(X.CT, 0) AS CT
		, X.LastRunDate
FROM dbo.[Catalog] C
	LEFT OUTER JOIN
		(
			SELECT	E2.ReportID
					, E2.UserName
					, E3.LastRunDate
					, E1.CT
			FROM dbo.[ExecutionLog] E2
				INNER JOIN
					(
						SELECT	ReportID
								, UserName
								, MAX(TimeEnd) AS LastRunDate
						FROM dbo.[ExecutionLog] 
						GROUP BY ReportID
								, UserName
					) E3 ON E3.ReportID = E2.ReportID
						AND E3.UserName = E2.UserName
						AND E3.LastRunDate = E2.TimeEnd
				LEFT OUTER JOIN
					(
						SELECT	ReportID
								, UserName
								, COUNT(ReportID) AS CT
						FROM dbo.[ExecutionLog] 
						GROUP BY ReportID
								, UserName
					) E1 ON E1.ReportID = E2.ReportID
						AND E1.UserName = E2.UserName
		) X ON X.ReportID = C.ItemID

WHERE C.[PATH] NOT LIKE '%/Data Sources/%'
	AND C.[PATH] NOT LIKE '%/DataSets/%'
	AND C.[PATH] <> ''
	AND CHARINDEX('/', C.[Path], 2) > 0
	AND C.[Description] IS NOT NULL
	AND CHARINDEX('FINANCE_Contract_Detail' , C.[Name]) > 0
	--and x.UserName = 'TPA\joshua.gordon'
	--and c.[Name] like '%MP3575%'
	--AND SUBSTRING(C.[Path], 2, CHARINDEX('/', C.[Path], 2) - 2) <> 'SQL 2012 TESTING_OBSOLETE_DELETE_AFTER_20161101'
	--AND C.[Name] NOT IN ('Data Sources', 'Datasets', 'Corporate', 'CDF Reports', 'Data Export', 'Dime Reports'
	--					, 'Finance', 'DP_Control', 'Hydra', 'IT Reports', 'Management', 'Medical', 'Navision'
	--					, 'Owens Corning')
	--AND C.[Hidden] = 1
	--AND Description IS NOT NULL
	--and C.[PATH] like '/Internal/dp_control%'
	--	or C.[PATH] like '/Internal/Navision%'
		--or C.[PATH] like '/Internal%'--/Operations%'
		--and X.UserName is not null

	--and (e1.UserName in ('TPA\Kyle.Zimmerman', 'TPA\Matthew.Farmer')
	--	or e1.UserName like '%ryan%'
	--	or e1.UserName like '%zell%')
--ORDER BY C.[PATH]
--ORDER BY C.[Name]
--order by name, COALESCE(E1.CT, 0) desc
--order by E4.LastRunDate
order by X.UserName 

--select *
--from dbo.[ExecutionLog] 
--where ReportID = 'E885EB37-38A1-4466-836F-C0E519763A01'

