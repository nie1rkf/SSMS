
DECLARE @PARM_CLIENTID		VARCHAR(12)
DECLARE @PARM_FACILITYID	VARCHAR(12)
DECLARE @PARM_ONE_FACILITY	VARCHAR(12)
DECLARE @PARM_SOURCE_TYPE	VARCHAR(20)
DECLARE @PARM_EMPLOYEE_STATUS	VARCHAR(12)
DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME

SET @PARM_CLIENTID	= '102427'
--set @PARM_FACILITYID = '224698'
SET @PARM_ONE_FACILITY	= '9999'
SET @PARM_START		= '1/1/2019'
SET @PARM_STOP		= '12/31/2019'
--SET @PARM_SOURCE_TYPE = 'UNIT'
--SET @PARM_EMPLOYEE_STATUS	= 'Active'


--======================================================================================================================
-- XM_DataPipe
--======================================================================================================================
IF OBJECT_ID('tempdb..#TBL_EXM_NAVISION') IS NOT NULL
    DROP TABLE #TBL_EXM_NAVISION

CREATE TABLE #TBL_EXM_NAVISION
(
	ORG2_ID			VARCHAR(12)
	, ORG9_ID		VARCHAR(12)
	, UNIT_days		DEC(10,2)
	, OHS_days		DEC(10,2)
	, Base_Charge	DEC(10,2)
)

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
    DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	ORG2_ID				VARCHAR(12)
	, ORG2_NAME			VARCHAR(50)
	, ORG9_ID			VARCHAR(12)
	, ORG9_NAME			VARCHAR(50)
	, DEPT_ID			VARCHAR(12)
	, DEPT_DESCRIPTION	VARCHAR(50)
	--, POS_ID			VARCHAR(12)
	--, POS_DESCRIPTION	VARCHAR(50)
	, EE				INT
	, EE_TESTS			INT
	--, BASELINE			INT
	, TESTS				INT
	--, STS				INT
	--, REC				INT
	, UNIT_days			DEC(10,2)
	, OHS_days			DEC(10,2)
	, Base_Charge		DEC(10,2)
)

INSERT INTO #TBL_EXM_NAVISION
	SELECT	E.ORG2_ID
			, E.ORG9_ID
			, SUM(E.UNIT_days) AS UNIT_days
			, SUM(E.OHS_days * E.UNIT_days) AS OHS_days
			, SUM(E.Base_Charge) AS Base_Charge
	FROM
	(
		SELECT	WOH.No_		AS WO_No
				, C.[Company No_]		AS ORG2_ID
				, WOH.[Customer No_]	AS ORG9_ID
				, S.Service_Date		AS SERVICE_DATE
				, COALESCE(MIS_Reports.dbo.uf_NAV_WOL_TotalDayRates(WOH.No_), 0)	AS UNIT_days
				, COALESCE(MIS_Reports.dbo.uf_NAV_WOL_TotalOHSReq(WOH.No_), 0)		AS OHS_days
				, Base_Charge														AS Base_Charge
		FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXM_NAVISION.dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
			INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
																			AND WOL.[Type] = 'CHARGE'
																			AND WOL.No_ LIKE '%Day%'
																			AND WOL.[Billing Option] = 'BILLABLE'
			LEFT OUTER JOIN
				(
					SELECT	[Work Order No_] AS WO_No
							, SUM(CASE WHEN [Type] = 'CHARGE' THEN [Amount] ELSE 0 END) AS Base_Charge
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line]
					GROUP BY [Work Order No_]
				) W ON W.WO_No = WOH.No_
		WHERE C.[Company No_] = @PARM_CLIENTID
			--AND WOH.[Customer No_] IN (@PARM_FACILITYID) 
			AND S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
			AND S.WO_Status NOT IN ('CANCELLED', 'LOST', 'OPEN')
	) E
	GROUP BY E.ORG2_ID
			, E.ORG9_ID

--SELECT * FROM #TBL_EXM_NAVISION

