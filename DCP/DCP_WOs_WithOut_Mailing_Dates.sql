SELECT	B.Event_ID
		, B.Batch_ID
		, B.Table_Ref
		, count(*) as EMPLOYEE_CT
from MIS_Reports.dbo.BI_DCP_Billing_Check_In_Out A
	INNER JOIN dbo.EXM_QCRulesLastRun B ON B.Event_ID = A.WO_No
									AND B.Mail_Date is null
WHERE DCP_Period_Yr = 2017
	AND DCP_Period = 11
	AND MAIL_COMPLETE = 0
group by B.Event_ID
		, B.Batch_ID
		, B.Table_Ref
order by B.Event_ID
		, B.Batch_ID
		, B.Table_Ref

