--select * from dbo.batch where wo_no = '555841'
/*
select * from dbo.batch where wo_no = '559284'
select * from dbo.batch where wo_no = '559285'
select * from dbo.batch where wo_no = '559504'
select * from dbo.batch where wo_no = '559574'
select * from dbo.batch where wo_no = '559677'
select * from dbo.batch where wo_no = '560411'
select * from dbo.batch where wo_no = '560412'
select * from dbo.batch where wo_no = '560413'
select * from dbo.batch where wo_no = '560414'
select * from dbo.batch where wo_no = '560415'
select * from dbo.batch where wo_no = '560416'
select * from dbo.batch where wo_no = '560451'
select * from dbo.batch where wo_no = '560452'
select * from dbo.batch where wo_no = '560486'
select * from dbo.batch where wo_no = '560747'
select * from dbo.batch where wo_no = '560899'
select * from dbo.batch where wo_no = '560993'
select * from dbo.batch where wo_no = '561081'
select * from dbo.batch where wo_no = '561176'
select * from dbo.batch where wo_no = '561456'
select * from dbo.batch where wo_no = '561538'
*/

INSERT INTO EXM_NAVISION.dbo.[Examinetics$Work Order Line] 
			([Work Order No_], [Line No_], [Type], [No_], [Shift Code], [Quantity], [Unit of Measure], [Price], [Amount], [Service Order No_], [Service Order Line], [Customer No_]
			, [Customer Name], [No_ Sold], [No_ Scheduled], [No_ Serviced], [Description], [Billing Option], [No_ Completed], [Shift Date], [Date Completed], [Invoice No_]
			, [No_ Invoiced], [flowrate], [department_code], [gl_account_no], [division_code], [invoice_description], [check_price], [invoice_ready], [no_received], [received_date], [dcp_override])
	SELECT	DISTINCT WOH.No_				AS [Work Order No_]
			, 20000							AS [Line No_]
			, 'CHARGE'						AS [Type]
			, 'NOTE'						AS [No_]
			, '' 							AS [Shift Code]
			, 0  							AS [Quantity]	
			, '' 							AS [Unit of Measure]
			, 0								AS [Price]
			, 0								AS [Amount]
			, ''							AS [Service Order No_]
			, 0								AS [Service Order Line]
			, WOH.[Customer No_]			AS [Customer No_]
			, WOH.[Customer Name]			AS [Customer Name]
			, 0								AS [No_ Sold]
			, 1								AS [No_ Scheduled]
			, 1								AS [No_ Serviced]
			, 'Source:  CHS'				AS [Description]
			, 'BILLABLE'					AS [Billing Option]
			, 0								AS [No_ Completed]
			, '1753-01-01 00:00:00.000'		AS [Shift Date]
			, '1753-01-01 00:00:00.000'		AS [Date Completed]
			, ''							AS [Invoice No_]
			, 0								AS [No_ Invoiced]
			, ''							AS [flowrate]
			, WOL.department_code			AS [department_code]
			, WOL.gl_account_no				AS [gl_account_no]
			, WOL.division_code				AS [division_code]
			, 0								AS [invoice_description]
			, 1								AS [check_price]
			, 1								AS [invoice_ready]
			, 0								AS [no_received]
			, '1753-01-01 00:00:00.000'		AS [received_date]
			, 0								AS [dcp_override]

--select woh.No_ as WO_No
--		, convert(varchar, h.CT) + ' tests, Dates: ' + convert(varchar(10), MIN_TEST_DATE, 101) + ' - ' + convert(varchar(10), MAX_TEST_DATE, 101) + ' Recvd. ' + convert(varchar(10), woh.[Service Start Date], 101)


from EXM_NAVISION.dbo.[Examinetics$Work Order Header] woh
	inner join EXM_NAVISION.dbo.[Examinetics$Work Order Line] wol on wol.[Work Order No_] = woh.No_
	--inner join
	--	(
	--		select b.WO_No
	--				, MIN(test_date) as MIN_TEST_DATE
	--				, MAX(test_date) as MAX_TEST_DATE
	--				, count(h.employee_id) as CT
	--		from dbo.hearing h
	--			inner join dbo.BATCH b on b.BATCH_ID = h.BATCH_ID
	--		where b.WO_No = '559284'
	--		group by b.WO_No
	--	) h on h.WO_No = woh.No_ collate Latin1_General_100_CI_AS

