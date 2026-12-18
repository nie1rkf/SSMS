select	AccountingPeriodYear
, tc.[Res_No]
, tc.[Res_Name]
, tc.[Blocked]
, tc.[Res_Group]
, tc.[Res_State]
, sum(tc.[Shift]				) as [Shift]
, sum(tc.[Drive]				) as [Drive]
, sum(tc.[Travel]				) as [Travel]
, sum(tc.[Admin]				) as [Admin]
, sum(tc.[Training]				) as [Training]
, sum(tc.[Maint]				) as [Maint]
, sum(tc.[Tot Prod Hrs]			) as [Tot Prod Hrs]
, sum(tc.[Tot NonProd Hrs]		) as [Tot NonProd Hrs]
, sum(tc.[AT]					) as [AT]
, sum(tc.[ST]					) as [ST]
, sum(tc.[OT]					) as [OT]
, sum(tc.[DT]					) as [DT]
, sum(tc.[Rotation]				) as [Rotation]
, sum(tc.[LOA]					) as [LOA]
, sum(tc.[Holiday]				) as [Holiday]
, sum(tc.[Final_PTO]			) as [Final_PTO]
, sum(tc.[Timecard_PTO]			) as [Timecard_PTO]
, sum(tc.[Prod_Off_PTO]			) as [Prod_Off_PTO]
, sum(tc.[Bereave]				) as [Bereave]
, sum(tc.[Jury]					) as [Jury]
, sum(coalesce(tc.[Night], 0)	) as [Night]
, sum(coalesce(tc.[WE], 0)		) as [WE]


from dbo.NAV_Tech_Timecard_Summary TC
	inner join dbo.Tableau_DimDate D on D.FullDate = tc.WeekOf
where tc.WeekOf >= '12/30/2018'
group by AccountingPeriodYear
, tc.[Res_No]
, tc.[Res_Name]
, tc.[Blocked]
, tc.[Res_Group]
, tc.[Res_State]
order by	AccountingPeriodYear 
		, tc.[Res_Name]