use EXM_NAVISION

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

SELECT WOL.[Work Order No_]
		, WOL.[Line No_]
INTO #TBL_TEMP
FROM [Examinetics$Work Order Header] WOH
	INNER JOIN [Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
												AND WOL.TYPE = 'CHARGE'
												AND WOL.No_ = 'HCP BINDER'
WHERE WOH.[Service Start Date] >= '1/1/2025'
	AND WOH.service_type IN ('AUDIO', 'AUDIO NT')
	AND WOH.Lost <> 1

if exists (select  * from tempdb.dbo.sysobjects o
    where o.xtype in ('U')  
   and o.id = object_id(N'tempdb..#FIELDS'))
DROP TABLE #FIELDS;


select * into #FIELDS From 
(values 

  ('156',	'Resource',	'14',	'Resource Group No.',	'Yes',	'',	'Yes')
, ('5050',	'Contact',	'5',	'Address',	'Yes',	'',	'Yes')
, ('5050',	'Contact',	'6',	'Address 2',	'Yes',	'',	'Yes')
, ('5050',	'Contact',	'7',	'City',	'Yes',	'',	'Yes')
, ('5050',	'Contact',	'35',	'Country/Region Code',	'Yes',	'',	'Yes')
, ('5050',	'Contact',	'91',	'ZIP Code',	'Yes',	'',	'Yes')
, ('5050',	'Contact',	'50090',	'Time Zone',	'Yes',	'',	'Yes')
, ('50004',	'Resource Schedule Entry',	'50',	'Class',	'Yes',	'',	'Yes')
, ('50004',	'Resource Schedule Entry',	'60',	'No.',	'Yes',	'',	'Yes')
, ('50004',	'Resource Schedule Entry',	'70',	'Description',	'Yes',	'',	'Yes')
, ('50004',	'Resource Schedule Entry',	'80',	'Date',	'Yes',	'',	'Yes')
, ('50004',	'Resource Schedule Entry',	'90',	'Start Time',	'Yes',	'',	'Yes')
, ('50004',	'Resource Schedule Entry',	'100',	'Stop Time',	'Yes',	'',	'Yes')
, ('50004',	'Resource Schedule Entry',	'110',	'Duration',	'Yes',	'',	'Yes')
, ('50004',	'Resource Schedule Entry',	'120',	'Start Actual',	'Yes',	'',	'Yes')
, ('50004',	'Resource Schedule Entry',	'125',	'Stop Actual',	'Yes',	'',	'Yes')
, ('50004',	'Resource Schedule Entry',	'160',	'Status',	'Yes',	'',	'Yes')
, ('50004',	'Resource Schedule Entry',	'230',	'Screening Stop',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'20',	'Creation Date',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'30',	'Status',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'40',	'Open',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'50',	'Requested',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'60',	'Verbal',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'70',	'Booked',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'80',	'Communicated',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'90',	'Serviced',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'100',	'Reported',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'110',	'Invoiced',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'120',	'Collected',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'130',	'Closed',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'140',	'Cancelled',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'150',	'Lost',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'160',	'Account Administrator',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'170',	'Service Address',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'180',	'Service Address 2',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'190',	'Service City',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'200',	'Service State',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'210',	'Service Post Code',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'220',	'Service Start Date',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'230',	'Service End Date',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'260',	'Customer No.',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'270',	'Customer Name',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'290',	'Primary Unit No.',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'310',	'Resources Requested',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'390',	'Reason Code',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'400',	'Time Zone',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'410',	'Unit Schedule Approval ID',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'420',	'Unit Schedule Approval Date',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'450',	'Travel Records',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'460',	'Travel Needs Booking',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'470',	'Months to Reschedule',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'480',	'Communication Sent',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'490',	'New Customer',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'500',	'Potential Revenue',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'510',	'Prior Work Order No.',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'530',	'Review Customer Comments',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'540',	'Final Screening Times TBD',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'550',	'Status_Date',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'630',	'Requires Spanish',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'640',	'Source',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'650',	'opportunity_key',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'660',	'CDT_done',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'670',	'Service Type',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'810',	'NUT Program',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'820',	'min_unit_required',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'830',	'required_days',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'840',	'required_techs',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'850',	'Prior Provider',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'860',	'Bound Resource',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'870',	'Region No.',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'880',	'Manager Override',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'1000',	'TEMP_backlogwo',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'1010',	'Department Code',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'1020',	'Salesperson Code',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'1030',	'Invoice Ready',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'1040',	'need_call_confirm',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'1050',	'Finance Override',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'1060',	'invoiced_manual',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'1070',	'SSER',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'1080',	'SSER User ID',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'1090',	'SSER Date',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'1100',	'Check Date',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'1110',	'Check User',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'5010',	'Do Not Copy Forward',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'5020',	'Variance',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'5030',	'Travel No.',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'5050',	'Travel Needs Booking',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'6000',	'Tech Assignment Override',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'6010',	'Tech Assignment Reason Code',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'6020',	'tech_assign_mgr_code',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'6030',	'travel_status',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'6040',	'received_date',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'6090',	'Warning',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'6091',	'warning_reason',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'6092',	'warning_chkd_date',	'Yes',	'',	'Yes')
, ('50006',	'Work Order Header',	'6093',	'warning_chkd_by',	'Yes',	'',	'Yes')
, ('50007',	'Work Order Customers',	'10',	'Work Order No.',	'Yes',	'',	'Yes')
, ('50007',	'Work Order Customers',	'30',	'Customer No.',	'Yes',	'',	'Yes')
, ('50007',	'Work Order Customers',	'40',	'Customer Name',	'Yes',	'',	'Yes')
, ('50007',	'Work Order Customers',	'50',	'Bill-to Customer No.',	'Yes',	'',	'Yes')
, ('50007',	'Work Order Customers',	'60',	'Bill-to Customer Name',	'Yes',	'',	'Yes')
, ('50007',	'Work Order Customers',	'80',	'Blank Hearing Cards',	'Yes',	'',	'Yes')
, ('50007',	'Work Order Customers',	'90',	'Spanish Preprinted Cards Required',	'Yes',	'',	'Yes')
, ('50007',	'Work Order Customers',	'100',	'Confirm Sent',	'Yes',	'',	'Yes')
, ('50007',	'Work Order Customers',	'110',	'Prep Sent',	'Yes',	'',	'Yes')
, ('50007',	'Work Order Customers',	'130',	'Prep Note',	'Yes',	'',	'Yes')
, ('50007',	'Work Order Customers',	'140',	'RC Questionnaires',	'Yes',	'',	'Yes')
, ('50007',	'Work Order Customers',	'150',	'Confirm Letter',	'Yes',	'',	'Yes')
, ('50007',	'Work Order Customers',	'160',	'Communicate To',	'Yes',	'',	'Yes')
, ('50007',	'Work Order Customers',	'170',	'Sent To AA',	'Yes',	'',	'Yes')
, ('50007',	'Work Order Customers',	'180',	'Customer PO',	'Yes',	'',	'Yes')
, ('50007',	'Work Order Customers',	'190',	'Confirm Call',	'Yes',	'',	'Yes')
, ('50007',	'Work Order Customers',	'200',	'Caller ID',	'Yes',	'',	'Yes')
, ('50007',	'Work Order Customers',	'210',	'Date Call Checked',	'Yes',	'',	'Yes')
, ('50007',	'Work Order Customers',	'220',	'WO Disposition Date',	'Yes',	'',	'Yes')
, ('50007',	'Work Order Customers',	'230',	'WO Disposition User ID',	'Yes',	'',	'Yes')
, ('50007',	'Work Order Customers',	'240',	'General HQ',	'Yes',	'',	'Yes')
, ('50007',	'Work Order Customers',	'250',	'Worker HQ',	'Yes',	'',	'Yes')
, ('50007',	'Work Order Customers',	'270',	'Dot Book',	'Yes',	'',	'Yes')
, ('50007',	'Work Order Customers',	'280',	'Hearing Booklet',	'Yes',	'',	'Yes')
, ('50007',	'Work Order Customers',	'290',	'OC Med Ques',	'Yes',	'',	'Yes')
, ('50007',	'Work Order Customers',	'300',	'Span Hear Bklt',	'Yes',	'',	'Yes')
, ('50007',	'Work Order Customers',	'310',	'Span RC Quest',	'Yes',	'',	'Yes')
, ('50007',	'Work Order Customers',	'330',	'Span OC Quest',	'Yes',	'',	'Yes')
, ('50007',	'Work Order Customers',	'331',	'post_confirm',	'Yes',	'',	'Yes')
, ('50007',	'Work Order Customers',	'340',	'post_caller',	'Yes',	'',	'Yes')
, ('50007',	'Work Order Customers',	'341',	'post_checked',	'Yes',	'',	'Yes')
, ('50012',	'Work Order Line',	'40',	'No.',	'Yes',	'',	'Yes')
, ('50012',	'Work Order Line',	'60',	'Shift Code',	'Yes',	'',	'Yes')
, ('50012',	'Work Order Line',	'80',	'Quantity',	'Yes',	'',	'Yes')
, ('50012',	'Work Order Line',	'90',	'Unit of Measure',	'Yes',	'',	'Yes')
, ('50012',	'Work Order Line',	'110',	'Price',	'Yes',	'',	'Yes')
, ('50012',	'Work Order Line',	'120',	'Amount',	'Yes',	'',	'Yes')
, ('50012',	'Work Order Line',	'130',	'Service Order No.',	'Yes',	'',	'Yes')
, ('50012',	'Work Order Line',	'140',	'Service Order Line',	'Yes',	'',	'Yes')
, ('50012',	'Work Order Line',	'150',	'Customer No.',	'Yes',	'',	'Yes')
, ('50012',	'Work Order Line',	'160',	'Customer Name',	'Yes',	'',	'Yes')
, ('50012',	'Work Order Line',	'170',	'No. Sold',	'Yes',	'',	'Yes')
, ('50012',	'Work Order Line',	'180',	'No. Scheduled',	'Yes',	'',	'Yes')
, ('50012',	'Work Order Line',	'190',	'No. Serviced',	'Yes',	'',	'Yes')
, ('50012',	'Work Order Line',	'200',	'Description',	'Yes',	'',	'Yes')
, ('50012',	'Work Order Line',	'210',	'Billing Option',	'Yes',	'',	'Yes')
, ('50012',	'Work Order Line',	'220',	'No. Completed',	'Yes',	'',	'Yes')
, ('50012',	'Work Order Line',	'240',	'Shift Date',	'Yes',	'',	'Yes')
, ('50012',	'Work Order Line',	'260',	'Date Completed',	'Yes',	'',	'Yes')
, ('50012',	'Work Order Line',	'270',	'Invoice No.',	'Yes',	'',	'Yes')
, ('50012',	'Work Order Line',	'280',	'No. Invoiced',	'Yes',	'',	'Yes')
, ('50012',	'Work Order Line',	'310',	'Flow Rate',	'Yes',	'',	'Yes')
, ('50012',	'Work Order Line',	'320',	'Department Code',	'Yes',	'',	'Yes')
, ('50012',	'Work Order Line',	'330',	'G/L Account No.',	'Yes',	'',	'Yes')
, ('50012',	'Work Order Line',	'340',	'Division Code',	'Yes',	'',	'Yes')
, ('50012',	'Work Order Line',	'350',	'Invoice Description',	'Yes',	'',	'Yes')
, ('50012',	'Work Order Line',	'370',	'Check Price',	'Yes',	'',	'Yes')
, ('50012',	'Work Order Line',	'380',	'Invoice Ready',	'Yes',	'',	'Yes')
, ('50012',	'Work Order Line',	'381',	'No. Received',	'Yes',	'',	'Yes')
, ('50012',	'Work Order Line',	'382',	'Received Date',	'Yes',	'',	'Yes')
, ('50032',	'travel',	'100',	'Travel No.',	'Yes',	'',	'Yes')
, ('50032',	'travel',	'1500',	'Travel Status',	'Yes',	'',	'Yes')
, ('50032',	'travel',	'2400',	'Approved',	'Yes',	'',	'Yes')
, ('50034',	'Per Diem',	'300',	'Breakfast',	'Yes',	'',	'Yes')
, ('50034',	'Per Diem',	'400',	'Lunch',	'Yes',	'',	'Yes')
, ('50034',	'Per Diem',	'500',	'Dinner',	'Yes',	'',	'Yes')
, ('50034',	'Per Diem',	'600',	'Lodging',	'Yes',	'',	'Yes')
, ('50034',	'Per Diem',	'700',	'comment',	'Yes',	'',	'Yes')
, ('50034',	'Per Diem',	'800',	'breakfast_actual',	'Yes',	'',	'Yes')
, ('50034',	'Per Diem',	'900',	'lunch_actual',	'Yes',	'',	'Yes')
, ('50034',	'Per Diem',	'1000',	'dinner_actual',	'Yes',	'',	'Yes')
, ('50034',	'Per Diem',	'1100',	'lodging_actual',	'Yes',	'',	'Yes')
, ('50034',	'Per Diem',	'1200',	'reason_code',	'Yes',	'',	'Yes')
, ('50034',	'Per Diem',	'1600',	'breakfast_not_paid',	'Yes',	'',	'Yes')
, ('50034',	'Per Diem',	'1700',	'lunch_not_paid',	'Yes',	'',	'Yes')
, ('50034',	'Per Diem',	'1800',	'dinner_not_paid',	'Yes',	'',	'Yes')
, ('50048',	'region_rule',	'200',	'Rule',	'Yes',	'',	'Yes')
, ('50048',	'region_rule',	'400',	'target_priority',	'Yes',	'',	'Yes')
, ('50049',	'region_mgmt',	'120',	'Name',	'Yes',	'',	'Yes')
, ('50049',	'region_mgmt',	'130',	'Type',	'Yes',	'',	'Yes')
, ('50049',	'region_mgmt',	'150',	'Productivity',	'Yes',	'',	'Yes')
, ('50049',	'region_mgmt',	'160',	'Start',	'Yes',	'',	'Yes')
, ('50049',	'region_mgmt',	'170',	'Stop',	'Yes',	'',	'Yes')
, ('50049',	'region_mgmt',	'200',	'AA',	'Yes',	'',	'Yes')

) F ([Table No.], [Table Caption], [Field No.], [Field Caption], [Log Insertion], [Log Modification], [Log Deletion])


select	ce.[Entry No_]
		, case 
			when ce.[Type of Change] = 0 then 'INSERT'
			when ce.[Type of Change] = 1 then 'UPDATE'
			when ce.[Type of Change] = 2 then 'DELETE'
			else '' end as ChangeType
		, o.name
		, F.[Field Caption]
		, CE.[Primary Key Field 1 Value] WO_NO 
		, woh.service_type
		--, woh.status
		--, woh.Invoiced, woh.date_invoiced, woh.[Service Start Date], woh.[Service End Date]
		, woh.[Account Administrator]
		, CE.[Primary Key Field 2 Value] WOL_NO
		,  [Primary Key Field 3 Value] 
		, [Old Value], [New Value]
		, [user id]
		, dateadd(hour, - 5, [Date and Time] ) ChangeDateTime
		, ce.* 
From [Examinetics$Change Log Entry] ce
	join (select * From Object where Type = 1) O on o.id = ce.[Table No_]
	left outer join #FIELDS F  on F.[Table No.] = ce.[Table No_] and f.[Field No.] = ce.[Field No_]
	left outer join [Examinetics$Work Order Header] woh on woh.no_ = ce.[Primary Key Field 1 Value]
	INNER JOIN #TBL_TEMP T ON T.[Work Order No_] = CE.[Primary Key Field 1 Value]
					AND T.[Line No_] = CE.[Primary Key Field 2 Value]
where (		ce.[Table No_] = '50004' -- RSE 
		or	ce.[Table No_] = '50005' -- SSER REPORT
		or	ce.[Table No_] = '50006' -- WOH
		or	ce.[Table No_] = '50007' -- WOC
		or	ce.[Table No_] = '50012' -- WOL
		)
	--and [Primary Key Field 1 Value] = '695839' -- '610550' 
	--and [New Value] = '0'
	--and ce.[Table No_] = '50012'
	AND F.[Field Caption] in ('No. Serviced', 'No. Completed', 'Invoice Ready')
	--and [New Value] = 'HCP BINDER'
	--AND F.[Field Caption] in ('Service end Date') --or F.[Field Caption] in ('Service end Date'))
	--AND F.[Field Caption] = 'Status'
	--AND [Primary Key Field 2 Value] = 40000
	--AND [Primary Key Field 3 Value] IN (70000, 80000, 90000, 100000, 110000, 120000, 130000, 140000, 150000)
	--AND [New Value] = 'Blood: Chem/HDL/CBC/Diff'
	--and dateadd(hour, - 5, [Date and Time] ) > '11/8/2022'
