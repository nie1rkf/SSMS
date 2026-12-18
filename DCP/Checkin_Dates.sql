/*
SELECT	WOH.No_ AS WO_No
		, WOH.service_type
		, S.WO_Status
		, S.Service_Date
		, NULLIF(WOH.received_date, '17530101') AS NAV_Received_Date
		, B.BATCH_ID
		, B.Source_Type
		, B.Source_Detail
		, CASE	WHEN WOH.service_type = 'AUDIO' THEN
				CASE WHEN B.Hearing_Tests_Expected > 0 THEN 'Audio'
					WHEN B.RespFit_Tests_Expected > 0 OR B.Clinic_Visit_Tests_Expected > 0 OR B.Spirometry_Tests_Expected > 0 OR B.Vision_Tests_Expected > 0 THEN 'Special Services' ELSE B.DESCRIPTION END
				WHEN WOH.service_type IN ('MMP', 'XRAY') THEN 'MMP' ELSE B.DESCRIPTION END AS DESCRIPTION
		, B.Date_Created
		, B.Date_Received_DCP
FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN dbo.BATCH B ON B.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
WHERE S.Service_Date BETWEEN '7/25/2021' AND GETDATE()
	AND WOH.service_type IN ('AUDIO', 'MMP', 'XRAY')
	AND S.WO_Status NOT IN ('LOST', 'CANCELLED', 'OPEN', 'REQUESTED', 'VERBAL')
	AND WOH.No_ <> '549498'
	AND WOH.received_date = '2021-08-04 00:00:00.000'
ORDER BY S.Service_Date
		, S.WO_No
		, B.Date_Created
		--, COALESCE(B.Hearing_Tests_Expected, 0) DESC
*/

--select * from dbo.BATCH where WO_No = '549498' order by Date_Created

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	WO_No	VARCHAR(20)
)
INSERT INTO #TBL_TEMP
select woh.No_
from EXM_NAVISION.dbo.[Examinetics$Work Order Header] woh 
	inner join EXM_NAVISION.dbo.uv_WO_Status s on s.WO_No = woh.No_
	inner join EXM_NAVISION.dbo.[Examinetics$Contact] c on c.No_ = woh.[Customer No_]
where c.[Company No_] = '100692'
	and s.Service_Date between '6/1/2021' and '8/31/2021'
	and s.WO_Status not in ('lost', 'cancelled')
	and woh.service_type in ('mmp', 'XRAY')

select	b.WO_No
		, B.BATCH_ID
		, c.THIS_Mod_Usr_Name
		, c.ChangedDate
		, c.Changed_Column
		, c.Changed_Value
		, NULLIF(woh.received_date,'17530101') AS NAV_Receive_Date
		, DATEDIFF(DAY, CONVERT(DATETIME, SUBSTRING(c.Changed_Value, 16, 10)), C.ChangedDate) AS Days_Checked_In_To_Actual_Checked
		, DATEDIFF(DAY, NULLIF(woh.received_date,'17530101'), CONVERT(DATETIME, CONVERT(DATE, C.ChangedDate))) AS Days_NAV_Receive_Date_DCP_Checkin
from DataPipe_MOD.dbo.Batch_Changes c
	inner join dbo.BATCH b on b.BATCH_ID = c.Batch_id
	INNER JOIN #TBL_TEMP T ON T.WO_No = B.WO_No
	inner join EXM_NAVISION.dbo.[Examinetics$Work Order Header] woh on woh.No_ = b.WO_No collate Latin1_General_100_CI_AS
where c.Changed_Column = 'Date_Received_DCP'
	and c.THIS_Mod_Usr_Name = 'lhoadley'
	AND CHARINDEX(''''' changed to ', c.Changed_Value) > 0
	and c.ChangedDate > '8/8/2021'
order by c.ChangedDate
