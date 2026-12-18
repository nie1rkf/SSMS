DECLARE @WO_No	VARCHAR(20)
DECLARE @No		VARCHAR(20)
DECLARE @New_Line_No INT
--DECLARE @Customer_No	VARCHAR(20)
DECLARE	@Amount	INT
DECLARE @Description VARCHAR(200)

SET @WO_No = '764459'

SET @Amount = 20

--SET @Description = 'Xray: Chest (PA) with "B" Read Basso,Anthony'

SET @No		= '5070'
SET @New_Line_No = (SELECT COALESCE(MAX([Line No_]), 0) FROM EXM_NAVISION.[dbo].[Examinetics$Work Order Line] WHERE [Work Order No_] = @WO_No) + 10000
--SELECT * FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line]  WHERE [Work Order No_] = @WO_No

		INSERT INTO EXM_NAVISION.dbo.[Examinetics$Work Order Line] 
					([Work Order No_], [Line No_], [Type], [No_], [Shift Code], [Quantity], [Unit of Measure], [Price], [Amount], [Service Order No_], [Service Order Line], [Customer No_]
					, [Customer Name], [No_ Sold], [No_ Scheduled], [No_ Serviced], [Description], [Billing Option], [No_ Completed], [Shift Date], [Date Completed], [Invoice No_]
					, [No_ Invoiced], [flowrate], [department_code], [gl_account_no], [division_code], [invoice_description], [check_price], [invoice_ready], [no_received], [received_date], [dcp_override]
					, [Billable Amount], [Billable Amount Incl_ VAT], [Billable VAT Amount])
			SELECT	DISTINCT WOH.[No_]				AS [Work Order No_]
					--, @New_Line_No					AS [Line No_]
					, (SELECT COALESCE(MAX([Line No_]), 0) FROM EXM_NAVISION.[dbo].[Examinetics$Work Order Line] WHERE [Work Order No_] = WOH.No_) + 10000 AS [Line No_]
					, 'TEST'						AS [Type]
					, @No							AS [No_]
					, '' 							AS [Shift Code]
					, 0  							AS [Quantity]	
					, '' 							AS [Unit of Measure]
					, P.price						AS [Price]
					, P.price * @Amount				AS [Amount]
					, ''							AS [Service Order No_]
					, 0								AS [Service Order Line]
					, WOH.[Customer No_]			AS [Customer No_]
					, WOH.[Customer Name]			AS [Customer Name]
					, 0								AS [No_ Sold]
					, @Amount						AS [No_ Scheduled]
					, 0								AS [No_ Serviced]
					--, 'Service: WRE (Work Relatedness Evaluation - As Needed)' AS [Description]
					--, (SELECT description FROM EXM_NAVISION.dbo.Examinetics$panel WHERE panel_no = @No)	AS [Description]
					, 'Service: WRE (Work Relatedness Evaluation & On-Demand Tablet - As Needed)'		AS [Description]
					, 'BILLABLE'					AS [Billing Option]
					, 0								AS [No_ Completed]
					, '1753-01-01 00:00:00.000'		AS [Shift Date]
					, '1753-01-01 00:00:00.000'		AS [Date Completed]
					, ''							AS [Invoice No_]
					, 0								AS [No_ Invoiced]
					, ''							AS [flowrate]
					, '540'							AS [department_code]
					, '4100'						AS [gl_account_no]
					, '50'							AS [division_code]
					, 0								AS [invoice_description]
					, ''							AS [check_price]
					, 0								AS [invoice_ready]
					, 0								AS [no_received]
					, WOL.[received_date]			AS [received_date]
					, 0								AS [dcp_override]
					, P.price						AS [Billable Amount]
					, P.price						AS [Billable Amount Incl_ VAT]
					, 0								AS [Billable VAT Amount]
			FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL
				INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = WOL.[Work Order No_]
				INNER JOIN EXM_NAVISION.dbo.Examinetics$Pricing P ON P.contract_no = WOH.contract_no
														AND P.type = 'TEST'
														AND P.product_no = @No
			WHERE WOH.No_ IN (
 '765354'
, '775138'
, '785501'
, '786249'
, '786835'
, '788284'
, '788892'
, '790024'
, '790502'
, '790958')
--SELECT * FROM dbo.Examinetics$Pricing WHERE contract_no = '170940' AND product_no = 'ON SITE DATA PROCESS'