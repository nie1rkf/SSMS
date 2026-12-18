DECLARE	@PARM_START			DateTime			
DECLARE	@PARM_STOP				DateTime			

SET @PARM_START = (SELECT DISTINCT AccountingPeriodStartDate FROM MIS_Reports.dbo.Tableau_DimDate WHERE AccountingPeriodStartDate = '2020-12-27')
SET @PARM_STOP = (SELECT DISTINCT AccountingPeriodStopDate FROM MIS_Reports.dbo.Tableau_DimDate WHERE AccountingPeriodStopDate = '2022-01-01')
SET @PARM_START = '1/1/2023'
SET @PARM_STOP	= '12/30/2023'
--SELECT @PARM_START, @PARM_STOP

DECLARE	@PARM_START_LY	DATETIME	
DECLARE	@PARM_STOP_LY	DATETIME
DECLARE @PARM_YEARS		INT

SET @PARM_YEARS = 1

--SELECT DISTINCT AccountingPeriodYear, AccountingPeriodYearStartDate, AccountingPeriodYearStopDate FROM MIS_Reports.dbo.Tableau_DimDate ORDER BY AccountingPeriodYear


SET @PARM_START_LY = (	SELECT	DISTINCT D.AccountingPeriodStartDate
						FROM MIS_Reports.dbo.Tableau_DimDate D
							INNER JOIN
								(
									SELECT *
									FROM MIS_Reports.dbo.Tableau_DimDate 		
									WHERE FullDate = @PARM_START
								) D1 ON D1.AccountingPeriodYear - @PARM_YEARS = D.AccountingPeriodYear
									AND D1.AccountingPeriodNumber = D.AccountingPeriodNumber)
SET @PARM_STOP_LY = (	SELECT	DISTINCT D.AccountingPeriodStopDate
						FROM MIS_Reports.dbo.Tableau_DimDate D
							INNER JOIN
								(
									SELECT *
									FROM MIS_Reports.dbo.Tableau_DimDate 		
									WHERE FullDate = @PARM_STOP
								) D1 ON D1.AccountingPeriodYear - @PARM_YEARS = D.AccountingPeriodYear
									AND D1.AccountingPeriodNumber = D.AccountingPeriodNumber)
--SELECT @PARM_START_LY, @PARM_STOP_LY

SELECT	DENSE_RANK() OVER (ORDER BY AccountingPeriodYear DESC) AS ROW_No
		, AccountingPeriodYear
		, AccountingPeriodNumber
		, AccountingPeriodName
		, Reviewer_Name
		, Abbrv_Description
		, Prod_Days
		, COUNT(Employee_ID) AS Employee_ID
