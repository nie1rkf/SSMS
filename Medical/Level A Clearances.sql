SELECT	WOH.service_type AS Service_Type
		, CASE WHEN C.Questionnaire_ID IN ('RESPCLR_007', 'RESPCLR_008', 'RESPCLR_009', 'RESPCLR_010', 'RESPCLR_012') THEN 'Online' ELSE 'Paper' END AS Quest_Type
		, O.ORG_NAME AS Client_Name
		--, COUNT(DISTINCT C.ORG2_ID) AS Clients
		--, COUNT(*) AS Clearance_Count
		--, SUM(CASE WHEN C.Target_Minimum_Level_ID = 4 THEN 1 ELSE 0 END) AS Target_Minimum_Level_A
		, SUM(CASE WHEN C.Level_ID = 4 THEN 1 ELSE 0 END) AS Level_A
FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.BATCH B ON B.WO_No = WOH.No_ collate Latin1_General_100_CI_AS
	INNER JOIN dbo.EXM_Clearance C ON C.Batch_ID = B.BATCH_ID
								AND C.Review_Category_ID = 2
	INNER JOIN dbo.EXM_ORGINFO O ON O.ORG_ID = C.Org2_ID
WHERE YEAR(WOH.[Service Start Date]) = 2024
--and woh.service_type = 'AUDIO'
AND C.Questionnaire_ID IS NOT NULL
GROUP BY WOH.service_type
		, CASE WHEN C.Questionnaire_ID IN ('RESPCLR_007', 'RESPCLR_008', 'RESPCLR_009', 'RESPCLR_010', 'RESPCLR_012') THEN 'Online' ELSE 'Paper' END
		, O.ORG_NAME
		order by WOH.service_type 
				, CASE WHEN C.Questionnaire_ID IN ('RESPCLR_007', 'RESPCLR_008', 'RESPCLR_009', 'RESPCLR_010', 'RESPCLR_012') THEN 'Online' ELSE 'Paper' END
				, O.ORG_NAME