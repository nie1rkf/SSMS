update dbo.[Examinetics$Work Order Line]
set [No_ Serviced] = 28
	, invoice_ready = 28
	, [No_ Completed] = 28
where [Work Order No_] = '553455'
and [Line No_] = 10000


select *
from dbo.[Examinetics$Work Order Line]
where [Work Order No_] = '553455'

DECLARE @WO_No				VARCHAR(20)
DECLARE @Customer_No		VARCHAR(12)
DECLARE @Type				VARCHAR(10)
DECLARE @Product_No		VARCHAR(20)
DECLARE @Quantity			DEC(10,2)


SET @WO_No			= '553455'
SET @Customer_No	= '276022'
SET @Type			= 'PANEL'
SET @Product_No		= '00020'
SET @Quantity		= 17

--SELECT * FROM dbo.Examinetics$panel where panel_no = '00020'

		DECLARE @New_Line_No INT
		SET @New_Line_No = (SELECT COALESCE(MAX([Line No_]), 0) FROM EXM_NAVISION.[dbo].[Examinetics$Work Order Line] WHERE [Work Order No_] = @WO_No) + 10000

		INSERT INTO EXM_NAVISION.dbo.[Examinetics$Work Order Line] 
					([Work Order No_], [Line No_], [Type], [No_], [Shift Code], [Quantity], [Unit of Measure], [Price], [Amount], [Service Order No_], [Service Order Line], [Customer No_]
					, [Customer Name], [No_ Sold], [No_ Scheduled], [No_ Serviced], [Description], [Billing Option], [No_ Completed], [Shift Date], [Date Completed], [Invoice No_]
					, [No_ Invoiced], [flowrate], [department_code], [gl_account_no], [division_code], [invoice_description], [check_price], [invoice_ready], [no_received], [received_date], [dcp_override])
			SELECT	DISTINCT @WO_No					AS [Work Order No_]
					, @New_Line_No					AS [Line No_]
					, @Type							AS [Type]
					, @Product_No					AS [No_]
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
					, @Quantity						AS [No_ Scheduled]
					, @Quantity						AS [No_ Serviced]
					, 'PFT,BP,Pulse'				AS [Description]
					, 'BILLABLE'					AS [Billing Option]
					, @Quantity						AS [No_ Completed]
					, '1753-01-01 00:00:00.000'		AS [Shift Date]
					, '1753-01-01 00:00:00.000'		AS [Date Completed]
					, ''							AS [Invoice No_]
					, 0								AS [No_ Invoiced]
					, ''							AS [flowrate]
					, S.default_department_code		AS [department_code]
					, S.default_gl_account_no		AS [gl_account_no]
					, S.default_division_code		AS [division_code]
					, 0								AS [invoice_description]
					, 1								AS [check_price]
					, @Quantity						AS [invoice_ready]
					, 0								AS [no_received]
					, '1753-01-01 00:00:00.000'		AS [received_date]
					, 0								AS [dcp_override]
			FROM EXM_NAVISION.dbo.Examinetics$Contact CON 
				INNER JOIN EXM_NAVISION.dbo.Examinetics$Option_Settings S ON S.type = 'svctype'
																		AND S.setting = (SELECT service_type FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WHERE no_ = @WO_No)
			where con.No_ = @Customer_No