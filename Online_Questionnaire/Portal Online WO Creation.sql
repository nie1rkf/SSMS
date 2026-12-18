IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	WO_No		VARCHAR(20)
	, ORG9_ID	VARCHAR(12)
	, Service_Order		VARCHAR(20)
	, QUEST_CT	INT
	, Revenue	INT
)

INSERT INTO #TBL_TEMP
select	woh.no_ AS WO_No
		, woh.[Customer No_]	AS ORG9_ID
		, right(b.source_detail, 5) as SO
		, wol.[No_ Completed] AS QUEST_CT
		, WOL.Amount		AS Revenue
from EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
	inner join EXM_NAVISION.dbo.uv_WO_Status s on s.WO_No = woh.No_
	inner join EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL on wol.[Work Order No_] = woh.No_
											and wol.Type = 'PANEL'
											AND WOL.No_ = '00024'
											AND WOL.[No_ Completed] > 0
	INNER JOIN DataPipe_PROD.dbo.BATCH b on b.WO_No = woh.No_ collate Latin1_General_100_CI_AS
										and b.Source_Type = 'ONLINE'
where [Service Start Date] = '4/1/2025'
	and [Service End Date] = '4/30/2025'
	and service_type = 'PROSVCS'
	--AND Modified_By =  'AutoOnClear'
	and reported = 1

	SELECT  DISTINCT
			STUFF((	SELECT DISTINCT ', ' + CONVERT(VARCHAR(10), Service_Order)
					FROM #TBL_TEMP 
					WHERE WO_No = T.WO_No FOR XML PATH('')),1,1,'') AS [Service Order]
			, O9.ORG_NAME AS Facility
			, T.QUEST_CT AS [# Tests]
			, '$' + CONVERT(VARCHAR(20), T.Revenue) AS Revenue
			, T.WO_No AS WO
	FROM #TBL_TEMP T
		INNER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = T.ORG9_ID

ORDER BY WO_No

