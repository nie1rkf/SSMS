USE [DataPipe_PROD]
GO

/****** Object:  StoredProcedure [dbo].[up_EXM_Portal_WO_Creation]    Script Date: 2/11/2022 8:12:47 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO








-- ======================================================================================================================
-- Author:		Randy Frain
-- Create date: 2/14/2022
-- Description:	Stored procedure to create WO's for BATCHES created on the Portal for clients monthly billing.
--				With the exception of BNSF & UP (weekly) and International Paper (quarterly)
-- ======================================================================================================================
CREATE PROCEDURE [dbo].[up_EXM_Portal_WO_Creation_Monthly_Billing]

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
		, Batch_Delete			INT
		, IsWOExists			VARCHAR(20)
		, TerminateThisMonth	INT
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
					AND O.id = object_id(N'tempdb..#TBL_QTR_BILLING'))
	DROP TABLE #TBL_QTR_BILLING;

	CREATE TABLE #TBL_QTR_BILLING
	(
		ORG2_ID			VARCHAR(12)
	)

	IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
				WHERE O.xtype IN ('U')  
					AND O.id = object_id(N'tempdb..#TBL_EMAIL'))
	DROP TABLE #TBL_EMAIL;

	CREATE TABLE #TBL_EMAIL
	(
		WO_No		VARCHAR(20)
		, ORG9_ID	VARCHAR(12)
		, ORG9_NAME	VARCHAR(50)
		, COMMENTS	VARCHAR(250)
	)

	DECLARE @PARM_START			DATETIME
	DECLARE @PARM_STOP			DATETIME
	DECLARE @PARM_SOM			DATETIME
	DECLARE @PARM_EOM			DATETIME
	DECLARE @PARM_PREV_SOM		DATETIME
	DECLARE @PARM_PREV_EOM		DATETIME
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
	DECLARE @VAR_BATCHID_DELETE VARCHAR(20)
	DECLARE @VAR_BASE_BATCHID	VARCHAR(20)
	DECLARE @VAR_MERGE_BATCHID	VARCHAR(20)
	DECLARE @VAR_Batch_Merged	INT
	DECLARE @VAR_CurrentUser	VARCHAR(20)
	DECLARE @VAR_Proofer		VARCHAR(20)
	DECLARE @VAR_Reviewer		VARCHAR(20)
	DECLARE @VAR_QUEST_CT		INT
	DECLARE @VAR_XMPortal		INT
	DECLARE @VAR_IsWOExists		VARCHAR(20)
	DECLARE @VAR_TerminateThisMonth	INT

	SET @PARM_START		= DATEADD(WEEK, -1, DATEADD(DAY, 1 - DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))), CONVERT(DATETIME, CONVERT(DATE, GETDATE()))))
	SET @PARM_STOP		= DATEADD(WEEK, -1, DATEADD(DAY, 7 - DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))), CONVERT(DATETIME, CONVERT(DATE, GETDATE()))))
	SET @VAR_CurrentUser = 'SVCDATA.CREATEWO'
	SET @VAR_Proofer	= 'INGRID.SINCLAIR'
	SET @VAR_Reviewer	= 'SQLPortalWO-Complete'
	SET @VAR_ServiceType	= 'DATASVCS'

	--=================================================================================
	-- Get Previous Month and Current Month start and end date
	--=================================================================================
	SET @PARM_SOM		= DATEADD(MONTH, DATEDIFF(MONTH, 0, @PARM_STOP), 0)
	SET @PARM_EOM		= CONVERT(DATETIME, EOMONTH(@PARM_STOP, 0))
	SET @PARM_PREV_SOM	= DATEADD(MONTH, DATEDIFF(MONTH, 0, @PARM_STOP) - 1, 0)
	SET @PARM_PREV_EOM	= CONVERT(DATETIME, EOMONTH(@PARM_STOP, -1))

	--========================================================================================================================================
	-- Create table showing BATCHS with out WO's
	-- Current code from the "Batch With No Work Order Associated" report
	--========================================================================================================================================
	-- Quarterly Billing Candidates
	INSERT INTO #TBL_QTR_BILLING
		VALUES('110543')	-- International Paper

	INSERT INTO #TBL_BATCHID
		SELECT	COMPANY_NO AS ORG2_ID
				, BATCH_ID
				, Source_Type
				, Source_Detail
		FROM dbo.BATCH
		WHERE WO_No IS NULL
			AND CONVERT(DATETIME, CONVERT(DATE, Date_Created)) > CONVERT(DATETIME, EOMONTH(DATEADD(MONTH, -2, GETDATE())))
			AND CONVERT(DATETIME, CONVERT(DATE, Date_Created)) <= @PARM_STOP --@PARM_START
			AND (( Company_No NOT IN ('100000', '100001'/*, 102457, '110802',*/, '111884', '110390', '111307', '100010')
					AND (Source_Detail LIKE 'XMPORTAL%' OR Source_Detail LIKE 'LHI Feed%'))	
				OR (Company_No = '110390'	AND Source_Detail LIKE 'LHI Feed%')) -- CSX 
			-- Temporary do not include Quarterly Billing Clients
			AND Company_No NOT IN (SELECT ORG2_ID FROM #TBL_QTR_BILLING)

	--	SELECT * FROM #TBL_BATCHID where batch_id = '4668922'

	INSERT INTO #TBL_CREATE_WOS 
		SELECT	B.ORG2_ID
				, O2.ORG_NAME AS ORG2_NAME
				, F.ORG9_ID
				, F.ORG9_NAME
				, NULL AS ORG_ID_TO_USE
				, NULL AS ORG_NAME_TO_USE
				, NULL AS BASE_BATCH_ID
				, B.BATCH_ID
				, F.TEST_TYPE
				, CASE	WHEN F.TEST_TYPE = 'HEARING' THEN 'TEST'
						WHEN F.TEST_TYPE = 'RESPFIT' THEN 'PANEL' END AS Product_Type
				, CASE	WHEN F.TEST_TYPE = 'HEARING' THEN '5033'
						WHEN F.TEST_TYPE = 'RESPFIT' THEN '00201' END AS Product_No
				, @PARM_SOM AS Service_Start_Date
				, @PARM_EOM AS Service_End_Date
				, B.SOURCE_TYPE
				, B.SOURCE_DETAIL
				, COALESCE(F.EMP_TESTS, 0) AS EMP_TESTS
				, COALESCE(F.CT_TESTS, 0) AS CT_TESTS
				, 0 AS Pricing
				, 0 AS Batch_Merged
				, CASE WHEN COALESCE(F.EMP_TESTS, 0) = 0 THEN 1 ELSE 0 END AS Batch_Delete 
				, NULL AS IsWOExists
				, 0 AS TerminateThisMonth
		FROM #TBL_BATCHID B
			INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = B.ORG2_ID
			LEFT OUTER JOIN
				(
					SELECT	X.ORG2_ID, X.ORG9_ID, O9.ORG_NAME AS ORG9_NAME, 'HEARING' AS TEST_TYPE, X.BATCH_ID, COUNT(DISTINCT X.EMPLOYEE_ID) AS EMP_TESTS, COUNT(X.EMPLOYEE_ID) AS CT_TESTS
					FROM dbo.HEARING X
						LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = X.ORG9_ID
					GROUP BY X.ORG2_ID, X.ORG9_ID, O9.ORG_NAME, X.BATCH_ID
					
					UNION ALL
					SELECT	X.ORG2_ID, X.ORG9_ID, O9.ORG_NAME AS ORG9_NAME, 'RESPFIT' AS TEST_TYPE, X.BATCH_ID, COUNT(DISTINCT X.EMPLOYEE_ID) AS EMP_TESTS, COUNT(X.EMPLOYEE_ID) AS CT_TESTS
					FROM dbo.RESPFIT X
						LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = X.ORG9_ID
					--WHERE O9.ORG_ID <> '239097' -- Omit Finishing Trades Institute Dist. Cancel 16 - Las Vegas NV
					GROUP BY X.ORG2_ID, X.ORG9_ID, O9.ORG_NAME, X.BATCH_ID
				) F ON F.BATCH_ID = B.BATCH_ID

	--========================================================================================================================================
	-- Start Batche Delete
	--========================================================================================================================================
	DECLARE Cursor_BATCHDELETE cursor FOR
		SELECT	DISTINCT BATCH_ID
		FROM #TBL_CREATE_WOS
		WHERE Batch_Delete = 1 
		ORDER BY BATCH_ID

		OPEN Cursor_BATCHDELETE
		FETCH NEXT
		FROM Cursor_BATCHDELETE
		INTO @VAR_BATCHID_DELETE

		-- Loop until no more records fetched
		WHILE (@@FETCH_STATUS = 0)
		BEGIN
			PRINT  @VAR_BATCHID_DELETE
			
			DELETE FROM dbo.EXMFLW_EntityQueues WHERE EntityID in (SELECT ID FROM dbo.EXMFLW_Entities WHERE BATCH_ID = @VAR_BATCHID_DELETE)
			DELETE FROM dbo.EXMFLW_EntityStateHistory WHERE EntityID in (SELECT ID FROM dbo.EXMFLW_Entities WHERE BATCH_ID = @VAR_BATCHID_DELETE)
			DELETE FROM dbo.EXMFLW_EntityOwnershipHistory WHERE EntityID in (SELECT ID FROM dbo.EXMFLW_Entities WHERE BATCH_ID = @VAR_BATCHID_DELETE)
			DELETE FROM dbo.EXMFLW_EntityPriorityHistory WHERE EntityID in (SELECT ID FROM dbo.EXMFLW_Entities WHERE BATCH_ID = @VAR_BATCHID_DELETE)
			DELETE FROM dbo.BATCH WHERE BATCH_ID = @VAR_BATCHID_DELETE

			-- fetch next record
			FETCH NEXT
			FROM Cursor_BATCHDELETE
			INTO @VAR_BATCHID_DELETE
		END

	-- Release cursor
	CLOSE Cursor_BATCHDELETE
	DEALLOCATE Cursor_BATCHDELETE

	--========================================================================================================================================
	-- Query for the ORG_ID_TO_USE values
	--========================================================================================================================================
	-- Duke Energy = 111016
	-- SWA		= 111225
	-- Ameren	= 100692
	-- Alliant Energy = 163424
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
					-- Duke Energy, SWA, Ameren
					WHERE ORG2_ID IN ('111016', '111225', '100692')
					GROUP BY ORG2_ID
				) B ON B.ORG_ID_TO_USE = A.ORG9_ID

		UNION ALL
		SELECT	COMPANY AS ORG2_ID
				, ORG_ID AS ORG9_ID
				, ORG_NAME AS ORG_NAME
		FROM dbo.EXM_ORGINFO
			-- 242338	112267\242338			SALT RIVER PROJECT112267\												SALT RIVER-ALL LOCATIONS242338
			-- 249245	102241\211990\249245	KAWASAKI HEAVY INDUSTRIES102241\KAWASAKI MOTORS MANUFACTURING211990\	KAWASAKI-LINCOLN NE249245
			-- 240988	111016\240988			DUKE ENERGY111016														DUKE-CORPORATE BILLING240988
			-- 280613	163424\280613			ALLIANT ENERGY CORP163424\	WISCONSIN DISTRIBUTION280613
			-- 280614	163424\280614			ALLIANT ENERGY CORP163424\	IOWA DISTRIBUTION280614			
			-- 280615	163424\280615			ALLIANT ENERGY CORP163424\	WISCONSIN GENERATION280615
			-- 280616	163424\280616			ALLIANT ENERGY CORP163424\	IOWA GENERATION280616	
		WHERE ORG_ID IN ('242338', '249245', '240988', '280613', '280614', '280615', '280616')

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
	SET ORG_ID_TO_USE = CASE WHEN SOURCE_TYPE = '3RD_PARTY' AND SOURCE_DETAIL = 'LHI Feed'  THEN '151878'
							WHEN SOURCE_TYPE = 'CLIENT' AND SOURCE_DETAIL LIKE 'XMPORTAL%' THEN '102457' END
		, ORG_NAME_TO_USE =  CASE WHEN SOURCE_TYPE = '3RD_PARTY' AND SOURCE_DETAIL = 'LHI Feed'  THEN 'BNSF FORT WORTH - TX'
								WHEN SOURCE_TYPE = 'CLIENT' AND SOURCE_DETAIL LIKE 'XMPORTAL%' THEN 'BNSF CORP' END
	WHERE ORG2_ID = '102457'

	-- 151878	102457\220527\151878	BNSF CORP102457\BNSF RED RIVER DIVISION220527\BNSF FORT WORTH - TX151878
	UPDATE #TBL_CREATE_WOS
	SET ORG_ID_TO_USE = CASE WHEN SOURCE_TYPE = '3RD_PARTY' AND SOURCE_DETAIL = 'LHI Feed'  THEN '158880'
							WHEN SOURCE_TYPE = 'CLIENT' AND SOURCE_DETAIL LIKE 'XMPORTAL%' THEN '158787' END
		, ORG_NAME_TO_USE =  CASE WHEN SOURCE_TYPE = '3RD_PARTY' AND SOURCE_DETAIL = 'LHI Feed'  THEN 'UPRR-OMAHA NE - LHI'
								WHEN SOURCE_TYPE = 'CLIENT' AND SOURCE_DETAIL LIKE 'XMPORTAL%' THEN 'UPRR-OMAHA NE - OHN TESTING' END
	WHERE ORG2_ID = '100500'

	--========================================================================================================================================
	--========================================================================================================================================
	-- Update table to determine which Customers have a Pricing contract for TEST 5033 (Hearing) or Panel 00201 (RespFit)
	UPDATE #TBL_CREATE_WOS
	SET Pricing = COALESCE((SELECT 1 FROM dbo.uf_EXM_Customer_Item_Pricing(COALESCE(ORG9_ID, ORG2_ID), Product_Type, Product_No, CT_TESTS)), 0) 

	--SELECT * FROM #TBL_CREATE_WOS order by BATCH_ID --where batch_id = '4673956'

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

		--SELECT * FROM #TBL_CREATE_WOS  ORDER BY ORG_ID_TO_USE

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

			PRINT  @VAR_BASE_BATCHID + ', ' + @VAR_MERGE_BATCHID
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
	-- Check and see if WO already exists for the client during the current month or set to expire
	--========================================================================================================================================
	UPDATE T
	SET T.IsWOExists = WOH.No_ COLLATE Latin1_General_100_CI_AS
	FROM #TBL_CREATE_WOS T
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH ON WOH.[Customer No_] = T.ORG_ID_TO_USE COLLATE Latin1_General_100_CI_AS
																	AND WOH.[Service Start Date] = T.Service_Start_Date
																	AND WOH.[Service End Date] = T.Service_End_Date
																	AND WOH.service_type = @VAR_ServiceType

	UPDATE T
	SET T.IsWOExists = WOH.No_ COLLATE Latin1_General_100_CI_AS
		, T.TerminateThisMonth = 1
	FROM #TBL_CREATE_WOS T
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH ON WOH.[Customer No_] = T.ORG_ID_TO_USE COLLATE Latin1_General_100_CI_AS
																	AND WOH.[Service Start Date] = @PARM_PREV_SOM
																	AND WOH.[Service End Date] = @PARM_PREV_EOM
																	AND WOH.service_type = @VAR_ServiceType
																	AND WOH.Reported = 0 
																	AND WOH.Closed = 0

		--	SELECT * FROM #TBL_CREATE_WOS ORDER BY ISWOEXISTS

	--========================================================================================================================================
	-- Start WO Processing
	-- Create new WOs
	--========================================================================================================================================
	DECLARE Cursor_ORG9 cursor FOR
		SELECT	ORG2_ID
				, ORG_ID_TO_USE
				, Service_Start_Date
				, Service_End_Date
				, TEST_TYPE
				, Product_Type
				, Product_No
				, BASE_BATCH_ID
				, Batch_Merged
				, CHARINDEX('XMPORTAL', SOURCE_DETAIL) AS XMPORTAL
				, IsWOExists
				, TerminateThisMonth
				, SUM(EMP_TESTS) AS EMP_TESTS
				, SUM(CT_TESTS)	AS CT_TESTS
		FROM #TBL_CREATE_WOS
		WHERE Pricing = 1 -- Only get the Customers that have the Pricing in their Contract
		GROUP BY ORG2_ID
				, ORG_ID_TO_USE
				, Service_Start_Date
				, Service_End_Date
				, TEST_TYPE
				, Product_Type
				, Product_No
				, BASE_BATCH_ID
				, Batch_Merged
				, CHARINDEX('XMPORTAL', SOURCE_DETAIL)
				, IsWOExists
				, TerminateThisMonth
		ORDER BY ORG_ID_TO_USE

		OPEN Cursor_ORG9
		FETCH NEXT
		FROM Cursor_ORG9
		INTO @VAR_ORG2_ID, @VAR_ORG9_ID, @VAR_ServiceStart, @VAR_ServiceEnd, @VAR_Test_Type, @VAR_Product_Type, @VAR_Product_No, @VAR_BASE_BATCHID, @VAR_Batch_Merged, @VAR_XMPortal, @VAR_IsWOExists, @VAR_TerminateThisMonth, @VAR_EMP_CT, @VAR_CT

		-- Loop until no more records fetched
		WHILE (@@FETCH_STATUS = 0)
		BEGIN
			IF @VAR_IsWOExists IS NULL OR @VAR_TerminateThisMonth = 1
			BEGIN
				--========================================================================================================================================
				-- Create new WO
				--========================================================================================================================================
				PRINT 'Create New WO for ' + @VAR_ORG9_ID

				IF @VAR_ORG2_ID IN ('102457', '100500')  -- Audiology wants BNSF & UP to emcompass the entire week
				BEGIN
					SET @VAR_ServiceStart	= DATEADD(DAY, -DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) + 1, CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
					SET @VAR_ServiceEnd		= DATEADD(DAY, 7 - DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))), CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
				END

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

			--SELECT * FROM EXM_NAVISION.dbo.[Examinetics$Work Order Customers] WHERE [Work Order No_] = @VAR_WO_No
			
				--========================================================================================================================================
				-- dbo.[Examinetics$Work Order Line]
				--========================================================================================================================================
				Print 'Create entry in [Examinetics$Work Order Line] ' + CONVERT(VARCHAR(27), GETDATE()) 
				EXEC dbo.up_EXM_WorkorderLineInsert @VAR_WO_No, @VAR_ORG9_ID, @VAR_Product_Type, @VAR_Product_No, @VAR_CT

				--SELECT * FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] WHERE [Work Order No_] = @VAR_WO_No

				-- BNSF WO's need two additional lines added
				IF (@VAR_ORG2_ID = '102457' AND @VAR_XMPortal = 1) -- BNSF Portal entries are not charger per Cassie.  Sheryl at BNSF is a Audiologist that Reviews them
				BEGIN
					UPDATE EXM_NAVISION.dbo.[Examinetics$Work Order Line]
					SET Price = 0
						, Amount = 0
						, [No_ Completed] = @VAR_CT
					WHERE [Work Order No_] = @VAR_WO_No
						AND Type = @VAR_Product_Type
						AND No_ = @VAR_Product_No

					UPDATE EXM_NAVISION.dbo.[Examinetics$Work Order Header]
					SET Closed = 1
						, date_closed = CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
						, Status = 'CLOSED'
					WHERE No_ = @VAR_WO_No
				END
				ELSE
				IF @VAR_ORG2_ID = '102457' AND @VAR_XMPortal = 0
				BEGIN
					DECLARE @DESCRIPTION	VARCHAR(200)
					DECLARE @MIN_TEST_DATE	DATETIME
					DECLARE @MAX_TEST_DATE	DATETIME

					SET @DESCRIPTION = 'Source: LHI'
					EXEC up_EXM_WorkorderLineInsert_BNSF @VAR_WO_No, @VAR_ORG9_ID, 'CHARGE', 'NOTE', @DESCRIPTION, 1
			
					SELECT	@MIN_TEST_DATE = MIN(TEST_DATE)
							, @MAX_TEST_DATE = MAX(TEST_DATE)
					FROM dbo.HEARING 
					WHERE BATCH_ID IN (SELECT DISTINCT BATCH_ID FROM #TBL_CREATE_WOS WHERE ORG_ID_TO_USE = @VAR_ORG9_ID AND TEST_TYPE = 'HEARING') 
				
					SET @DESCRIPTION = CONVERT(VARCHAR(10), @VAR_CT) + ' Tests, Dates: ' + CONVERT(VARCHAR(10), @MIN_TEST_DATE, 101) + ' - ' + CONVERT(VARCHAR(10), @MAX_TEST_DATE, 101) + ' Recvd. ' + CONVERT(VARCHAR(10),@VAR_ServiceStart, 101)
					EXEC up_EXM_WorkorderLineInsert_BNSF @VAR_WO_No, @VAR_ORG9_ID, 'CHARGE', 'NOTE', @DESCRIPTION, 1
			
					UPDATE EXM_NAVISION.dbo.[Examinetics$Work Order Line]
					SET [Billing Option] = 'BILLABLE'
					WHERE [Work Order No_] = @VAR_WO_No
						AND [Billing Option] = 'NON-BILLABLE'
						AND Type = 'CHARGE'
						AND No_ = 'NOTE'
				END
				-- UP WO's need additional lines added
				IF @VAR_ORG2_ID = '100500' AND @VAR_XMPortal = 1
				BEGIN
					EXEC up_EXM_WorkorderLineInsert_BNSF @VAR_WO_No, @VAR_ORG9_ID, 'TEST', '5072', 'Service: Audiology Review', 0
					EXEC up_EXM_WorkorderLineInsert_BNSF @VAR_WO_No, @VAR_ORG9_ID, 'TEST', '6045', 'Letter Creation and Distribution', 0
					EXEC up_EXM_WorkorderLineInsert_BNSF @VAR_WO_No, @VAR_ORG9_ID, 'CHARGE', 'SCANNING', 'Scanning Charge', 0
					EXEC up_EXM_WorkorderLineInsert_BNSF @VAR_WO_No, @VAR_ORG9_ID, 'CHARGE', 'NOTE', 'Zero counts and Values are correct', 0
				END
				IF @VAR_ORG2_ID = '100500' AND @VAR_XMPortal = 0
				BEGIN
					EXEC up_EXM_WorkorderLineInsert_BNSF @VAR_WO_No, @VAR_ORG9_ID, 'TEST', '5072', 'Service: Audiology Review', 0
					EXEC up_EXM_WorkorderLineInsert_BNSF @VAR_WO_No, @VAR_ORG9_ID, 'TEST', '6045', 'Letter Creation and Distribution', 0
					EXEC up_EXM_WorkorderLineInsert_BNSF @VAR_WO_No, @VAR_ORG9_ID, 'CHARGE', 'SCANNING', 'Scanning Charge', 0
				END

				-- Set invoice_ready = 0, Reported = 0 and WO Status = COMMUNICATED (Not Ready for Billing)
				UPDATE EXM_NAVISION.dbo.[Examinetics$Work Order Line]
				SET invoice_ready = 0
				WHERE [Work Order No_] = @VAR_WO_No
					AND Type = @VAR_Product_Type
					AND No_ = @VAR_Product_No

				UPDATE EXM_NAVISION.dbo.[Examinetics$Work Order Header]
				SET Reported = 0
					, date_communicated = CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
					, Status = 'COMMUNICATED'
				WHERE No_ = @VAR_WO_No
				
				-- Insert into #TBL_EMAIL to be used later in emailing to DCP
				INSERT INTO #TBL_EMAIL (WO_No, ORG9_ID, ORG9_NAME, COMMENTS)
					SELECT No_ AS WO_No
							, [Customer No_] AS ORG9_ID
							, [Customer Name] AS ORG9_NAME
							, 'New WO created - ' + @VAR_WO_No AS COMMENTS
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header]
					WHERE No_ = @VAR_WO_No
			END
			ELSE
			IF @VAR_IsWOExists IS NOT NULL AND @VAR_TerminateThisMonth = 0
			BEGIN
				IF NOT EXISTS (	SELECT 1 -- If TEST 5033 does not exist then add line to WO
								FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] 
								WHERE [Work Order No_] = @VAR_IsWOExists 
									AND Type = @VAR_Product_Type
									AND No_ = @VAR_Product_No)
				BEGIN
					EXEC dbo.up_EXM_WorkorderLineInsert @VAR_IsWOExists, @VAR_ORG9_ID, @VAR_Product_Type, @VAR_Product_No, @VAR_CT

					INSERT INTO #TBL_EMAIL (WO_No, ORG9_ID, ORG9_NAME, COMMENTS)
						SELECT No_ AS WO_No
								, [Customer No_] AS ORG9_ID
								, [Customer Name] AS ORG9_NAME
								, 'TEST 5033 line as been added to the WO' AS COMMENTS
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header]
						WHERE No_ = @VAR_IsWOExists
				END
				ELSE
				BEGIN
					UPDATE EXM_NAVISION.dbo.[Examinetics$Work Order Line]
					SET [No_ Scheduled] = [No_ Scheduled] + @VAR_CT
						, [No_ Serviced] = [No_ Serviced] + @VAR_CT
					WHERE [Work Order No_] = @VAR_IsWOExists
						AND Type = @VAR_Product_Type
						AND No_ = @VAR_Product_No

					INSERT INTO #TBL_EMAIL (WO_No, ORG9_ID, ORG9_NAME, COMMENTS)
						SELECT No_ AS WO_No
								, [Customer No_] AS ORG9_ID
								, [Customer Name] AS ORG9_NAME
								, 'WO TEST counts have been updated' AS COMMENTS
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header]
						WHERE No_ = @VAR_IsWOExists
				
					-- Set @VAR_WO_No = @VAR_IsWOExists to be used later in updating the new BATCH_ID
					SET @VAR_WO_No = @VAR_IsWOExists
				END
			END
			IF @VAR_IsWOExists IS NOT NULL AND @VAR_TerminateThisMonth = 1
			BEGIN
				UPDATE EXM_NAVISION.dbo.[Examinetics$Work Order Line]
				SET [No_ Scheduled] = [No_ Scheduled] + @VAR_CT
					, [No_ Serviced] = [No_ Serviced] + @VAR_CT
				WHERE [Work Order No_] = @VAR_IsWOExists
					AND Type = @VAR_Product_Type
					AND No_ = @VAR_Product_No

				UPDATE EXM_NAVISION.dbo.[Examinetics$Work Order Line]
				SET invoice_ready = [No_ Serviced]
					, [No_ Completed] = [No_ Serviced]
				WHERE [Work Order No_] = @VAR_IsWOExists
					AND Type = @VAR_Product_Type
					AND No_ = @VAR_Product_No

				UPDATE EXM_NAVISION.dbo.[Examinetics$Work Order Header]
				SET Serviced			= 1
					, date_serviced		= COALESCE(NULLIF(date_serviced, '17530101'), CONVERT(DATE, GETDATE())) 
					, Reported			= 1
					, date_reported		= COALESCE(NULLIF(date_reported, '17530101'), CONVERT(DATE, GETDATE())) 
					, Status = 'REPORTED'
					, Modified_Date = CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
					, Modified_By = @VAR_CurrentUser
				WHERE No_ = @VAR_IsWOExists

				INSERT INTO #TBL_EMAIL (WO_No, ORG9_ID, ORG9_NAME, COMMENTS)
					SELECT No_					COLLATE Latin1_General_100_CI_AS AS WO_No
							, [Customer No_]	COLLATE Latin1_General_100_CI_AS AS ORG9_ID
							, [Customer Name]	COLLATE Latin1_General_100_CI_AS AS ORG9_NAME
							, 'WO has been placed in REPORTED to be Invoiced' AS COMMENTS
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header]
					WHERE No_ = @VAR_IsWOExists
			END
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
						, Source_Type				= CASE WHEN Source_Detail LIKE 'XMPORTAL%' AND NOT(Company_No = '102457' AND @VAR_XMPortal = 1) THEN 'ONLINE' ELSE Source_Type END
						, Date_Received_DCP			= COALESCE(Date_Received_DCP, CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
						, Hearing_Total_Participants = @VAR_EMP_CT
						, Hearing_Tests_Expected	= @VAR_CT
						, Hearing_Tests_Imported	= @VAR_CT
						, Hearing_Date_Imported		= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
						, Hearing_Name_Importer		= 'AutoUnitAudioImport'
						, Hearing_Date_QC_Completed = CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
						, Hearing_Tests_Proofed		= @VAR_CT
						, Hearing_Date_Proofed		= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
						, Hearing_Name_Proofer		= @VAR_Proofer
						, Hearing_Name_Reviewer		= @VAR_Reviewer
						, Hearing_Date_Reviewed		= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
						, Hearing_Tests_Reviewed	= 0
						, Hearing_Tests_Review_Approved = 0
						, Hearing_Date_Mailed		= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
					WHERE BATCH_ID = @VAR_BASE_BATCHID
				END
				ELSE
				BEGIN
					UPDATE dbo.BATCH
					SET MOD_USR_NAME	= @VAR_CurrentUser
						, MOD_DATE_TIME	= GETDATE()
						, WO_No			= @VAR_WO_No
						, Source_Type	= CASE WHEN NOT(Company_No = '102457' AND @VAR_XMPortal = 1) AND Source_Detail LIKE 'XMPORTAL%' THEN 'ONLINE' ELSE Source_Type END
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

				--========================================================================================================================================
				-- Update Event_ID and Mailing date in the dbo.EXM_QCRulesLastRun table
				--========================================================================================================================================
				UPDATE dbo.EXM_QCRulesLastRun
				SET Event_ID = @VAR_WO_No
					, Mail_Date = CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
				WHERE Batch_ID = @VAR_BASE_BATCHID

				-- Insert any employees into the dbo.EXM_QCRulesLastRun that don't have a HEARING entry
				INSERT INTO dbo.EXM_QCRulesLastRun (Employee_ID, Event_ID, Table_Ref, Batch_ID, Rules_Date, Errors, Mail_Date)
					SELECT DISTINCT H.EMPLOYEE_ID	AS Employee_ID
							, @VAR_WO_No			AS Event_ID
							, 'Hearing'				AS Table_Ref
							, @VAR_BASE_BATCHID		AS Batch_ID
							, GETDATE()				AS Rules_Date
							, 0						AS Errors
							, CONVERT(DATETIME, CONVERT(DATE, GETDATE())) AS  Mail_Date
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
				INSERT INTO dbo.EXM_QCRulesLastRun (Employee_ID, Event_ID, Table_Ref, Batch_ID, Rules_Date, Errors, Mail_Date)
					SELECT DISTINCT H.EMPLOYEE_ID	AS Employee_ID
							, @VAR_WO_No			AS Event_ID
							, 'Questionnaire'		AS Table_Ref
							, @VAR_BASE_BATCHID		AS Batch_ID
							, GETDATE()				AS Rules_Date
							, 0						AS Errors
							, CONVERT(DATETIME, CONVERT(DATE, GETDATE())) AS  Mail_Date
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
			
				Print 'Adds Workflow entries: ' + CONVERT(VARCHAR(27), GETDATE()) 
				--========================================================================================================================================
				--	Adds Workflow entries.  Hearing entities sent to RTE-AUDIO-REVIEW, Questionnaire entires set to Completed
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

				-- Update Mailing date in the dbo.EXM_QCRulesLastRun table
				UPDATE dbo.EXM_QCRulesLastRun
				SET Mail_Date = CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
				WHERE Event_ID = @VAR_WO_No

				-- Insert any employees into the dbo.EXM_QCRulesLastRun that don't have a RESPFIT entry
				INSERT INTO dbo.EXM_QCRulesLastRun (Employee_ID, Event_ID, Table_Ref, Batch_ID, Rules_Date, Errors, Mail_Date)
					SELECT DISTINCT R.EMPLOYEE_ID	AS Employee_ID
							, @VAR_WO_No			AS Event_ID
							, 'Respfit'				AS Table_Ref
							, @VAR_BASE_BATCHID		AS Batch_ID
							, GETDATE()				AS Rules_Date
							, 0						AS Errors
							, CONVERT(DATETIME, CONVERT(DATE, GETDATE())) AS  Mail_Date
					FROM dbo.RESPFIT R
						LEFT OUTER JOIN dbo.EXM_QCRulesLastRun RR ON RR.Employee_ID = R.EMPLOYEE_ID
																AND RR.Event_ID = @VAR_WO_No
																AND RR.Batch_ID = R.BATCH_ID
																AND RR.Table_Ref = 'Respfit'
					WHERE R.BATCH_ID = @VAR_BASE_BATCHID
						AND RR.Employee_ID IS NULL

				--========================================================================================================================================
				--	Adds Workflow entries.  Respfit entires set to Completed
					EXEC dbo.up_EXM_Portal_Batch_WorkFlow @VAR_BASE_BATCHID
				--========================================================================================================================================			
			END

		-- fetch next record
		FETCH NEXT
		FROM Cursor_ORG9
		INTO @VAR_ORG2_ID, @VAR_ORG9_ID, @VAR_ServiceStart, @VAR_ServiceEnd, @VAR_Test_Type, @VAR_Product_Type, @VAR_Product_No, @VAR_BASE_BATCHID, @VAR_Batch_Merged, @VAR_XMPortal, @VAR_IsWOExists, @VAR_TerminateThisMonth, @VAR_EMP_CT, @VAR_CT
	END

	-- Release cursor
	CLOSE Cursor_ORG9
	DEALLOCATE Cursor_ORG9

	--===================================================================================================================
	--  DECLARE and set variables for email parameters
	--===================================================================================================================
		DECLARE @Output_Name		VARCHAR(50)
				, @EmailSubject		VARCHAR(255)
				, @EmailTO			VARCHAR(500)
				, @EmailCC			VARCHAR(500)
				, @EmailBC			VARCHAR(500)
				, @EmailProfileName	VARCHAR(255)
				, @EmailFrom		VARCHAR(255)
				, @EmailImportance	VARCHAR(40)
				, @EmailSensitivity	VARCHAR(40)
				, @tableHTML		NVARCHAR(MAX)
				, @ReportCount		VARCHAR(40)

	--===================================================================================================================
		SET @Output_Name = 'Portal_Qtr_Billing'

		SET @ReportCount = (SELECT COUNT(*) FROM #TBL_EMAIL)

		IF @ReportCount > 0
		BEGIN

			SELECT	@EmailSubject = 'Client Activity with Monthly Portal WO''s'
					, @EmailTO = EmailTo
					--, @EmailCC = EmailCC
					--, @EmailBC = EmailBC
					, @EmailProfileName = EmailProfileName 
					, @EmailFrom = NULLIF(EmailFrom , 'Default')
					, @EmailImportance = EmailImportance 
					, @EmailSensitivity = EmailSensitivity 
			FROM dbo.EXM_QC_DESTINATION 
			WHERE Output_Server = @@SERVERNAME 
				AND Output_Name = @Output_Name
				AND Output_Type = 'Email'
				AND GETDATE() BETWEEN Start_Date AND End_Date 
				AND Deleted = 0  

			SET @tableHTML =
				N'<H1><u>Client Activity with Monthly Portal WO''s</u></H1>'
				+ N'<H4>The following WO''s had activity during the Portal processing of tests.<br>'
				+ N'<table border="1">'
				+ N'<tr>'
				+ N'<th>WO_No</th>'
				+ N'<th>Customer No</th>'
				+ N'<th>Customer Name</th>'
				+ N'<th>Comments</th>'
				+ N'</tr>'
				+ CAST (( 
						SELECT	'vertical-align:top'	AS "@style",
								COALESCE(WO_No, '')		AS "td"	, '', 
								COALESCE(ORG9_ID, '')	AS "td"	, '',
								COALESCE(ORG9_NAME, '')	AS "td"	, '',
								COALESCE(COMMENTS, '')	AS "td"	, ''
						FROM 
						(
							SELECT	WO_No
									, ORG9_ID
									, ORG9_NAME
									, COMMENTS
							FROM #TBL_EMAIL
						) T	
						FOR XML PATH('tr'), TYPE 
				) AS NVARCHAR(MAX))
				+ N'</table>'
				+ N'<H4>Count of Records: ' + @ReportCount + '<br>'
				+ N'<H4>' + @@SERVERNAME + '</H4>';

				SET @tableHTML = REPLACE(@tableHTML, '<td>', '<td align=center>')

				EXEC msdb.dbo.sp_send_dbmail 
					@profile_name = @EmailProfileName 
					, @recipients =  @EmailTO
					, @copy_recipients = @EmailCC
					, @blind_copy_recipients = @EmailBC
					, @from_address = @EmailFrom 
					, @subject = @EmailSubject
					, @body = @tableHTML
					, @body_format = 'HTML' 
					, @importance = @EmailImportance
					, @sensitivity = @EmailSensitivity
		END
END
GO