--order by wo_no, ce.[Entry No_] desc 

AND case 
			when ce.[Type of Change] = 0 then 'INSERT'
			when ce.[Type of Change] = 1 then 'UPDATE'
			when ce.[Type of Change] = 2 then 'DELETE'
			else '' end = 'UPDATE'
AND [user id] NOT IN ('TPA\KRIS.SILVER', 'TPA\AMANDA.SINCLAIR', 'TPA\CHRISSIE.TOPPING', 'TPA\ALEXUS.PARKER', 'TPA\INGRID.SINCLAIR', 'TPA\DEE.GASTON', 'TPA\JEREMY.MCBURNEY')
--order by dateadd(hour, - 5, [Date and Time]) desc

--select * from [Examinetics$EXM_ChangeLog] where keyValue = '494714' order by changeLogNo
--SELECT * FROM #TBL_TEMP WHERE [Work Order No_] = '695839'
--SELECT * FROM [Examinetics$Work Order Line] WHERE [Work Order No_] = '695839'

 
--, ('50007',	'Work Order Customers',	'30',	'Customer No.',	'Yes',	'',	'Yes')
--, ('50007',	'Work Order Customers',	'40',	'Customer Name',	'Yes',	'',	'Yes')
--, ('50007',	'Work Order Customers',	'80',	'Blank Hearing Cards',	'Yes',	'',	'Yes')
--, ('50007',	'Work Order Customers',	'90',	'Spanish Preprinted Cards Required',	'Yes',	'',	'Yes')
--, ('50007',	'Work Order Customers',	'140',	'RC Questionnaires',	'Yes',	'',	'Yes')
--, ('50007',	'Work Order Customers',	'160',	'Communicate To',	'Yes',	'',	'Yes')
--, ('50007',	'Work Order Customers',	'240',	'General HQ',	'Yes',	'',	'Yes')
--, ('50007',	'Work Order Customers',	'250',	'Worker HQ',	'Yes',	'',	'Yes')
--, ('50007',	'Work Order Customers',	'270',	'Dot Book',	'Yes',	'',	'Yes')
--, ('50007',	'Work Order Customers',	'280',	'Hearing Booklet',	'Yes',	'',	'Yes')
--, ('50007',	'Work Order Customers',	'290',	'OC Med Ques',	'Yes',	'',	'Yes')
--, ('50007',	'Work Order Customers',	'300',	'Span Hear Bklt',	'Yes',	'',	'Yes')
--, ('50007',	'Work Order Customers',	'310',	'Span RC Quest',	'Yes',	'',	'Yes')
--, ('50007',	'Work Order Customers',	'330',	'Span OC Quest',	'Yes',	'',	'Yes')

--select *
--from dbo.Examinetics$Contact
--where no_ = '264405'