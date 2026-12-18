use EXM_NAVISION

select * From Object where name like '%contact%'

if exists (select  * from tempdb.dbo.sysobjects o
    where o.xtype in ('U')  
   and o.id = object_id(N'tempdb..#FIELDS'))
DROP TABLE #FIELDS;


select * into #FIELDS From 
(values 
  ( '156', 'Resource', '14', 'Resource Group No.', 'Yes', 'Yes', 'Yes') 
, ( '5050', 'Contact', '5', 'Address', 'Yes', 'Yes', 'Yes') 
, ( '5050', 'Contact', '6', 'Address 2', 'Yes', 'Yes', 'Yes') 
, ( '5050', 'Contact', '7', 'City', 'Yes', 'Yes', 'Yes') 
, ( '5050', 'Contact', '35', 'Country/Region Code', 'Yes', 'Yes', 'Yes') 
, ( '5050', 'Contact', '91', 'ZIP Code', 'Yes', 'Yes', 'Yes') 
, ( '5050', 'Contact', '50090', 'Time Zone', 'Yes', 'Yes', 'Yes') 
, ( '50004', 'Resource Schedule Entry', '50', 'Class', 'Yes', 'Yes', 'Yes') 
, ( '50004', 'Resource Schedule Entry', '60', 'No.', 'Yes', 'Yes', 'Yes') 
, ( '50004', 'Resource Schedule Entry', '70', 'Description', 'Yes', 'Yes', 'Yes') 
, ( '50004', 'Resource Schedule Entry', '80', 'Date', 'Yes', 'Yes', 'Yes') 
, ( '50004', 'Resource Schedule Entry', '90', 'Start Time', 'Yes', 'Yes', 'Yes') 
, ( '50004', 'Resource Schedule Entry', '100', 'Stop Time', 'Yes', 'Yes', 'Yes') 
, ( '50004', 'Resource Schedule Entry', '110', 'Duration', 'Yes', 'Yes', 'Yes') 
, ( '50004', 'Resource Schedule Entry', '120', 'Start Actual', 'Yes', 'Yes', 'Yes') 
, ( '50004', 'Resource Schedule Entry', '125', 'Stop Actual', 'Yes', 'Yes', 'Yes') 
, ( '50004', 'Resource Schedule Entry', '160', 'Status', 'Yes', 'Yes', 'Yes') 
, ( '50004', 'Resource Schedule Entry', '230', 'Screening Stop', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '20', 'Creation Date', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '30', 'Status', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '40', 'Open', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '50', 'Requested', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '60', 'Verbal', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '70', 'Booked', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '80', 'Communicated', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '90', 'Serviced', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '100', 'Reported', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '110', 'Invoiced', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '120', 'Collected', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '130', 'Closed', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '140', 'Cancelled', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '150', 'Lost', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '160', 'Account Administrator', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '170', 'Service Address', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '180', 'Service Address 2', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '190', 'Service City', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '200', 'Service State', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '210', 'Service Post Code', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '220', 'Service Start Date', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '230', 'Service End Date', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '260', 'Customer No.', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '270', 'Customer Name', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '290', 'Primary Unit No.', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '310', 'Resources Requested', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '390', 'Reason Code', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '400', 'Time Zone', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '410', 'Unit Schedule Approval ID', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '420', 'Unit Schedule Approval Date', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '450', 'Travel Records', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '460', 'Travel Needs Booking', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '470', 'Months to Reschedule', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '480', 'Communication Sent', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '490', 'New Customer', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '500', 'Potential Revenue', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '510', 'Prior Work Order No.', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '530', 'Review Customer Comments', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '540', 'Final Screening Times TBD', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '550', 'Status_Date', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '630', 'Requires Spanish', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '640', 'Source', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '650', 'opportunity_key', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '660', 'CDT_done', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '670', 'Service Type', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '810', 'NUT Program', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '820', 'min_unit_required', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '830', 'required_days', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '840', 'required_techs', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '850', 'Prior Provider', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '860', 'Bound Resource', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '870', 'Region No.', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '880', 'Manager Override', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '1000', 'TEMP_backlogwo', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '1010', 'Department Code', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '1020', 'Salesperson Code', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '1030', 'Invoice Ready', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '1040', 'need_call_confirm', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '1050', 'Finance Override', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '1060', 'invoiced_manual', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '1070', 'SSER', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '1080', 'SSER User ID', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '1090', 'SSER Date', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '1100', 'Check Date', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '1110', 'Check User', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '5010', 'Do Not Copy Forward', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '5020', 'Variance', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '5030', 'Travel No.', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '5050', 'Travel Needs Booking', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '6000', 'Tech Assignment Override', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '6010', 'Tech Assignment Reason Code', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '6020', 'tech_assign_mgr_code', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '6030', 'travel_status', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '6040', 'received_date', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '6090', 'Warning', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '6091', 'warning_reason', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '6092', 'warning_chkd_date', 'Yes', 'Yes', 'Yes') 
, ( '50006', 'Work Order Header', '6093', 'warning_chkd_by', 'Yes', 'Yes', 'Yes') 
, ( '50007', 'Work Order Customers', '100', 'Confirm Sent', 'Yes', 'Yes', 'Yes') 
, ( '50007', 'Work Order Customers', '110', 'Prep Sent', 'Yes', 'Yes', 'Yes') 
, ( '50012', 'Work Order Line', '40', 'No.', 'Yes', 'Yes', 'Yes') 
, ( '50012', 'Work Order Line', '60', 'Shift Code', 'Yes', 'Yes', 'Yes') 
, ( '50012', 'Work Order Line', '80', 'Quantity', 'Yes', 'Yes', 'Yes') 
, ( '50012', 'Work Order Line', '90', 'Unit of Measure', 'Yes', 'Yes', 'Yes') 
, ( '50012', 'Work Order Line', '110', 'Price', 'Yes', 'Yes', 'Yes') 
, ( '50012', 'Work Order Line', '120', 'Amount', 'Yes', 'Yes', 'Yes') 
, ( '50012', 'Work Order Line', '130', 'Service Order No.', 'Yes', 'Yes', 'Yes') 
, ( '50012', 'Work Order Line', '140', 'Service Order Line', 'Yes', 'Yes', 'Yes') 
, ( '50012', 'Work Order Line', '150', 'Customer No.', 'Yes', 'Yes', 'Yes') 
, ( '50012', 'Work Order Line', '160', 'Customer Name', 'Yes', 'Yes', 'Yes') 
, ( '50012', 'Work Order Line', '170', 'No. Sold', 'Yes', 'Yes', 'Yes') 
, ( '50012', 'Work Order Line', '180', 'No. Scheduled', 'Yes', 'Yes', 'Yes') 
, ( '50012', 'Work Order Line', '190', 'No. Serviced', 'Yes', 'Yes', 'Yes') 
, ( '50012', 'Work Order Line', '200', 'Description', 'Yes', 'Yes', 'Yes') 
, ( '50012', 'Work Order Line', '210', 'Billing Option', 'Yes', 'Yes', 'Yes') 
, ( '50012', 'Work Order Line', '220', 'No. Completed', 'Yes', 'Yes', 'Yes') 
, ( '50012', 'Work Order Line', '240', 'Shift Date', 'Yes', 'Yes', 'Yes') 
, ( '50012', 'Work Order Line', '260', 'Date Completed', 'Yes', 'Yes', 'Yes') 
, ( '50012', 'Work Order Line', '270', 'Invoice No.', 'Yes', 'Yes', 'Yes') 
, ( '50012', 'Work Order Line', '280', 'No. Invoiced', 'Yes', 'Yes', 'Yes') 
, ( '50012', 'Work Order Line', '310', 'Flow Rate', 'Yes', 'Yes', 'Yes') 
, ( '50012', 'Work Order Line', '320', 'Department Code', 'Yes', 'Yes', 'Yes') 
, ( '50012', 'Work Order Line', '330', 'G/L Account No.', 'Yes', 'Yes', 'Yes') 
, ( '50012', 'Work Order Line', '340', 'Division Code', 'Yes', 'Yes', 'Yes') 
, ( '50012', 'Work Order Line', '350', 'Invoice Description', 'Yes', 'Yes', 'Yes') 
, ( '50012', 'Work Order Line', '370', 'Check Price', 'Yes', 'Yes', 'Yes') 
, ( '50012', 'Work Order Line', '380', 'Invoice Ready', 'Yes', 'Yes', 'Yes') 
, ( '50012', 'Work Order Line', '381', 'No. Received', 'Yes', 'Yes', 'Yes') 
, ( '50012', 'Work Order Line', '382', 'Received Date', 'Yes', 'Yes', 'Yes') 
, ( '50032', 'travel', '100', 'Travel No.', 'Yes', 'Yes', 'Yes') 
, ( '50032', 'travel', '1500', 'Travel Status', 'Yes', 'Yes', 'Yes') 
, ( '50032', 'travel', '2400', 'Approved', 'Yes', 'Yes', 'Yes') 
, ( '50034', 'Per Diem', '300', 'Breakfast', 'Yes', 'Yes', 'Yes') 
, ( '50034', 'Per Diem', '400', 'Lunch', 'Yes', 'Yes', 'Yes') 
, ( '50034', 'Per Diem', '500', 'Dinner', 'Yes', 'Yes', 'Yes') 
, ( '50034', 'Per Diem', '600', 'Lodging', 'Yes', 'Yes', 'Yes') 
, ( '50034', 'Per Diem', '700', 'comment', 'Yes', 'Yes', 'Yes') 
, ( '50034', 'Per Diem', '800', 'breakfast_actual', 'Yes', 'Yes', 'Yes') 
, ( '50034', 'Per Diem', '900', 'lunch_actual', 'Yes', 'Yes', 'Yes') 
, ( '50034', 'Per Diem', '1000', 'dinner_actual', 'Yes', 'Yes', 'Yes') 
, ( '50034', 'Per Diem', '1100', 'lodging_actual', 'Yes', 'Yes', 'Yes') 
, ( '50034', 'Per Diem', '1200', 'reason_code', 'Yes', 'Yes', 'Yes') 
, ( '50034', 'Per Diem', '1600', 'breakfast_not_paid', 'Yes', 'Yes', 'Yes') 
, ( '50034', 'Per Diem', '1700', 'lunch_not_paid', 'Yes', 'Yes', 'Yes') 
, ( '50034', 'Per Diem', '1800', 'dinner_not_paid', 'Yes', 'Yes', 'Yes') 
, ( '50048', 'region_rule', '200', 'Rule', 'Yes', 'Yes', 'Yes') 
, ( '50048', 'region_rule', '400', 'target_priority', 'Yes', 'Yes', 'Yes') 
, ( '50049', 'region_mgmt', '120', 'Name', 'Yes', 'Yes', 'Yes') 
, ( '50049', 'region_mgmt', '130', 'Type', 'Yes', 'Yes', 'Yes') 
, ( '50049', 'region_mgmt', '150', 'Productivity', 'Yes', 'Yes', 'Yes') 
, ( '50049', 'region_mgmt', '160', 'Start', 'Yes', 'Yes', 'Yes') 
, ( '50049', 'region_mgmt', '170', 'Stop', 'Yes', 'Yes', 'Yes') 
, ( '50049', 'region_mgmt', '200', 'AA', 'Yes', 'Yes', 'Yes') 
) F ([Table No.], [Table Caption], [Field No.], [Field Caption], [Log Insertion], [Log Modification], [Log Deletion])


