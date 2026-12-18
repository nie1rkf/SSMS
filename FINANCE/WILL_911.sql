--SELECT C.*

select distinct a.No_ as WO_No
			, a.Status as WO_Status
			, a.service_type
			, a.[Service Start Date]
		--, A.Serviced
		--, A.Reported
		--, A.Communicated

--UPDATE A
--SET a.[No_ Completed] = a.invoice_ready

--SET a.Reported = 0
--	, A.Invoiced = 0
--	, A.Closed = 0
--	, A.Status = 'SERVICE'
--FROM dbo.[Examinetics$Work Order Line] A
FROM dbo.[Examinetics$Work Order Header] A
INNER JOIN
	(
		SELECT	DISTINCT WOH.No_ AS WO_No
				, woh.service_type
				, S.Service_Date
				--, B.BATCH_ID
				, WOL.[Line No_]
				, WOH.Status
				, S.WO_Status
				, WOL.[No_ Scheduled]
				, WOL.[No_ Serviced]
				, WOL.invoice_ready
				, WOL.[No_ Completed]
				, woh.invoice_ready as woh_invoice_ready
				, woh.Invoiced
				, wol.Amount
				--, coalesce(B.Hearing_Tests_Keyed, B.Hearing_Tests_Imported) as Hearing_Tests
				--, B.Hearing_Date_QC_Completed
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
			--left outer JOIN DataPipe_PROD.dbo.BATCH B ON B.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
		--where woh.No_ = '443578'
		WHERE YEAR(WOH.[Service Start Date]) = 2017
			AND MONTH(WOH.[Service Start Date]) < 10
			--AND S.WO_Status NOT IN ('CLOSED', 'CANCELLED', 'LOST', 'REPORTED')
			--and woh.Status <> 'REPORTED'
			--and wol.[No_ Completed] > 0
			and woh.Invoiced = 1
			AND WOL.[No_ Scheduled] > 0
			and wol.[No_ Serviced] > 0
			and WOL.invoice_ready > 0
			and wol.[No_ Completed] > 0
		--and B.Hearing_Date_QC_Completed is not null
			and S.WO_Status not in  ('CLOSED', 'CANCELLED', 'lost')
			--and wol.Amount > 0
			--and wol.[Billing Option] = 'BILLABLE'
			--and wol.[Invoice No_] = ''
			--and woh.No_ not in ('419996', '428193', '431308', '424950', '432323', '432759', '433751')
			--and B.Hearing_Date_QC_Completed is null
			--and b.BATCH_ID is not null
	) C ON C.WO_No = a.No_ --A.[Work Order No_]
	--AND C.[Line No_] = A.[Line No_]
	
	ORDER BY [Service Start Date]
	
	--	SELECT * FROM DataPipe_PROD.dbo.BATCH  WHERE wo_nO = '421819'
	--select * from DataPipe_PROD.dbo.HEARING where BATCH_ID = '4493304'
/*
	update dbo.[Examinetics$Work Order Header]
	set Invoiced = 0
			, closed = 0
			, status = 'SERVICE'
			, Reported = 0
	where No_ = '431308'


*/
