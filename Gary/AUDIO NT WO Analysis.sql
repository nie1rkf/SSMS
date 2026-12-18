select *
from
(
	SELECT	C.[Company No_]				AS ORG2_ID
			, C.[Company Name]			AS ORG2_NAME
			, WOH.[Customer No_]		AS ORG9_ID
			, WOH.[Customer Name]		AS ORG9_NAME
			, S.WO_Status				AS WO_Status
			, WOH.service_type			AS Service_Type
			, WOH.[Service Start Date]	AS Service_Start_Date
			, WOH.[Service End Date]	AS Service_End_Date
			, DATEDIFF(DAY, WOH.[Service Start Date], WOH.[Service End Date]) + 1 AS Service_Days
			, WOH.No_					AS WO_No
			, STUFF((	SELECT DISTINCT'|' +  TEST_CATEGORY
						FROM
						(
							SELECT	W.[Work Order No_] AS WO_No
									, T.dp_table AS TEST_CATEGORY
							FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
								INNER JOIN EXM_NAVISION.dbo.Examinetics$panel P ON P.panel_no = W.No_
								INNER JOIN EXM_NAVISION.dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
								INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = PL.test_no
							WHERE W.[No_ Scheduled] > 0
								AND W.TYPE = 'PANEL'
								AND T.dp_table IN ('HEARING', 'CVISIT', 'SPIROMETRY', 'RESPFIT', 'VISION')

							UNION ALL
							SELECT	W.[Work Order No_] AS WO_No
									, T.dp_table AS TEST_CATEGORY
							FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
								INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = W.No_
							WHERE W.[No_ Scheduled] > 0
								AND W.TYPE = 'TEST'
								AND T.dp_table IN ('HEARING', 'CVISIT', 'SPIROMETRY', 'RESPFIT', 'VISION')
						) A 
						WHERE WO_No = WOH.No_
						FOR XML PATH('')),1,1,'') AS WO_Test_Category

			, STUFF((	SELECT DISTINCT'|' +  No_
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line]
						WHERE [Work Order No_] = WOH.No_
							AND Type = 'CHARGE'
							AND No_ NOT IN ('SAFETY SANI FUEL', 'SURCHARGE ROUTED', 'EQUIPMENT', 'RESPIRATOR LOAN FEE', 'OT RATE', 'PORTACOUNT'
												, 'DISC-CANCELLATION', 'DISC-PRICING', 'HCP BINDER', 'NOTE')

						FOR XML PATH('')),1,1,'') AS WO_Charge

			, WOL.DESCRIPTION
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Customer CUS ON CUS.No_ = WOH.[Customer No_]
													AND CUS.[Credit Limit (LCY)] = 0
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
																AND WOL.Type = 'CHARGE'
																AND WOL.No_ = 'HCP Binder'
	WHERE year(WOH.[Service End Date]) IN (2025)
	--WHERE DATEADD(DAY, 7, WOH.[Service End Date]) BETWEEN @PARM_START AND  @PARM_STOP
		AND S.WO_Status NOT IN ('LOST', 'CANCELLED')
		AND WOH.service_type IN ( 'AUDIO NT')
) x
WHERE CHARINDEX('HEARING', WO_Test_Category) = 0