IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_BEST'))
DROP TABLE #TBL_BEST;

CREATE TABLE #TBL_BEST
(
	WO_No	VARCHAR(20)
	, Customer_No	VARCHAR(30)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_ALL'))
DROP TABLE #TBL_ALL;

CREATE TABLE #TBL_ALL
(
	WO_No	VARCHAR(20)
	, Customer_No	VARCHAR(30)
	, CT	INT
)

INSERT INTO #TBL_BEST
select WOH.No_ AS WO_No
		, WOH.[Customer No_] AS Customer_No
from EXM_NAVISION.dbo.[Examinetics$Work Order Header] woh
	inner join EXM_NAVISION.dbo.[Examinetics$Work Order Line] wol on wol.[Work Order No_] = woh.No_
														and wol.Type = 'TEST'
														and wol.No_ = '2416'
where woh.no_ in (

select distinct WO_No collate Latin1_General_100_CI_AS
from dbo.BATCH
where year(Date_Created) = 2024
	and WO_No in (
 '660475'
, '660478'
, '660481'
, '660484'
, '660485'
, '660488'
, '660491'
, '660492'
, '660493'
, '662600'
, '662601'
, '662911'
, '663115'
, '663117'
, '663721'
, '664074'
, '664076'
, '664080'
, '664217'
, '664338'
, '664339'
, '664686'
, '664687'
, '664688'
, '664689'
, '664789'
, '666290'
, '667320'
, '667794'
, '670648'
, '670649'
, '672672'
, '672673'
, '672674'
, '672675'
, '672676'
, '672677'
, '672678'
, '672679'
, '672680'
, '672681'
, '672682'
, '675640'
, '675798'
, '675800'
, '675801'
, '675802'
, '675803'
, '675804'
, '678168'
, '678662'
, '678665'
, '682760'
, '683930'
, '683942'
, '683943'
, '683944'
, '683945'
, '683947'
, '683948'
, '683949'
, '683950'
, '683951'
, '683952'
, '683953'
, '683954'
, '683955'
, '683956'
, '683957'
, '683958'
, '686318'
, '686320'
, '688158'
, '688160'
, '688162'
, '688164'
, '688165'
, '688166'
, '688168'
, '688169'
, '688170'
, '688171'
, '688172'
, '688173'
, '688174'
, '688178'
, '690037'
, '690052'
, '690795'
, '690797'
, '691722'
, '691723'
, '692178'
, '692179'
, '692180'
, '692181'
, '692185'
, '692186'
, '692187'
, '692189'
, '692190'
, '692191'
, '692193'
, '692194'
, '692528'
, '692529'
, '693512'
, '695246'
, '695585'
, '698378'
, '698413'
, '698415'
, '698419'
, '698420'
, '698531'
, '698533'
, '698537'
, '700890'
, '700892'
, '700952'
, '701260'
, '701261'
, '703822'
, '703825'
, '703829'
, '704081'
, '704329'
, '704331'
, '704334'
, '711736'
, '711737'
, '714759'
, '714760'
, '714762'
, '714763'
, '714764'
, '658789'
, '658790'
, '658791'
, '658793'
, '658795'
, '658798'
, '658802'
, '659962'
, '659967'
, '659968'
, '659969'
, '659971'
, '659972'
))

INSERT INTO #TBL_ALL
select WOH.No_ AS WO_No
		, WOH.[Customer No_] AS Customer_No
		, COUNT(X.EMPLOYEE_ID) AS CT
from EXM_NAVISION.dbo.[Examinetics$Work Order Header] woh
	inner join EXM_NAVISION.dbo.[Examinetics$contact] c on c.No_ = woh.[Customer No_]
	inner join EXM_NAVISION.dbo.[Examinetics$Work Order Line] wol on wol.[Work Order No_] = woh.No_
														and wol.Type = 'TEST'
														and wol.No_ = '2416'
	INNER JOIN dbo.BATCH B 
			INNER JOIN dbo.ILOX X ON X.BATCH_ID = B.BATCH_ID
		ON B.WO_No = WOH.No_ collate Latin1_General_100_CI_AS
where c.[Company No_] = '112936'
	and year(woh.[Service Start Date]) = 2024
	and woh.service_type = 'DATASVCS'
GROUP BY WOH.No_
		, WOH.[Customer No_]

SELECT Division_No
		, D.ORG_NAME
		, COUNT(ALL_WO) AS ALL_WO_CT
		, SUM(ALL_CT) AS ALL_CT
		, COUNT(BEST_WO) AS BEST_WO_CT
		, SUM(BEST_CT) AS BEST_CT
FROM
(
	SELECT A.WO_No AS ALL_WO
			, SUBSTRING(T.HIERARCHY, 8,6) AS Division_No
			--, COUNT(A.WO_No) AS ALL_CT
			, SUM(A.CT) AS ALL_CT
			, B.WO_No AS BEST_WO
			, CASE WHEN B.WO_No IS NOT NULL THEN SUM(A.CT) ELSE 0 END AS BEST_CT

	FROM #TBL_ALL A
		INNER JOIN dbo.EXM_CustomerHierarchyTBL T ON T.ORG_ID = A.Customer_No
		LEFT OUTER JOIN #TBL_BEST B 
					INNER JOIN dbo.EXM_CustomerHierarchyTBL T1 ON T1.ORG_ID = B.Customer_No
			ON B.WO_No = A.WO_No
	GROUP BY A.WO_No
			, SUBSTRING(T.HIERARCHY, 8,6)
			, B.WO_No
) X
INNER JOIN dbo.EXM_CustomerHierarchyTBL D ON D.ORG_ID = X.Division_No
GROUP BY Division_No
		, D.ORG_NAME
