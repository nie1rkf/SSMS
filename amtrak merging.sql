--select *
--from dbo.EXM_EMPLOYEE_FEED_102293
--where LOG_ID = 33
--and EMPLOYEE_ID is null
--order by id

--select *
--from dbo.EXM_EMPLOYEE_FEED_102293 t
select	T.EMPLOYEE_ID
		, T.SECOND_ID
		, T.LAST_NAME
		, T.FIRST_NAME
		--, H.HEARING_CT
from PERSONNEL t
	--INNER JOIN
	--	(
	--		SELECT EMPLOYEE_ID
	--				, COUNT(*) AS HEARING_CT
	--		FROM HEARING
	--		GROUP BY EMPLOYEE_ID
	--	) H ON H.EMPLOYEE_ID = T.EMPLOYEE_ID
	inner join
		(
			select	LAST_NAME
					, FIRST_NAME
					, BIRTH_DATE
					, count(*) ct
			from dbo.PERSONNEL
			where ORG2_ID = '102293'
			group by LAST_NAME
					, FIRST_NAME
					, BIRTH_DATE
			having count(*) > 1
		) p on p.LAST_NAME = t.LAST_NAME
			and p.FIRST_NAME = t.FIRST_NAME
			and p.BIRTH_DATE = t.BIRTH_DATE
where ORG2_ID = '102293'
order by t.LAST_NAME, t.FIRST_NAME, SECOND_ID

--select *
--from PERSONNEL
--where ORG2_ID = '102293'
--	and LAST_NAME = 'adel'
--	and FIRST_NAME = 'ABRAHIM'
