DECLARE @PARM_WO	VARCHAR(20)
SET @PARM_WO = '511416'

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	EMPLOYEE_ID				VARCHAR(25)
	, SECOND_ID				VARCHAR(25)
	, LAST_NAME				VARCHAR(30)
	, FIRST_NAME			VARCHAR(30)
	, FACILITY_NAME			VARCHAR(50)
	, WO_No					VARCHAR(20)
	, LOG_TEST_DATE			DATETIME
	, PANEL_No				VARCHAR(5)
	, CVISIT				VARCHAR(20)
	--, HEARING				VARCHAR(20)
	, PFT					VARCHAR(20)
	, QLFT					VARCHAR(20)
	, QNFT					VARCHAR(20)
	, [3M 8233]				VARCHAR(20)
	, [ADVANTAGE 200 LS]	VARCHAR(20)
	, [SURVIVAIR 2020]		VARCHAR(20)
)

INSERT INTO #TBL_TEMP
	SELECT	EMPLOYEE_ID
			, SECOND_ID
			, LAST_NAME
			, FIRST_NAME
			, FACILITY_NAME
			, WO_No
			, LOG_TEST_DATE
			, PANEL_No
			, CVISIT
			--, HEARING
			, PFT
			, QLFT
			, QNFT
			, [3M 8233]
			, [ADVANTAGE 200 LS]
			, [SURVIVAIR 2020]
	FROM
	(
		SELECT	A.EMPLOYEE_ID
				, A.SECOND_ID
				, A.LAST_NAME
				, A.FIRST_NAME
				, WOH.[Customer Name] AS FACILITY_NAME
				, A.WO_No
				, A.LOG_TEST_DATE
				, A.PANEL_No
				, CASE WHEN B.CVISIT IS NULL AND NULLIF(A.BP_PULSE, '') IS NOT NULL THEN 'LOG/No Test'
						WHEN B.CVISIT IS NOT NULL AND A.BP_PULSE IS NULL THEN 'No LOG/DP' 
						WHEN A.PANEL_No IN ('C', 'D', 'E', 'F', 'H', 'J') AND B.CVISIT IS NULL THEN 'Missing CVISIT' 
						ELSE '' END AS CVISIT
				, CASE WHEN B.HEARING IS NULL AND NULLIF(A.HEARING, '') IS NOT NULL THEN 'LOG/No Test'
						WHEN B.HEARING IS NOT NULL AND A.HEARING IS NULL THEN 'No LOG/DP' ELSE '' END AS HEARING
				, CASE WHEN B.SPIROMETRY IS NULL AND NULLIF(A.PFT, '') IS NOT NULL THEN 'LOG/No Test'
						WHEN B.SPIROMETRY IS NOT NULL AND A.PFT IS NULL THEN 'No LOG/DP' 
						WHEN A.PANEL_No IN ('C', 'D', 'E', 'F', 'H', 'J') AND B.SPIROMETRY IS NULL THEN 'Missing PFT' 
						ELSE '' END AS PFT
				, CASE WHEN B.QLFT IS NULL AND NULLIF(A.QLFT, '') IS NOT NULL THEN 'LOG/No Test'
						WHEN B.QLFT IS NOT NULL AND A.QLFT IS NULL THEN 'No LOG/DP' ELSE '' END AS QLFT
				, CASE WHEN B.QNFT IS NULL AND NULLIF(A.QNFT, '') IS NOT NULL THEN 'LOG/No Test'
						WHEN B.QNFT IS NOT NULL AND A.QNFT IS NULL THEN 'No LOG/DP' ELSE '' END AS QNFT

				, CASE	WHEN  A.[3M8233] = 'F' AND B.[3M 8233] IS NULL THEN 'Failed'
						WHEN B.[3M 8233] IS NULL AND NULLIF(A.[3M8233], '') IS NOT NULL THEN 'LOG/No Test'
						WHEN B.[3M 8233] IS NOT NULL AND A.[3M8233] IS NULL THEN 'No LOG/DP' ELSE '' END AS [3M 8233]

				, CASE WHEN B.[ADVANTAGE 200 LS] IS NULL AND NULLIF(A.[ADVANTAGE200LS], '') IS NOT NULL THEN 'LOG/No Test'
						WHEN B.[ADVANTAGE 200 LS] IS NOT NULL AND A.[ADVANTAGE200LS] IS NULL THEN 'No LOG/DP' ELSE '' END AS [ADVANTAGE 200 LS]

				, CASE WHEN B.[SURVIVAIR 2020] IS NULL AND NULLIF(A.SuvivairPanther2020, '') IS NOT NULL THEN 'LOG/No Test'
						WHEN B.[SURVIVAIR 2020] IS NOT NULL AND A.SuvivairPanther2020 IS NULL THEN 'No LOG/DP' ELSE '' END AS [SURVIVAIR 2020]
		FROM dbo.SWA_DialyLogs A
			INNER JOIN [MERCATOR\ALPHA].EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = A.WO_No COLLATE Latin1_General_100_CI_AS
			LEFT OUTER JOIN dbo.uf_zzz_EXM_SWA_Daily_Log (@PARM_WO) B ON B.XID = A.EMPLOYEE_ID
		WHERE A.WO_No = @PARM_WO
	) X
	WHERE (IIF(NULLIF(CVISIT, '') IS NOT NULL, 1, 0) + IIF(NULLIF(HEARING, '') IS NOT NULL, 1, 0) + IIF(NULLIF(PFT, '') IS NOT NULL, 1, 0) + IIF(NULLIF(QLFT, '') IS NOT NULL, 1, 0)
		+ IIF(NULLIF(QNFT, '') IS NOT NULL, 1, 0) + IIF(NULLIF([3M 8233], '') IS NOT NULL, 1, 0) + IIF(NULLIF([ADVANTAGE 200 LS], '') IS NOT NULL, 1, 0) + IIF(NULLIF([SURVIVAIR 2020], '') IS NOT NULL, 1, 0)) > 0
	and [3M 8233] <> 'Failed'
	ORDER BY LAST_NAME, FIRST_NAME

