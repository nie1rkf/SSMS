SELECT	YEAR(C.Test_Date) AS YR
		, CL.Title
		, B.Source_Type
		, COUNT(C.Employee_ID) AS CT
FROM dbo.EXM_CLEARANCE C
	INNER JOIN dbo.BATCH B ON B.BATCH_ID = C.Batch_ID
	INNER JOIN dbo.EXM_ClearanceLevels CL ON CL.Review_Category_ID = C.Review_Category_ID
										AND CL.Level_ID = C.Level_ID
WHERE C.Org2_ID = '102457'
	AND C.Test_Date BETWEEN '1/1/2014' AND '6/30/2017'
	AND C.Review_Category_ID = 2
	--AND C.Level_ID = 8
GROUP BY YEAR(C.Test_Date)
		, CL.Title
		, B.Source_Type
		, C.Level_ID
ORDER BY C.Level_ID
		, YEAR(C.Test_Date) 
		
		, B.Source_Type


--SELECT * FROM dbo.EXM_ClearanceLevels