--select * From Object where name like '%resource sch%'
--select * From Object where name like '%SSER%'




select ce.[Entry No_]
, case 
	when ce.[Type of Change] = 0 then 'INSERT'
	when ce.[Type of Change] = 1 then 'UPDATE'
	when ce.[Type of Change] = 2 then 'DELETE'
	else '' 
  end as ChangeType
,  o.name, F.[Field Caption]
, [Primary Key Field 1 Value] WO_NO 
, woh.service_type
--, woh.status
--, woh.Invoiced, woh.date_invoiced, woh.[Service Start Date], woh.[Service End Date]
, woh.[Account Administrator]
, [Primary Key Field 2 Value] WOL_NO
, [Old Value], [New Value]
, [user id]
, dateadd(hour, - 5, [Date and Time] ) ChangeDateTime
, ce.* 
--select top 100 * 
--select distinct [table no_], o.name
--select distinct woh.no_ 
From [Examinetics$Change Log Entry] ce
join ( select * From Object where Type = 1) O on o.id = ce.[Table No_]
left outer join #FIELDS F  on F.[Table No.] = ce.[Table No_] and f.[Field No.] = ce.[Field No_]
left outer join [Examinetics$Work Order Header] woh on woh.no_ = ce.[Primary Key Field 1 Value]
where 
(
	ce.[Table No_] = '50006'
	or
	ce.[Table No_] = '50012'
	or 
	ce.[Table No_] = '50004' -- RSE 
	or 
	ce.[Table No_] = '50005' -- SSER REPORT
)
--and dateadd(hour, -5 , [Date and Time]) between '20180531 0:00' and '20180531 17:00' 
--and ce.[Primary Key Field 1 Value] in ('471517','471521','471179','471520','471522')
--and ce.[User ID] = 'TPA\STEPHANIE.FEW'
--471517 – Arconic
--471521 – Domtar
--471179 – Crown cork
--471520 – Domtar
--471522 – Lockheed Martin
--and convert(date, dateadd(hour, -5 , [Date and Time])) = '20180531'  
--and convert(date, dateadd(hour, -5 , [Date and Time])) between  '20180401'  and getdate()
-- and convert(date, dateadd(hour, -5 , [Date and Time])) > '20180401'  
 and [Primary Key Field 1 Value] = '498253' 
