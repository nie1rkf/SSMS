--select distinct No_
--from dbo.[Examinetics$Resource Schedule Entry]
--where Type = 2
--	and Purpose = 'shift'
--	and [Work Order No_] in (
--'545389'
--,'570368'
--,'574587'
--,'573336'
--,'573331'
----,'576508'
----,'567503'
--,'550455'
--,'568469'
--,'550492'
--,'579441'
--,'545209'
----,'577816'
--,'583657'
--,'555169'
--,'555825'
--,'541084'
--,'537090'
--,'557270')

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	WO_No	VARCHAR(20)
	, Unit	VARCHAR(20)
)

INSERT INTO #TBL_TEMP
VALUES
 ('537090', 'UN10048')
, ('541084', 'UN10084')
, ('545209', 'UN10093')
, ('545389', 'UN10090')
, ('550455', 'UN10131')
, ('550492', 'UN10059')
, ('555169', 'UN10059')
, ('555825', 'UN10038')
, ('557270', 'UN10006')
, ('568469', 'UN10131')
, ('570368', 'UN10034')
, ('573331', 'UN10085')
, ('573336', 'UN10018')
, ('574587', 'UN10117')
, ('579441', 'UN10005')
, ('583657', 'UN10112')


select unit.WO_No, unit.Unit, ohs.Description, ohs.[Work Order No_], ohs.date as Dte
from dbo.[Examinetics$Resource Schedule Entry] ohs
	inner join
		(
			select T.WO_No, T.Unit as Unit, RSE.[Work Order No_], MAX(Date) AS Dte
			from dbo.[Examinetics$Resource Schedule Entry] RSE
				INNER JOIN #TBL_TEMP T ON T.Unit = RSE.No_ COLLATE Latin1_General_100_CI_AS
			where Purpose = 'shift'
				--and date between '6/1/2021' and '6/5/2021'
				--and t.Unit not in ('UN10048', 'UN10034')
				--and date between '6/7/2021' and '6/12/2021'
				--and t.Unit in ('UN10006', 'UN10117', 'UN10005', 'UN10112')
				and date = '7/21/2021'
				and t.Unit = 'UN10005'
			GROUP BY T.WO_No, RSE.[Work Order No_], T.Unit

		) unit on unit.Dte = ohs.Date
			and unit.[Work Order No_] = ohs.[Work Order No_]
where ohs.Purpose = 'shift'
	and ohs.Type = 1
	and CHARINDEX('tech', ohs.Description) = 0
order by Date

select max(date)
from dbo.[Examinetics$Resource Schedule Entry]
where No_ = 'UN10117'
order by date







