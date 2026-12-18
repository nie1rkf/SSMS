select	ORG_ID
		, ORG_NAME
		, C.Name AS [Report-To Contact]
		--, C1.Name
from dbo.EXM_ORGINFO O
	LEFT OUTER join EXM_NAVISION.dbo.Examinetics$Customer CUS 
			INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = CUS.[Report-To Contact No_]
			--LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Additional Contacts] AC 
			--		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C1 ON C1.No_ = AC.contact_no
			--	ON AC.customer_no = CUS.No_
			--	AND AC.type = 'REPORT-TO'
		ON CUS.No_ = O.ORG_ID COLLATE Latin1_General_100_CI_AS
where COMPANY = '103984'
	and O.INACTIVE = 0
	AND C.Name IS NOT NULL
order by ORG_NAME

--SELECT * FROM EXM_NAVISION.dbo.[Examinetics$Additional Contacts]