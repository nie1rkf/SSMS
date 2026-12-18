DECLARE @WO_No	VARCHAR(20)
DECLARE @No		VARCHAR(20)
DECLARE @New_Line_No INT
DECLARE @Customer_No	VARCHAR(20)
DECLARE	@Amount	INT
DECLARE @Description VARCHAR(200)

SET @WO_No = '714297'

SET @Amount = 1

--SET @Description = 'Xray: Chest (PA) with "B" Read Basso,Anthony'

SET @No		= 'HCP BINDER'
SET @New_Line_No = (SELECT COALESCE(MAX([Line No_]), 0) FROM EXM_NAVISION.[dbo].[Examinetics$Work Order Line] WHERE [Work Order No_] = @WO_No) + 10000
SET @Customer_No = (SELECT [Customer No_] FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header]  WHERE No_ = @WO_No)
SELECT * FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line]  WHERE [Work Order No_] = @WO_No

		INSERT INTO EXM_NAVISION.dbo.[Examinetics$Work Order Line] 
					([Work Order No_], [Line No_], [Type], [No_], [Shift Code], [Quantity], [Unit of Measure], [Price], [Amount], [Service Order No_], [Service Order Line], [Customer No_]
					, [Customer Name], [No_ Sold], [No_ Scheduled], [No_ Serviced], [Description], [Billing Option], [No_ Completed], [Shift Date], [Date Completed], [Invoice No_]
					, [No_ Invoiced], [flowrate], [department_code], [gl_account_no], [division_code], [invoice_description], [check_price], [invoice_ready], [no_received], [received_date], [dcp_override]
					, [Billable Amount], [Billable Amount Incl_ VAT], [Billable VAT Amount])
			SELECT	@WO_No							AS [Work Order No_]
					, @New_Line_No					AS [Line No_]
					, 'PANEL'						AS [Type]
					, @No							AS [No_]
					, '' 							AS [Shift Code]
					, 0  							AS [Quantity]	
					, '' 							AS [Unit of Measure]
					, 0								AS [Price]
					, 0								AS [Amount]
					, ''							AS [Service Order No_]
					, 0								AS [Service Order Line]
					, @Customer_No					AS [Customer No_]
					, CONVERT(VARCHAR(30), CON.Name) AS [Customer Name]
					, 0								AS [No_ Sold]
					, @Amount						AS [No_ Scheduled]
					, @Amount						AS [No_ Serviced]
					, 'HCP BINDER' --(SELECT description FROM EXM_NAVISION.dbo.Examinetics$panel WHERE panel_no = @No)	AS [Description]
					--, (SELECT description FROM EXM_NAVISION.dbo.Examinetics$panel WHERE panel_no = @No)	AS [Description]
					, 'NON-BILLABLE'				AS [Billing Option]
					, @Amount						AS [No_ Completed]
					, '1753-01-01 00:00:00.000'		AS [Shift Date]
					, '1753-01-01 00:00:00.000'		AS [Date Completed]
					, ''							AS [Invoice No_]
					, 0								AS [No_ Invoiced]
					, ''							AS [flowrate]
					, '550'							AS [department_code]
					, '4100'						AS [gl_account_no]
					, '50'							AS [division_code]
					, 0								AS [invoice_description]
					, ''							AS [check_price]
					, @Amount						AS [invoice_ready]
					, 0								AS [no_received]
					, '1753-01-01 00:00:00.000'		AS [received_date]
					, 0								AS [dcp_override]
					, 0								AS [Billable Amount]
					, 0								AS [Billable Amount Incl_ VAT]
					, 0								AS [Billable VAT Amount]
			FROM EXM_NAVISION.dbo.Examinetics$Contact CON
			WHERE CON.no_ = @Customer_No

--delete FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line]  WHERE [Work Order No_] = @WO_No and [Line No_] = 80000

--select * from EXM_NAVISION.dbo.Examinetics$panel where panel_no = '12016'
--select * from EXM_NAVISION.dbo.Examinetics$panel where description = 'QLFT'