SELECT	DISTINCT T.EMPLOYEE_ID			
		, T.SECOND_ID			
		, T.LAST_NAME			
		, T.FIRST_NAME		
		, T.FACILITY_NAME		
		, T.WO_No				
		, T.LOG_TEST_DATE		
		, T.PANEL_No			
		, COALESCE(NULLIF(PFT.EXCEPTION, ''),  T.CVISIT) AS CVISIT
		--, T.HEARING			
		, COALESCE(NULLIF(PFT.EXCEPTION, ''),  T.PFT) AS PFT
		, CASE WHEN COALESCE(M.Employee_ID, MSA.Employee_ID, SURV.Employee_ID) IS NULL THEN T.QLFT ELSE '' END AS QLFT				
		, CASE WHEN COALESCE(M.Employee_ID, MSA.Employee_ID, SURV.Employee_ID) IS NULL THEN T.QNFT ELSE '' END AS QNFT
		, CASE WHEN M.ImportStatus NOT IN ('Processed', 'Complete_Not_Imported') THEN M.EXCEPTION ELSE T.[3M 8233] END AS [3M 8233]
		, CASE WHEN MSA.ImportStatus NOT IN ('Processed', 'Complete_Not_Imported') THEN MSA.EXCEPTION ELSE T.[ADVANTAGE 200 LS] END AS [ADVANTAGE 200 LS]
		, CASE WHEN SURV.ImportStatus NOT IN ('Processed', 'Complete_Not_Imported') THEN SURV.EXCEPTION ELSE T.[SURVIVAIR 2020] END AS [SURVIVAIR 2020]
		, COALESCE(CV.Tech, PFT.Tech, MSA.Tech, M.Tech, SURV.Tech, 'No Upload') AS Tech
