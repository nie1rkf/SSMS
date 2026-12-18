SELECT	X.LOG_ENTRY
		, X.WO_no
		, X.Status
		, X.Period
		, X.service_date
		, X.date_booked
		, X.date_lost
		, X.date_cancelled
		, X.OHS_days
		, T.WO_no
		, T.WO_Status
		, T.Period
		, T.service_date
		, T.date_booked
		, T.date_lost
		, T.date_cancelled
		, T.OHS_days

FROM
(
	SELECT R.*, D.AccountingPeriodNumber AS Period
	FROM MIS_Reports.dbo.RPR_WO_DailyLog R
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = R.service_date
	WHERE AA = 'SARAH.SLEDD'
	AND CONVERT(DATETIME, CONVERT(DATE, LOG_ENTRY)) = '9/27/2020'
		--AND Status NOT IN ('OPEN')
		AND D.AccountingPeriodYear = 2020
		AND D.AccountingPeriodNumber = 10
		AND R.service_type = 'AUDIO'
		AND (R.date_lost > '9/26/2020' OR R.date_lost IS NULL)
		--AND (R.date_cancelled > '9/26/2020' OR R.date_cancelled IS NULL)
and r.WO_no in ('534773' )

) X
	FULL OUTER JOIN
		(
			SELECT S.WO_Status, R.*, D.AccountingPeriodNumber AS Period
			FROM MIS_Reports.dbo.RPR_WO_DailyLog R
				INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = R.service_date
				INNER JOIN dbo.uv_WO_Status S ON S.WO_No = R.WO_no COLLATE Latin1_General_100_CI_AS
			WHERE AA = 'SARAH.SLEDD'
			AND CONVERT(DATETIME, CONVERT(DATE, LOG_ENTRY)) = '10/6/2020'
				AND Status NOT IN ('OPEN')
				AND D.AccountingPeriodYear = 2020
				AND D.AccountingPeriodNumber = 10
				AND R.service_type = 'AUDIO'
				AND (R.date_lost > '9/26/2020' OR R.date_lost IS NULL)
				--AND (R.date_cancelled > '9/26/2020' OR R.date_cancelled IS NULL)
			--AND S.WO_Status NOT IN ('CANCELLED', 'LOST')
and r.WO_no in ('534773' )

		) T ON T.WO_no = X.WO_no


--where not(x.WO_no is null and t.WO_Status = 'open')
	--where NOT (x.WO_no is null and t.WO_Status = 'LOST')
where T.WO_Status not in ('CANCELLED', 'OPEN', 'lost')
	--where t.Period <> x.Period
--and X.WO_no IS NULL

