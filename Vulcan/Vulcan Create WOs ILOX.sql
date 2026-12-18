			--========================================================================================================================================
			-- Create new WO
			--========================================================================================================================================
			DECLARE @VAR_ORG2_ID		VARCHAR(12)
			DECLARE @VAR_ORG9_ID		VARCHAR(12)
			DECLARE @VAR_ServiceStart	DATETIME	
			DECLARE @VAR_ServiceEnd		DATETIME
			DECLARE @VAR_ServiceType	VARCHAR(20)
			DECLARE @VAR_RegionNo		VARCHAR(20)
			DECLARE @VAR_CurrentUser	VARCHAR(25)
			DECLARE	@VAR_WO_No			VARCHAR(20)
			DECLARE @VAR_Product_Type	VARCHAR(20)
			DECLARE @VAR_Product_No		VARCHAR(20)
			DECLARE @VAR_Description	VARCHAR(200)
			DECLARE @VAR_CT				INT
			DECLARE @DCP_NameOwner		VARCHAR(25)

			SET @VAR_ServiceStart	= '1/1/2022'
			SET @VAR_ServiceEnd		= '1/31/2022'
			SET @VAR_ServiceType	= 'DATASVCS'
			SET @VAR_ORG2_ID		= '112936'
			SET @VAR_ORG9_ID		= '291835'
			SET @VAR_CurrentUser	= SYSTEM_USER
			SET @VAR_Product_Type	= 'TEST'
			SET @VAR_Product_No		= '2410'
			SET @VAR_CT				= 3
			SET @DCP_NameOwner		= 'INGRID.SINCLAIR'

			PRINT 'Create New WO for ' + @VAR_ORG9_ID

			-- Get the Region Number based on the Customer
			SET @VAR_RegionNo = (	SELECT TOP 1 RR.region_no
									FROM EXM_NAVISION.dbo.Examinetics$region_rule RR
										INNER JOIN EXM_NAVISION.dbo.Examinetics$region_mgmt RM ON RM.region_no = RR.region_no
									WHERE RR.type = 'CUSTOMER'
										AND RR.target = @VAR_ORG9_ID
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
										FROM EXM_NAVISION.dbo.Examinetics$Customer C
											INNER JOIN EXM_NAVISION.dbo.Examinetics$region_rule RR 
													INNER JOIN EXM_NAVISION.dbo.Examinetics$region_mgmt RM ON RM.region_no = RR.region_no
												ON RR.target = C.[Post Code]
													AND RR.type = 'ZIPCODE'
													AND COALESCE(NULLIF(RM.date_start, '17530101'), '99991231') <= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
													AND COALESCE(NULLIF(RM.date_stop, '17530101'), '99991231') > CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
										WHERE C.No_ = @VAR_ORG9_ID
										ORDER BY RM.priority 
												, RM.date_start desc)
			END

			IF @VAR_RegionNo IS NULL
			BEGIN
				-- Get the Region Number based on the STATE
				SET @VAR_RegionNo = (	SELECT TOP 1 RR.region_no
										FROM EXM_NAVISION.dbo.Examinetics$Customer C
											INNER JOIN EXM_NAVISION.dbo.Examinetics$region_rule RR 
													INNER JOIN EXM_NAVISION.dbo.Examinetics$region_mgmt RM ON RM.region_no = RR.region_no
												ON RR.target = C.County
													AND RR.type = 'STATE'
													AND COALESCE(NULLIF(RM.date_start, '17530101'), '99991231') <= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
													AND COALESCE(NULLIF(RM.date_stop, '17530101'), '99991231') > CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
										WHERE C.No_ = @VAR_ORG9_ID
										ORDER BY RM.priority 
												, RM.date_start desc)
			END

			IF @VAR_RegionNo IS NULL
			BEGIN
				SET @VAR_RegionNo = ''
			END

			--========================================================================================================================================
			-- dbo.[Examinetics$Work Order Header]
			--========================================================================================================================================
			PRINT 'Create WO in [Examinetics$Work Order Header] ' + CONVERT(VARCHAR(27), GETDATE()) 
			-- Parameters Customer No, Account Administrator, Service Start Date, Service End Date, Service Type, Region No
			EXEC dbo.up_EXM_WorkorderInsert @VAR_ORG9_ID, @VAR_CurrentUser, @VAR_ServiceStart, @VAR_ServiceEnd, @VAR_ServiceType, @VAR_RegionNo, @WO_No = @VAR_WO_No OUTPUT
			
			--========================================================================================================================================
			-- dbo.[Examinetics$Work Order Customers]
			--========================================================================================================================================
			EXEC dbo.up_EXM_WorkorkorderCustomerInsert @VAR_WO_No, @VAR_ORG9_ID 

			--========================================================================================================================================
			-- dbo.[Examinetics$Work Order Line]
			--========================================================================================================================================
			select	@VAR_Description = 'Xray: Chest (PA) with "B" Read ' + p.LAST_NAME + ', ' + p.FIRST_NAME
			from dbo.ilox x
				inner join dbo.PERSONNEL p on p.EMPLOYEE_ID = x.EMPLOYEE_ID
				inner join dbo.BATCH b on b.BATCH_ID = x.BATCH_ID
			where b.WO_No = '605537'
				and x.ORG9_ID = @VAR_ORG9_ID

				Print 'Create entry in [Examinetics$Work Order Line] ' + CONVERT(VARCHAR(27), GETDATE()) 
				EXEC dbo.up_EXM_WorkorderLineInsert @VAR_WO_No, @VAR_ORG9_ID, @VAR_Product_Type, @VAR_Product_No, @VAR_CT

			-- Set Completed #
				UPDATE EXM_NAVISION.dbo.[Examinetics$Work Order Line]
				SET [No_ Completed] = @VAR_CT
					, Description = @VAR_Description
				WHERE [Work Order No_] = @VAR_WO_No
					AND Type = @VAR_Product_Type
					AND No_ = @VAR_Product_No

	
	--=======================================================================================================================================================
	-- Batch Creation
	--=======================================================================================================================================================
	PRINT 'Start Batch Creation ' + CONVERT(VARCHAR(27), GETDATE())
	BEGIN TRANSACTION
		
	DECLARE @BatchCount				INT 
	DECLARE @BatchCurrentNumberOUT	INT

	SET @BatchCount = 1

	EXEC dbo.up_EXM_GetSerialNumber 'BATCH', @BatchCount, @BatchCurrentNumberOUT OUTPUT

	IF @BatchCurrentNumberOUT <= 0 
	BEGIN
		PRINT 'ERROR: Could not acquire new IDs for new batch.' 
		RETURN
	END

	INSERT INTO dbo.BATCH (BATCH_ID, MOD_USR_NAME, MOD_DATE_TIME, DESCRIPTION, WO_No, Source_Type, Source_Detail, Company_No, Start, Stop, Historical, Date_Received_DCP
							, MMP_Total_Participants, ILOX_Tests_Expected, ILOX_Tests_Imported, ILOX_Date_Imported, ILOX_Name_Importer, Name_Owner)
		SELECT	@BatchCurrentNumberOUT			AS BATCH_ID
				, SYSTEM_USER					AS MOD_USR_NAME
				, GETDATE()						AS MOD_DATE_TIME
				, 'Vulcan ILOX'					AS DESCRIPTION
				, @VAR_WO_No					AS WO_No
				,'CLIENT'						AS Source_Type
				, 'Client Submitted'			AS Source_Detail
				, @VAR_ORG2_ID					AS Company_No
				, @VAR_ServiceStart				AS Start
				, @VAR_ServiceEnd				AS Stop
				, 0								AS Historical
				, CONVERT(DATETIME, CONVERT(DATE, GETDATE())) AS Date_Received_DCP
				, @VAR_CT						AS MMP_Total_Participants
				, @VAR_CT						AS ILOX_Tests_Expected	
				, @VAR_CT						AS ILOX_Tests_Imported	
				, GETDATE()						AS ILOX_Date_Imported		
				, SYSTEM_USER					AS ILOX_Name_Importer		
				, @DCP_NameOwner				AS Name_Owner
	COMMIT


