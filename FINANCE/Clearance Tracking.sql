DECLARE @VAR_CurrentDate	DATETIME
DECLARE @VAR_PeriodStart	DATETIME
DECLARE @VAR_PeriodStop		DATETIME
DECLARE @VAR_CurrentPeriodName	VARCHAR(31)
DECLARE @VAR_NAVServiceStart	DATETIME
DECLARE @VAR_NAVServiceEnd		DATETIME

SET @VAR_CurrentDate		= DATEADD(WEEK, -1, CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
SET @VAR_PeriodStart		= (SELECT DISTINCT AccountingPeriodStartDate FROM MIS_Reports.dbo.Tableau_DimDate WHERE FullDate = @VAR_CurrentDate)
SET @VAR_PeriodStop			= (SELECT DISTINCT AccountingPeriodStopDate FROM MIS_Reports.dbo.Tableau_DimDate WHERE FullDate = @VAR_CurrentDate)
SET @VAR_CurrentPeriodName	= (SELECT DISTINCT AccountingPeriodName FROM MIS_Reports.dbo.Tableau_DimDate WHERE FullDate = @VAR_CurrentDate)
SET @VAR_NAVServiceStart	= (SELECT DISTINCT CONVERT(VARCHAR(2), AccountingPeriodNumber) + '/1/' + CONVERT(VARCHAR(4), AccountingPeriodYear) FROM MIS_Reports.dbo.Tableau_DimDate WHERE FullDate = @VAR_CurrentDate)
SET @VAR_NAVServiceEnd		= CONVERT(DATETIME, EOMONTH(@VAR_NAVServiceStart))

						SELECT Source
								, WO_No
								, Clearance_Revenue AS Clearance_Revenue
								, Clearance_Ct
						FROM
						(
							SELECT	'Van WOs' AS Source
									, WOH.No_ AS WO_No
									, CONVERT(DEC(10,2), COALESCE(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'CLEAR'), 0)) AS Clearance_Revenue
									, COALESCE(C.Clearance_Ct, 0) AS Clearance_Ct
							FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
								INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
								LEFT OUTER JOIN
									(
										SELECT	B.WO_No
												, COUNT(*) AS Clearance_Ct											
										FROM dbo.EXM_Clearance X
											INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
										GROUP BY B.WO_No
									) C ON C.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
							WHERE S.Service_Date BETWEEN @VAR_PeriodStart AND @VAR_PeriodStop
								AND S.WO_Status NOT IN ('OPEN', 'VERBAL', 'REQUESTED', 'CANCELLED', 'LOST')
								AND WOH.service_type IN ('AUDIO', 'MMP', 'XRAY')
	
							UNION ALL
							SELECT	'DATASVCS' AS Source
									, WOH.No_ AS WO_No
									, CONVERT(DEC(10,2), COALESCE(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'CLEAR'), 0)) AS Clearance_Revenue
									, COALESCE(C.Clearance_Ct, 0) AS Clearance_Ct
							FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
								INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
								LEFT OUTER JOIN
									(
										SELECT	B.WO_No
												, COUNT(*) AS Clearance_Ct											
										FROM dbo.EXM_Clearance X
											INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
										GROUP BY B.WO_No
									) C ON C.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
							WHERE S.Service_Date BETWEEN @VAR_PeriodStart AND @VAR_PeriodStop
								AND S.WO_Status NOT IN ('OPEN', 'VERBAL', 'REQUESTED', 'CANCELLED', 'LOST')
								AND WOH.service_type IN ('NESS','DATASVCS','OTHER')

							UNION ALL
							SELECT	'OnLine' AS Source
									, WOH.No_ AS WO_No
									, CONVERT(DEC(10,2), COALESCE(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'CLEAR'), 0)) AS Clearance_Revenue
									, COALESCE(C.Clearance_Ct, 0) AS Clearance_Ct
							FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
								INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
								INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
																							AND WOL.Type = 'PANEL'
																							AND WOL.No_ = '00024'
								LEFT OUTER JOIN
									(
										SELECT	B.WO_No
												, COUNT(*) AS Clearance_Ct											
										FROM dbo.EXM_Clearance X
											INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
										GROUP BY B.WO_No
									) C ON C.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
							WHERE S.Service_Date BETWEEN @VAR_NAVServiceStart AND @VAR_NAVServiceEnd
								AND S.WO_Status NOT IN ('OPEN', 'VERBAL', 'REQUESTED', 'CANCELLED', 'LOST')
								AND WOH.service_type IN ('PROSVCS')

						) X
						WHERE Clearance_Revenue > 0 
							and Clearance_Ct = 0
							and 
						ORDER BY Source

--select * 
--FROM dbo.QUESTIONNAIRE X
--	INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
--where b.WO_No = '595151'


--select * 
--FROM dbo.EXM_Clearance X
--	INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
--where b.WO_No = '595151'

--select * from dbo.BATCH where WO_No = '590393'
select *
from EXM_NAVISION.dbo.[Examinetics$Work Order Header]
where no_ in (
 '590393'
, '590394'
, '590479'
, '590480'
, '590482'
, '590484'
, '590678'
, '590679'
, '590703'
, '590708'
, '590710'
, '590711'
, '590712'
, '590713'
, '590891'
, '591728'
, '591729'
, '591733'
, '592081'
, '592098'
, '592347'
, '592348'
, '592349'
, '593630'
, '593633'
, '593640'
, '593654'
, '594147'
, '594149'
, '594151'
, '594389'
, '594521'
, '594522'
, '594524'
, '594526'
, '594529'
, '594742'
, '594912'
, '594913'
, '595028'
, '595151'
, '595424'
, '595477'
, '595994'
, '595995')