/*
PHILLIPS 66: 259561, 225776
PENN STATE UNIVERSITY: 283581
NAVAL AIR WEAPONS STATION: 287485
TESLA: 275636, 286773, 242012, 280305
UNION TANK CAR COMPANY: 252053, 254671, 254672, 254673, 258366
KAISER ALUMINUM: 155124, 275678
All CALIFORNIA WATER SERVICE (100905) facilities
*/

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_ORG'))
DROP TABLE #TBL_ORG;

CREATE TABLE #TBL_ORG
(
	ORG9_ID	VARCHAR(12)
)

INSERT INTO #TBL_ORG
VALUES
  ('259561')
, ('225776')
, ('283581')
, ('287485')
, ('275636')
, ('286773')
, ('242012')
, ('280305')
, ('252053')
, ('254671')
, ('254672')
, ('254673')
, ('258366')
, ('155124')
, ('275678')

INSERT INTO #TBL_ORG
	SELECT ORG_ID
	FROM dbo.EXM_ORGINFO
	WHERE COMPANY IN ('100905', '113274') --CALIFORNIA WATER SERVICE CO. & Arconic 
		AND INACTIVE = 0

SELECT	S.WO_No
		, C.[Company No_]		AS Company_No
		, C.[Company Name]		AS Company_Name
		, WOH.[Customer No_]	AS Customer_No
		, WOH.[Customer Name]	AS Customer_Name
		, S.Service_Date		AS Service_Date
		, S.WO_Status			AS WO_Status
FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
	INNER JOIN #TBL_ORG O ON O.ORG9_ID = WOH.[Customer No_]	COLLATE Latin1_General_100_CI_AS	
	LEFT OUTER JOIN
		(
			SELECT	DISTINCT WO_No
			FROM
			(
				SELECT	W.[Work Order No_] AS WO_No
				FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
					INNER JOIN EXM_NAVISION.dbo.Examinetics$panel P ON P.panel_no = W.No_
					INNER JOIN EXM_NAVISION.dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
					INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = PL.test_no
				WHERE W.[No_ Scheduled] > 0 
					--AND W.[No_ Serviced] = 0 
					AND W.TYPE = 'PANEL'
					AND T.dp_table = 'HEARING'

				UNION ALL
				SELECT	W.[Work Order No_] AS WO_No
				FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
					INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = W.No_
				WHERE W.[No_ Scheduled] > 0 
					--AND W.[No_ Serviced] = 0
					AND W.TYPE = 'TEST'
					AND T.dp_table = 'HEARING'
			) A
		) WOL ON WOL.WO_No = WOH.No_
WHERE S.WO_Status NOT IN ('LOST', 'CANCELLED', 'OPEN', 'CLOSED')
	AND DATEADD(WEEK, 1, S.Service_Date) BETWEEN '1/2/2022' AND GETDATE()
	AND WOH.service_type <> 'DATASVCS'
	AND WOL.WO_No IS NOT NULL
ORDER BY S.Service_Date