--and 
--(
--    [Field Caption] like '%No. Serviced%'
--or  [Field Caption] like '%No. Completed%'
----or  [Field Caption] like '%No. Invoiced%'
--or  [Field Caption] like '%Invoice Ready%'
----    [Field Caption] like '%Invoice%'
----or  [Field Caption] like '%status%'
----or  [Field Caption] like '%close%'
--)
--and [Date and Time] >= '20180710 10:00'
order by wo_no, ce.[Entry No_] desc 


select no_ From Examinetics$Contact where name like '%l-3%' and type in (0,2) order by type, no_

select * From Examinetics$Contact where [Company No_] = '110398'
select NO_ From Examinetics$Contact where [Company No_] = '110398' 





select * 
From Examinetics$EXM_ChangeLog 
where 
keyValue in (select NO_ From Examinetics$Contact where [Company No_] = '110398' )
-- = '448855' 
and 
changeDateTime > '20180401'
order by changeLogNo desc 



select * From object 
where type = 1
and name like '%FIEL%'
order by name 

select * From object 
where type = 8
and name like '%FIEL%'
order by name 






--select ce.[User ID], o.name, [Primary Key Field 1 Value], f.[Field Caption], count(*) 
select ce.[User ID], o.name, f.[Field Caption], count(*) 
From [Examinetics$Change Log Entry] ce
join ( select * From Object where Type = 1) O on o.id = ce.[Table No_]
left outer join #FIELDS F  on F.[Table No.] = ce.[Table No_] and f.[Field No.] = ce.[Field No_]
where ce.[Table No_] in ('50006', '50012')
and dateadd(hour, -5 , [Date and Time]) between '20180531 13:00' and '20180531 17:00' 
and [Field Caption] like '%Invoice%'
--group by ce.[User ID], o.name, [Primary Key Field 1 Value], f.[Field Caption]
group by ce.[User ID], o.name, f.[Field Caption]
--order by 4,1,2,3,count(*) desc 
order by 3,1,2,count(*) desc 


