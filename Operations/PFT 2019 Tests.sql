SELECT	T.WO_No
		, Company_No
		, Company_Name
		, T.Customer_No
		, T.Customer_Name
		, T.Service_Type
		, T.Service_Start_Date
		, T.Service_End_Date
		, T.Test_Type
		, T.Test_NO
		, SP.PFT_CT
		, T.Description
FROM
(
	SELECT	WOH.No_ AS WO_No
			, C.[Company No_] AS Company_No
			, C.[Company Name] AS Company_Name
			, WOH.[Customer No_] AS Customer_No
			, WOH.[Customer Name] AS Customer_Name
			, WOH.service_type	AS Service_Type
			, S.Service_Start_Date
			, S.Service_End_Date
			, WOL.Test_Type
			, WOL.Test_NO
			, WOL.Description
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		INNER JOIN
			(
				SELECT	DISTINCT WO_No
						, Test_Type
						, Test_NO
						, Description
				FROM
				(
					SELECT	W1.[Work Order No_] AS WO_No
							, W1.Type AS Test_Type
							, W1.No_ AS Test_NO
							, W1.Description
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W1
						INNER JOIN	
							(
								SELECT	W.[Work Order No_] AS WO_No
										, MAX(W.[Line No_]) AS Line_No
								FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
									INNER JOIN EXM_NAVISION.dbo.Examinetics$panel P ON P.panel_no = W.No_
									INNER JOIN EXM_NAVISION.dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
									INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = PL.test_no
								WHERE W.TYPE = 'PANEL'
									AND T.dp_table IN ('SPIROMETRY')
								GROUP BY [Work Order No_]
							) M ON M.WO_No = W1.[Work Order No_]
								AND M.Line_No = W1.[Line No_]

					UNION ALL
					SELECT	W1.[Work Order No_] AS WO_No
							, W1.Type AS Test_Type
							, W1.No_ AS Test_NO
							, W1.Description
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W1
						INNER JOIN	
							(
								SELECT	W.[Work Order No_] AS WO_No
										, MAX(W.[Line No_]) AS Line_No
								FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
									INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = W.No_
									WHERE W.TYPE = 'TEST'
										AND T.dp_table IN ('SPIROMETRY')
								GROUP BY [Work Order No_]
							) M ON M.WO_No = W1.[Work Order No_]
								AND M.Line_No = W1.[Line No_]
				) A
			) WOL ON WOL.WO_No = WOH.No_
	WHERE year(WOH.[Service End Date]) = 2019
		AND S.WO_Status NOT IN ('LOST', 'CANCELLED')
		AND WOH.service_type IN ('AUDIO', 'MMP', 'XRAY')
) T
	INNER JOIN
		(
			SELECT	B.WO_No
					, COUNT(*) AS PFT_CT
			FROM dbo.SPIROMETRY S
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = S.BATCH_ID
			GROUP BY B.WO_No
		) SP ON SP.WO_No = T.WO_No COLLATE Latin1_General_100_CI_AS
