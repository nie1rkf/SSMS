
IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_BATCHID'))
DROP TABLE #TBL_BATCHID

CREATE TABLE #TBL_BATCHID
(
	ORG2_ID			VARCHAR(12)
	, BATCH_ID		VARCHAR(20)
	, SOURCE_TYPE	VARCHAR(20)
	, SOURCE_DETAIL	VARCHAR(100)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_CREATE_WOS'))
DROP TABLE #TBL_CREATE_WOS;

CREATE TABLE #TBL_CREATE_WOS
(
	ORG2_ID					VARCHAR(12)
	, ORG2_NAME				VARCHAR(50)
	, ORG9_ID				VARCHAR(12)
	, ORG9_NAME				VARCHAR(50)
	, ORG_ID_TO_USE			VARCHAR(12)
	, ORG_NAME_TO_USE		VARCHAR(50)
	, BATCH_ID				VARCHAR(20)
	, TEST_TYPE				VARCHAR(20)
	, Product_Type			VARCHAR(10)
	, Product_No			VARCHAR(10)
	, Service_Start_Date	DATETIME
	, Service_End_Date		DATETIME
	, SOURCE_TYPE			VARCHAR(20)
	, SOURCE_DETAIL			VARCHAR(100)
	, CT_TESTS				INT
	, Pricing				INT
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_ORG_ID_TO_USE'))
DROP TABLE #TBL_ORG_ID_TO_USE;

CREATE TABLE #TBL_ORG_ID_TO_USE
(
	ORG2_ID		VARCHAR(12)
	, ORG9_ID	VARCHAR(12)
	, ORG9_NAME	VARCHAR(50)
)

--========================================================================================================================================
-- Create table showing BATCHS with out WO's
-- Current code from the "Batch With No Work Order Associated" report
--========================================================================================================================================
DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START = DATEADD(DAY, 1 - DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))), CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
SET @PARM_STOP = DATEADD(DAY, 7 - DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))), CONVERT(DATETIME, CONVERT(DATE, GETDATE())))

INSERT INTO #TBL_BATCHID
	SELECT	ORG2_ID
			, BATCH_ID
			, Source_Type
			, Source_Detail
	FROM
	(
		SELECT	COMPANY_NO AS ORG2_ID
				, BATCH_ID
				, CONVERT(DATETIME, CONVERT(DATE, Start))	AS START_DATE
				, CONVERT(DATETIME, CONVERT(DATE, Stop))	AS STOP_DATE
				, Source_Type
				, Source_Detail
				, CONVERT(DATETIME, CONVERT(DATE, Date_Created)) AS Date_Created
		FROM dbo.BATCH
		WHERE Company_No NOT IN ('100000', '100001', '102457', '110802', '110390', '111884', '111307', '100010')
			AND (Source_Detail LIKE 'XMPORTAL%' OR Source_Detail LIKE 'LHI Feed%')
			AND WO_No IS NULL

	-- Add BNSF & CSX entries
		UNION ALL
		SELECT	COMPANY_NO AS ORG2_ID
				, BATCH_ID
				, CONVERT(DATETIME, CONVERT(DATE, Start))	AS START_DATE
				, CONVERT(DATETIME, CONVERT(DATE, Stop))	AS STOP_DATE
				, Source_Type
				, Source_Detail
				, CONVERT(DATETIME, CONVERT(DATE, Date_Created)) AS Date_Created
		FROM dbo.BATCH
		WHERE Company_No IN ('102457', '110390')
			AND Source_Detail LIKE 'LHI Feed%'
			AND WO_No IS NULL
	) T
	WHERE Date_Created > '12/31/2018' AND Date_Created < @PARM_START
	 	--AND T.ORG2_ID NOT IN ('103984')
		
	--SELECT * FROM #TBL_BATCHID

