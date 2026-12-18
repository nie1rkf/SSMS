/*
update WOH 
set closed = 1
, date_closed = convert(date, getdate()) 
, status = 'CLOSED'
, Status_Date = convert(date, getdate()) 
, serviced = 1
, date_serviced = case when serviced = 0 then convert(date, getdate()) else date_serviced end 
, Reported = 1
, date_reported = case when serviced = 0 then convert(date, getdate()) else date_serviced end 
, Modified_By = 'AutoClose'
, Modified_Date = convert(date, getdate()) 
*/
select *
from
(
SELECT WOH.NO_ as WO_No
	, case when woh.Reported = 1 then 'REPORTED' else S.WO_Status end as WO_Status
	, s.WO_Status as rf_WO_Status
	, dcp.RealBaseStateName
	, woh.service_type
	, woh.[Service Start Date]
	, woh.[Service End Date]
	, woh.[Account Administrator] as csc
	, (select count(*) from DataPipe_PROD.dbo.hearing h inner join DataPipe_PROD.dbo.BATCH b on b.BATCH_ID = h.BATCH_ID where b.WO_No = WOH.No_ collate Latin1_General_100_CI_AS) as Hearing_Ct
	, (select count(*) from DataPipe_PROD.dbo.RESPFIT h inner join DataPipe_PROD.dbo.BATCH b on b.BATCH_ID = h.BATCH_ID where b.WO_No = WOH.No_ collate Latin1_General_100_CI_AS) as RespFit_Ct
	, (select count(*) from DataPipe_PROD.dbo.CVISIT h inner join DataPipe_PROD.dbo.BATCH b on b.BATCH_ID = h.BATCH_ID where b.WO_No = WOH.No_ collate Latin1_General_100_CI_AS) as CVISIT_Ct
	, (select count(*) from DataPipe_PROD.dbo.VISION h inner join DataPipe_PROD.dbo.BATCH b on b.BATCH_ID = h.BATCH_ID where b.WO_No = WOH.No_ collate Latin1_General_100_CI_AS) as VISION_Ct
	, (select count(*) from DataPipe_PROD.dbo.SPIROMETRY h inner join DataPipe_PROD.dbo.BATCH b on b.BATCH_ID = h.BATCH_ID where b.WO_No = WOH.No_ collate Latin1_General_100_CI_AS) as PFT_Ct
	, (select count(*) from DataPipe_PROD.dbo.QUESTIONNAIRE h inner join DataPipe_PROD.dbo.BATCH b on b.BATCH_ID = h.BATCH_ID where b.WO_No = WOH.No_ collate Latin1_General_100_CI_AS) as Quest_Ct
	, Lines.[No_ Scheduled]
	, Lines.[No_ Serviced]
	, Lines.invoice_ready
	, Lines.[No_ Completed]
	, Communicated, date_communicated
	, Booked, date_booked
	, serviced, date_serviced
	, Reported, date_reported
	, closed, date_closed
	, status, Status_Date, Modified_By, Modified_Date, ScheduledBILLABLELines, BILLABLELinesServAndComp, BILLABLELinesInvoiced, BILLABLELinesWithNoCount, BILLABLELinesNotInvoiced, BILLABLELinesNotOnContractOrInvoiced, BILLABLELinesNotInvoicedNoAmount, BILLABLELinesNotOnContract

FROM dbo.[Examinetics$Work Order Header] WOH
	left outer join
		(
			SELECT	DISTINCT WO_No
					, StateName  as RealBaseStateName
			FROM datapipe_prod.[dbo].[uf_EXM_DCP_WO_Analysis] ('1/1/2026', '12/31/2026')
		) dcp on dcp.WO_No = woh.No_
	JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	JOIN 
		(
			SELECT L.[Work Order No_] AS WO_No
					, SUM(CASE WHEN L.[Billing Option] = 'BILLABLE' and L.[No_ Scheduled] > 0 THEN 1 ELSE 0 END) ScheduledBILLABLELines
					, SUM(CASE WHEN L.[Billing Option] = 'BILLABLE' and L.[No_ Scheduled] > 0 AND (L.[No_ Serviced] > 0 AND L.invoice_ready > 0 AND L.[No_ Completed] > 0)  THEN 1 ELSE 0 END) BILLABLELinesServAndComp
					, SUM(CASE WHEN L.[Billing Option] = 'BILLABLE' and L.[No_ Scheduled] > 0 AND (L.[No_ Invoiced] > 0 AND L.[Invoice No_] <> '') THEN 1 ELSE 0 END) BILLABLELinesInvoiced
													   
					, SUM(CASE WHEN L.[Billing Option] = 'BILLABLE' AND L.[No_ Scheduled] > 0 AND L.Amount <> 0 AND (L.[No_ Serviced] = 0 OR L.invoice_ready = 0 OR L.[No_ Completed] = 0) THEN 1 ELSE 0 END) BILLABLELinesWithNoCount
					, SUM(CASE WHEN L.[Billing Option] = 'BILLABLE' AND L.[No_ Scheduled] > 0 AND L.check_price = 1 AND L.Amount = 0  THEN 1 ELSE 0 END) BILLABLELinesNotOnContract
					, SUM(CASE WHEN L.[Billing Option] = 'BILLABLE' AND L.[No_ Scheduled] > 0 AND L.check_price = 1 AND NOT (L.[No_ Invoiced] > 0 OR L.[Invoice No_] <> '')  THEN 1 ELSE 0 END) BILLABLELinesNotOnContractOrInvoiced
					, SUM(CASE WHEN L.[Billing Option] = 'BILLABLE' AND L.[No_ Scheduled] > 0 AND L.Amount <> 0 AND (L.[No_ Invoiced] = 0 OR L.[Invoice No_] = '' ) THEN 1 ELSE 0 END) BILLABLELinesNotInvoiced
					, SUM(CASE WHEN L.[Billing Option] = 'BILLABLE' AND L.[No_ Scheduled] > 0 AND L.Amount = 0 AND (L.[No_ Invoiced] = 0 OR  L.[Invoice No_] = '' ) THEN 1 ELSE 0 END) BILLABLELinesNotInvoicedNoAmount
					, L.[No_ Scheduled]
					, L.[No_ Serviced]
					, L.invoice_ready
					, L.[No_ Completed]
					--, COUNT(*) RC 
					--, (SELECT DISTINCT  '[' 
					--		+ CONVERT(VARCHAR(25), L2.[Line No_]) + '|' 
					--		+ L2.Type                             + '|' 
					--		+ L2.No_							  + '|' 
					--		+ L2.[Billing Option]				  + '|' 
					--		+ 'P' + '$' + CONVERT(VARCHAR(25), CONVERT(DEC(10,2), L2.Price ))  + '|'
					--		+ 'A' + '$' + CONVERT(VARCHAR(25), CONVERT(DEC(10,2), L2.Amount )) + '|'
					--		+ 'S' + CONVERT(VARCHAR(25), CONVERT(int, L2.[No_ Scheduled] )) + '|'
					--		+ 's' + CONVERT(VARCHAR(25), CONVERT(int, L2.[No_ Serviced]  )) + '|'
					--		+ 'C' + CONVERT(VARCHAR(25), CONVERT(int, L2.[No_ Completed] )) + '|'
					--		+ 'R' + CONVERT(VARCHAR(25), CONVERT(int, L2.invoice_ready ))   + '|'
					--		+ 'I' + CONVERT(VARCHAR(25), CONVERT(int, L2.[No_ Invoiced]  )) + '|'
					--		+ CASE WHEN check_price = 1 THEN 'XK' ELSE '--' END + '|'
					--		+ COALESCE(NULLIF(L2.[Invoice No_], ''), 'X')  + ']' AS "data()"
					--	FROM dbo.[Examinetics$Work Order Line] L2 
					--	WHERE L2.[Work Order No_] = L.[Work Order No_] 
					--		AND L2.[Billing Option] = 'BILLABLE'
					--		AND L2.[No_ Scheduled] > 0 
					--		AND ((L2.[No_ Serviced] = 0 OR l2.invoice_ready = 0) 
					--			OR (L2.[No_ Invoiced] = 0 OR l2.[Invoice No_] = '' ) 
					--			OR (L2.check_price = 1 AND (L2.[No_ Invoiced] = 0 OR  L2.[Invoice No_] = '' ))
					--			OR (L2.amount = 0 AND (L2.[No_ Invoiced] = 0 OR  L2.[Invoice No_] = '' )))
					--	ORDER BY 1
					--	FOR XML PATH('')) OffENDingLines 
					--, (SELECT DISTINCT  '[' 
					--		+ CONVERT(VARCHAR(25), L2.[Line No_]) + '|' 
					--		+ L2.Type                             + '|' 
					--		+ L2.No_							  + '|' 
					--		+ L2.[Billing Option]				  + '|' 
					--		+ 'P' + '$' + CONVERT(VARCHAR(25), CONVERT(DEC(10,2), L2.price ))  + '|'
					--		+ 'A' + '$' + CONVERT(VARCHAR(25), CONVERT(DEC(10,2), L2.amount )) + '|'
					--		+ 'S' + CONVERT(VARCHAR(25), CONVERT(INT, L2.[No_ Scheduled] )) + '|'
					--		+ 's' + CONVERT(VARCHAR(25), CONVERT(INT, L2.[No_ Serviced]  )) + '|'
					--		+ 'C' + CONVERT(VARCHAR(25), CONVERT(INT, L2.[No_ Completed] )) + '|'
					--		+ 'R' + CONVERT(VARCHAR(25), CONVERT(INT, L2.invoice_ready ))   + '|'
					--		+ 'I' + CONVERT(VARCHAR(25), CONVERT(INT, L2.[No_ Invoiced]  )) + '|'
					--		+ CASE WHEN L2.check_price = 1 THEN 'XK' ELSE '--' END + '|'
					--		+ COALESCE(NULLIF(L2.[Invoice No_], ''), 'X')  + ']' AS "data()"
					--	FROM dbo.[Examinetics$Work Order Line] L2 
					--	WHERE L2.[Work Order No_] = L.[Work Order No_] 
					--	ORDER BY 1
					--	FOR XML PATH('')) AllLines 
			FROM dbo.[Examinetics$Work Order Line] L
			GROUP BY [Work Order No_] 
					, L.[No_ Scheduled]
					, L.[No_ Serviced]
					, L.invoice_ready
					, L.[No_ Completed]
		) Lines on Lines.WO_No = WOH.No_ 
WHERE 1=1
	and WOH.service_type not IN ('ON DEMAND', 'PROSVCS') --, 'DATASVCS')
	--and WOH.service_type in ('PROSVCS')
	AND woh.lost + woh.closed + woh.cancelled = 0 
	and s.WO_Status <> 'CLOSED'
	--and woh.Invoiced = 1 
	--and BillableLinesWithNoCount = 0 -- <> 0  
	--and BillableLinesNotInvoiced = 0 -- <> 0 
	--and BillableLinesNotOnContractOrInvoiced <> 0
	--and BillableLinesNotInvoicedNoAmount <> 0
	--and case when woh.Reported = 1 then 'REPORTED' else S.WO_Status end = 'REPORTED'
	AND YEAR(WOH.[Service End Date]) = 2026
	AND MONTH(WOH.[Service End Date]) = 10
	--and (select count(*) from DataPipe_PROD.dbo.QUESTIONNAIRE h inner join DataPipe_PROD.dbo.BATCH b on b.BATCH_ID = h.BATCH_ID where b.WO_No = WOH.No_ collate Latin1_General_100_CI_AS) > 0
) x
--where RealBaseStateName IS not NULL
--where  x.No_ not in ('683183', '683436')
	--and x.WO_Status <> 'reported'
order by x.WO_No
--select [Credit Limit (LCY)], *
--from dbo.Examinetics$Customer
--where No_ = '254871'

 --update dbo.Examinetics$Customer
 --set [Credit Limit (LCY)] = .01
 --where No_ = '297552'

--select *
--from DataPipe_PROD.dbo.QUESTIONNAIRE x
--	inner join DataPipe_PROD.dbo.BATCH b on b.batch_id = x.batch_id
--where b.wo_no = '749401'