where woh.No_ IN (
 '559285'
, '559504'
, '559574'
, '559677'
, '560411'
, '560412'
, '560413'
, '560414'
, '560415'
, '560416'
, '560451'
, '560452'
, '560486'
, '560747'
, '560899'
, '560993'
, '561081'
, '561176'
, '561456'
, '561538'
)

INSERT INTO EXM_NAVISION.dbo.[Examinetics$Work Order Line] 
			([Work Order No_], [Line No_], [Type], [No_], [Shift Code], [Quantity], [Unit of Measure], [Price], [Amount], [Service Order No_], [Service Order Line], [Customer No_]
			, [Customer Name], [No_ Sold], [No_ Scheduled], [No_ Serviced], [Description], [Billing Option], [No_ Completed], [Shift Date], [Date Completed], [Invoice No_]
			, [No_ Invoiced], [flowrate], [department_code], [gl_account_no], [division_code], [invoice_description], [check_price], [invoice_ready], [no_received], [received_date], [dcp_override])

	SELECT	DISTINCT WOH.No_				AS [Work Order No_]
			, 30000							AS [Line No_]
			, 'CHARGE'						AS [Type]
			, 'NOTE'						AS [No_]
			, '' 							AS [Shift Code]
			, 0  							AS [Quantity]	
			, '' 							AS [Unit of Measure]
			, 0								AS [Price]
			, 0								AS [Amount]
			, ''							AS [Service Order No_]
			, 0								AS [Service Order Line]
			, WOH.[Customer No_]			AS [Customer No_]
			, WOH.[Customer Name]			AS [Customer Name]
			, 0								AS [No_ Sold]
			, 1								AS [No_ Scheduled]
			, 1								AS [No_ Serviced]
			, convert(varchar, h.CT) + ' tests, Dates: ' + convert(varchar(10), MIN_TEST_DATE, 101) + ' - ' + convert(varchar(10), MAX_TEST_DATE, 101) + ' Recvd. ' + convert(varchar(10), woh.[Service Start Date], 101)				AS [Description]
			, 'BILLABLE'					AS [Billing Option]
			, 0								AS [No_ Completed]
			, '1753-01-01 00:00:00.000'		AS [Shift Date]
			, '1753-01-01 00:00:00.000'		AS [Date Completed]
			, ''							AS [Invoice No_]
			, 0								AS [No_ Invoiced]
			, ''							AS [flowrate]
			, WOL.department_code			AS [department_code]
			, WOL.gl_account_no				AS [gl_account_no]
			, WOL.division_code				AS [division_code]
			, 0								AS [invoice_description]
			, 1								AS [check_price]
			, 1								AS [invoice_ready]
			, 0								AS [no_received]
			, '1753-01-01 00:00:00.000'		AS [received_date]
			, 0								AS [dcp_override]

from EXM_NAVISION.dbo.[Examinetics$Work Order Header] woh
	inner join EXM_NAVISION.dbo.[Examinetics$Work Order Line] wol on wol.[Work Order No_] = woh.No_
	inner join
		(
			select b.WO_No
					, MIN(test_date) as MIN_TEST_DATE
					, MAX(test_date) as MAX_TEST_DATE
					, count(h.employee_id) as CT
			from dbo.hearing h
				inner join dbo.BATCH b on b.BATCH_ID = h.BATCH_ID
			--where b.WO_No = '559284'
			group by b.WO_No
		) h on h.WO_No = woh.No_ collate Latin1_General_100_CI_AS

where woh.No_ IN (
 '559285'
, '559504'
, '559574'
, '559677'
, '560411'
, '560412'
, '560413'
, '560414'
, '560415'
, '560416'
, '560451'
, '560452'
, '560486'
, '560747'
, '560899'
, '560993'
, '561081'
, '561176'
, '561456'
, '561538'
)


