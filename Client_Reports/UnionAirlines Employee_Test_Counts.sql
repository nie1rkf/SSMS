select	P1.ORG9_ID
		, P1.ORG_NAME
		--, T.Source_Type
		, COUNT(P1.EMPLOYEE_ID) AS EMP_CT
		, COUNT(DISTINCT T.EMPLOYEE_ID) AS EMP_CT
		, COUNT(T.EMPLOYEE_ID) AS TEST_CT
--select distinct p1.employee_id, p1.LAST_NAME, p1.FIRST_NAME, p1.EMPLOYMENT_STATUS, p1.MARITAL_STATUS, t.*
		
FROM
(
	select p.ORG9_ID, o.ORG_NAME, EMPLOYEE_ID, LAST_NAME, FIRST_NAME, EMPLOYMENT_STATUS, MARITAL_STATUS -- COUNT(*) as EMP_CT
	from dbo.PERSONNEL p
		inner join dbo.EXM_ORGINFO o on o.ORG_ID = p.ORG9_ID
	where p.ORG2_ID = '102427'
		AND o.ORG_ID in ('157716', '157710', '159019', '159050', '275172', '159035', '159044', '159017', '159021', '274524', '275171', '159047')
		AND p.EMPLOYMENT_STATUS = 'active'
		--AND p.MARITAL_STATUS = 'YES'
	--group by p.ORG9_ID, o.ORG_NAME
) P1
	LEFT OUTER JOIN
		(
			select h.ORG9_ID, o.ORG_NAME, b.Source_Type, EMPLOYEE_ID	--COUNT(distinct h.EMPLOYEE_ID) as EMP_CT, COUNT(h.EMPLOYEE_ID) as TEST_CT
			from dbo.HEARING h 
				inner join dbo.BATCH b on b.BATCH_ID = h.BATCH_ID
									and b.Source_Type = 'UNIT'
				inner join dbo.EXM_ORGINFO o on o.ORG_ID = h.ORG9_ID
			where h.ORG2_ID = '102427'
				--AND o.ORG_ID in ('157716', '157710', '159019', '159050', '275172', '159035', '159044', '159017', '159021', '274524', '275171', '159047', '275517')
				AND year(h.TEST_DATE) = 2020
			--group by h.ORG9_ID, o.ORG_NAME, b.Source_Type
		) T ON T.EMPLOYEE_ID = P1.EMPLOYEE_ID
--where p1.ORG9_ID = '157710'
	and t.ORG9_ID is not null
--	p1.EMPLOYEE_ID = '17867386'
GROUP BY P1.ORG9_ID
		, P1.ORG_NAME
		--, T.Source_Type
order by P1.ORG_NAME
--order by p1.LAST_NAME, p1.FIRST_NAME
