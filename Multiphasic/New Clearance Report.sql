DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START = CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
SET @PARM_STOP = DATEADD(WEEK, 2, CONVERT(DATETIME, CONVERT(DATE, GETDATE())))

--SELECT @PARM_START, @PARM_STOP

SELECT	WOH.No_					AS WO_No
		, S.Service_Start_Date	AS Service_Start_Date
		, S.Service_End_Date	AS Service_End_Date
		, C.[Company No_]		AS Company_No
		, C.[Company Name]		AS Company_Name
		, WOH.[Customer No_]	AS Customer_No
		, WOH.[Customer Name]	AS Customer_Name
		, s.WO_Status
		, COALESCE(NULLIF(STE.Name		 , ''), 'N/A')		AS Site_Contact_Name
		, COALESCE(NULLIF(STE.[E-Mail]	 , ''), 'N/A')		AS Site_Contact_Email
		, COALESCE(NULLIF(STE.[Phone No_], ''), 'N/A')		AS Site_Contact_Phone
		, X.LNF_NAME			AS LNF_NAME
		, X.Last_Clr_Date		AS Last_Clr_Date
		, CASE WHEN CONVERT(DEC(10,1), ROUND((DATEDIFF(DAY, X.Last_Clr_Date, S.Service_Start_Date) * 1.0) / 364, 1)) > 3 THEN 'Red' END AS OverDue_Red
FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
	INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN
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
						AND W.TYPE = 'PANEL'
						AND T.dp_table = 'RESPFIT'

				UNION ALL
				SELECT	W.[Work Order No_] AS WO_No
				FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
					INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = W.No_
					WHERE W.[No_ Scheduled] > 0 
						AND W.TYPE = 'TEST'
						AND T.dp_table = 'RESPFIT'
			) A
		) WOL ON WOL.WO_No = WOH.No_
	LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Customer CUS 
			LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Contact STE ON STE.No_ = CUS.[Site Contact No_]
		ON CUS.No_ = WOH.[Customer No_]
	LEFT OUTER JOIN 
		(
			SELECT	P.ORG9_ID
					, C.Employee_ID
					, P.LAST_NAME + ', ' + P.FIRST_NAME AS LNF_NAME
					, MAX(Test_Date) AS Last_Clr_Date
			FROM dbo.EXM_Clearance C
				INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = C.Employee_ID
									AND P.EMPLOYMENT_STATUS = 'Active'
			WHERE C.Review_Category_ID = 2
			GROUP BY P.ORG9_ID
					, C.Employee_ID
					, P.LAST_NAME + ', ' + P.FIRST_NAME
		) X ON X.ORG9_ID = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS
WHERE WOH.[Service End Date] BETWEEN @PARM_START AND @PARM_STOP
	AND S.WO_Status IN ('SCHEDULED', 'BOOKED')
	AND WOH.service_type IN ('AUDIO', 'AUDIO NT', 'MMP', 'XRAY')