INSERT INTO #TBL_CREATE_WOS 
	SELECT	F.ORG2_ID
			, O2.ORG_NAME AS ORG2_NAME
			, F.ORG9_ID
			, O9.ORG_NAME AS ORG9_NAME
			, NULL AS ORG_ID_TO_USE
			, NULL AS ORG_NAME_TO_USE
			, F.BATCH_ID
			, F.TEST_TYPE
			, CASE	WHEN F.TEST_TYPE = 'HEARING' THEN 'TEST'
					WHEN F.TEST_TYPE = 'RESPFIT' THEN 'PANEL' END AS Product_Type
			, CASE	WHEN F.TEST_TYPE = 'HEARING' THEN '5033'
					WHEN F.TEST_TYPE = 'RESPFIT' THEN '00201' END AS Product_No
			, @PARM_START AS Service_Start_Date
			, @PARM_STOP AS Service_End_Date
			, F.SOURCE_TYPE
			, F.SOURCE_DETAIL
			, F.CT_TESTS
			, 0 AS Pricing
	FROM
	(
		SELECT	X.ORG2_ID, ORG9_ID, 'HEARING' AS TEST_TYPE, X.BATCH_ID, B.SOURCE_TYPE, B.SOURCE_DETAIL, COUNT(X.EMPLOYEE_ID) AS CT_TESTS
		FROM #TBL_BATCHID B
			INNER JOIN dbo.HEARING X ON X.BATCH_ID = B.BATCH_ID
		GROUP BY X.ORG2_ID, ORG9_ID, X.BATCH_ID, B.SOURCE_TYPE, SOURCE_DETAIL
					
		UNION ALL
		SELECT	X.ORG2_ID, ORG9_ID, 'RESPFIT' AS TEST_TYPE, X.BATCH_ID, B.SOURCE_TYPE, SOURCE_DETAIL, COUNT(X.EMPLOYEE_ID) AS CT_TESTS
		FROM #TBL_BATCHID B 
			INNER JOIN dbo.RESPFIT X ON X.BATCH_ID = B.BATCH_ID
		GROUP BY X.ORG2_ID, ORG9_ID, X.BATCH_ID, B.SOURCE_TYPE, SOURCE_DETAIL
	) F
			INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = F.ORG2_ID
			LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = F.ORG9_ID
	
--========================================================================================================================================
-- Duke Energy = 111016
-- SWA		= 111225
-- Ameren	= 100692
INSERT INTO #TBL_ORG_ID_TO_USE
	SELECT	A.ORG2_ID
			, A.ORG9_ID
			, A.ORG9_NAME
	FROM #TBL_CREATE_WOS A
		INNER JOIN
			(
				SELECT	ORG2_ID
						, MIN(ORG9_ID) AS ORG_ID_TO_USE
				FROM #TBL_CREATE_WOS
				-- Duke Energy
				WHERE ORG2_ID IN ('111016', '111225', '100692')
				GROUP BY ORG2_ID
			) B ON B.ORG_ID_TO_USE = A.ORG9_ID

	UNION ALL
	SELECT	COMPANY AS ORG2_ID
			, ORG_ID AS ORG9_ID
			, ORG_NAME AS ORG_NAME
	FROM dbo.EXM_ORGINFO
	WHERE ORG_ID IN ('151878', '242338', '249245')

-- Update ORG_ID_TO_USE and ORG_NAME_TO_USE to be used as the Customer for the WO (With the exception of 100500-UP)
UPDATE WO
SET WO.ORG_ID_TO_USE = COALESCE(O.ORG9_ID, WO.ORG9_ID, WO.ORG2_ID)
	, WO.ORG_NAME_TO_USE = COALESCE(O.ORG9_NAME, WO.ORG9_NAME, WO.ORG2_NAME)
FROM #TBL_CREATE_WOS WO
	LEFT OUTER JOIN #TBL_ORG_ID_TO_USE O ON O.ORG2_ID = WO.ORG2_ID
WHERE WO.ORG2_ID <> '100500'

--Update ORG_ID_TO_USE and ORG_NAME_TO_USE to be used as the Customer for the WO or 100500-UP
UPDATE WO
SET WO.ORG_ID_TO_USE = X.ORG9_ID
	, WO.ORG_NAME_TO_USE = X.ORG_NAME
FROM #TBL_CREATE_WOS WO
	INNER JOIN
		(
			SELECT	UP.BATCH_ID
					, UP.ORG2_ID
					, UP.ORG9_ID
					, O9.ORG_NAME
			FROM
			(
				SELECT	BATCH_ID
						, ORG2_ID
						, CASE WHEN SOURCE_TYPE = '3RD_PARTY' AND SOURCE_DETAIL = 'LHI Feed'  THEN '158880'
								WHEN SOURCE_TYPE = 'CLIENT' AND SOURCE_DETAIL LIKE 'XMPORTAL%' THEN '158787' END AS ORG9_ID
				FROM #TBL_CREATE_WOS A
			) UP 
					INNER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = UP.ORG9_ID
		) X ON X.BATCH_ID = WO.BATCH_ID
WHERE WO.ORG2_ID = '100500'

--SELECT * FROM #TBL_CREATE_WOS ORDER BY ORG_NAME_TO_USE

--========================================================================================================================================
-- Update table to determine which Customers have a Pricing contract for TEST 5033 (Hearing) or Panel 00201 (RespFit)
UPDATE #TBL_CREATE_WOS
SET Pricing = COALESCE((SELECT 1 FROM dbo.uf_EXM_Customer_Item_Pricing(ORG2_ID, Product_Type, Product_No, CT_TESTS)), 0) 

--	SELECT * FROM #TBL_CREATE_WOS where ORG2_ID = '100500' --  WHERE Pricing = 1

