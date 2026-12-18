DECLARE @PARM_WO			VARCHAR(20)
SET @PARM_WO = '511400'
SET @PARM_WO = '460553'
set @PARM_WO = '377957'
SET @PARM_WO = '550375'
SET @PARM_WO = '534700'


/*
DECLARE @PARM_WO			VARCHAR(20)
SET @PARM_WO = '511400'
*/

--DECLARE @PARM_ServiceDate	DATETIME

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	Customer_No			VARCHAR(30)
	, Service_End_Date	DATETIME

)
IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_FINAL'))
DROP TABLE #TBL_FINAL;

CREATE TABLE #TBL_FINAL
(
	WO_No				VARCHAR(20)
	, ORG2_ID			VARCHAR(12)
	, ORG2_NAME			VARCHAR(50)
	, ORG9_ID			VARCHAR(12)
	, ORG9_NAME			VARCHAR(50)
	, XID				VARCHAR(25)
	, EMPLOYEE_ID		VARCHAR(25)
	, LAST_NAME			VARCHAR(30)
	, FIRST_NAME		VARCHAR(30)
	, TEST_DATE			DATETIME
	, FEV_TEST_RESULT	DEC(10,4)
	, FVC_TEST_RESULT	DEC(10,4)
	, PASS_FAIL			VARCHAR(5)
)

INSERT INTO #TBL_TEMP
	SELECT	DISTINCT WOC.[Customer No_] AS Customer_No
			, S.Service_End_Date
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Customers] WOC ON WOC.[Work Order No_] = WOH.No_
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL 
				INNER JOIN
					(
						SELECT	'Panel'			AS Test_Type
								, P.panel_no	AS Test_No
								, description	AS Test_Description
						FROM EXM_NAVISION.dbo.Examinetics$panel P 
							INNER JOIN EXM_NAVISION.dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
							INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = PL.test_no
																		AND T.dp_table = 'SPIROMETRY'
						WHERE NULLIF(inactive_date, '17530101') IS NULL

						UNION ALL
						SELECT	'Test'		AS Test_Type
								, test_no	AS Test_No
								, name		AS Test_Description
						FROM EXM_NAVISION.dbo.Examinetics$test
						WHERE dp_table = 'SPIROMETRY'
							AND inactive = 0
					) PFT ON PFT.Test_Type = WOL.Type
						AND PFT.Test_No = WOL.No_
			ON WOL.[Work Order No_] = WOH.No_
	WHERE WOH.No_ = @PARM_WO

