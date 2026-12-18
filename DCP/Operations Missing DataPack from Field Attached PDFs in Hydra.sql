DECLARE @PARM_START DATETIME
DECLARE @PARM_STOP DATETIME

SET @PARM_START = (SELECT CONVERT(DATETIME, CONVERT(DATE, MIN(CreatedDateTime))) AS MIN_CreatedDateTime FROM dbo.EXMFLW_Entities WHERE Year(CreatedDateTime) >= 2019 AND CurrentBaseStateID NOT IN (33, 34, 63))
SET @PARM_STOP  = DATEADD(DAY, -1, CONVERT(DATETIME, CONVERT(DATE, GETDATE())))

SELECT *
FROM 
(
	SELECT DISTINCT DCP.WO_No
			, DCP.Service_End_Date
			, B.BATCH_ID
			, B.Source_Type
			, B.Source_Detail
			, B.DESCRIPTION
			, C.[Company No_]
			, C.[Company Name]
			, DCP.Techs
			, DCP.Unit
			, DCP.Tests_Scheduled
			, 'EOJ PDF files available' AS File_Source
	FROM dbo.uf_EXM_DCP_WO_Analysis (@PARM_START, @PARM_STOP) DCP
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
				INNER JOIN EXM_NAVISION.dbo.[Examinetics$Contact] c on c.No_ = woh.[Customer No_]
			ON WOH.No_ = DCP.WO_No COLLATE Latin1_General_100_CI_AS
		INNER JOIN dbo.BATCH B 
				INNER JOIN dbo.BATCHATTCH BA on BA.BATCH_ID = B.BATCH_ID
										and CHARINDEX('eoj', BA.FILE_SOURCE) > 0
				--LEFT OUTER JOIN 
				--	(
				--		SELECT DISTINCT BATCH_ID
				--		FROM dbo.RESPFIT
				--	) R ON R.BATCH_ID = B.BATCH_ID
			ON B.WO_No = DCP.WO_No COLLATE Latin1_General_100_CI_AS
	WHERE DCP.DCP_Processor = 'Operations'
		AND DCP.StateName = 'Missing DataPack from Field'
/*
	UNION ALL
	SELECT DISTINCT DCP.WO_No
			, DCP.Service_End_Date
			, B.BATCH_ID
			, B.Source_Type
			, B.Source_Detail
			, B.DESCRIPTION
			, C.[Company No_]
			, C.[Company Name]
			, DCP.Techs
			, DCP.Unit
			, DCP.Tests_Scheduled
			, 'Audio PDF files NOT UPLOADED for Batch ' + b.BATCH_ID AS File_Source
	FROM dbo.uf_EXM_DCP_WO_Analysis (@PARM_START, @PARM_STOP) DCP
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
				INNER JOIN EXM_NAVISION.dbo.[Examinetics$Contact] c on c.No_ = woh.[Customer No_]
			ON WOH.No_ = DCP.WO_No COLLATE Latin1_General_100_CI_AS
		INNER JOIN dbo.BATCH B 
			INNER JOIN
				(
					SELECT DISTINCT BATCH_ID
					FROM dbo.HEARING
				) H ON H.BATCH_ID = B.BATCH_ID
				LEFT OUTER join dbo.BATCHATTCH BA on BA.BATCH_ID = B.BATCH_ID
			ON B.WO_No = DCP.WO_No COLLATE Latin1_General_100_CI_AS
	WHERE DCP.DCP_Processor = 'Operations'
		AND DCP.StateName = 'Missing DataPack from Field'
		AND ba.BATCH_ID IS NULL
		--and DCP.WO_No = '588800'
*/
) X
where WO_No in (
 '679159'
, '642101'
, '643806'
, '646260'
, '616879'
, '646751'
, '679745'
, '641375'
, '651635'
, '641376'
, '680747'
, '678291'
, '659272'
, '648224'
, '644857'
, '659273'
, '649346'
, '651148'
, '651549'
, '668110'
, '610576'
, '683963'
, '678858'
, '660632'
, '652608'
, '648450'
, '651825'
, '646566'
, '680606'
, '678972'
, '678973'
, '655245'
, '682206'
, '661614'
, '662683'
, '651436'
, '651545'
, '679071'
, '654986'
, '654220'
, '651449'
, '650226'
, '683259'
, '654000'
, '682483'
, '651561'
, '621886'
, '664029'
, '664023'
, '688515'
, '654357'
, '657302'
, '685544'
, '655953'
, '654651'
, '655703'
, '654877'
, '649583'
, '657277'
, '646237'
, '654488'
, '649779'
, '552750'
, '657632'
, '658457'
, '659036'
, '657319'
, '686630'
, '655071'
, '657735'
, '656237'
, '686443'
, '659048'
, '692306'
, '664838'
, '657020'
, '654181'
, '690151'
, '651908'
, '657111'
, '656058'
, '655048'
, '688888'
, '655648'
, '691667'
, '687214'
, '663161'
, '525045'
, '621781'
, '683475'
, '576148'
, '658403'
, '661373'
, '659033'
, '658471'
, '659326'
, '657633'
, '655816'
, '686396'
, '573821'
, '688209'
, '658128'
, '658060'
, '655422'
, '654755'
, '663300'
, '655851'
, '599860'
, '657785'
, '658412'
, '690817'
, '692499'
, '685798'
, '690325'
, '660136'
, '657327'
, '658084'
, '657939'
, '657940'
, '657288'
, '688063'
, '693105'
, '657092'
, '663290'
, '658955'
, '637001'
, '657616'
, '661645'
, '658407'
, '658505'
, '658718'
, '690389'
, '657283'
, '658776'
, '655826'
, '658197'
, '682764'
, '658761'
, '659026'
, '689662'
, '664362'
, '657297'
, '659159'
, '691617'
, '654358'
, '654359'
, '644865'
, '661740'
, '652162'
, '690329'
, '618633'
, '664713'
, '660641'
, '658067'
, '660007'
, '658072'
, '659309'
, '655513'
, '656377'
, '654077'
, '655860'
, '658475'
, '659055'
, '689025'
, '642510'
, '657412'
, '654869'
, '659021'
, '689459'
, '657068'
, '658513'
, '662522'
, '658208'
, '660611'
, '655828'
, '653181'
, '656210'
, '655067'
, '658480'
, '652161'
, '686926'
, '688568'
)
ORDER BY  Service_End_Date
