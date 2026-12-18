
SELECT	E.No_ AS EID
		, E.[First Name]
		, E.[Last Name]
		, E.[Class Code]
		, E.[Job Title]
		, E.Extension
		, E.[Search Name]
		, E.blocked
		, R.[Resource Group No_] 
FROM dbo.Examinetics$Employee E
	LEFT OUTER JOIN dbo.Examinetics$Resource R on R.No_ = E.[Resource No_]
ORDER BY E.[Last Name]
		, E.[First Name]