select * from dbo.BATCH where WO_No = @VAR_WO_No

select	x.ORG9_ID, x.BATCH_ID, count(*) ct
from dbo.ilox x
	inner join dbo.PERSONNEL p on p.EMPLOYEE_ID = x.EMPLOYEE_ID
	inner join dbo.BATCH b on b.BATCH_ID = x.BATCH_ID
where b.WO_No = '605537'
--and x.BATCH_ID = ''
group by x.ORG9_ID, x.BATCH_ID

			select	
			'Xray: Chest (PA) with "B" Read ' + p.LAST_NAME + ', ' + p.FIRST_NAME
			from dbo.ilox x
				inner join dbo.PERSONNEL p on p.EMPLOYEE_ID = x.EMPLOYEE_ID
				inner join dbo.BATCH b on b.BATCH_ID = x.BATCH_ID
			where b.WO_No = '605537'
			order by 'Xray: Chest (PA) with "B" Read ' + p.LAST_NAME + ', ' + p.FIRST_NAME

delete from EXM_NAVISION.dbo.[Examinetics$Work Order Line] where [Work Order No_] = '605537'
and [Line No_]  in 
(10000
, 20000
, 30000
, 40000
, 60000
, 70000
, 90000
, 110000
, 120000
, 130000
, 140000
, 150000
, 160000
, 170000
, 180000
, 210000
, 220000
, 230000
, 240000
, 260000
, 270000
, 290000
, 300000
, 310000
, 320000
, 330000
, 350000
, 380000
, 390000
, 400000
, 410000
, 420000
, 430000)
order by Description