TPA\MADISON.HEATH	842
TPA\MEGHAN.MURPHY	512
TPA\LORRIE.TROUT	500
TPA\JASON.SHERMAN	287
TPA\APRIL.PARKER	209
TPA\JENSLEY	189
TPA\RHOLLEY	155
TPA\BILLIE.WIGGS	136
TPA\LASHAUNDA.JACKSON	123
TPA\RANDALL.BOURNE	104
TPA\KEVIN.WILLIAMS	98
TPA\DOUG.DOWN	94
TPA\RENO.BIANCO	70
TPA\DBATSON	69
TPA\CHERYL.JOSEPH	61
TPA\ZACH.KIRMSE	57
TPA\MICHELLE.MARCUM	54
TPA\AHEADY	36
TPA\RANDI.SHAW	30
TPA\JAMES.POWELL	27
TPA\BPRATT	26
TPA\JORDAN.BUNCE	24
TPA\KBANDEL	23
TPA\CBLOYER	20
TPA\JOE.GAYOSSO	19
TPA\DORIS.JOHNSON	16
TPA\SARAH.SLEDD	15
TPA\FBOHANNON	4
TPA\DBACHMAN	3
TPA\LHOADLEY	3


--select * from [Examinetics$Change Log Entry]

--select [BLOB Reference] --, convert(varchar(max), [BLOB Reference] )
--From Object where name like '%fiel%'
--and [BLOB Reference] is not null 