/*
	SELECT R.*, D.AccountingPeriodNumber AS Period
	FROM MIS_Reports.dbo.RPR_WO_DailyLog R
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = R.service_date
	WHERE AA = 'SARAH.SLEDD'
	AND CONVERT(DATETIME, CONVERT(DATE, LOG_ENTRY)) = '9/27/2020'
	and r.WO_no IN (
 '475382'
, '510074'
, '516564'
, '526766'
, '527593'
, '529194'
, '529195'
, '529211'
, '529304'
, '534523'
, '534776'
, '534807'
, '539345'
, '546842'
, '558785'
, '561677'
)
order by wo_no

select * FROM MIS_Reports.dbo.RPR_WO_DailyLog R where wo_no = '534773' order by log_id desc

	SELECT S.WO_Status , R.*, D.AccountingPeriodNumber AS Period
	FROM MIS_Reports.dbo.RPR_WO_DailyLog R
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = R.service_date
				INNER JOIN dbo.uv_WO_Status S ON S.WO_No = R.WO_no COLLATE Latin1_General_100_CI_AS
	WHERE AA = 'SARAH.SLEDD'
	AND CONVERT(DATETIME, CONVERT(DATE, LOG_ENTRY)) = '10/6/2020'
	and r.WO_no IN (
 '475382'
, '510074'
, '516564'
, '526766'
, '527593'
, '529194'
, '529195'
, '529211'
, '529304'
, '534523'
, '534776'
, '534807'
, '539345'
, '546842'
, '558785'
, '561677'
)
order by wo_no
 */

 --SELECT * FROM MIS_Reports.dbo.Tableau_NAV_RPR_WOs WHERE WO_No = '534773'

 --			SELECT S.WO_Status, R.*, D.AccountingPeriodNumber AS Period
	--		FROM MIS_Reports.dbo.RPR_WO_DailyLog R
	--			INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = R.service_date
	--			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = R.WO_no COLLATE Latin1_General_100_CI_AS
	--		WHERE AA = 'SARAH.SLEDD'
	--		AND CONVERT(DATETIME, CONVERT(DATE, LOG_ENTRY)) = '10/7/2020'
	--			AND Status NOT IN ('OPEN')
	--			AND D.AccountingPeriodYear = 2020
	--			AND D.AccountingPeriodNumber = 10
	--			AND R.service_type = 'AUDIO'
	--			AND (R.date_lost > '9/26/2020' OR R.date_lost IS NULL)
	--			--AND (R.date_cancelled > '9/26/2020' OR R.date_cancelled IS NULL)
	--		--AND S.WO_Status NOT IN ('CANCELLED', 'LOST')
	--		AND S.WO_No = '534773'


SELECT S.WO_Status, D.AccountingPeriodNumber AS Period, r.WO_no, r.OHS_days
FROM MIS_Reports.dbo.RPR_WO_DailyLog R
	INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = R.service_date
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = R.WO_no COLLATE Latin1_General_100_CI_AS
WHERE CONVERT(DATETIME, CONVERT(DATE, LOG_ENTRY)) = '10/6/2020'
	and r.WO_no in (
				SELECT distinct wo_no
	FROM MIS_Reports.dbo.RPR_WO_DailyLog R
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = R.service_date
	WHERE AA = 'SARAH.SLEDD'
	AND CONVERT(DATETIME, CONVERT(DATE, LOG_ENTRY)) = '9/27/2020'
		AND Status NOT IN ('OPEN')
		AND D.AccountingPeriodYear = 2020
		AND D.AccountingPeriodNumber = 10
		AND R.service_type = 'AUDIO'
		AND (R.date_lost > '9/26/2020' OR R.date_lost IS NULL))
and S.WO_Status <> 'cancelled'
and d.AccountingPeriodNumber = 10
	group by S.WO_Status, D.AccountingPeriodNumber

SELECT S.WO_Status, D.AccountingPeriodNumber AS Period, sum(ohs_days) as OHS_Days
	FROM MIS_Reports.dbo.RPR_WO_DailyLog R
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = R.service_date
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = R.WO_no COLLATE Latin1_General_100_CI_AS
	WHERE AA = 'SARAH.SLEDD'
	AND CONVERT(DATETIME, CONVERT(DATE, LOG_ENTRY)) = '10/6/2020'
		AND Status NOT IN ('OPEN')
		AND D.AccountingPeriodYear = 2020
		AND D.AccountingPeriodNumber = 10
		AND R.service_type = 'AUDIO'
		AND (R.date_lost > '9/26/2020' OR R.date_lost IS NULL)
	AND R.WO_no NOT IN (
				SELECT distinct wo_no
	FROM MIS_Reports.dbo.RPR_WO_DailyLog R
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = R.service_date
	WHERE AA = 'SARAH.SLEDD'
	AND CONVERT(DATETIME, CONVERT(DATE, LOG_ENTRY)) = '9/27/2020'
		AND Status NOT IN ('OPEN')
		AND D.AccountingPeriodYear = 2020
		AND D.AccountingPeriodNumber = 10
		AND R.service_type = 'AUDIO'
		AND (R.date_lost > '9/26/2020' OR R.date_lost IS NULL))
	group by S.WO_Status, D.AccountingPeriodNumber
