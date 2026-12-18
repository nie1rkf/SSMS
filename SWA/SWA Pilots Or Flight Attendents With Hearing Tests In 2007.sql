select	p.EMPLOYEE_ID as XID
		, p.SECOND_ID as Employee_ID
		, p.LAST_NAME as Last_Name
		, p.FIRST_NAME as First_Name
		, p.EMPLOYMENT_STATUS as Employee_Status
		, h.TEST_TYPE as Test_Type
		, eo.description as Test_Type_Description
		, h.TEST_DATE + h.TEST_TIME	as Test_Date_Time
		, p1.DESCRIPTION as JobTitle
from hearing h
	inner join EXM_Options eo on eo.option_type in ('HEARCON_TESTTYPE', 'HEARWELL_TESTTYPE')
							and eo.option_id = h.TEST_TYPE
	inner join PERSONNEL p on p.EMPLOYEE_ID = h.EMPLOYEE_ID
	inner join 
		(
			select pp.EMPLOYEE_ID
					, pd.DESCRIPTION
			from PERSPOSITION pp
				inner join positiondef pd on pd.POSITION_ID = pp.POSITION_ID
			where org2_id = '111225'
			and (DESCRIPTION like '%pil%'
				or DESCRIPTION like '%fli%')
		) p1 on p1.EMPLOYEE_ID = h.EMPLOYEE_ID
where year(TEST_DATE) > 2014
--and p.EMPLOYEE_ID = '2175372'
order by LAST_NAME, FIRST_NAME, h.TEST_DATE + h.TEST_TIME

--select distinct option_type
--from EXM_Options

select * from PERSONNEL where LAST_NAME = 'Swenson' and ORG2_ID = '111225'
select * from HEARING where EMPLOYEE_ID = '2175372'

			select pp.EMPLOYEE_ID
					--, pd.DESCRIPTION
			from PERSPOSITION pp
				--inner join positiondef pd on pd.POSITION_ID = pp.POSITION_ID
			where EMPLOYEE_ID = '2175372'

select * from EXM_ORGINFO where ORG_ID = '223968'

select * from BATCH where BATCH_ID = '4464285'