INSERT INTO #TBL_FINAL
	SELECT	ORG2_ID
			, ORG2_NAME
			, ORG9_ID
			, ORG9_NAME
			, DEPT_ID
			, DEPT_DESCRIPTION
			--, POS_ID
			--, POS_DESCRIPTION
			, SUM(EE)		AS EE		
			, SUM(EE_TESTS)	AS EE_TESTS
			--, SUM(BASELINE)	AS BASELINE
			, SUM(TESTS)	AS TESTS
			--, SUM(STS)		AS STS
			--, SUM(REC)		AS REC
			, 0				AS UNIT_days		
			, 0				AS OHS_days		
			, 0				AS Base_Charge
	FROM
	(
		SELECT	A.EMPLOYEE_ID
				, A.ORG2_ID
				, A.ORG2_NAME
				, A.ORG9_ID
				, A.ORG9_NAME
				, CASE WHEN A.DEPT_ID IS NULL	THEN '999999'				ELSE A.DEPT_ID		END AS DEPT_ID
				, CASE WHEN A.DEPT_ID IS NULL	THEN 'UnClassified'			ELSE PT.DESCRIPTION	END AS DEPT_DESCRIPTION
				--, CASE WHEN A.POS_ID IS NULL	THEN '999999'				ELSE A.POS_ID		END AS POS_ID
				--, CASE WHEN A.POS_ID IS NULL	THEN 'UnClassified'			ELSE PP.DESCRIPTION	END AS POS_DESCRIPTION
				, A.EE
				--, A.BASELINE
				, A.EE_TESTS
				, A.TESTS
				--, A.STS
				--, A.REC
		FROM
		(
			SELECT	P.EMPLOYEE_ID
					, P.ORG2_ID
					, O2.ORG_NAME AS ORG2_NAME
					, CASE WHEN P.ORG9_ID IS NULL	THEN '999999'				ELSE P.ORG9_ID		END AS ORG9_ID
					, CASE WHEN O9.ORG_NAME IS NULL THEN 'No Facility Assigned' ELSE O9.ORG_NAME	END AS ORG9_NAME
					, (SELECT TASK_ID FROM dbo.uf_EXM_ParticipantDepartment(P.EMPLOYEE_ID, GETDATE())) AS DEPT_ID
					--, (SELECT POSITION_ID FROM dbo.uf_EXM_ParticipantPosition(P.EMPLOYEE_ID, GETDATE())) AS POS_ID
					, 1 AS EE
					--, COALESCE(B.BASELINE, 0) AS BASELINE
					, CASE WHEN COALESCE(T.TESTS , 0) > 0 THEN 1 ELSE 0 END AS EE_TESTS
					, COALESCE(T.TESTS , 0) AS TESTS
					--, COALESCE(S.STS, 0) AS STS
					--, COALESCE(R.REC, 0) AS REC
			FROM dbo.PERSONNEL P
				INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = P.ORG2_ID
				LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = P.ORG9_ID
/*
				LEFT OUTER JOIN -- Baseline
					(
						SELECT	EMPLOYEE_ID
								, 1 AS BASELINE
						FROM dbo.EXM_Hearing
						WHERE ((Left_10dB_Baseline_Age_Corr = 'B' OR Right_10dB_Baseline_Age_Corr = 'B') AND Age_Correction_Applied <> 0)
									OR ((Left_10dB_Baseline = 'B' OR Right_10dB_Baseline = 'B') AND Age_Correction_Applied = 0)
					) B ON B.EMPLOYEE_ID = P.EMPLOYEE_ID
*/
				LEFT OUTER JOIN -- Count Hearing tests
					(
						SELECT	H.EMPLOYEE_ID
								, COUNT(*)	AS TESTS
						FROM dbo.HEARING H
							INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
						WHERE H.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
							AND ((B.Source_Type = 'CLIENT' AND @PARM_SOURCE_TYPE = 'CLIENT')
								OR (B.Source_Type <> 'CLIENT' AND @PARM_SOURCE_TYPE <> 'CLIENT')
								OR @PARM_SOURCE_TYPE IS NULL)
						GROUP BY H.EMPLOYEE_ID
					) T ON T.EMPLOYEE_ID = P.EMPLOYEE_ID
/*
				LEFT OUTER JOIN -- Count STS
					(
							SELECT	H.EMPLOYEE_ID
									, CASE WHEN COALESCE(EH.Left_STS, 0) + COALESCE(EH.Right_STS, 0) > 0 THEN 1 ELSE 0 END AS STS
							FROM dbo.HEARING H
								INNER JOIN dbo.EXM_Hearing EH ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
															AND EH.TEST_DATE = H.TEST_DATE
															AND EH.TEST_TIME = H.TEST_TIME
								INNER JOIN
									(
										SELECT	EMPLOYEE_ID
												, MAX(TEST_DATE + TEST_TIME) AS MAX_TEST_DATE_TIME
										FROM dbo.HEARING
										GROUP BY EMPLOYEE_ID
									) M ON M.EMPLOYEE_ID = H.EMPLOYEE_ID
										AND M.MAX_TEST_DATE_TIME = H.TEST_DATE + H.TEST_TIME
								INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
							WHERE H.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
								AND ((B.Source_Type = 'CLIENT' AND @PARM_SOURCE_TYPE = 'CLIENT')
									OR (B.Source_Type <> 'CLIENT' AND @PARM_SOURCE_TYPE <> 'CLIENT')
									OR @PARM_SOURCE_TYPE IS NULL)
					) S ON S.EMPLOYEE_ID = P.EMPLOYEE_ID
				LEFT OUTER JOIN -- Count REC
					(
							SELECT	H.EMPLOYEE_ID
									, CASE WHEN COALESCE(EH.Left_PR, 0) + COALESCE(EH.Right_PR, 0) > 0 THEN 1 ELSE 0 END AS REC
							FROM dbo.HEARING H
								INNER JOIN dbo.EXM_Hearing EH ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
															AND EH.TEST_DATE = H.TEST_DATE
															AND EH.TEST_TIME = H.TEST_TIME
								INNER JOIN
									(
										SELECT	EMPLOYEE_ID
												, MAX(TEST_DATE + TEST_TIME) AS MAX_TEST_DATE_TIME
										FROM dbo.HEARING
										GROUP BY EMPLOYEE_ID
									) M ON M.EMPLOYEE_ID = H.EMPLOYEE_ID
										AND M.MAX_TEST_DATE_TIME = H.TEST_DATE + H.TEST_TIME
								INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
							WHERE H.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
								AND ((B.Source_Type = 'CLIENT' AND @PARM_SOURCE_TYPE = 'CLIENT')
									OR (B.Source_Type <> 'CLIENT' AND @PARM_SOURCE_TYPE <> 'CLIENT')
									OR @PARM_SOURCE_TYPE IS NULL)
					) R ON R.EMPLOYEE_ID = P.EMPLOYEE_ID
*/
			WHERE P.ORG2_ID = @PARM_CLIENTID
				--AND (COALESCE(P.ORG9_ID, @PARM_ONE_FACILITY) IN (@PARM_FACILITYID) 
				--	OR (COALESCE(P.ORG9_ID, '10000') IN (@PARM_FACILITYID)))
				AND ((P.EMPLOYMENT_STATUS = 'ACTIVE' AND @PARM_EMPLOYEE_STATUS = 'ACTIVE') 
					OR @PARM_EMPLOYEE_STATUS IS NULL) -- All
		) A
			LEFT OUTER JOIN dbo.TASKDEF AS PT ON PT.TASK_ID = A.DEPT_ID
			--LEFT OUTER JOIN dbo.POSITIONDEF AS PP ON PP.POSITION_ID = A.POS_ID
	) X
	GROUP BY ORG2_ID
			, ORG2_NAME
			, ORG9_ID
			, ORG9_NAME
			, DEPT_ID
			, DEPT_DESCRIPTION
			--, POS_ID
			--, POS_DESCRIPTION