FROM
(
	SELECT	D.AccountingPeriodYear
			, D.AccountingPeriodNumber
			, D.AccountingPeriodName
			, T.Employee_ID
			, T.Test_Date
			, T.Review_Category_ID
			, CASE 	WHEN T.Review_Category_ID = 1 THEN 'ASB'
					WHEN T.Review_Category_ID = 2 AND T.Source_Type <> 'ONLINE' THEN 'Resp'
					WHEN T.Review_Category_ID = 2 AND T.Source_Type = 'ONLINE' THEN 'OnClear'
					WHEN T.Review_Category_ID = 6 THEN 'ER'
					WHEN T.Review_Category_ID = 7 THEN 'ForkOps'
					WHEN T.Review_Category_ID = 8 THEN 'HazMat'
					WHEN T.Review_Category_ID = 9 THEN 'Crane'
					WHEN T.Review_Category_ID = 10 THEN 'Fire Guide'
					WHEN T.Review_Category_ID = 11 THEN 'Fire Brigade'
					WHEN T.Review_Category_ID = 13 THEN 'Hex'
					WHEN T.Review_Category_ID = 16 THEN 'MDA'
					WHEN T.Review_Category_ID = 19 THEN 'Form Hyde'
					WHEN T.Review_Category_ID = 20 THEN 'Acrylo'
					WHEN T.Review_Category_ID = 24 THEN 'Silica'
					WHEN T.Review_Category_ID = 25 THEN 'Mobile Equip'
					WHEN T.Review_Category_ID = 99 THEN 'PLHCP'
					ELSE Y.description END AS Abbrv_Description
			, T.Reviewer_Name
			, P.Prod_Days
	FROM
	(
		SELECT DISTINCT
				C.Employee_ID
				, C.Test_Date
				, CASE WHEN COALESCE(CS.Status, 'COMPL') = 'PLHCP' THEN 99 ELSE C.Review_Category_ID END Review_Category_ID
				, B.Source_Type
				, F.Reviewer_Name
				, F.Review_Date
				, b.WO_No
		FROM dbo.EXM_Clearance C
			LEFT OUTER JOIN dbo.vw_EXM_ClearanceStatus CS ON CS.Employee_ID = C.Employee_ID
													AND CS.Test_Date = C.Test_Date
													AND CS.Test_Time = C.Test_Time
													AND CS.Review_Category_ID = C.Review_Category_ID
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = C.Batch_ID
			INNER JOIN dbo.EXM_MedicalReviewFindings F ON F.Employee_ID = C.Employee_ID 
												AND F.Test_Date = C.Test_Date 
												AND F.Test_Time = C.Test_Time 
												AND F.Review_Category_ID = C.Review_Category_ID
		WHERE C.Review_Category_ID <> 15
			AND (F.Review_Date BETWEEN @PARM_START_LY AND @PARM_STOP_LY
				OR F.Review_Date BETWEEN @PARM_START AND @PARM_STOP)
			AND F.Reviewer_Role = 2

		UNION ALL
		SELECT DISTINCT
				C.Employee_ID
				, C.Test_Date
				, CASE WHEN COALESCE(CS.Status, 'COMPL') = 'PLHCP' THEN 99 ELSE C.Review_Category_ID END Review_Category_ID
				, B.Source_Type
				, F.Name_Creator AS Reviewer_Name
				, F.Review_Date
				, b.WO_No
		FROM dbo.EXM_Clearance C
			LEFT OUTER JOIN dbo.vw_EXM_ClearanceStatus CS ON CS.Employee_ID = C.Employee_ID
													AND CS.Test_Date = C.Test_Date
													AND CS.Test_Time = C.Test_Time
													AND CS.Review_Category_ID = C.Review_Category_ID
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = C.Batch_ID
			INNER JOIN dbo.EXM_MedicalReviewFindings F ON F.Employee_ID = C.Employee_ID 
												AND F.Test_Date = C.Test_Date 
												AND F.Test_Time = C.Test_Time 
												AND F.Review_Category_ID = C.Review_Category_ID
		WHERE C.Review_Category_ID <> 15
			AND (F.Review_Date BETWEEN @PARM_START_LY AND @PARM_STOP_LY
				OR F.Review_Date BETWEEN @PARM_START AND @PARM_STOP)
			AND F.Reviewer_Role = 1
			AND F.Name_Creator IS NOT NULL
	) T
		LEFT OUTER JOIN dbo.EXM_Options Y ON CONVERT(INT, Y.Option_ID) = T.Review_Category_ID
								AND Y.Option_Type = 'MED_RVW_CATEGORIES'
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D 
				INNER JOIN
					(
						SELECT	AccountingPeriodYear
								, AccountingPeriodNumber
								, COUNT(FullDate) - SUM(Holiday) AS Prod_Days
						FROM MIS_Reports.dbo.Tableau_DimDate 
						WHERE DayNumberOfWeek NOT IN (1,7)
						GROUP BY AccountingPeriodYear
								, AccountingPeriodNumber
					) P ON P.AccountingPeriodYear = D.AccountingPeriodYear
						AND P.AccountingPeriodNumber = D.AccountingPeriodNumber
		ON D.FullDate = T.Review_Date

	WHERE Reviewer_Name NOT IN ('Cheryl Hotchkiss', 'Susan Gambrill')
) X
where AccountingPeriodYear = 2023
and Reviewer_Name = 'Amber Wallace, LPN'
GROUP BY AccountingPeriodYear
		, AccountingPeriodNumber
		, AccountingPeriodName
		, Reviewer_Name
		, Abbrv_Description
		, Prod_Days
		, Review_Category_ID
ORDER BY AccountingPeriodYear
		, AccountingPeriodNumber
		, Reviewer_Name