FROM #TBL_TEMP T
	LEFT OUTER JOIN
		(
			SELECT	DISTINCT COALESCE(FP.XID, FP.Second_ID) AS Employee_ID
					, I.WorkOrder
					, T.ImportStatus
					, I.Tech
					, COALESCE(T.Exception, FP.Exception) AS EXCEPTION
			FROM [MERCATOR\ALPHA].DataPipe_PROD.dbo.EXM_FDI_CVisit T
				INNER JOIN [MERCATOR\ALPHA].DataPipe_PROD.dbo.EXM_FDI_Personnel FP ON FP.ImportId = T.ImportId
																				AND FP.Employee_ID = T.Employee_ID
				INNER JOIN [MERCATOR\ALPHA].DataPipe_PROD.dbo.EXM_FDI_Import I ON I.ImportId = T.ImportId
			WHERE I.ImportStatus <> 'Duplicate'
		) CV ON CV.Employee_ID = T.EMPLOYEE_ID
			AND CV.WorkOrder = T.WO_No
	LEFT OUTER JOIN
		(
			SELECT	DISTINCT COALESCE(FP.XID, FP.Second_ID) AS Employee_ID
					, I.WorkOrder
					, T.ImportStatus
					, I.Tech
					, COALESCE(T.Exception, FP.Exception) AS EXCEPTION
			FROM [MERCATOR\ALPHA].DataPipe_PROD.dbo.EXM_FDI_Spiro T
				INNER JOIN [MERCATOR\ALPHA].DataPipe_PROD.dbo.EXM_FDI_Personnel FP ON FP.ImportId = T.ImportId
																				AND FP.Employee_ID = T.Employee_ID
				INNER JOIN [MERCATOR\ALPHA].DataPipe_PROD.dbo.EXM_FDI_Import I ON I.ImportId = T.ImportId
			WHERE I.ImportStatus <> 'Duplicate'
			--WHERE COALESCE(T.Exception, FP.Exception) NOT LIKE 'ERROR:%'
		) PFT ON PFT.Employee_ID = T.EMPLOYEE_ID
			AND PFT.WorkOrder = T.WO_No
	LEFT OUTER JOIN
		(
			SELECT	DISTINCT COALESCE(FP.XID, FP.Second_ID) AS Employee_ID
					, I.WorkOrder
					, T.ImportStatus
					, T.MaskBrand
					, I.Tech
					, COALESCE(CASE WHEN T.Exception LIKE 'PPE not found%' THEN 'Bad PPEID' ELSE T.Exception END, FP.Exception) AS EXCEPTION
			FROM [MERCATOR\ALPHA].DataPipe_PROD.dbo.EXM_FDI_RespFit T
				INNER JOIN [MERCATOR\ALPHA].DataPipe_PROD.dbo.EXM_FDI_Personnel FP ON FP.ImportId = T.ImportId
																				AND FP.Employee_ID = T.Employee_ID
				INNER JOIN [MERCATOR\ALPHA].DataPipe_PROD.dbo.EXM_FDI_Import I ON I.ImportId = T.ImportId
			WHERE I.ImportStatus <> 'Duplicate'
				AND COALESCE(T.Exception, FP.Exception) NOT LIKE 'ERROR:%'
		) MSA ON MSA.Employee_ID = T.EMPLOYEE_ID
			AND MSA.WorkOrder = T.WO_No
			AND MSA.MaskBrand = 'MSA'
	LEFT OUTER JOIN
		(
			SELECT	DISTINCT COALESCE(FP.XID, FP.Second_ID) AS Employee_ID
					, I.WorkOrder
					, T.ImportStatus
					, T.MaskBrand
					, I.Tech
					, COALESCE(CASE WHEN T.Exception LIKE 'PPE not found%' THEN 'Bad PPEID' ELSE T.Exception END, FP.Exception) AS EXCEPTION
			FROM [MERCATOR\ALPHA].DataPipe_PROD.dbo.EXM_FDI_RespFit T
				INNER JOIN [MERCATOR\ALPHA].DataPipe_PROD.dbo.EXM_FDI_Personnel FP ON FP.ImportId = T.ImportId
																				AND FP.Employee_ID = T.Employee_ID
				INNER JOIN [MERCATOR\ALPHA].DataPipe_PROD.dbo.EXM_FDI_Import I ON I.ImportId = T.ImportId
			WHERE I.ImportStatus <> 'Duplicate'
				AND COALESCE(T.Exception, FP.Exception) NOT LIKE 'ERROR:%'
		) M ON M.Employee_ID = T.EMPLOYEE_ID
			AND M.WorkOrder = T.WO_No
			AND M.MaskBrand = '3M'
	LEFT OUTER JOIN
		(
			SELECT	DISTINCT COALESCE(FP.XID, FP.Second_ID) AS Employee_ID
					, I.WorkOrder
					, T.ImportStatus
					, T.MaskBrand
					, I.Tech
					, COALESCE(CASE WHEN T.Exception LIKE 'PPE not found%' THEN 'Bad PPEID' ELSE T.Exception END, FP.Exception) AS EXCEPTION
			FROM [MERCATOR\ALPHA].DataPipe_PROD.dbo.EXM_FDI_RespFit T
				INNER JOIN [MERCATOR\ALPHA].DataPipe_PROD.dbo.EXM_FDI_Personnel FP ON FP.ImportId = T.ImportId
																				AND FP.Employee_ID = T.Employee_ID
				INNER JOIN [MERCATOR\ALPHA].DataPipe_PROD.dbo.EXM_FDI_Import I ON I.ImportId = T.ImportId
			WHERE I.ImportStatus <> 'Duplicate'
				AND COALESCE(T.Exception, FP.Exception) NOT LIKE 'ERROR:%'
		) SURV ON SURV.Employee_ID = T.EMPLOYEE_ID
			AND SURV.WorkOrder = T.WO_No
			AND SURV.MaskBrand = 'SURVIVAIR'
