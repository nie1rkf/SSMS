DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START	= '1/1/2019'
SET @PARM_STOP	= '12/31/2021'


select Yr
		, SUM(WOL_Unit_Days) AS WOL_Unit_Days
		, SUM(Physician_Fee) AS Physician_Fee
from
(
	select	Yr
			, WO.WO_No
			, WOL_Unit_Days
			, COALESCE(Physician_Fee, 0) AS Physician_Fee
	from MIS_Reports.dbo.Tableau_NAV_RPR_WOs WO
		LEFT OUTER JOIN
			(
				SELECT	[Work Order No_] AS WO_No
						, MIS_Reports.dbo.uf_NAV_WOL_BestLineItemTotal([Work Order No_], [Line No_]) as Physician_Fee
				FROM dbo.[Examinetics$Work Order Line]
				WHERE No_ = 'PHYSICIAN FEE'
			) P ON P.WO_No = WO.WO_No COLLATE Latin1_General_100_CI_AS
	where Service_Type = 'MMP'
		and WO_Status not in ('lost', 'cancelled', 'OPEN')
		and Yr BETWEEN 2019 AND 2021
) x
	group by Yr
order by Yr

select Yr
		, SUM(WOL_Unit_Days) AS WOL_Unit_Days
		, SUM(Physician_Fee) AS Physician_Fee
from
(
	select	Yr
			, WO.WO_No
			, WOL_Unit_Days
			, COALESCE(Physician_Fee, 0) AS Physician_Fee
	from MIS_Reports.dbo.Tableau_NAV_RPR_WOs WO
		LEFT OUTER JOIN
			(
				SELECT	[Work Order No_] AS WO_No
						, MIS_Reports.dbo.uf_NAV_WOL_BestLineItemTotal([Work Order No_], [Line No_]) as Physician_Fee
				FROM dbo.[Examinetics$Work Order Line]
				WHERE No_ = 'PHYSICIAN FEE'
			) P ON P.WO_No = WO.WO_No COLLATE Latin1_General_100_CI_AS
	where Service_Type = 'XRAY'
		and WO_Status not in ('lost', 'cancelled', 'OPEN')
		and Yr BETWEEN 2019 AND 2021
) x
	group by Yr
order by Yr


SELECT	Yr
		, Service_Type
		, SUM(Unit_Days) AS Unit_Days
		, SUM(Physician_Fee) AS Physician_Fee
FROM
(
	SELECT	YEAR(S.Service_Date) AS Yr
			, WOH.service_type AS Service_Type
			, WOH.No_ AS WO_No
			, A.Unit_Days
			, COALESCE((SELECT CONVERT(DEC(10,1), SUM([No_ Scheduled])) FROM dbo.[Examinetics$Work Order Line] WHERE [Work Order No_] = WOH.No_ AND  CHARINDEX('PHYSICIAN', No_) > 0), 0) AS Physician_Fee

	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] =  WOH.[No_]
				-- WOL_OHS_Days & WOL_Unit_Days
		INNER JOIN
			(
				SELECT	WO_No
						, CONVERT(DEC(10,1), SUM(WOL_Unit_Days))	AS Unit_Days
				FROM
				(
					SELECT	WO_No
							, CASE	WHEN ((WOL_Item LIKE '%DAY-%' OR WOL_Item = 'XRAY MOBILE' OR WOL_Item LIKE 'COVID SCR%') AND CHARINDEX('NUT', WOL_Item) = 0)
									THEN WOL_BestLineItemTotal * Charge_Unit_day ELSE 0 END AS WOL_Unit_Days
					FROM
					(
						SELECT	WOH.No_ AS WO_No
								, WOL.Type AS WOL_Type
								, WOL.No_ AS WOL_Item
								, COALESCE(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
													CASE	WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
														ELSE CASE WHEN WOL.[Billing Option] = 'BILLABLE' THEN 
																CASE WHEN WOL.[No_ Invoiced] > 0 THEN WOL.[No_ Invoiced] 
																	ELSE WOL.[No_ Completed] END END END
												, CASE	WHEN (WOL.[No_ Completed] > 0) THEN WOL.[No_ Completed]
														WHEN (WOL.[No_ Invoiced] > 0) THEN WOL.[No_ Invoiced]
														WHEN (WOL.invoice_ready > 0) THEN WOL.invoice_ready
														WHEN (WOL.[No_ Serviced] > 0) THEN WOL.[No_ Serviced]
														WHEN (WOL.[No_ Scheduled] > 0) THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END) AS WOL_BestLineItemTotal									
								, CHARGE.OHS_day AS Charge_OHS_day
								, CHARGE.days	AS Charge_Unit_day
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
							INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
							INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
							LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Charge Code] CHARGE ON CHARGE.Code = WOL.No_
						WHERE WOL.Type = 'CHARGE'
					) T
				) B	
				WHERE WOL_Unit_Days > 0
				GROUP BY B.WO_No
			) A ON A.WO_No = WOH.No_
	WHERE S.Service_Date BETWEEN @PARM_START AND  @PARM_STOP
		AND WOH.service_type IN ('MMP', 'XRAY')
		AND S.WO_Status NOT IN ('LOST', 'CANCELLED')
		AND (CHARINDEX('DAY', WOL.No_) > 0 OR CHARINDEX('XRAY', WOL.No_) > 0)
		AND CHARINDEX('HDAY', WOL.No_)  = 0
) X
GROUP BY Yr
		, Service_Type