SELECT	C.Employee_ID
		, B.WO_No
		, C.Test_Date + C.Test_Time AS TEST_DATETIME
		, C.Employee_ID + '_Silica_' 
			+ CONVERT(VARCHAR(4), DATEPART(YEAR, C.Test_Date + C.Test_Time))
				+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(MONTH, C.Test_Date + C.Test_Time)), 2)
				+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(DAY, C.Test_Date + C.Test_Time)), 2) + '_'
				+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(HOUR, C.Test_Date + C.Test_Time)), 2)
				+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(MINUTE, C.Test_Date + C.Test_Time)), 2) AS FileName
		, '\\Mercator\cdf\OutGoing\AOC'	AS [Path]
		, 'pdf'		AS RenderFormat
		, 'TPA\svcSSRS-ClientReport' AS UserName
		, 'R638Drs3aQ'		AS Password
FROM dbo.EXM_Clearance C
	INNER JOIN dbo.BATCH B ON B.BATCH_ID = C.Batch_ID
WHERE C.Org2_ID = '163988'
	AND C.Test_Date > '1/1/2021'
	AND C.Review_Category_ID = 24
	--and c.Employee_ID = '19209093'
ORDER BY C.Employee_ID
		, C.Test_Date



