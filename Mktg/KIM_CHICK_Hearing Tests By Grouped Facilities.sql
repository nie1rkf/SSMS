IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

	select	ORG9_ID
			, b.WO_No
			, count(*) as CT
			--, WOL_OHS_Days as OHS_Days
	into #tbl_temp
	from dbo.hearing h
		inner join dbo.BATCH b on b.BATCH_ID = h.BATCH_ID
								and b.WO_No is not null
	where year(TEST_DATE) = 2021
	and ORG9_ID is not null
	and ORG2_ID not in (
 '100000'
, '100001'
, '100001'
, '100001'
, '100001'
, '100010'
, '100010'
, '100010'
, '100020'
, '100030')
	group by ORG9_ID
			, b.WO_No
			--, wo.WOL_OHS_Days

--select	'Van' as WO_Type
--		, sum(case when ct < 30 then 1 else 0 end) as 'Less than 30 People'
--		, sum(case when ct between 30 and 50 then 1 else 0 end) as '30-50'
--		, sum(case when ct between 51 and 100 then 1 else 0 end) as '51-100'
--		, sum(case when ct between 101 and 200 then 1 else 0 end) as '101-200'
--		, sum(case when ct > 200 then 1 else 0 end) as '200+'

--		, sum(case when ct < 30 then OHS_Days else 0 end) as 'Less than 30 People Days'
--		, sum(case when ct between 30 and 50 then OHS_Days else 0 end) as '30-50 Days'
--		, sum(case when ct between 51 and 100 then OHS_Days else 0 end) as '51-100 Days'
--		, sum(case when ct between 101 and 200 then OHS_Days else 0 end) as '101-200 Days'
--		, sum(case when ct > 200 then OHS_Days else 0 end) as '200+ Days'
--from
--(
	select ORG9_ID
			, sum(ct) as Hearing_Tests
			, sum(coalesce(WO.WOL_OHS_Days, 0)) as OHS_Days
	from #tbl_temp t
		left outer join MIS_Reports.dbo.Tableau_NAV_RPR_WOs wo on wo.WO_No = t.WO_No
	--where wo.WOL_OHS_Days is not null
	group by ORG9_ID
) x
union all
select	'Client Submitted' as WO_Type
		, sum(case when ct < 30 then 1 else 0 end) as 'Less than 30 People'
		, sum(case when ct between 30 and 50 then 1 else 0 end) as '30-50'
		, sum(case when ct between 51 and 100 then 1 else 0 end) as '51-100'
		, sum(case when ct between 101 and 200 then 1 else 0 end) as '101-200'
		, sum(case when ct > 200 then 1 else 0 end) as '200+'

		, sum(case when ct < 30 then OHS_Days else 0 end) as 'Less than 30 People Days'
		, sum(case when ct between 30 and 50 then OHS_Days else 0 end) as '30-50 Days'
		, sum(case when ct between 51 and 100 then OHS_Days else 0 end) as '51-100 Days'
		, sum(case when ct between 101 and 200 then OHS_Days else 0 end) as '101-200 Days'
		, sum(case when ct > 200 then OHS_Days else 0 end) as '200+ Days'
from
(
	select ORG9_ID
			, sum(ct) as ct
			, sum(WO.WOL_OHS_Days) as OHS_Days
	from #tbl_temp t
		left outer join MIS_Reports.dbo.Tableau_NAV_RPR_WOs wo on wo.WO_No = t.WO_No
	where wo.WOL_OHS_Days is null
	group by ORG9_ID
) x