--========================================================================================================================================
-- Start WO Processing
--========================================================================================================================================
DECLARE @VAR_ORG2_ID		VARCHAR(12)
DECLARE @VAR_ORG9_ID		VARCHAR(12)
DECLARE @VAR_Product_Type	VARCHAR(10)
DECLARE @VAR_Product_No		VARCHAR(10)
DECLARE @VAR_Test_Type		VARCHAR(10)
DECLARE @VAR_CT				INT
DECLARE @VAR_WO_No			VARCHAR(20)
DECLARE @VAR_ServiceStart	DATETIME
DECLARE @VAR_ServiceEnd		DATETIME
DECLARE @VAR_ServiceType	VARCHAR(20)
DECLARE @VAR_RegionNo		VARCHAR(20)
DECLARE @VAR_BATCHID		VARCHAR(20)
DECLARE @VAR_CurrentUser	VARCHAR(20)

SET @VAR_CurrentUser = 'SVCDATA.CREATEWO'

DECLARE Cursor_ORG9 cursor FOR
	SELECT	DISTINCT WO.ORG2_ID
			, WO.ORG_ID_TO_USE
			, WO.TEST_TYPE
			, B.MIN_BATCH_ID AS BATCH_ID
	FROM #TBL_CREATE_WOS WO
		INNER JOIN
			(
				SELECT ORG_ID_TO_USE
						, TEST_TYPE
						, MIN(BATCH_ID) AS MIN_BATCH_ID
				FROM #TBL_CREATE_WOS
				GROUP BY ORG_ID_TO_USE
						, TEST_TYPE
			) B ON B.ORG_ID_TO_USE = WO.ORG_ID_TO_USE
				AND B.MIN_BATCH_ID = WO.BATCH_ID
				AND B.TEST_TYPE = WO.TEST_TYPE
	WHERE Pricing = 1 -- Only get the Customers that have the Pricing in their Contract
	ORDER BY WO.ORG_ID_TO_USE

	OPEN Cursor_ORG9
	FETCH NEXT
	FROM Cursor_ORG9
	INTO @VAR_ORG2_ID, @VAR_ORG9_ID, @VAR_Test_Type, @VAR_BATCHID

	-- Loop until no more records fetched
	WHILE (@@FETCH_STATUS <> -1)
	BEGIN
		--========================================================================================================================================
		-- Create new WO
		--========================================================================================================================================
		PRINT 'Create New WO for ' + @VAR_ORG9_ID

		SET @VAR_ServiceStart	= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
		SET @VAR_ServiceEnd		= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
		SET @VAR_ServiceType	= 'DATASVCS'

		-- Get the Region Number based on the Company
		SET @VAR_RegionNo = (	SELECT TOP 1 RR.region_no
								FROM EXM_NAVISION.dbo.Examinetics$region_rule RR
									INNER JOIN EXM_NAVISION.dbo.Examinetics$region_mgmt RM ON RM.region_no = RR.region_no
																					AND RM.date_start <= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
																					AND (NULLIF(RM.date_stop, '1/1/1753') IS NULL OR RM.date_stop > CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
								WHERE RR.type = 'COMPANY'
									AND RR.target = @VAR_ORG2_ID
								ORDER BY date_start)
			
		IF @VAR_RegionNo IS NULL
		BEGIN
			SET @VAR_RegionNo = (	SELECT TOP 1 RR.region_no
									FROM #TBL_CREATE_WOS T 
										INNER JOIN EXM_NAVISION.dbo.Examinetics$Customer C ON C.No_ = T.ORG9_ID COLLATE Latin1_General_100_CI_AS
										INNER JOIN EXM_NAVISION.dbo.Examinetics$region_rule RR ON RR.target = C.[Post Code]
																						AND RR.type = 'ZIPCODE'
										INNER JOIN EXM_NAVISION.dbo.Examinetics$region_mgmt RM ON RM.region_no = RR.region_no
																						AND RM.date_start <= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
																						AND (NULLIF(RM.date_stop, '1/1/1753') IS NULL OR RM.date_stop > CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
									WHERE T.ORG2_ID = @VAR_ORG2_ID
									ORDER BY date_start)
		END
		IF @VAR_RegionNo IS NULL
		BEGIN
			SET @VAR_RegionNo = ''
		END

		-- dbo.[Examinetics$Work Order Header]
		Print 'Create WO in [Examinetics$Work Order Header] ' + CONVERT(VARCHAR(27), GETDATE()) 
		-- Parameters Customer No, Account Administrator, Service Start Date, Service End Date, Service Type, Region No
		EXEC dbo.up_EXM_WorkorderInsert @VAR_ORG9_ID, @VAR_CurrentUser, @VAR_ServiceStart, @VAR_ServiceEnd, @VAR_ServiceType, @VAR_RegionNo, @WO_No = @VAR_WO_No OUTPUT
			
		--SELECT @VAR_ORG9_ID, @VAR_CurrentUser, @VAR_ServiceStart, @VAR_ServiceEnd, @VAR_ServiceType, @VAR_RegionNo
		--SELECT * FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WHERE No_ = @VAR_WO_No

		--========================================================================================================================================
		-- dbo.[Examinetics$Work Order Customers]
		--========================================================================================================================================
		Print 'Create entry in [Examinetics$Work Order Customers] ' + CONVERT(VARCHAR(27), GETDATE()) 
		EXEC dbo.up_EXM_WorkorkorderCustomerInsert @VAR_WO_No, @VAR_ORG9_ID 
			
		--SELECT @VAR_WO_No, @VAR_ORG9_ID 
		--SELECT * FROM EXM_NAVISION.dbo.[Examinetics$Work Order Customers] WHERE [Work Order No_] = @VAR_WO_No
			
		--========================================================================================================================================
		-- dbo.[Examinetics$Work Order Line]
		--========================================================================================================================================
		SELECT	@VAR_Test_Type		= TEST_TYPE
				, @VAR_Product_Type	= Product_Type
				, @VAR_Product_No	= PRODUCT_No
				, @VAR_CT			= SUM(CT_TESTS)
		FROM #TBL_CREATE_WOS
		WHERE ORG_ID_TO_USE = @VAR_ORG9_ID
			AND TEST_TYPE = @VAR_Test_Type
		GROUP BY TEST_TYPE
				, Product_Type
				, PRODUCT_No

		Print 'Create entry in [Examinetics$Work Order Line] ' + CONVERT(VARCHAR(27), GETDATE()) 
		EXEC dbo.up_EXM_WorkorderLineInsert @VAR_WO_No, @VAR_ORG9_ID, @VAR_Product_Type, @VAR_Product_No, @VAR_CT

		-- Set invoice_ready = 0 for all the Railroads per Audiology
		IF @VAR_ORG2_ID IN ('102457', '110390', '100500', '110390')
		BEGIN
			UPDATE EXM_NAVISION.dbo.[Examinetics$Work Order Line]
			SET invoice_ready = 0
			WHERE [Work Order No_] = @VAR_WO_No
				AND Type = @VAR_Product_Type
				AND No_ = @VAR_Product_No
				AND [Line No_] = 10000
		END
		--SELECT @VAR_WO_No, @VAR_ORG9_ID, @VAR_Product_Type, @VAR_Product_No, @VAR_CT
		--SELECT * FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] WHERE [Work Order No_] = @VAR_WO_No
	
		--========================================================================================================================================
		-- Update BATCH table with the WO and test counts
		--========================================================================================================================================
		Print 'UPDATE BATCH Counts: ' + CONVERT(VARCHAR(27), GETDATE()) 
		IF @VAR_Test_Type = 'HEARING'
		BEGIN
			UPDATE dbo.BATCH
			SET MOD_USR_NAME				= @VAR_CurrentUser
				, MOD_DATE_TIME				= GETDATE()
				, WO_No						= @VAR_WO_No
				, Date_Received_DCP			= GETDATE()
				, Hearing_Total_Participants	= @VAR_CT
				, Hearing_Tests_Expected	= @VAR_CT
				, Hearing_Tests_Imported	= @VAR_CT
				, Hearing_Date_Imported		= GETDATE()
				, Hearing_Name_Importer		= @VAR_CurrentUser
			WHERE BATCH_ID = @VAR_BATCHID
		END
		ELSE
		IF @VAR_Test_Type = 'RESPFIT'
		BEGIN
			UPDATE dbo.BATCH
			SET MOD_USR_NAME				= @VAR_CurrentUser
				, MOD_DATE_TIME				= GETDATE()
				, WO_No						= @VAR_WO_No
				, Date_Received_DCP			= GETDATE()
				, RespFit_Tests_Expected	= RespFit_Tests_Expected + @VAR_CT
				, RespFit_Tests_Imported	= RespFit_Tests_Imported + @VAR_CT
				, RespFit_Date_Imported		= GETDATE()
				, RespFit_Name_Importer		= @VAR_CurrentUser
			WHERE BATCH_ID = @VAR_BATCHID
		END

--SELECT @VAR_WO_No
--SELECT * FROM dbo.BATCH WHERE BATCH_ID = @VAR_BATCHID

	-- fetch next record
	FETCH NEXT
	FROM Cursor_ORG9
	INTO @VAR_ORG2_ID, @VAR_ORG9_ID, @VAR_Test_Type, @VAR_BATCHID
END

-- Release cursor
CLOSE Cursor_ORG9
DEALLOCATE Cursor_ORG9

