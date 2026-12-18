USE [DataPipe_PROD]
GO

/****** Object:  StoredProcedure [dbo].[up_EXM_WorkorderLineInsert]    Script Date: 1/9/2026 2:50:22 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO













CREATE PROCEDURE [dbo].[up_EXM_WorkorderLineInsert_INFORM] 
(	@WO_No				VARCHAR(20)
	, @Customer_No		VARCHAR(12)
	, @Type				VARCHAR(10)
	, @Product_No		VARCHAR(20)
	, @Quantity			DEC(10,2)
	, @NAV_Date			DATETIME
) 
AS
BEGIN 
		--DECLARE @WO_No			VARCHAR(20)
		--DECLARE @Customer_No	VARCHAR(12)
		--DECLARE @Type			VARCHAR(10)
		--DECLARE @Product_No		VARCHAR(20)
		--DECLARE @Quantity		DEC(10,2)
		--DECLARE @NAV_Date		DATETIME

		--SET @WO_No			= '749947'
		--SET @Customer_No	= '238396'
		--SET @Type			= 'PANEL'
		--SET @Product_No		= '00024'
		--SET @Quantity		= 1
		--SET @NAV_Date		= '12/31/2025'
		--SET @NAV_Date		= '1/31/2026'

	--============================================================================================================================================================================
	-- Error Checking
	--============================================================================================================================================================================
	IF @WO_No IS NULL OR @WO_No NOT IN (SELECT No_ FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header])
	BEGIN
		PRINT 'You must supply a VALID Work Order number.'
		RETURN
	END

	IF @Customer_No IS NULL 
		OR @Customer_No NOT IN (SELECT CON.No_ 
								FROM EXM_NAVISION.dbo.[Examinetics$Contact] CON
									INNER JOIN EXM_NAVISION.dbo.[Examinetics$Customer] CUS ON CUS.No_ = CON.No_ 
								WHERE CON.Type IN (0, 2))
	BEGIN
		PRINT 'You must supply a VALID Customer number.'
		RETURN
	END 	

	IF @Customer_No IN (SELECT CON.No_ 
						FROM EXM_NAVISION.dbo.[Examinetics$Contact] CON
							INNER JOIN EXM_NAVISION.dbo.[Examinetics$Customer] CUS ON CUS.No_ = CON.No_ 
						WHERE CON.Type IN (0, 2)
							AND CON.Inactive = 1)
	BEGIN
		PRINT 'You must supply an ACTIVE Customer number.'
		RETURN
	END 
			
	IF (SELECT [Company No_] FROM EXM_NAVISION.dbo.[Examinetics$Contact] WHERE No_ = @Customer_No)
		<> (SELECT [Company No_]
			FROM EXM_NAVISION.dbo.[Examinetics$Contact] CON
				INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH ON WOH.[Customer No_] = CON.No_
			WHERE WOH.No_ = @WO_No)
	BEGIN
			PRINT 'The CUSTOMER is not in the same COMPANY as the work order.'
			RETURN
	END
	--============================================================================================================================================================================
	-- END Error Checking
	--============================================================================================================================================================================
	
	IF EXISTS (	SELECT * 
				FROM tempdb.dbo.sysobjects
				WHERE xtype in ('U')  
					AND id = object_id(N'tempdb..#TMP_WO'))
	DROP TABLE #TMP_WO;

	SELECT * INTO #TMP_WO FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WHERE No_ = @WO_No 

	IF (SELECT COUNT(*) FROM #TMP_WO) <> 1
	BEGIN
		PRINT 'An error has occurred rerieving the work order FROM NAVISION.'
		RETURN
	END 

	IF EXISTS (	SELECT * 
				FROM tempdb.dbo.sysobjects
				WHERE xtype in ('U')  
					AND id = object_id(N'tempdb..#TMP_DFLT'))
	DROP TABLE #TMP_DFLT;

	SELECT * INTO #TMP_DFLT FROM EXM_NAVISION.dbo.Examinetics$Option_Settings WHERE type = 'svctype' AND setting = (SELECT service_type FROM #TMP_WO)

	--============================================================================================================================================================================
	-- What IF Customer is orgnum = 2 and not in [work order customers] table?  Do we add? YES. 
	-- ADD CUSTOMER RECORD TO WO (IF NEW) 
	IF NOT EXISTS (SELECT 1 FROM EXM_NAVISION.dbo.[Examinetics$Work Order Customers] WHERE [Work Order No_] = @WO_No and  [Customer No_] = @Customer_No)
	BEGIN	
		EXEC up_EXM_WorkorkorderCustomerInsert @WO_No, @Customer_No
	END 

 	IF EXISTS (	SELECT 1 
				FROM EXM_NAVISION.dbo.Examinetics$Contract C
				INNER JOIN EXM_NAVISION.dbo.Examinetics$Pricing PRC ON PRC.contract_no = C.contract_no
															AND PRC.type = @Type
															AND PRC.product_no = @Product_No
				WHERE C.contract_no = MIS_Reports.dbo.uf_NAV_Contract_ForDate (@Customer_No, @NAV_Date))
	BEGIN
		DECLARE @New_Line_No INT
		SET @New_Line_No = (SELECT COALESCE(MAX([Line No_]), 0) FROM EXM_NAVISION.[dbo].[Examinetics$Work Order Line] WHERE [Work Order No_] = @WO_No) + 10000
		
		INSERT INTO EXM_NAVISION.dbo.[Examinetics$Work Order Line] 
					([Work Order No_], [Line No_], [Type], [No_], [Shift Code], [Quantity], [Unit of Measure], [Price], [Amount], [Service Order No_], [Service Order Line], [Customer No_]
					, [Customer Name], [No_ Sold], [No_ Scheduled], [No_ Serviced], [Description], [Billing Option], [No_ Completed], [Shift Date], [Date Completed], [Invoice No_]
					, [No_ Invoiced], [flowrate], [department_code], [gl_account_no], [division_code], [invoice_description], [check_price], [invoice_ready], [no_received], [received_date], [dcp_override]
					, [Billable Amount], [Billable Amount Incl_ VAT], [Billable VAT Amount])
			SELECT	DISTINCT @WO_No					AS [Work Order No_]
					, @New_Line_No					AS [Line No_]
					, @Type							AS [Type]
					, @Product_No					AS [No_]
					, '' 							AS [Shift Code]
					, 0  							AS [Quantity]	
					, '' 							AS [Unit of Measure]
					, PRC.price						AS [Price]
					, PRC.price * @Quantity			AS [Amount]
					, ''							AS [Service Order No_]
					, 0								AS [Service Order Line]
					, @Customer_No					AS [Customer No_]
					, CONVERT(VARCHAR(30), CON.Name) AS [Customer Name]
					, 0								AS [No_ Sold]
					, @Quantity						AS [No_ Scheduled]
					, @Quantity						AS [No_ Serviced]
					, 'RespCLR - Online Questionnaire'	AS [Description]
					, 'BILLABLE'					AS [Billing Option]
					, 0								AS [No_ Completed]
					, '1753-01-01 00:00:00.000'		AS [Shift Date]
					, '1753-01-01 00:00:00.000'		AS [Date Completed]
					, ''							AS [Invoice No_]
					, 0								AS [No_ Invoiced]
					, ''							AS [flowrate]
					, S.default_department_code		AS [department_code]

					-- RKF - 20210507
					-- PANEL 00024 RespCLR - Online Questionnaire use default_gl_account_no = 4550 (Per Melinda Tiffany)
					, CASE WHEN @Type = 'PANEL' AND @Product_No = '00024' THEN '4550' ELSE S.default_gl_account_no END	AS [gl_account_no]
					
					, S.default_division_code		AS [division_code]
					, 0								AS [invoice_description]
					--, PRC.CheckPricing				AS [check_price]
					, CASE WHEN C.contract_no = 'DEFAULT' OR NOT GETDATE() BETWEEN C.start_date and C.END_date THEN 1 ELSE 0 END AS [check_price]
					, @Quantity						AS [invoice_ready]
					, 0								AS [no_received]
					, '1753-01-01 00:00:00.000'		AS [received_date]
					, 0								AS [dcp_override]
					, 0								AS [Billable Amount]
					, 0								AS [Billable Amount Incl_ VAT]
					, 0								AS [Billable VAT Amount]
			FROM EXM_NAVISION.dbo.Examinetics$Contract C
				INNER JOIN EXM_NAVISION.dbo.Examinetics$Pricing PRC ON PRC.contract_no = C.contract_no
															AND PRC.type = @Type
															AND PRC.product_no = @Product_No
				INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact CON on CON.no_ = @Customer_No
				INNER JOIN EXM_NAVISION.dbo.Examinetics$Option_Settings S ON S.type = 'svctype'
																		AND S.setting = (SELECT service_type FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WHERE no_ = @WO_No)
			WHERE C.contract_no = MIS_Reports.dbo.uf_NAV_Contract_ForDate (@Customer_No, @NAV_Date)
					 
	END 
	ELSE 
	BEGIN
		PRINT 'The Product specified is not on the contract.'
		RETURN
	END 	
 
END 
GO