-- deleted WOs in 2018 
	select ce.[Entry No_]
	, case 
		when ce.[Type of Change] = 0 then 'INSERT'
		when ce.[Type of Change] = 1 then 'UPDATE'
		when ce.[Type of Change] = 2 then 'DELETE'
		else '' end as ChangeType

	,  o.name, F.[Field Caption]
	, [Primary Key Field 1 Value] WO_NO 
	, woh.service_type
	, woh.status
	--, woh.Invoiced, woh.date_invoiced, woh.[Service Start Date], woh.[Service End Date]
	, woh.[Account Administrator]
	, [Primary Key Field 2 Value] WOL_NO
	, [Old Value], [New Value]
	, [user id]
	, dateadd(hour, - 5, [Date and Time] ) ChangeDateTime
	, ce.* 
	-- select distinct ce.[User ID], ce.[Primary Key Field 1 Value] 
	From [Examinetics$Change Log Entry] ce
	join ( select * From Object where Type = 1) O on o.id = ce.[Table No_]
	left outer join #FIELDS F  on F.[Table No.] = ce.[Table No_] and f.[Field No.] = ce.[Field No_]
	left outer join [Examinetics$Work Order Header] woh on woh.no_ = ce.[Primary Key Field 1 Value]
	where 
	(
		ce.[Table No_] = '50006'
		--or
		--ce.[Table No_] = '50012'
	)
	and ce.[Type of Change] = 2
	--and dateadd(hour, -5 , [Date and Time]) between '20180531 0:00' and '20180531 17:00' 
	and convert(date, dateadd(hour, -5 , [Date and Time])) >= '20180101' -- '20180531'  
	--and [Field Caption] like '%Invoice%'
	order by wo_no, ce.[Entry No_] desc 





-------------------------------------------------------------------------------------------------------------




select ce.[Entry No_]
, case 
	when ce.[Type of Change] = 0 then 'INSERT'
	when ce.[Type of Change] = 1 then 'UPDATE'
	when ce.[Type of Change] = 2 then 'DELETE'
	else '' 
  end as ChangeType
,  o.name, F.[Field Caption]
, [Primary Key Field 1 Value] WO_NO 
, woh.service_type
--, woh.status
--, woh.Invoiced, woh.date_invoiced, woh.[Service Start Date], woh.[Service End Date]
, woh.[Account Administrator]
, [Primary Key Field 2 Value] WOL_NO
, [Old Value], [New Value]
, [user id]
, dateadd(hour, - 5, [Date and Time] ) ChangeDateTime
, ce.* 
--select distinct woh.no_ 
From [Examinetics$Change Log Entry] ce
join ( select * From Object where Type = 1) O on o.id = ce.[Table No_]
left outer join #FIELDS F  on F.[Table No.] = ce.[Table No_] and f.[Field No.] = ce.[Field No_]
left outer join [Examinetics$Work Order Header] woh on woh.no_ = ce.[Primary Key Field 1 Value]
where 
[Primary Key Field 1 Value] = '429327' 
and
(
	ce.[Table No_] = '50006'
	--or
	--ce.[Table No_] = '50012'
)
and 
(
    [Field Caption] like '%new cu%'
)
order by wo_no, o.name, ce.[Entry No_] desc 





select ce.[Entry No_]
, case 
	when ce.[Type of Change] = 0 then 'INSERT'
	when ce.[Type of Change] = 1 then 'UPDATE'
	when ce.[Type of Change] = 2 then 'DELETE'
	else '' 
  end as ChangeType
,  o.name, F.[Field Caption]
, [Primary Key Field 1 Value] Contact_NO 
, [Primary Key Field 2 Value] 
, [Old Value], [New Value]
, [user id]
, dateadd(hour, - 5, [Date and Time] ) ChangeDateTime
, ce.* 
From [Examinetics$Change Log Entry] ce
join ( select * From Object where Type = 1) O on o.id = ce.[Table No_]
left outer join #FIELDS F  on F.[Table No.] = ce.[Table No_] and f.[Field No.] = ce.[Field No_]
where 
--[Primary Key Field 1 Value] = '' 
--and
(
	o.name like '%contact%'
	--or
	--ce.[Table No_] = '50012'
)
--and 
--(
--    [Field Caption] like '%salesp%'
--)
and [Primary Key Field 1 Value] -- = '265043'
in (select NO_ From Examinetics$Contact where [Company No_] = '110398' )
order by ce.[Entry No_]  desc 



