select	p.EMPLOYEE_ID as XID
		, p.SECOND_ID as EMPLOYEE_ID
		, p.LAST_NAME
		, p.FIRST_NAME
		, h.ORG9_ID
		, O.ClientCode AS Workgroup
		, O.ORG_NAME
		, b.WO_No
		, h.APPLY_DATE AS TEST_DATE
from dbo.QUESTIONNAIRE h
	inner join dbo.PERSONNEL p on p.EMPLOYEE_ID = h.EMPLOYEE_ID
	INNER JOIN dbo.EXM_ORGINFO O ON O.ORG_ID = h.ORG9_ID
	inner join
		(
			select *
			from dbo.batch
			where Company_No = '100692'
				and year(Date_Created) = 2019
				and Source_Type = 'ONLINE'
				AND Source_Detail LIKE 'OnClear%'
				AND WO_No IS NOT NULL
		) b on b.BATCH_ID = h.BATCH_ID