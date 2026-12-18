select * 
from dbo.EXM_ORGINFO 
where COMPANY = '110390' 
	--AND ORG_ID = '232039'
	--and INACTIVE = 0
	and charindex('jacksonville', org_name) > 0
order by ORG_NAME

SELECT	X.NEW_ORG9_NAME, G.LocationDescription, G.org9_id
FROM
(
	select distinct LTRIM(RTRIM(REPLACE(CASE WHEN CHARINDEX('-', ORG9_NAME) > 0 THEN LEFT(ORG9_NAME, CHARINDEX('-', ORG9_NAME) - 1) ELSE ORG9_NAME END, ',', ''))) AS NEW_ORG9_NAME
	from dbo.EXM_EMPLOYEE_FEED_110390
	where LOG_ID = 470
	--order by REPLACE(CASE WHEN CHARINDEX('-', ORG9_NAME) > 0 THEN LEFT(ORG9_NAME, CHARINDEX('-', ORG9_NAME) - 2) ELSE ORG9_NAME END, ',', '')
) X
	FULL OUTER JOIN dbo.EXM_EMPLOYEE_FEED_110390_WorkGroups G ON G.LocationDescription = X.NEW_ORG9_NAME
ORDER BY COALESCE(X.NEW_ORG9_NAME, G.LocationDescription)

UPDATE dbo.EXM_EMPLOYEE_FEED_110390_WorkGroups
SET LocationDescription = 'Great Lakes'
WHERE LocationDescription = 'Great Lakes Division - Floatin'   


DELETE FROM dbo.EXM_EMPLOYEE_FEED_110390_WorkGroups
WHERE LocationDescription = 'Acme NC'

SELECT DISTINCT ORG9_NAME
from dbo.EXM_EMPLOYEE_FEED_110390
where LOG_ID = 469
	AND CHARINDEX ('Russell', ORG9_NAME) > 0


SELECT Inactive, county, *
FROM EXM_NAVISION.dbo.Examinetics$Contact
WHERE [Company No_] = '110390'
	and Type = 2
	and No_ 	IN (
   '231980'
 , '213371'
)
ORDER BY Name

SELECT * FROM dbo.PERSONNEL WHERE ORG9_ID = '231980'
SELECT * FROM dbo.PERSONNEL WHERE ORG9_ID = '213371'


UPDATE EXM_NAVISION.dbo.Examinetics$Contact SET Inactive = 1 WHERE No_ = '231980'
UPDATE EXM_NAVISION.dbo.Examinetics$Customer SET Inactive = 1 WHERE No_ = '231980'

--	SELECT LEN('CSX WG-WHITE SULPHUR SPRINGS WV')
UPDATE EXM_NAVISION.dbo.Examinetics$Contact
SET Name = 'CSX-Union City GA'
	, [Search Name] = 'CSX-UNION CITY GA'
WHERE No_ = '213371'

UPDATE EXM_NAVISION.dbo.Examinetics$Customer
SET Name = 'CSX-Union City GA'
	, [Search Name] = 'CSX-UNION CITY GA'
WHERE No_ = '213371'


--SELECT * FROM dbo.EXM_CustomerHierarchyTBL WHERE ORG_ID IN ('231574', '231575')