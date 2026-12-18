SELECT *
FROM
(
	SELECT *
			, (SELECT COUNT(*) FROM DataPipe_PROD.dbo.HEARING H INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID WHERE B.WO_No COLLATE Latin1_General_100_CI_AS = X.WO_No) AS HEARING_CT
			, (SELECT COUNT(*) FROM DataPipe_PROD.dbo.RESPFIT H INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID WHERE B.WO_No COLLATE Latin1_General_100_CI_AS = X.WO_No) AS RESPFIT_CT
			, (SELECT COUNT(*) FROM DataPipe_PROD.dbo.SPIROMETRY H INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID WHERE B.WO_No COLLATE Latin1_General_100_CI_AS = X.WO_No) AS PFT_CT
			, (SELECT TOP 1 BS.Name FROM DataPipe_PROD.dbo.EXMFLW_Entities E INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = E.BATCH_ID INNER JOIN DataPipe_PROD.dbo.EXMFLW_BaseStates BS ON BS.ID = E.CurrentBaseStateID WHERE B.WO_No COLLATE Latin1_General_100_CI_AS = X.WO_No ORDER BY BS.State_Comparison_Weight DESC) AS BaseName
	FROM
	(
		select	WOH.No_ AS WO_No
				, WOH.[Service Start Date]
				, WOH.[Service End Date]
				, CASE WHEN WOH.Reported = 1 THEN 'REPORTED' ELSE S.WO_Status END AS WO_Status
				, WOH.Invoiced
				, COUNT(DISTINCT BS.Name) AS CT
		from dbo.[Examinetics$Work Order Header] WOH 
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN DataPipe_PROD.dbo.BATCH B
					INNER JOIN DataPipe_PROD.dbo.EXMFLW_Entities E 
					INNER JOIN DataPipe_PROD.dbo.EXMFLW_BaseStates BS ON BS.ID = E.CurrentBaseStateID 
				ON E.BATCH_ID = B.BATCH_ID 
					AND E.Table_Ref = 'BATCH'
			ON B.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
		WHERE S.WO_Status NOT IN ('LOST', 'CANCELLED', 'CLOSED', 'OPEN', 'REQUESTED')
			AND YEAR(WOH.[Service Start Date]) = 2022
			AND MONTH(WOH.[Service Start Date]) IN (7)
			AND MONTH(WOH.[Service End Date]) <> 9
			AND WOH.[Customer No_] NOT IN ('100001')
			--AND WOH.Invoiced = 1
			AND CASE WHEN WOH.Reported = 1 THEN 'REPORTED' ELSE S.WO_Status END <> 'REPORTED'
		GROUP BY WOH.No_
				, WOH.[Service Start Date]
				, WOH.[Service End Date]
				, CASE WHEN WOH.Reported = 1 THEN 'REPORTED' ELSE S.WO_Status END
				, WOH.Invoiced
	) X
	WHERE CT = 1
) T
WHERE T.BaseName = 'Completed'
--WHERE WO_No = '577986'
ORDER BY T.WO_No

