SELECT	test_no AS Test_No
		, name	AS Test_Name
		, CASE WHEN independent = 1 THEN 'Independent' ELSE 'Panel-Based' END AS PanelOrNot
FROM dbo.Examinetics$test
ORDER BY CASE WHEN independent = 1 THEN 'Independent' ELSE 'Panel-Based' END
		, test_no