select no_, name, address, [E-Mail], [E-Mail 2], last_modified_by, * From Examinetics$Contact where no_ 
in (select NO_ From Examinetics$Contact where [Company No_] = '110398' )







select * From Examinetics$EXM_ChangeLog where keyValue = '429327' and fieldName = 'New Customer' order by changeLogNo desc 

--select distinct tableName From Examinetics$EXM_ChangeLog 
--select top 100 * from Examinetics$EXM_ChangeLog where tableName = 'contact' --and fieldName like '%sales%' 
--order by changeLogNo desc 
--select * From Examinetics$EXM_ChangeLog where keyValue = '' and fieldName like '%sales%' order by changeLogNo desc 

--select * 
--from Examinetics$EXM_ChangeLog where tableName = 'work order header' and fieldName like '%sales%' 
--and keyValue in (select woh.no_ from [Examinetics$Work Order Header] woh join Examinetics$Contact con on con.no_ = woh.[Customer No_] where con.[Company No_] = '100919' )
--and newvalue <> oldValue 
--and not (newvalue = '' and oldValue = 'n/a')
--order by changeLogNo desc 

--select * 
--from Examinetics$EXM_ChangeLog where tableName = 'work order header' and fieldName like '%sales%' 
--and keyValue in (select woh.no_ from [Examinetics$Work Order Header] woh join Examinetics$Contact con on con.no_ = woh.[Customer No_] where con.[Company No_] = '111767' )
--and newvalue <> oldValue 
--and not (newvalue = '' and oldValue = 'n/a')
--order by changeLogNo desc 


--Update the NAVISION.dbo.[Examinetics$Work Order Header] table [New Customer] field from "EXISTING" TO "NEW" on any WO's that fall into 5 categories shown in the T-SQL






select *
From [Examinetics$Change Log Entry] ce
join ( select * From Object where Type = 1) O on o.id = ce.[Table No_]
left outer join #FIELDS F  on F.[Table No.] = ce.[Table No_] and f.[Field No.] = ce.[Field No_]
left outer join [Examinetics$Work Order Header] woh on woh.no_ = ce.[Primary Key Field 1 Value]

where [Primary Key Field 1 Value] = '442358'


select *
from dbo.[Examinetics$Resource Schedule Entry]
where [Work Order No_] = '480213'

select ce.[Entry No_]
		, woh.No_ as WO_No
, case 
	when ce.[Type of Change] = 0 then 'INSERT'
	when ce.[Type of Change] = 1 then 'UPDATE'
	when ce.[Type of Change] = 2 then 'DELETE'
	else '' 
  end as ChangeType
,  o.name
, F.[Field Caption]
--, [Primary Key Field 1 Value] WO_NO 
, woh.service_type
--, woh.status
--, woh.Invoiced, woh.date_invoiced, woh.[Service Start Date], woh.[Service End Date]
, woh.[Account Administrator]
--, [Primary Key Field 2 Value] WOL_NO
--, wol.Description
, [Old Value], [New Value]
, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) AS RPR_revenue
, [user id]
, dateadd(hour, - 5, [Date and Time] ) ChangeDateTime
--, ce.* 
--select top 100 * 
--select distinct [table no_], o.name
--select distinct woh.no_ 
From [Examinetics$Change Log Entry] ce
join ( select * From Object where Type = 1) O on o.id = ce.[Table No_]
left outer join #FIELDS F  on F.[Table No.] = ce.[Table No_] and f.[Field No.] = ce.[Field No_]
left outer join [Examinetics$Work Order Header] woh on woh.no_ = ce.[Primary Key Field 1 Value]
left outer join [Examinetics$Work Order Line] wol on wol.[Work Order No_] = ce.[Primary Key Field 1 Value]
												and wol.[Line No_] = ce.[Primary Key Field 2 Value]

where o.name = 'Resource Schedule Entry'
	--and dateadd(hour, - 5, [Date and Time]) > '11/12/2018'
	--and woh.[Account Administrator] = 'DOUG.DOWN'
	and woh.No_ = '480213'
order by [Date and Time] 
		, [Field Caption]
--in (select NO_ From Examinetics$Contact where [Company No_] = '110398' )





select * from dbo.uv_WO_Status where WO_No = '447336'








