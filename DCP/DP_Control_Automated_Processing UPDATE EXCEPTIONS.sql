DECLARE @PARM_WO	VARCHAR(20)
SET @PARM_WO = '478117'

	SELECT	I.ImportId
			, 'Audio' AS TEST_CATEGORY
			, COALESCE(FP.XID, FP.Second_ID) AS Employee_ID
			, FP.LAST_NAME + ', ' + FP.FIRST_NAME AS LNF_NAME
			, I.WorkOrder
			, T.ImportStatus
			, COALESCE(T.Exception, FP.Exception) AS EXCEPTION
			, FP.ImportStatus
	FROM dbo.EXM_FDI_Hearing T
		INNER JOIN dbo.EXM_FDI_Personnel FP ON FP.ImportId = T.ImportId
						AND FP.Employee_ID = T.Employee_ID
		INNER JOIN dbo.EXM_FDI_Import I ON I.ImportId = T.ImportId
	WHERE FP.ImportStatus = 'EXCEPTION'
		AND T.ImportStatus IS NULL
		AND I.WorkOrder = @PARM_WO

UPDATE T
SET T.ImportStatus = 'Processed'
FROM dbo.EXM_FDI_Hearing T
		INNER JOIN dbo.EXM_FDI_Personnel FP ON FP.ImportId = T.ImportId
						AND FP.Employee_ID = T.Employee_ID
		INNER JOIN dbo.EXM_FDI_Import I ON I.ImportId = T.ImportId
	WHERE FP.ImportStatus = 'EXCEPTION'
		AND T.ImportStatus IS NULL
		AND I.WorkOrder = @PARM_WO
