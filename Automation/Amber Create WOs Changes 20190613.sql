USE [DataPipe_PROD]
GO


SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

-- ======================================================================================================================
-- Author:		Randy Frain
-- Create date: 9/23/2019
-- Description:	Stored procedure to create WO's for BATCHES created on the Portal and process once DCP completes the merging of BATCHES.
-- ======================================================================================================================
alter PROCEDURE [dbo].[up_EXM_Portal_WO_Creation]

AS
BEGIN
	SET NOCOUNT ON;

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
		, BASE_BATCH_ID			VARCHAR(20)
		, BATCH_ID				VARCHAR(20)
		, TEST_TYPE				VARCHAR(20)
		, Product_Type			VARCHAR(10)
		, Product_No			VARCHAR(10)
		, Service_Start_Date	DATETIME
		, Service_End_Date		DATETIME
		, SOURCE_TYPE			VARCHAR(20)
		, SOURCE_DETAIL			VARCHAR(100)
		, EMP_TESTS				INT
		, CT_TESTS				INT
		, Pricing				INT
		, Batch_Merged			INT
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

	IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
				WHERE O.xtype IN ('U')  
					AND O.id = object_id(N'tempdb..#TBL_TYSON_ORG_ID_TO_USE'))
	DROP TABLE #TBL_TYSON_ORG_ID_TO_USE;

	CREATE TABLE #TBL_TYSON_ORG_ID_TO_USE
	(
		ORG2_ID			VARCHAR(12)
		, ORG9_ID		VARCHAR(12)
		, ORG_ID_TO_USE	VARCHAR(12)
	)

	DECLARE @PARM_START	DATETIME
	DECLARE @PARM_STOP	DATETIME
	DECLARE @VAR_ORG2_ID		VARCHAR(12)
	DECLARE @VAR_ORG9_ID		VARCHAR(12)
	DECLARE @VAR_WOC_ORG9_ID	VARCHAR(12)
	DECLARE @VAR_Product_Type	VARCHAR(10)
	DECLARE @VAR_Product_No		VARCHAR(10)
	DECLARE @VAR_Test_Type		VARCHAR(10)
	DECLARE @VAR_EMP_CT			INT
	DECLARE @VAR_CT				INT
	DECLARE @VAR_WO_No			VARCHAR(20)
	DECLARE @VAR_ServiceStart	DATETIME
	DECLARE @VAR_ServiceEnd		DATETIME
	DECLARE @VAR_ServiceType	VARCHAR(20)
	DECLARE @VAR_RegionNo		VARCHAR(20)
	DECLARE @VAR_BASE_BATCHID	VARCHAR(20)
	DECLARE @VAR_MERGE_BATCHID	VARCHAR(20)
	DECLARE @VAR_Batch_Merged	INT
	DECLARE @VAR_CurrentUser	VARCHAR(20)
	DECLARE @VAR_PROOFER		VARCHAR(20)
	DECLARE @VAR_QUEST_CT		INT

	SET @PARM_START		= DATEADD(WEEK, -1, DATEADD(DAY, 1 - DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))), CONVERT(DATETIME, CONVERT(DATE, GETDATE()))))
	SET @PARM_STOP		= DATEADD(WEEK, -1, DATEADD(DAY, 7 - DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))), CONVERT(DATETIME, CONVERT(DATE, GETDATE()))))
	SET @VAR_CurrentUser = 'SVCDATA.CREATEWO'
	SET @VAR_PROOFER	= 'INGRID.SINCLAIR'

	--========================================================================================================================================
	-- Create table showing BATCHS with out WO's
	-- Current code from the "Batch With No Work Order Associated" report
	--========================================================================================================================================
	INSERT INTO #TBL_BATCHID
			SELECT	COMPANY_NO AS ORG2_ID
					, BATCH_ID
					, Source_Type
					, Source_Detail
			FROM dbo.BATCH
			WHERE WO_No IS NULL
				AND CONVERT(DATETIME, CONVERT(DATE, Date_Created)) > CONVERT(DATETIME, EOMONTH(DATEADD(MONTH, -2, GETDATE())))
				AND CONVERT(DATETIME, CONVERT(DATE, Date_Created)) <= @PARM_STOP --@PARM_START
				AND (( Company_No NOT IN ('100000', '100001', '102457', '110802', '110390', '111884', '111307', '100010')
						AND (Source_Detail LIKE 'XMPORTAL%' OR Source_Detail LIKE 'LHI Feed%'))	
					OR -- BNSF & CSX 
					(Company_No IN ('102457', '110390')
						AND Source_Detail LIKE 'LHI Feed%'))

	--	SELECT * FROM #TBL_BATCHID where batch_id = '4673956'

	INSERT INTO #TBL_CREATE_WOS 
		SELECT	F.ORG2_ID
				, O2.ORG_NAME AS ORG2_NAME
				, F.ORG9_ID
				, O9.ORG_NAME AS ORG9_NAME
				, NULL AS ORG_ID_TO_USE
				, NULL AS ORG_NAME_TO_USE
				, NULL AS BASE_BATCH_ID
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
				, F.EMP_TESTS
				, F.CT_TESTS
				, 0 AS Pricing
				, 0 AS Batch_Merged
		FROM
		(
			SELECT	X.ORG2_ID, ORG9_ID, 'HEARING' AS TEST_TYPE, X.BATCH_ID, B.SOURCE_TYPE, B.SOURCE_DETAIL, COUNT(DISTINCT X.EMPLOYEE_ID) AS EMP_TESTS, COUNT(X.EMPLOYEE_ID) AS CT_TESTS
			FROM #TBL_BATCHID B
				INNER JOIN dbo.HEARING X ON X.BATCH_ID = B.BATCH_ID
			GROUP BY X.ORG2_ID, ORG9_ID, X.BATCH_ID, B.SOURCE_TYPE, SOURCE_DETAIL
					
			UNION ALL
			SELECT	X.ORG2_ID, ORG9_ID, 'RESPFIT' AS TEST_TYPE, X.BATCH_ID, B.SOURCE_TYPE, SOURCE_DETAIL, COUNT(DISTINCT X.EMPLOYEE_ID) AS EMP_TESTS, COUNT(X.EMPLOYEE_ID) AS CT_TESTS
			FROM #TBL_BATCHID B 
				INNER JOIN dbo.RESPFIT X ON X.BATCH_ID = B.BATCH_ID
			GROUP BY X.ORG2_ID, ORG9_ID, X.BATCH_ID, B.SOURCE_TYPE, SOURCE_DETAIL
		) F
				INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = F.ORG2_ID
				LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = F.ORG9_ID

	--========================================================================================================================================
	-- Query for the ORG_ID_TO_USE values
	--========================================================================================================================================
	INSERT INTO #TBL_TYSON_ORG_ID_TO_USE (ORG2_ID, ORG9_ID, ORG_ID_TO_USE)
		VALUES ('103984', '249308', '248640')
				, ('103984', '259037', '248594')
				, ('103984', '248820', '248829')
				, ('103984', '248825', '248829')
				, ('103984', '248827', '248829')
				, ('103984', '248823', '248829')
				, ('103984', '248830', '248829')
				, ('103984', '248432', '248434')
				, ('103984', '248430', '248434')
				, ('103984', '248433', '248434')
				, ('103984', '248435', '248434')
				, ('103984', '248489', '248493')
				, ('103984', '248863', '248869')
				, ('103984', '248683', '248686')
				, ('103984', '248685', '248686')
				, ('103984', '248410', '248413')
				, ('103984', '248412', '248413')
				, ('103984', '248414', '248418')
				, ('103984', '248416', '248418')
				, ('103984', '248417', '248418')
				, ('103984', '248543', '248544')
				, ('103984', '248541', '248544')
				, ('103984', '275807', '248544')
				, ('103984', '248545', '248544')
				, ('103984', '248678', '248682')
				, ('103984', '248680', '248682')
				, ('103984', '248681', '248682')
				, ('103984', '248697', '248702')
				, ('103984', '248699', '248702')
				, ('103984', '248701', '248702')
				, ('103984', '248656', '248659')
				, ('103984', '248658', '248659')
				, ('103984', '248704', '248706')
				, ('103984', '248483', '248486')
				, ('103984', '248485', '248486')
				, ('103984', '248665', '248660')
				, ('103984', '248757', '248792')
				, ('103984', '248790', '248792')
				, ('103984', '248791', '248792')
				, ('103984', '248795', '248792')
				, ('103984', '248929', '248937')
				, ('103984', '251981', '248937')
				, ('103984', '248925', '248937')
				, ('103984', '248933', '248937')
				, ('103984', '248935', '248937')
				, ('103984', '248573', '248579')
				, ('103984', '248459', '248579')
				, ('103984', '248460', '248579')
				, ('103984', '249006', '249010')
				, ('103984', '249011', '249010')
				, ('103984', '248592', '248669')
				, ('103984', '248666', '248669')
				, ('103984', '248668', '248669')
				, ('103984', '248670', '248669')
				, ('103984', '248833', '248835')
				, ('103984', '248826', '248835')
				, ('103984', '248834', '248835')
				, ('103984', '248832', '248835')
				, ('103984', '248836', '248835')
				, ('103984', '248671', '248677')
				, ('103984', '248674', '248677')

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
			-- 151878	   102457\220527\151878	BNSF CORP102457\BNSF RED RIVER DIVISION220527\								BNSF FORT WORTH - TX151878
			-- 242338	   112267\242338		SALT RIVER PROJECT112267\													SALT RIVER-ALL LOCATIONS242338
			-- 249245	   102241\211990\249245	KAWASAKI HEAVY INDUSTRIES102241\KAWASAKI MOTORS MANUFACTURING211990\		KAWASAKI-LINCOLN NE249245
		WHERE ORG_ID IN ('151878', '242338', '249245')

	--SELECT * FROM #TBL_ORG_ID_TO_USE

	-- Update ORG_ID_TO_USE and ORG_NAME_TO_USE to be used as the Customer for the WO (With the exception of 103984-Tyson)
	UPDATE WO
	SET WO.ORG_ID_TO_USE = COALESCE(O.ORG9_ID, WO.ORG9_ID, WO.ORG2_ID)
		, WO.ORG_NAME_TO_USE = COALESCE(O.ORG9_NAME, WO.ORG9_NAME, WO.ORG2_NAME)
	FROM #TBL_CREATE_WOS WO
		LEFT OUTER JOIN #TBL_ORG_ID_TO_USE O ON O.ORG2_ID = WO.ORG2_ID
	WHERE WO.ORG2_ID NOT IN ('103984', '100500')

	--Update ORG_ID_TO_USE and ORG_NAME_TO_USE to be used as the Customer for WO's for 100500-UP
	UPDATE #TBL_CREATE_WOS
	SET ORG_ID_TO_USE = CASE WHEN SOURCE_TYPE = '3RD_PARTY' AND SOURCE_DETAIL = 'LHI Feed'  THEN '158880'
							WHEN SOURCE_TYPE = 'CLIENT' AND SOURCE_DETAIL LIKE 'XMPORTAL%' THEN '158787' END
		, ORG_NAME_TO_USE =  CASE WHEN SOURCE_TYPE = '3RD_PARTY' AND SOURCE_DETAIL = 'LHI Feed'  THEN 'UPRR-OMAHA NE - LHI'
								WHEN SOURCE_TYPE = 'CLIENT' AND SOURCE_DETAIL LIKE 'XMPORTAL%' THEN 'UPRR-OMAHA NE - OHN TESTING' END
	WHERE ORG2_ID = '100500'

	--Update ORG_ID_TO_USE and ORG_NAME_TO_USE to be used as the Customer for WO's for Tyson (Tyson is SPECIAL)
	UPDATE WO
	SET WO.ORG_ID_TO_USE = COALESCE(O.ORG_ID, WO.ORG9_ID)
		, WO.ORG_NAME_TO_USE = COALESCE(O.ORG_NAME, WO.ORG9_NAME)
	FROM #TBL_CREATE_WOS WO
		LEFT OUTER JOIN #TBL_TYSON_ORG_ID_TO_USE T
				INNER JOIN dbo.EXM_ORGINFO O ON O.ORG_ID = T.ORG_ID_TO_USE
			ON T.ORG2_ID = WO.ORG2_ID
			AND T.ORG9_ID = WO.ORG9_ID
	WHERE WO.ORG2_ID = '103984'

	--	SELECT * FROM #TBL_CREATE_WOS where batch_id = '4673956'
	--========================================================================================================================================

	--========================================================================================================================================
	-- Update table to determine which Customers have a Pricing contract for TEST 5033 (Hearing) or Panel 00201 (RespFit)
	UPDATE #TBL_CREATE_WOS
	SET Pricing = COALESCE((SELECT 1 FROM dbo.uf_EXM_Customer_Item_Pricing(ORG2_ID, Product_Type, Product_No, CT_TESTS)), 0) 

	--	SELECT * FROM #TBL_CREATE_WOS order by ORG_NAME_TO_USE

	--========================================================================================================================================
	-- Update BASE_BATCH_ID
	UPDATE WO
	SET BASE_BATCH_ID = X.MIN_BATCH_ID
	FROM #TBL_CREATE_WOS WO
		INNER JOIN
			(
				SELECT	ORG2_ID
						, ORG_ID_TO_USE
						, TEST_TYPE
						, MIN(CONVERT(INT, BATCH_ID)) AS MIN_BATCH_ID
				FROM #TBL_CREATE_WOS
				WHERE Pricing = 1 -- Only get the Customers that have the Pricing in their Contract
				GROUP BY ORG2_ID
						, ORG_ID_TO_USE
						, TEST_TYPE
			) X ON X.ORG_ID_TO_USE = WO.ORG_ID_TO_USE

		--SELECT * FROM #TBL_CREATE_WOS 

	--========================================================================================================================================
	-- Start Merging Batches
	--========================================================================================================================================
	DECLARE Cursor_BATCHMERGE cursor FOR
		SELECT	DISTINCT BASE_BATCH_ID
				, BATCH_ID
		FROM #TBL_CREATE_WOS
		WHERE BASE_BATCH_ID <> BATCH_ID
			AND Pricing = 1 
		ORDER BY BASE_BATCH_ID

		OPEN Cursor_BATCHMERGE
		FETCH NEXT
		FROM Cursor_BATCHMERGE
		INTO @VAR_BASE_BATCHID, @VAR_MERGE_BATCHID

		-- Loop until no more records fetched
		WHILE (@@FETCH_STATUS = 0)
		BEGIN

			--PRINT  @VAR_BASE_BATCHID + ', ' + @VAR_MERGE_BATCHID
			EXEC dbo.up_EXM_Portal_BatchMerge @VAR_BASE_BATCHID, @VAR_MERGE_BATCHID
			
			UPDATE #TBL_CREATE_WOS
			SET Batch_Merged = 1
			WHERE BASE_BATCH_ID = @VAR_BASE_BATCHID

			-- fetch next record
			FETCH NEXT
			FROM Cursor_BATCHMERGE
			INTO @VAR_BASE_BATCHID, @VAR_MERGE_BATCHID
		END

	-- Release cursor
	CLOSE Cursor_BATCHMERGE
	DEALLOCATE Cursor_BATCHMERGE

	--========================================================================================================================================
	-- Start WO Processing
	--========================================================================================================================================
	DECLARE Cursor_ORG9 cursor FOR
		SELECT	DISTINCT ORG2_ID
				, ORG_ID_TO_USE
				, TEST_TYPE
				, BASE_BATCH_ID
				, Batch_Merged
		FROM #TBL_CREATE_WOS
		WHERE Pricing = 1 -- Only get the Customers that have the Pricing in their Contract
		ORDER BY ORG_ID_TO_USE

		OPEN Cursor_ORG9
		FETCH NEXT
		FROM Cursor_ORG9
		INTO @VAR_ORG2_ID, @VAR_ORG9_ID, @VAR_Test_Type, @VAR_BASE_BATCHID, @VAR_Batch_Merged

		-- Loop until no more records fetched
		WHILE (@@FETCH_STATUS = 0)
		BEGIN
			--========================================================================================================================================
			-- Create new WO
			--========================================================================================================================================
			PRINT 'Create New WO for ' + @VAR_ORG9_ID

			SET @VAR_ServiceStart	= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
			SET @VAR_ServiceEnd		= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
			SET @VAR_ServiceType	= 'DATASVCS'

			-- Get the Region Number based on the Customer
			SET @VAR_RegionNo = (	SELECT TOP 1 RR.region_no
									FROM EXM_NAVISION.dbo.Examinetics$region_rule RR
										INNER JOIN EXM_NAVISION.dbo.Examinetics$region_mgmt RM ON RM.region_no = RR.region_no
									WHERE RR.type = 'CUSTOMER'
										AND RR.target = @VAR_ORG2_ID
										AND COALESCE(NULLIF(RM.date_start, '17530101'), '99991231') <= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
										AND COALESCE(NULLIF(RM.date_stop, '17530101'), '99991231') > CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
									ORDER BY RM.priority 
											, RM.date_start desc)

			IF @VAR_RegionNo IS NULL
			BEGIN
				-- Get the Region Number based on the Company
				SET @VAR_RegionNo = (	SELECT TOP 1 RR.region_no
										FROM EXM_NAVISION.dbo.Examinetics$region_rule RR
											INNER JOIN EXM_NAVISION.dbo.Examinetics$region_mgmt RM ON RM.region_no = RR.region_no
										WHERE RR.type = 'COMPANY'
											AND RR.target = @VAR_ORG2_ID
											AND COALESCE(NULLIF(RM.date_start, '17530101'), '99991231') <= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
											AND COALESCE(NULLIF(RM.date_stop, '17530101'), '99991231') > CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
										ORDER BY RM.priority 
												, RM.date_start desc)
			END
			
			IF @VAR_RegionNo IS NULL
			BEGIN
				-- Get the Region Number based on the ZIPCODE
				SET @VAR_RegionNo = (	SELECT TOP 1 RR.region_no
										FROM #TBL_CREATE_WOS T 
											INNER JOIN EXM_NAVISION.dbo.Examinetics$Customer C ON C.No_ = T.ORG9_ID COLLATE Latin1_General_100_CI_AS
											INNER JOIN EXM_NAVISION.dbo.Examinetics$region_rule RR 
													INNER JOIN EXM_NAVISION.dbo.Examinetics$region_mgmt RM ON RM.region_no = RR.region_no
												ON RR.target = C.[Post Code]
													AND RR.type = 'ZIPCODE'
													AND COALESCE(NULLIF(RM.date_start, '17530101'), '99991231') <= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
													AND COALESCE(NULLIF(RM.date_stop, '17530101'), '99991231') > CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
										WHERE T.ORG2_ID = @VAR_ORG2_ID
										ORDER BY RM.priority 
												, RM.date_start desc)
			END

			IF @VAR_RegionNo IS NULL
			BEGIN
				-- Get the Region Number based on the STATE
				SET @VAR_RegionNo = (	SELECT TOP 1 RR.region_no
										FROM #TBL_CREATE_WOS T 
											INNER JOIN EXM_NAVISION.dbo.Examinetics$Customer C ON C.No_ = T.ORG9_ID COLLATE Latin1_General_100_CI_AS
											INNER JOIN EXM_NAVISION.dbo.Examinetics$region_rule RR 
													INNER JOIN EXM_NAVISION.dbo.Examinetics$region_mgmt RM ON RM.region_no = RR.region_no
												ON RR.target = C.County
													AND RR.type = 'STATE'
													AND COALESCE(NULLIF(RM.date_start, '17530101'), '99991231') <= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
													AND COALESCE(NULLIF(RM.date_stop, '17530101'), '99991231') > CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
										WHERE T.ORG2_ID = @VAR_ORG2_ID
										ORDER BY RM.priority 
												, RM.date_start desc)
			END

			IF @VAR_RegionNo IS NULL
			BEGIN
				SET @VAR_RegionNo = ''
			END

			-- dbo.[Examinetics$Work Order Header]
			PRINT 'Create WO in [Examinetics$Work Order Header] ' + CONVERT(VARCHAR(27), GETDATE()) 
			-- Parameters Customer No, Account Administrator, Service Start Date, Service End Date, Service Type, Region No
			EXEC dbo.up_EXM_WorkorderInsert @VAR_ORG9_ID, @VAR_CurrentUser, @VAR_ServiceStart, @VAR_ServiceEnd, @VAR_ServiceType, @VAR_RegionNo, @WO_No = @VAR_WO_No OUTPUT
			
			--SELECT @VAR_ORG9_ID, @VAR_CurrentUser, @VAR_ServiceStart, @VAR_ServiceEnd, @VAR_ServiceType, @VAR_RegionNo
			--SELECT * FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WHERE No_ = @VAR_WO_No

			--========================================================================================================================================
			-- dbo.[Examinetics$Work Order Customers]
			--========================================================================================================================================
			Print 'Create entry in [Examinetics$Work Order Customers] ' + CONVERT(VARCHAR(27), GETDATE()) 
			IF @VAR_ORG2_ID IN ('100692', '111016') -- Ameren and Duke
			BEGIN
				DECLARE Cursor_WOC cursor FOR
					SELECT	DISTINCT ORG9_ID
					FROM #TBL_CREATE_WOS
					WHERE ORG2_ID = @VAR_ORG2_ID
					ORDER BY ORG9_ID

					OPEN Cursor_WOC
					FETCH NEXT
					FROM Cursor_WOC
					INTO @VAR_WOC_ORG9_ID

					-- Loop until no more records fetched
					WHILE (@@FETCH_STATUS = 0)
					BEGIN
						EXEC dbo.up_EXM_WorkorkorderCustomerInsert @VAR_WO_No, @VAR_WOC_ORG9_ID 
			
						-- fetch next record
						FETCH NEXT
						FROM Cursor_WOC
						INTO @VAR_WOC_ORG9_ID
					END

				-- Release cursor
				CLOSE Cursor_WOC
				DEALLOCATE Cursor_WOC
			END
			ELSE
			BEGIN
				EXEC dbo.up_EXM_WorkorkorderCustomerInsert @VAR_WO_No, @VAR_ORG9_ID 
			END			

			--SELECT @VAR_WO_No, @VAR_ORG9_ID 
			--SELECT * FROM EXM_NAVISION.dbo.[Examinetics$Work Order Customers] WHERE [Work Order No_] = @VAR_WO_No
			
			--========================================================================================================================================
			-- dbo.[Examinetics$Work Order Line]
			--========================================================================================================================================
			SELECT	@VAR_Test_Type		= TEST_TYPE
					, @VAR_Product_Type	= Product_Type
					, @VAR_Product_No	= PRODUCT_No
					, @VAR_EMP_CT		= SUM(EMP_TESTS)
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
			IF @VAR_Test_Type = 'HEARING' AND @VAR_ORG2_ID IN ('102457', '110390', '100500', '110390')
			BEGIN
				UPDATE EXM_NAVISION.dbo.[Examinetics$Work Order Line]
				SET invoice_ready = 0
				WHERE [Work Order No_] = @VAR_WO_No
					AND Type = @VAR_Product_Type
					AND No_ = @VAR_Product_No
					AND [Line No_] = 10000
			END
			ELSE
			IF @VAR_ORG2_ID NOT IN ('102457', '110390', '100500', '110390')
			BEGIN
				UPDATE EXM_NAVISION.dbo.[Examinetics$Work Order Line]
				SET [No_ Completed] = @VAR_CT
				WHERE [Work Order No_] = @VAR_WO_No
					AND Type = @VAR_Product_Type
					AND No_ = @VAR_Product_No
					AND [Line No_] = 10000
			END

			--SELECT @VAR_WO_No, @VAR_ORG9_ID, @VAR_Product_Type, @VAR_Product_No, @VAR_CT
			--SELECT * FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] WHERE [Work Order No_] = @VAR_WO_No

			--========================================================================================================================================
			-- Update Event_ID in the dbo.EXM_QCRulesLastRun table
			UPDATE dbo.EXM_QCRulesLastRun
			SET Event_ID = @VAR_WO_No
			WHERE Batch_ID = @VAR_BASE_BATCHID
	
			PRINT @VAR_WO_No
			--========================================================================================================================================
			-- Update BATCH table with the WO and test counts
			--========================================================================================================================================
			Print 'UPDATE BATCH Counts: ' + CONVERT(VARCHAR(27), GETDATE()) 
			IF @VAR_Test_Type = 'HEARING'
			BEGIN
				IF @VAR_Batch_Merged <> 1
				BEGIN
					UPDATE dbo.BATCH
					SET MOD_USR_NAME				= @VAR_CurrentUser
						, MOD_DATE_TIME				= GETDATE()
						, WO_No						= @VAR_WO_No
						, Date_Received_DCP			= COALESCE(Date_Received_DCP, CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
						, Hearing_Total_Participants = @VAR_EMP_CT
						, Hearing_Tests_Expected	=  @VAR_CT
						, Hearing_Tests_Imported	=  @VAR_CT
						, Hearing_Date_Imported		=  CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
						, Hearing_Name_Importer		=  'AutoUnitAudioImport'
						, Hearing_Date_QC_Completed =  CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
						, Hearing_Tests_Proofed		=  @VAR_CT
						, Hearing_Date_Proofed		=  CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
						, Hearing_Name_Proofer		=  @VAR_PROOFER
					WHERE BATCH_ID = @VAR_BASE_BATCHID
				END
				ELSE
				BEGIN
					UPDATE dbo.BATCH
					SET MOD_USR_NAME				= @VAR_CurrentUser
						, MOD_DATE_TIME				= GETDATE()
						, WO_No						= @VAR_WO_No
					WHERE BATCH_ID = @VAR_BASE_BATCHID
				END

				SET @VAR_QUEST_CT = (SELECT	COUNT(*) FROM dbo.QUESTIONNAIRE	WHERE BATCH_ID = @VAR_BASE_BATCHID GROUP BY BATCH_ID)
				IF @VAR_QUEST_CT IS NOT NULL
				BEGIN
					IF @VAR_Batch_Merged <> 1
					BEGIN
						UPDATE dbo.BATCH
						SET Questionnaire_Tests_Expected	= @VAR_QUEST_CT
							, Questionnaire_Tests_Imported	= @VAR_QUEST_CT
							, Questionnaire_Date_Imported	= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
							, Questionnaire_Name_Importer	= 'AutoUnitAudioImport'
							, Questionnaire_Date_QC_Completed = CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
						WHERE BATCH_ID = @VAR_BASE_BATCHID
					END
					ELSE
					BEGIN
						UPDATE dbo.BATCH
						SET MOD_USR_NAME				= @VAR_CurrentUser
							, MOD_DATE_TIME				= GETDATE()
							, WO_No						= @VAR_WO_No
						WHERE BATCH_ID = @VAR_BASE_BATCHID
					END
				END

				-- Insert any employees into the dbo.EXM_QCRulesLastRun that don't have a HEARING entry
				INSERT INTO dbo.EXM_QCRulesLastRun (Employee_ID, Event_ID, Table_Ref, Batch_ID, Rules_Date, Errors)
					SELECT DISTINCT H.EMPLOYEE_ID	AS Employee_ID
							, @VAR_WO_No			AS Event_ID
							, 'Hearing'				AS Table_Ref
							, @VAR_BASE_BATCHID		AS Batch_ID
							, GETDATE()				AS Rules_Date
							, 0						AS Errors
					FROM dbo.HEARING H
						INNER JOIN dbo.EXM_Hearing EX ON EX.EMPLOYEE_ID = H.EMPLOYEE_ID
													AND	EX.TEST_DATE = H.TEST_DATE
													AND EX.TEST_TIME = H.TEST_TIME
						LEFT OUTER JOIN dbo.EXM_QCRulesLastRun RR ON RR.Employee_ID = H.EMPLOYEE_ID
																AND RR.Event_ID = @VAR_WO_No
																AND RR.Batch_ID = H.BATCH_ID
																AND RR.Table_Ref = 'Hearing'
					WHERE H.BATCH_ID = @VAR_BASE_BATCHID
						AND RR.Employee_ID IS NULL

				-- Insert any employees into the dbo.EXM_QCRulesLastRun that don't have a QUESTIONNAIRE entry
				INSERT INTO dbo.EXM_QCRulesLastRun (Employee_ID, Event_ID, Table_Ref, Batch_ID, Rules_Date, Errors)
					SELECT DISTINCT H.EMPLOYEE_ID	AS Employee_ID
							, @VAR_WO_No			AS Event_ID
							, 'Questionnaire'		AS Table_Ref
							, @VAR_BASE_BATCHID		AS Batch_ID
							, GETDATE()				AS Rules_Date
							, 0						AS Errors
					FROM dbo.HEARING H
						INNER JOIN dbo.EXM_Hearing EX ON EX.EMPLOYEE_ID = H.EMPLOYEE_ID
													AND	EX.TEST_DATE = H.TEST_DATE
													AND EX.TEST_TIME = H.TEST_TIME
						LEFT OUTER JOIN dbo.EXM_QCRulesLastRun RR ON RR.Employee_ID = H.EMPLOYEE_ID
																AND RR.Event_ID = @VAR_WO_No
																AND RR.Batch_ID = H.BATCH_ID
																AND RR.Table_Ref = 'Questionnaire'
					WHERE H.BATCH_ID = @VAR_BASE_BATCHID
						AND RR.Employee_ID IS NULL
			
				--========================================================================================================================================
				-- Adds Workflow entries.  Hearing entities sent to RTE-AUDIO-REVIEW, Questionnaire entires set to Completed
				EXEC dbo.up_EXM_Portal_Batch_WorkFlow @VAR_BASE_BATCHID
				--========================================================================================================================================			
			END
			ELSE
			IF @VAR_Test_Type = 'RESPFIT'
			BEGIN
				IF @VAR_Batch_Merged <> 1
				BEGIN
					UPDATE dbo.BATCH
					SET MOD_USR_NAME				= @VAR_CurrentUser
						, MOD_DATE_TIME				= GETDATE()
						, WO_No						= @VAR_WO_No
						, Date_Received_DCP			= COALESCE(Date_Received_DCP, CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
						, RespFit_Tests_Expected	= @VAR_CT
						, RespFit_Tests_Imported	= @VAR_CT
						, RespFit_Date_Imported		= COALESCE(RespFit_Date_Imported, GETDATE())
						, RespFit_Name_Importer		= 'AutoUnitRFitImport'
						, RespFit_Date_QC_Completed = CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
					WHERE BATCH_ID = @VAR_BASE_BATCHID
				END
				ELSE
				BEGIN
					UPDATE dbo.BATCH
					SET MOD_USR_NAME				= @VAR_CurrentUser
						, MOD_DATE_TIME				= GETDATE()
						, WO_No						= @VAR_WO_No
					WHERE BATCH_ID = @VAR_BASE_BATCHID
				END

				-- Insert any employees into the dbo.EXM_QCRulesLastRun that don't have a RESPFIT entry
				INSERT INTO dbo.EXM_QCRulesLastRun (Employee_ID, Event_ID, Table_Ref, Batch_ID, Rules_Date, Errors)
					SELECT DISTINCT R.EMPLOYEE_ID	AS Employee_ID
							, @VAR_WO_No			AS Event_ID
							, 'Respfit'				AS Table_Ref
							, @VAR_BASE_BATCHID		AS Batch_ID
							, GETDATE()				AS Rules_Date
							, 0						AS Errors
					FROM dbo.RESPFIT R
						LEFT OUTER JOIN dbo.EXM_QCRulesLastRun RR ON RR.Employee_ID = R.EMPLOYEE_ID
																AND RR.Event_ID = @VAR_WO_No
																AND RR.Batch_ID = R.BATCH_ID
																AND RR.Table_Ref = 'Respfit'
					WHERE R.BATCH_ID = @VAR_BASE_BATCHID
						AND RR.Employee_ID IS NULL
			END

		-- fetch next record
		FETCH NEXT
		FROM Cursor_ORG9
		INTO @VAR_ORG2_ID, @VAR_ORG9_ID, @VAR_Test_Type, @VAR_BASE_BATCHID, @VAR_Batch_Merged
	END

	-- Release cursor
	CLOSE Cursor_ORG9
	DEALLOCATE Cursor_ORG9
END

GO


