/****** Script for SelectTopNRows command from SSMS  ******/
SELECT	[Yr]
		,[Period]
		, count([WO_No]) as wo_ct
		,sum([WOL_Unit_Days]) as [WOL_Unit_Days]
		,sum([WOL_OHS_Days]	) as [WOL_OHS_Days]
		,sum([RPR_revenue]	) as [RPR_revenue]
  FROM [MIS_Reports].[dbo].[Tableau_NAV_RPR_WOs]
  where Service_Type in ('AUDIO', 'COTTON DUST')
  and WO_Status not in ('LOST', 'CANCELLED', 'OPEN', 'REQUESTED', 'VERBAL')
  group by [Yr]
		,[Period]
  order by yr, [Period]