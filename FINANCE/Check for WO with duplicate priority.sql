USE [EXM_NAVISION]
GO


	if exists (select  * from tempdb.dbo.sysobjects o
		where o.xtype in ('U')  
	   and o.id = object_id(N'tempdb..#TEMP_CRR'))
	DROP TABLE #TEMP_CRR;

	if exists (select  * from tempdb.dbo.sysobjects o
		where o.xtype in ('U')  
	   and o.id = object_id(N'tempdb..#TEMP_UPDATEREGION'))
	DROP TABLE #TEMP_UPDATEREGION;


	select 
	--  RM.[timestamp]		'RM_timestamp'
	  RM.[region_no]		'RM_region_no'
	, RM.[no_series]		'RM_no_series'
	, RM.[name]				'RM_name'
	, RM.[type]				'RM_type'
	, RM.[priority]			'RM_priority'
	, RM.[productivity]		'RM_productivity'
	, RM.[date_start]		'RM_date_start'
	, RM.[date_stop]		'RM_date_stop'
	, RM.[owner]			'RM_owner'
	--, RR.[timestamp]		'RR_timestamp'
	--, RR.[region_no]		'RR_region_no'
	, RR.[type]				'RR_type'
	, RR.[target]			'RR_target'
	, RR.[rule]				'RR_rule'
	, RR.[target_priority]  'RR_target_priority'
	, CRRSVC.RM_SERVICE		'RM_SERVICE'
	--select distinct rr.type 
	into #TEMP_CRR
	from Examinetics$region_mgmt RM 
	join Examinetics$region_rule RR on RM.region_no = RR.region_no
	left outer join 
	(
		select rr.region_no, RR.Target 'RM_SERVICE'
		from Examinetics$region_mgmt RM 
		join Examinetics$region_rule RR on RM.region_no = RR.region_no
		where getdate() between coalesce(nullif(date_start, '17530101'), '19000101') and coalesce(nullif(date_stop, '17530101'), '99991231')
		and rr.type = 'SERVICE'
	) CRRSVC on CRRSVC.region_no = RM.region_no
	where getdate() between coalesce(nullif(date_start, '17530101'), '19000101') and coalesce(nullif(date_stop, '17530101'), '99991231')
	and rr.type in ('STATE', 'ZIPCODE', 'COMPANY', 'CUSTOMER')



