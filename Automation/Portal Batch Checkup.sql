IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	WO_No	VARCHAR(20)
	, WOL_Total	INT
	, WOL_BATCH_ID	VARCHAR(20)
	, REAL_WO	VARCHAR(20)
)
DECLARE @WO_No		VARCHAR(20)
DECLARE @WOL_Total	INT
DECLARE @WOL_BATCH_ID	VARCHAR(20)
DECLARE @REAL_WO		VARCHAR(20)

--INSERT INTO #TBL_TEMP
--SELECT TOP 1 
--		@WO_No = WO_No
--		, @WOL_Total = WOL_Total
--		, @WOL_BATCH_ID = WOL_BATCH_ID
--		, @REAL_WO = REAL_WO
select *
FROM
(
select	distinct wol.[Work Order No_] AS WO_No
		, woh.[Service Start Date]
		, b1.Name_Owner
		, B1.BaseName
		, b1.WO_No as BB_WO_No
		, B1.HEARING_CT
		, WOL.[No_ Completed] AS WOL_Completed
		, CASE WHEN WOH.Reported = 1 AND woh.Closed = 0 THEN 'REPORTED' ELSE S.WO_Status END AS WO_Status
		, wol.Type
		, wol.no_
		, RIGHT(WOL.Description, 7) AS WOL_BATCH_ID
		, B1.BATCH_ID AS BB_BATCH_ID
		, WOL.[Billing Option]
		, WOL.[Customer No_]
		, B1.BaseStateID
		, woh.Invoiced

--UPDATE WOL
--SET [No_ Scheduled]		= B1.HEARING_CT
--	, [No_ Serviced]	= B1.HEARING_CT
--	, invoice_ready		= B1.HEARING_CT
--	, [No_ Completed]	= B1.HEARING_CT
--	, Amount = price *	B1.HEARING_CT

--UPDATE WOH
--	SET Serviced			= 1
--	, date_serviced		= COALESCE(NULLIF(date_serviced, '17530101'), CONVERT(DATE, GETDATE())) 
--	, Reported			= 1
--	, date_reported		= COALESCE(NULLIF(date_reported, '17530101'), CONVERT(DATE, GETDATE())) 
--	, Status			= 'REPORTED'
--	, Modified_Date		= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
--	, Modified_By		= SYSTEM_USER
--==================================================================================================================
-- WOL.[Billing Option] = 'NON-BILLABLE' - CLOSE OUT
--==================================================================================================================
--UPDATE WOH
--SET Closed			= 1
--	, date_closed	= COALESCE(NULLIF(date_reported, '17530101'), CONVERT(DATE, GETDATE())) 
--	, Status		= 'CLOSED'
--	, Modified_Date	= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
--	, Modified_By	= SYSTEM_USER
--select wol.*
From EXM_NAVISION.dbo.[Examinetics$Work Order Header] woh
	INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER joiN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
															--AND WOL.Type = 'TEST'
															--AND WOL.No_ = '5033'
															--AND WOL.Type = 'CHARGE'
															--AND WOL.No_ = 'NOTE'
														AND WOL.Type = 'PANEL'
														AND WOL.No_ = '00200'
	inner JOIN
		(
			SELECT	B.WO_No
					, B.BATCH_ID
					, B.Name_Owner
					, BS.ID		AS BaseStateID
					, BS.Name AS BaseName
					, COUNT(H.EMPLOYEE_ID) HEARING_CT
			FROM dbo.BATCH B 
				LEFT OUTER JOIN dbo.HEARING H ON H.BATCH_ID = B.BATCH_ID
				LEFT OUTER JOIN dbo.EXMFLW_Entities E 
						INNER JOIN dbo.EXMFLW_BaseStates bs on bs.id = e.CurrentBaseStateID
															--and bs.id = 33
					ON E.Batch_ID = B.BATCH_ID
					 AND E.Table_Ref = 'HEARING'
			where Date_Created > '1/1/2026'
			GROUP BY B.WO_No
					, BS.ID	
					, BS.Name
					, B.BATCH_ID
					, B.Name_Owner
		) B1 ON 1=1
				and B1.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
			   and  B1.BATCH_ID = RIGHT(WOL.Description, 7) COLLATE Latin1_General_100_CI_AS
where 1=1
	and [Account Administrator] IN ('JESSICA.BUTLER' )     --'SVCDATA.CREATEWO'  -- 'LHOADLEY' --'JESSICA.BUTLER' 
	and [Service Start Date] = '11/1/2026'
	and [Service End Date] = '11/30/2026'
	and  CASE WHEN WOH.Reported = 1 AND woh.Closed = 0 THEN 'REPORTED' ELSE S.WO_Status END NOT IN ('REPORTED', 'CLOSED', 'LOST')
	--and WOL.[Billing Option] = 'NON-BILLABLE'
	--and WOL.[Billing Option] = 'CANCELLED'
--and woh.No_ <> b1.WO_No COLLATE Latin1_General_100_CI_AS
	--AND WOH.No_ in ('790833')
	--And RIGHT(WOL.Description, 7) = '5041563'
	--and B1.BaseStateID = 33
	--and HEARING_CT <> WOL.[No_ Completed]
	--and WOL.[No_ Completed] = 0
--	and woh.No_ in ( 

) X
	--where WO_No <> BB_WO_No COLLATE Latin1_General_100_CI_AS
		
		--where HEARING_CT <> WOL_Completed
		--and X.BaseStateID = 33
		--and WO_No not in ('630464', '630719', '630960')
--where COMPLETED_CT = BATCH_CT

ORDER BY WO_No, WOL_BATCH_ID
--ORDER BY WOL_BATCH_ID

	--	select * from dbo.BATCH where wo_no = '792429'
	--select * from dbo.BATCH where BATCH_ID = '5122223'
--SELECT	EntityID
--FROM
--(
--	SELECT	E.ID AS EntityID
--			, ROW_NUMBER() OVER (PARTITION BY B.WO_No ORDER BY BS.State_Comparison_Weight) AS ROWNO
--	FROM dbo.EXMFLW_Entities E
--				INNER JOIN dbo.EXMFLW_BaseStates BS on BS.ID = E.CurrentBaseStateID
--	WHERE E.EntityTypeID <> 1
--) X
--WHERE ROWNO = 1

--	select org9_id, count(*) from dbo.hearing where BATCH_ID = '5043333' group by org9_id
	--	select * from dbo.BATCH where WO_No = '792186'
	--	select * from dbo.BATCH where BATCH_ID = '5120821'
	--	select * from dbo.hearing where BATCH_ID = '5074039'
	--	select * from dbo.BATCH where BATCH_ID = '5068058'
	--	select * from dbo.hearing where BATCH_ID = '5089881'

--	update dbo.BATCH set MOD_DATE_TIME = GETDATE(), MOD_USR_NAME = SYSTEM_USER, WO_No = '766793' where BATCH_ID = '5075782'

			--SELECT	B.WO_No
			--		, B.BATCH_ID
			--		, COUNT(H.EMPLOYEE_ID) HEARING_CT
			--FROM dbo.BATCH B 
			--	LEFT OUTER JOIN dbo.HEARING H ON H.BATCH_ID = B.BATCH_ID
			--	INNER JOIN dbo.EXMFLW_Entities E 
			--			INNER JOIN dbo.EXMFLW_BaseStates bs on bs.id = e.CurrentBaseStateID
			--												--and bs.id = 33
			--		ON E.Batch_ID = B.BATCH_ID
			--		 AND E.Table_Ref = 'HEARING'
			--where Date_Created > '1/1/2025'
			--and b.WO_No = '756208'
			--GROUP BY B.WO_No
			--		, B.BATCH_ID

			--select *
			--from dbo.QUESTIONNAIRE x
			--	inner join dbo.BATCH b on b.BATCH_ID = x.BATCH_ID
			--where b.WO_No = '790902'