ORDER BY LAST_NAME
		, FIRST_NAME


--SELECT *
--FROM #TBL_TEMP
--WHERE EMPLOYEE_ID = '16616430'

			--SELECT *
			--FROM [MERCATOR\ALPHA].DataPipe_PROD.dbo.RespFit
			--WHERE EMPLOYEE_ID = '2197573'


--update dbo.SWA_DialyLogs
--set WO_No = '465187'
--where WO_No = '499709'
--and LOG_TEST_DATE = '2019-02-13 00:00:00.000'

--select *
--from dbo.SWA_DialyLogs
--where WO_No = '500857'
--and LOG_TEST_DATE = '2/9/2019'
--ORDER BY LAST_NAME, FIRST_NAME

/*
SELECT	A.EMPLOYEE_ID
		, A.SECOND_ID
		, A.LAST_NAME
		, A.FIRST_NAME
		, A.WO_No
		, A.LOG_TEST_DATE
		--, A.PANEL_No
		, A.BP_PULSE AS CVISIT
		, A.HEARING
		, A.PFT
		, A.QLFT
		, A.QNFT
		, A.[3M8233]
		, A.Advantage200LS
		, A.SuvivairPanther2020
FROM dbo.SWA_DialyLogs A
WHERE EMPLOYEE_ID IN (	SELECT	EMPLOYEE_ID
						FROM dbo.SWA_DialyLogs
						WHERE WO_No = @PARM_WO
						GROUP BY EMPLOYEE_ID
						HAVING COUNT(*) > 1)
ORDER BY A.LAST_NAME
		, A.FIRST_NAME
		, A.LOG_TEST_DATE
*/