--------------------------------------------------------------------------------------


	-- UPDATE LIST 


	;with CTE as
	(
	select WOH.NO_ WO_NO
	, Eight.[8Man]	
	, RESPCLR.RESPCLR 
	, CON.[Company No_] , CON.[Company Name]
	, WOH.[Customer No_], CON.Name
	, WOH.[Service State]
	, WOH.[Service Post Code]
	, WOH.service_type
	, WOH.Status
	, woh.[Open], woh.[Requested], woh.[Verbal], woh.[Written], woh.[Booked], woh.[Communicated], woh.[Serviced], woh.[Reported], woh.[Invoiced], woh.[Collected], woh.[Closed], woh.[Cancelled], woh.[Lost]
	--, WOH.serviced,WOH.reported,WOH.invoiced,WOH.cancelled,WOH.closed ,WOH.lost
	, WOH.[Service Start Date]
	, WOH.[Service End Date]
	, crr.RM_date_start
	, crr.RM_date_stop
	, coalesce(RSVC.RM_SERVICE, 'ALL') 'CurrentRegionService'
	, WOH.region_no 'CurrentRegion'
	, R.Name 'CurrentRegionName'
	, R.priority 'CurrentRegionPriority'
	, coalesce(convert(varchar(10), nullif(r.date_stop , '17530101'), 121), 'Never') 'CurrentRegionEndDate'
	, CRR.RM_SERVICE 'NewRegionService' 
	, CRR.RM_region_no 'NewRegion'
	, CRR.RM_Name 'NewRegionName'
	, CRR.RM_priority 'NewRegionPriority'
	, coalesce(convert(varchar(10), nullif(CRR.RM_date_stop , '17530101'), 121), 'Never') 'NewRegionEndDate'
	, row_number() over(partition by woh.no_ order by CRR.RM_priority, CRR.RM_Region_no) as Ranking 
	, WOH.timestamp		'WOH_timestamp'
	, WOH.[Account Administrator] 'AA'
	, case when RESPCLR.RESPCLR = 'Y' then 'RHOLLEY' else CRR.RM_owner end as RM_owner -- NEW 20171002 - Regardless of region PROSVCS with Panel 00024 belong to RHOLLEY as AA.
	from 
	#TEMP_CRR CRR -- CurrentRegionRules
	join [Examinetics$Work Order Header] WOH 
		LEFT OUTER JOIN 
			(
				select distinct [Work Order No_], 'Y' as '8Man' from [Examinetics$Work ORder Line] where Description LIKE '%8-Man%'
			) Eight ON WOH.[NO_] = Eight.[Work ORder No_]
		LEFT OUTER JOIN				-- NEW 20171002 - Regardless of region PROSVCS with Panel 00024 belong to RHOLLEY as AA.
			(
				select woh.no_ [Work Order No_], 'Y' as RESPCLR 
				from [Examinetics$Work Order Header]  WOH 
				join [Examinetics$Work Order Line] WOL on woh.no_ = wol.[Work Order No_]
				where  woh.service_type = 'PROSVCS' and (wol.type = 'PANEL'  and wol.no_ = '00024')
			) RESPCLR on RESPCLR.[Work Order No_] = woh.no_ 
		join Examinetics$region_mgmt R on R.region_no = woh.region_no
		join [Examinetics$Contact] CON 
				join [Examinetics$Contact] CO
					on co.no_ = con.[Company No_] 
			on WOH.[Customer No_] = CON.NO_
		left outer join 
		(
			select rr.region_no, RR.Target RM_SERVICE
			from Examinetics$region_mgmt RM 
			join Examinetics$region_rule RR on RM.region_no = RR.region_no
			where getdate() between coalesce(nullif(date_start, '17530101'), '19000101') and coalesce(nullif(date_stop, '17530101'), '99991231')
			and rr.type = 'SERVICE'
		) RSVC on RSVC.region_no = R.region_no
	on 
	(
		CRR.RM_SERVICE = woh.service_type 
		or 
		CRR.RM_SERVICE is null 
	)
	and
	(
	   (CRR.RR_TYPE = 'STATE' and WOH.[Service State] = RR_target)
	or (CRR.RR_TYPE = 'ZIPCODE' and left(WOH.[Service Post Code], 5) = RR_target)
	or (CRR.RR_TYPE = 'COMPANY' and CON.[Company No_] = RR_target)
	or (CRR.RR_TYPE = 'CUSTOMER' and WOH.[Customer No_] = RR_target)
	)
	where 	
	service_type in ('AUDIO','MMP','NESS')
	and WOH.serviced = 0 and WOH.reported = 0 and WOH.invoiced = 0 and WOH.cancelled = 0 and WOH.closed = 0 and WOH.lost = 0 
	--and getdate() < coalesce(nullif(woh.[service end date], '17530101'),'99991231')
	--and coalesce(nullif(woh.[service start date], '17530101'), getdate()) > dateadd(year, -1, getdate())
	and woh.[Service Start Date] between coalesce(nullif(crr.RM_date_start, '17530101'),'19000101') and coalesce(nullif(crr.RM_date_stop, '17530101'),'99991231') 
	and con.[Company No_] <> '100001' 
	and co.Inactive = 0 
	and woh.[Service End Date] > getdate() 
	)
	select * into #TEMP_UPDATEREGION
	From cte 

--select * From #TEMP_UPDATEREGION

--;
--select wo_no, newregionpriority From #TEMP_UPDATEREGION
--group by wo_no, newregionpriority
--having count(*) > 1

select * From #TEMP_UPDATEREGION
where wo_no in 
(
	select wo_no From #TEMP_UPDATEREGION
	group by wo_no, newregionpriority
	having count(*) > 1
)
order by wo_no, newregionpriority


