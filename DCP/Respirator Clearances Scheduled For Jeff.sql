/*
				SELECT	C.[Company No_]			AS Company_No
						, C.[Company Name]		AS Company_Name
						, WOH.[Customer No_]	AS Customer_No
						, WOH.[Customer Name]	AS Customer_Name
						, WOH.[Service End Date]	AS Service_End_Date
						, WOH.No_				AS WO_No
						, WOL.Panel_No
						, WOL.Description
						, WOL.Scheduled
						, WOL.Serviced
						, WOL.Invoiced
						, D.EMPLOYEE_CT
						, D.CLEARANCE_CT
				FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
					INNER JOIN EXAM_PROD.dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
					INNER JOIN
						(
							SELECT	W.[Work Order No_]	AS WO_No
									, W.No_				AS Panel_No
									, W.Description		AS Description
									, W.[No_ Scheduled] AS Scheduled
									, W.[No_ Serviced]	AS Serviced
									, W.[No_ Invoiced]	AS Invoiced
							FROM EXAM_PROD.dbo.[Examinetics$Work Order Line] W
								INNER JOIN EXAM_PROD.dbo.Examinetics$panel P ON P.panel_no = W.No_
								--INNER JOIN EXAM_PROD.dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
								--INNER JOIN EXAM_PROD.dbo.Examinetics$test T ON T.test_no = PL.test_no
							WHERE W.TYPE IN ('PANEL')
								AND W.No_ IN ('00010', '00011', '00012', '00013', '00014', '00023', '00024', '00201')
								--AND T.dp_table = 'RESPFIT' 
								
							--UNION ALL
							--SELECT	W.[Work Order No_] AS WO_No
							--		, W.Description
							--		, W.[No_ Scheduled] AS Scheduled
							--		, W.[No_ Serviced]	AS Serviced
							--		, W.[No_ Invoiced]	AS Invoiced
							--FROM EXAM_PROD.dbo.[Examinetics$Work Order Line] W
							--	INNER JOIN EXAM_PROD.dbo.Examinetics$test T ON T.test_no = W.No_
							--WHERE W.TYPE IN ('TEST')
							--	AND T.dp_table = 'RESPFIT' 
						) WOL ON WOL.WO_No = WOH.No_
						LEFT OUTER JOIN
							(
								SELECT	B.WO_No
										, COUNT(C.EMPLOYEE_ID) AS CLEARANCE_CT
										, COUNT(DISTINCT C.EMPLOYEE_ID) AS EMPLOYEE_CT
								FROM dbo.EXM_Clearance C
									INNER JOIN dbo.BATCH B ON B.BATCH_ID = C.BATCH_ID
								GROUP BY B.WO_No
							) D ON D.WO_No = WOH.No_ COLLATE SQL_Latin1_General_CP1_CI_AS
					WHERE WOH.[Service Start Date] >= '8/20/2015' AND WOH.[Service End Date] <= '10/9/2015'
*/
SELECT	C.[Company No_]			AS Company_No
		, C.[Company Name]		AS Company_Name
		, WOH.[Customer No_]	AS Customer_No
		, WOH.[Customer Name]	AS Customer_Name
		, WOH.[Service Start Date]	AS Service_Start_Date
		, WOH.[Service End Date]	AS Service_End_Date
		, WOH.No_				AS WO_No
		, WOL.Panel_No
		, WOL.Description
		, WOL.Scheduled
		, WOL.Serviced
		, WOL.Invoiced
		, COALESCE(D.EMPLOYEE_CT, 0)	AS EMPLOYEE_CT
		, COALESCE(D.CLEARANCE_CT, 0)	AS CLEARANCE_CT
FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN EXAM_PROD.dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
	INNER JOIN
		(
			SELECT	W.[Work Order No_]	AS WO_No
					, W.No_				AS Panel_No
					, W.Description		AS Description
					, W.[No_ Scheduled] AS Scheduled
					, W.[No_ Serviced]	AS Serviced
					, W.[No_ Invoiced]	AS Invoiced
			FROM EXAM_PROD.dbo.[Examinetics$Work Order Line] W
				INNER JOIN EXAM_PROD.dbo.Examinetics$panel P ON P.panel_no = W.No_
														AND (P.description LIKE '%RESPCLR%' OR panel_no IN ('00010', '00011', '00012', '00013', '00014', '00023', '00024', '00201'))
														AND NULLIF(inactive_date, '1753-01-01 00:00:00.000') IS NULL
			WHERE W.TYPE IN ('PANEL')
				--AND W.No_ IN ('00010', '00011', '00012', '00013', '00014', '00023', '00024', '00201')
		) WOL ON WOL.WO_No = WOH.No_
	LEFT OUTER JOIN
		(
			SELECT	B.WO_No
					, COUNT(C.EMPLOYEE_ID) AS CLEARANCE_CT
					, COUNT(DISTINCT C.EMPLOYEE_ID) AS EMPLOYEE_CT
			FROM dbo.EXM_Clearance C
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = C.BATCH_ID
			GROUP BY B.WO_No
		) D ON D.WO_No = WOH.No_ COLLATE SQL_Latin1_General_CP1_CI_AS
WHERE WOH.[Service Start Date] >= '8/20/2015' AND WOH.[Service End Date] <= '10/9/2015'
ORDER BY Company_Name
		, Customer_Name		

	--SELECT p.*
	--FROM EXAM_PROD.dbo.Examinetics$panel P
	--WHERE (description LIKE '%RESPCLR%' or description like '%cl_rc%')
	--	and nullif(inactive_date, '1753-01-01 00:00:00.000') is null
	--ORDER BY panel_no

	--SELECT P.*
	--FROM EXAM_PROD.dbo.Examinetics$panel P
	--WHERE panel_no IN ('00010', '00011', '00012', '00013', '00014', '00023', '00024', '00201')
	--ORDER BY panel_no

	--SELECT P.*
	--FROM EXAM_PROD.dbo.Examinetics$panel P
	--WHERE gen_prod_posting_group = 'CLEAR'
	--ORDER BY panel_no

--SELECT * FROM BATCH WHERE BATCH_ID IN (
-- '4352733'
--, '4353915'
--, '4354963'
--, '4356030'
--, '4357048'
--, '4358952'
--, '4359266'
--)