--SET @PARM_ServiceDate = (SELECT DISTINCT Service_End_Date FROM #TBL_TEMP)

INSERT INTO #TBL_FINAL
	SELECT	@PARM_WO		AS WO_No
			, O2.ORG_ID		AS ORG2_ID
			, O2.ORG_NAME	AS ORG2_NAME
			, O9.ORG_ID		AS ORG9_ID
			, O9.ORG_NAME	AS ORG9_NAME
			, P.EMPLOYEE_ID AS XID
			, P.SECOND_ID	AS EMPLOYEE_ID
			, P.LAST_NAME	AS LAST_NAME
			, P.FIRST_NAME	AS FIRST_NAME
			, X.TEST_DATE
			, X.FEV_TEST_RESULT
			, X.FVC_TEST_RESULT
			, CASE WHEN X.FEV_TEST_RESULT >= .55 AND X.FVC_TEST_RESULT >= .5 AND X.QCT_CT = 0 THEN 'Y' ELSE
					CASE WHEN X.QCT_CT > 0 THEN 'N*' ELSE 'N' END END  AS PASS_FAIL
	FROM DataPipe_PROD.dbo.PERSONNEL P
		INNER JOIN #TBL_TEMP T ON T.Customer_No = P.ORG9_ID
		INNER JOIN DataPipe_PROD.dbo.EXM_ORGINFO O2 ON O2.ORG_ID = P.ORG2_ID
		INNER JOIN DataPipe_PROD.dbo.EXM_ORGINFO O9 ON O9.ORG_ID = P.ORG9_ID
		INNER JOIN
			(
				SELECT	S.EMPLOYEE_ID
						, S.TEST_DATE
						-- FEV_1_PercentPredicted
						, CONVERT(DEC(10,4), ROUND(SS.FEV_1 / SP.FEV_1, 4)) AS FEV_TEST_RESULT
						-- FVC_PercentPredicted
						, CONVERT(DEC(10,4), ROUND(SS.FVC / SP.FVC, 4))	AS FVC_TEST_RESULT
						, COALESCE(EO.QCT_CT, 0) AS QCT_CT
				FROM DataPipe_PROD.dbo.SPIROMETRY S
					INNER JOIN
						(
							SELECT EMPLOYEE_ID
									, MAX(TEST_DATE + TEST_TIME) AS MAX_TEST_DATETIME
							FROM DataPipe_PROD.dbo.SPIROMETRY
							GROUP BY EMPLOYEE_ID
						) M ON M.EMPLOYEE_ID = S.EMPLOYEE_ID
							AND M.MAX_TEST_DATETIME = S.TEST_DATE + S.TEST_TIME
					LEFT OUTER JOIN DataPipe_PROD.dbo.SPIROEFFORT SP	ON SP.EMPLOYEE_ID = S.EMPLOYEE_ID
															AND SP.TEST_DATE = S.TEST_DATE
															AND SP.TEST_TIME = S.TEST_TIME
															AND SP.EFFORT_NUM = 'P'
					LEFT OUTER JOIN DataPipe_PROD.dbo.SPIROEFFORT SS	ON SS.EMPLOYEE_ID = S.EMPLOYEE_ID
															AND SS.TEST_DATE = S.TEST_DATE
															AND SS.TEST_TIME = S.TEST_TIME
															AND SS.EFFORT_NUM = 'S'
					LEFT OUTER JOIN 
						(
							SELECT	EMPLOYEE_ID
									, TEST_DATE
									, TEST_TIME
									, COUNT(*) AS QCT_CT
							FROM DataPipe_PROD.dbo.EXM_OptionsXref
							WHERE table_ref = 'SPIROMETRY'
								AND option_id not in ('1142', '1243', '1271', '1272', '1273', '1274', '1277', '1278')  -- QCS Codes to Exclude
								/*
								1142 - Does Not Meet NIOSH Criteria
								1243 - Spirometry efforts do not meet NIOSH criteria
								1271 - Unable to obtain more than 1 valid effort
								1272 - Unable to obtain more than 2 valid efforts
								1273 - Unable to obtain more than 3 valid efforts, standards not met
								1274 - Unable to obtain more than 4 valid efforts, standards not met
								1277 - Unable to obtain more than 5 valid efforts, standards not met
								1278 - Unable to obtain more than 6 valid efforts, standards not met
								*/
							GROUP BY EMPLOYEE_ID
									, TEST_DATE
									, TEST_TIME
						) EO ON EO.EMPLOYEE_ID = S.EMPLOYEE_ID
							AND EO.TEST_DATE = S.TEST_DATE
							AND EO.TEST_TIME = S.TEST_TIME
				) X ON X.EMPLOYEE_ID = P.EMPLOYEE_ID

IF EXISTS (SELECT 1 FROM #TBL_FINAL)
BEGIN
	SELECT *
	FROM #TBL_FINAL
	ORDER BY LAST_NAME
			 , FIRST_NAME
END
ELSE
BEGIN
	SELECT	@PARM_WO		AS WO_No
			, COMPANY		AS ORG2_ID
			, COMPANY_NAME	AS ORG2_NAME
			, ORG_ID		AS ORG9_ID
			, ORG_NAME		AS ORG9_NAME
			, NULL			AS XID
			, NULL			AS EMPLOYEE_ID
			, NULL			AS LAST_NAME
			, NULL			AS FIRST_NAME
			, NULL			AS TEST_DATE
			, NULL			AS FEV_TEST_RESULT
			, NULL			AS FVC_TEST_RESULT
			, NULL AS PASS_FAIL
	FROM DataPipe_PROD.dbo.EXM_ORGINFO O
		INNER JOIN #TBL_TEMP T ON T.Customer_No = O.ORG_ID

END