-- SELECT	* FROM #TBL_FINAL

INSERT INTO #TBL_FINAL
	SELECT	DISTINCT T.ORG2_ID				
			, T.ORG2_NAME			
			, T.ORG9_ID			
			, T.ORG9_NAME			
			, '000001'	AS DEPT_ID			
			, '1PlaceHolder for Chgs'	AS TASK_DESCRIPTION	
			--, '000001'	AS POS_ID			
			--, '2PlaceHolder for Chgs'	AS POS_DESCRIPTION	
			, 0			AS EE				
			, 0			AS TESTED			
			--, 0			AS BASELINE
			, 0			AS EE_TESTS		
			--, 0			AS STS				
			--, 0			AS REC				
			, 0			AS UNIT_days		
			, 0			AS OHS_days		
			, 0			AS Base_Charge
	FROM #TBL_FINAL T

UPDATE T
SET T.UNIT_days = A.UNIT_days
	, T.OHS_days = A.OHS_days
	, T.Base_Charge = A.Base_Charge
FROM #TBL_FINAL T
	INNER JOIN #TBL_EXM_NAVISION A ON A.ORG2_ID = T.ORG2_ID
							AND A.ORG9_ID = T.ORG9_ID
WHERE DEPT_ID = '000001'

SELECT * FROM #TBL_FINAL -- where ORG9_ID = '159050'
