
INSERT INTO dbo.EXMDTK_BusinessRuleBatchLog (Employee_ID, Table_Ref, Batch_ID, User_ID, Status_Code)
SELECT DISTINCT
       H.Employee_ID
       , 'HEARING'      AS Table_Ref
	   , H.Batch_ID
	   , 'AudioBusinessRuleService' AS User_ID
	   , 'PENDING' AS Status

    --   , h.Test_Type 
	   ----, X.Left_Mid_Range_Avg
	   ----, X.Right_Mid_Range_Avg
	   --, H.Batch_ID
	   --, B.Source_Type
	   --, B.Source_Detail
    --   , H.Test_Date
    --   , H.Test_Time
    --   , H.Test_Type
    --   , X.Date_Created
	   --, b.Date_Created
FROM dbo.Hearing H
	INNER JOIN
		(
			SELECT EMPLOYEE_ID
					, MAX(TEST_DATE) AS TEST_DATE
			FROM dbo.HEARING
			GROUP BY EMPLOYEE_ID
		) M ON M.EMPLOYEE_ID = H.EMPLOYEE_ID
			AND M.TEST_DATE = H.TEST_DATE
	INNER JOIN dbo.BATCH b on b.BATCH_ID = H.BATCH_ID
	INNER JOIN dbo.EXM_Hearing X ON  H.Employee_ID = X.Employee_ID
							 AND H.Test_Date   = X.Test_Date
							 AND H.Test_Time   = X.Test_Time
WHERE  X.Left_Mid_Range_Avg  IS NULL
  AND  X.Right_Mid_Range_Avg IS NULL
  AND  H.Test_Type IS NOT NULL
  AND  H.Test_Type NOT IN ('W','BC','BCM','ACM','HA','X')
  --AND  H.Test_Type NOT IN ('B','R', 'V')
  AND  X.Date_Created >= DATEADD(MONTH, -28, GETDATE())
  --order by b.Date_Created


  --	select * from dbo.EXMDTK_BusinessRuleBatchLog where Status_Code = 'pending'

