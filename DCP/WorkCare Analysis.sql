--SELECT service_type
--		, avg(Days_Processed) AS Days_Processed
--FROM
--(
	select	woh.No_ AS WO_No
			, c.[Company No_]
			, c.[Company Name]
			, WOH.[Customer Name]
			, WOH.Source
			, WOH.[Service End Date]
			, WOH.service_type
			, H.CurrentFlowStateDateTime
			, H.BaseStateName
			, DATEDIFF(DAY, WOH.[Service End Date], H.CurrentFlowStateDateTime) AS Days_Processed

--select distinct c.[Company No_]
--			, c.[Company Name]
--			, woh.source

	from EXM_NAVISION.dbo.[Examinetics$Work Order Header] woh
		inner join EXM_NAVISION.dbo.Examinetics$Contact c on c.No_ = woh.[Customer No_]
		inner join EXM_NAVISION.dbo.uv_WO_Status s on s.WO_No = woh.No_
		inner join
			(
				SELECT	DISTINCT B.WO_No
						, CONVERT(DATETIME, CONVERT(DATE, E.CurrentFlowStateDateTime)) AS CurrentFlowStateDateTime
						, BS.Name AS BaseStateName
				FROM dbo.EXMFLW_Entities E
					INNER JOIN dbo.BATCH B ON B.BATCH_ID = E.Batch_ID
					INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = E.CurrentBaseStateID
					INNER JOIN
						(
							select	B.WO_No
									, MAX(E.CurrentFlowStateDateTime) AS MAX_CurrentFlowStateDateTime
							FROM dbo.EXMFLW_Entities E
								INNER JOIN dbo.BATCH B ON B.BATCH_ID = E.Batch_ID
							WHERE Table_Ref NOT IN ('BATCH', 'QUESTIONNAIRE')
							GROUP BY B.WO_No
						) M ON M.WO_No = B.WO_No
							AND M.MAX_CurrentFlowStateDateTime = E.CurrentFlowStateDateTime
				WHERE BS.ID = 33
			) h on h.WO_No = woh.No_ COLLATE Latin1_General_100_CI_AS

	where [Service Start Date] between dateadd(year, -1, convert(datetime, convert(date, getdate()))) and convert(datetime, convert(date, getdate()))
		and (c.source = 'WC' or C.[Company No_]= '102113')
		and s.WO_Status NOT IN ('LOST', 'CANCELLED')
		AND WOH.service_type NOT IN ('DATASVCS')
		and woh.service_type in ('xray', 'mmp')
		--and c.[Company No_] = '103180'
	--order by  c.[Company Name]
--) X

