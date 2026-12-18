;WITH CTE
AS
(
	SELECT	SCP.[Work Order No_] AS WO_No
			, CONVERT(DATETIME, SCP.WO_ServiceStartDate) AS Service_Start_Date
			, CONVERT(DATETIME,  DATEADD(DAY, 1, EOMONTH(SCP.WO_ServiceEndDate))) AS Service_End_Date
			, SCP.[Included Hearing Test Count] AS Included_Tests
			, CONVERT(DATETIME, DATEADD(MONTH, -1, DATEADD(DAY, 1, EOMONTH(GETDATE())))) AS StartOfMonth
			, 1 AS Start_Months_Left
			, DATEDIFF(MONTH, CONVERT(DATETIME, SCP.WO_ServiceStartDate), DATEADD(DAY, 1, EOMONTH(GETDATE()))) - 2 AS Program_Months_Used
			, DATEDIFF(MONTH, CONVERT(DATETIME, DATEADD(DAY, 1, EOMONTH(GETDATE()))), CONVERT(DATETIME, SCP.WO_ServiceEndDate)) + 2 AS Program_Months_Left
			, A1.AvgTest_Ct AS Test_Ct
			, A1.SumTest_Ct
			, SCP.[Included Hearing Test Count] - A1.SumTest_Ct AS Tests_Left
	FROM dbo.EXM_SaluxProgramMasterList SCP
		INNER JOIN
			(
				SELECT	WO_No
						, SUM(Test_Ct) AS SumTest_Ct
						, CONVERT(INT, ROUND(AVG(Test_Ct * 1.0), 0)) AS AvgTest_Ct
				FROM
				(
					SELECT	WorkOrderNo AS WO_No
							, YEAR(Record_Date) AS Yr
							, MONTH(Record_Date) AS Mon
							, COUNT(*) Test_CT
					FROM [DataPipe_PROD].[dbo].[EXM_OnDemandService]
					WHERE ServiceTypeID & 1 = 1
						AND Record_Date >= CONVERT(DATETIME, DATEADD(MONTH, -3, DATEADD(DAY, 1, EOMONTH(GETDATE()))))
					GROUP BY WorkOrderNo
						, YEAR(Record_Date)
						, MONTH(Record_Date)
				) A
				GROUP BY WO_No
			) A1 ON A1.WO_No = SCP.[Work Order No_] COLLATE Latin1_General_100_CI_AS
	WHERE SCP.[Tier Level] IN ('TIER 1', 'TIER 2', 'TIER 3', 'TIER 4', 'TIER 5')
		AND SCP.WO_ServiceEndDate > CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
		AND SCP.WO_Status NOT IN ('LOST', 'CANCELLED', 'CLOSED')
		AND SCP.Company <> '100000'
	AND SCP.[Work Order No_] in ('629803', '629840', '629852', '630195', '630272')

	UNION ALL
	SELECT	WO_No
			, Service_Start_Date
			, Service_End_Date
			, Included_Tests
			, DATEADD(MONTH, 1, StartOfMonth) AS StartOfMonth
			, Start_Months_Left + 1 AS Start_Months_Left
			, Program_Months_Used
			, Program_Months_Left
			, Test_Ct
			, SumTest_Ct
			, Tests_Left - Test_Ct AS Tests_Left
	FROM CTE
	WHERE Start_Months_Left + 1 <= Program_Months_Left
		AND Tests_Left - Test_Ct > 0

)

--SELECT * FROM CTE ORDER BY WO_No

SELECT	WO_No
		, Included_Tests
		, Yr
		, Mon
		, Test_Ct
		, Actual_Forecast
		, CASE WHEN Actual_Forecast = 'A' THEN '#12239E' ELSE '#FF0000' END AS LineColor
FROM
(
	SELECT	SCP.[Work Order No_] AS WO_No
			, SCP.[Included Hearing Test Count] AS Included_Tests
			, T.Yr
			, T.Mon
			, T.Test_Ct
			, 'A' AS Actual_Forecast
	FROM dbo.EXM_SaluxProgramMasterList SCP
		INNER JOIN
			(
				SELECT	WorkOrderNo AS WO_No
						, YEAR(Record_Date) AS Yr
						, MONTH(Record_Date) AS Mon
						, COUNT(*) Test_Ct
				FROM [DataPipe_PROD].[dbo].[EXM_OnDemandService]
				WHERE ServiceTypeID & 1 = 1
					AND Record_Date < CONVERT(DATETIME, DATEADD(MONTH, -1, DATEADD(DAY, 1, EOMONTH(GETDATE()))))
				GROUP BY WorkOrderNo
					, YEAR(Record_Date)
					, MONTH(Record_Date)
			) T ON T.WO_No = SCP.[Work Order No_] COLLATE Latin1_General_100_CI_AS
	WHERE SCP.[Tier Level] IN ('TIER 1', 'TIER 2', 'TIER 3', 'TIER 4', 'TIER 5')
		AND SCP.WO_ServiceEndDate > CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
		AND SCP.WO_Status NOT IN ('LOST', 'CANCELLED', 'CLOSED')
		AND SCP.Company <> '100000'
	AND SCP.[Work Order No_] in ('629803', '629840', '629852', '630195', '630272')
	
	UNION ALL
	SELECT	WO_No
			, Included_Tests
			, YEAR(StartOfMonth) AS Yr
			, MONTH(StartOfMonth) AS Mon
			, Test_Ct
			, 'F' AS Actual_Forecast
	FROM CTE
) X

/*
select *  FROM dbo.uv_OnDemand_WO_Header --where WO_No in ('629956', '632863')
select *  FROM dbo.EXM_SaluxProgramMasterList  where Company <> '100000' AND WO_Status <> 'LOST' AND [Work Order No_] in ('642310')

*/