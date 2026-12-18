select	c.Employee_ID	as XID
		, p.SECOND_ID	as Employee_ID
		, p.LAST_NAME
		, p.FIRST_NAME
		, F.LOCATION
		, c.Test_Date	as Test_Date
		, cl.Title		as Cleared_Level
		, F.JOB_DESCRIPTION
from dbo.EXM_Clearance c
	inner join dbo.PERSONNEL p on p.EMPLOYEE_ID = c.Employee_ID
	inner join dbo.EXM_ClearanceLevels cl on cl.Review_Category_ID = c.Review_Category_ID
											and cl.Level_ID = c.Level_ID
	inner join
		(
			select Employee_ID
					, max(test_date) as max_test_date
			from dbo.EXM_Clearance
			group by Employee_ID
		) m on m.Employee_ID = c.Employee_ID
			and m.max_test_date = c.Test_Date
	inner join
		(	
			select Employee_ID
					, LOCATION
					, JOB_DESCRIPTION
			from dbo.EXM_EMPLOYEE_FEED_111225
			where LOCATION = 'phx'
			and EMPLOYMENT_STATUS = 'A'
			and JOB_DESCRIPTION like '%inspector%'
		) F ON F.EMPLOYEE_ID = C.Employee_ID

