select	p.FIRST_NAME + ' ' + p.LAST_NAME as Employee_Name
		, p.SECOND_ID as Employee_Number
		, h.TEST_DATE as Test_Date
		, h.TEST_TIME	as Test_Time
		, convert(date, getdate()) as  Entry_Date
		, case when h.test_type = 'B' then 1 else 0 end as Left_Baseline
		, 'SALUX' as Audiometer_Name
		, coalesce(i.SERIAL_NUMBER, '1255') as Audiometer_Serial_Number
		, i.LAST_CALIBRATED_DATE as AudiometerDate_Of_Calibration
		, 'VAN1' as Examiner
		, 'Hartford' as Health_Center
		, case h.test_type
			when 'A' then 'ANNUAL'
			when 'B' then 'BASELINE' END AS Test_Type
		, -1 AS Booth	
		, H.LEFT_500HZ		L500
		, H.RIGHT_500HZ		R500	
		, H.LEFT_1KHZ		L1000
		, H.RIGHT_1KHZ		R1000
		, H.LEFT_2KHZ		L2000
		, H.RIGHT_2KHZ		R2000
		, H.LEFT_3KHZ		L3000
		, H.RIGHT_3KHZ		R3000
		, H.LEFT_4KHZ		L4000
		, H.RIGHT_4KHZ		R4000
		, H.LEFT_6KHZ		L6000
		, H.RIGHT_6KHZ		R6000
		, H.LEFT_8KHZ		L8000
		, H.RIGHT_8KHZ		R8000
		, 0 AS Otiscopic_Exam_Left
		, '' AS Otoscopic_Notes_Left
		, 0 AS Otiscopic_Exam_Right
		, '' AS Otoscopic_Notes_Right
		, case when h.test_type = 'B' then 1 else 0 end as Right_Baseline
from dbo.hearing h
	inner join dbo.exm_hearing eh on eh.EMPLOYEE_ID = h.EMPLOYEE_ID
								and eh.TEST_DATE = h.TEST_DATE
								AND eh.TEST_TIME = h.TEST_TIME
	left outer join dbo.INSTRUMENT i on i.INSTRUMENT_ID = h.INSTRUMENT_ID
	left outer join dbo.EXM_INSTRUMENT ei on ei.INSTRUMENT_ID = h.EXM_Instrument_ID
	inner join dbo.BATCH b on b.BATCH_ID = h.BATCH_ID
	inner join dbo.PERSONNEL p on p.EMPLOYEE_ID = h.EMPLOYEE_ID
where b.WO_No = '639217'