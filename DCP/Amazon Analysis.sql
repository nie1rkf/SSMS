IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	WO_No	VARCHAR(20)
)
INSERT INTO #TBL_TEMP
VALUES  ('673455')
, ('670231')
, ('673289')
, ('676131')
, ('671718')
, ('670233')
, ('670885')
, ('673205')
, ('674326')
, ('676132')
, ('670234')
, ('673203')
, ('676497')
, ('677204')
, ('676428')
, ('670635')
, ('678968')
, ('679596')
, ('679412')
, ('678377')
, ('673735')
, ('678841')
, ('679634')
, ('679977')
, ('673768')
, ('679351')
, ('678842')
, ('679978')
, ('680120')
, ('680685')
, ('680710')
, ('680784')
, ('670792')
, ('681770')
, ('676262')
, ('676627')
, ('679930')
, ('680687')
, ('680785')
, ('681716')
, ('678310')
, ('679270')
, ('669738')
, ('680786')
, ('678311')
, ('678922')
, ('682474')
, ('682481')
, ('680073')
, ('680777')
, ('684030')
, ('678312')
, ('680677')
, ('680988')
, ('678313')
, ('680990')
, ('680075')
, ('680605')
, ('680678')
, ('680778')
, ('682903')
, ('682446')
, ('680679')
, ('680076')
, ('676263')
, ('680606')
, ('681636')
, ('683682')
, ('682129')
, ('682133')
, ('682639')
, ('675809')
, ('680218')
, ('680706')
, ('683058')
, ('683254')
, ('683257')
, ('683255')
, ('679687')
, ('683259')
, ('685172')

select *
from #TBL_TEMP t
	left outer join
	(
		select *
		from [dbo].[uf_EXM_DCP_WO_Analysis_TEST]('1/1/2023', '4/30/2024')  
	) d on d.WO_No = t.WO_No collate Latin1_General_100_CI_AS
where d.StateName IN ('Initially Assigned (DCP)', 'Pending Initial Assignment (DCP)')


select *
from #TBL_TEMP t
	left outer join dbo.batch b on b.wo_no = t.wo_no
	where b.wo_no is null

SELECT	WO_No
		, BATCH_ID_CT
		, CASE WHEN EOD > BATCH_ID_CT THEN 0 ELSE BATCH_ID_CT - EOD END AS Missing_EOD
		, CASE WHEN EOJ > 0 THEN 0 ELSE 1 END AS Missing_EOJ
		--, NO_EOD		AS Missing_EOD
		, Tech
FROM
(
	SELECT	WO_No
			, COUNT(DISTINCT BATCH_ID) AS BATCH_ID_CT
			, SUM(EOD) AS EOD
			, SUM(EOJ) AS EOJ
			, SUM(NO_EOD) AS NO_EOD
			, Tech
	--SELECT	WO_No
	--		, BATCH_ID
	--		, MAX(EOD) AS EOD
	--		, MAX(EOJ) AS EOJ
	--		, MAX(NO_EOD_EOJ) AS NO_EOD_EOJ
	--		, Tech

	FROM
	(
		SELECT DISTINCT t.WO_No
				, b.BATCH_ID
				, CASE WHEN ba.AttachmentType = 2 THEN 1 ELSE 0 END AS EOD
				, CASE WHEN ba.AttachmentType = 3 THEN 1 ELSE 0 END AS EOJ
				, CASE WHEN BA.BATCH_ID IS NULL THEN 1 ELSE 0 END AS NO_EOD
				, STUFF((SELECT DISTINCT ', ' + Description
						FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry]
							WHERE [Work Order No_] = T.WO_No collate Latin1_General_100_CI_AS
								and Type = 1
							FOR XML PATH('')),1,1,'') AS Tech
				, BA.FILE_SOURCE
		FROM #TBL_TEMP T
			INNER JOIN dbo.BATCH B 
					LEFT OUTER JOIN dbo.BATCHATTCH BA ON BA.BATCH_ID = B.BATCH_ID
				ON B.WO_No = T.WO_No
		WHERE B.DESCRIPTION = 'AutoUnitAudioImport'
		and b.WO_No in (
 '679978'
--, '685172'
--, '673205'
--, '675809'
--, '682639'
--, '683254'
)
and ba.AttachmentType = 3
order by t.WO_No
		--and b.WO_No = '680075'
		--AND B.BATCH_ID = '4906561'
			--AND CHARINDEX('eoj', BA.FILE_SOURCE) = 0
			--and ba.BATCH_ID is null
			--and ba.AttachmentType = 3
		--WHERE B.WO_No IS NULL
	) X
	GROUP BY WO_No
			--, BATCH_ID
			, Tech
) T
/*
		SELECT t.WO_No
				--, b.BATCH_ID
				, sum(b.Hearing_Tests_Expected) as Hearing_Keyed
				--, CASE WHEN ba.AttachmentType = 2 THEN 1 ELSE 0 END AS EOD
				--, CASE WHEN ba.AttachmentType = 3 THEN 1 ELSE 0 END AS EOJ
				--, CASE WHEN BA.BATCH_ID IS NULL THEN 1 ELSE 0 END AS NO_EOD
				, STUFF((SELECT DISTINCT ', ' + Description
						FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry]
							WHERE [Work Order No_] = T.WO_No collate Latin1_General_100_CI_AS
								and Type = 1
							FOR XML PATH('')),1,1,'') AS Tech
		FROM #TBL_TEMP T
			INNER JOIN dbo.BATCH B ON B.WO_No = T.WO_No
		WHERE CHARINDEX('key', B.DESCRIPTION) > 0
		group by t.WO_No
*/