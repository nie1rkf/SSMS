DECLARE	@PARM_START			DateTime			
DECLARE	@PARM_STOP				DateTime			

SET @PARM_START = '1/1/2020'
SET @PARM_STOP = '12/31/2020'


	SELECT DISTINCT
			D.AccountingPeriodYear
			, D.AccountingPeriodNumber
			, D.AccountingPeriodName
			, C.Employee_ID
			, B.WO_No
			, C.Batch_ID
			, C.Test_Date
			, CASE WHEN COALESCE(CS.Status, 'COMPL') = 'PLHCP' THEN 99 ELSE C.Review_Category_ID END Review_Category_ID
			, CASE WHEN COALESCE(CS.Status, 'COMPL') = 'PLHCP' THEN 'PLHCP' ELSE Y.Description END AS Clearance_Type
			, CASE C.Review_Category_ID
					WHEN 1 THEN 'ASB'
					WHEN 2 THEN 'Resp'
					WHEN 6 THEN 'ER'
					WHEN 7 THEN 'ForkOps'
					WHEN 8 THEN 'HazMat'
					WHEN 9 THEN 'Crane'
					WHEN 10 THEN 'Fire Guide'
					WHEN 11 THEN 'Fire Brigade'
					WHEN 13 THEN 'Hex'
					WHEN 24 THEN 'Silica'
					ELSE Y.description 
					END AS Abbrv_Description
			, COALESCE(CS.Status, 'COMPL') AS Clearance_Status
			, F.Reviewer_Role
			, F.Review_Date
			, F.Reviewer_Name
			, CONVERT(DEC(10,2), COALESCE(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(B.WO_No, 'OPEN', NULL, 'CLEAR'), 0)) AS RPR_Revenue
	FROM dbo.EXM_Clearance C
		LEFT OUTER JOIN dbo.vw_EXM_ClearanceStatus CS ON CS.Employee_ID = C.Employee_ID
												AND CS.Test_Date = C.Test_Date
												AND CS.Test_Time = C.Test_Time
												AND CS.Review_Category_ID = C.Review_Category_ID
		INNER JOIN dbo.BATCH B ON B.BATCH_ID = C.Batch_ID
		INNER JOIN dbo.EXM_MedicalReviewFindings F ON C.Employee_ID = F.Employee_ID 
											AND C.Test_Date = F.Test_Date 
											AND C.Test_Time = F.Test_Time 
		INNER JOIN dbo.EXM_Options Y ON CONVERT(INT, Y.Option_ID) = C.Review_Category_ID
								AND Y.Option_Type = 'MED_RVW_CATEGORIES'
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = F.Review_Date
	WHERE C.Review_Category_ID <> 15
		AND F.Review_Date BETWEEN @PARM_START AND @PARM_STOP
		AND F.Reviewer_Role = 2
	ORDER BY D.AccountingPeriodYear
			, D.AccountingPeriodNumber
			, F.Reviewer_Name
