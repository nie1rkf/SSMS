--===============================================================================
-- XM_DCP_Received
--===============================================================================
SELECT	Sort
		, WE_Received_DCP
		, Date_Received_DCP
		, AUDIO_Revenue
		, MMP_Revenue
		, XRAY_Revenue
		, CLEARANCE_Revenue
		, DATASVCS_Revenue
		, TOTAL_Revenue
FROM
(
	SELECT	1 AS Sort
			, WE_Received_DCP
			, Date_Received_DCP
			, SUM(AUDIO_Revenue) AS AUDIO_Revenue
			, SUM(MMP_Revenue) AS MMP_Revenue
			, SUM(XRAY_Revenue) AS XRAY_Revenue
			, SUM(CLEARANCE_Revenue) AS CLEARANCE_Revenue
			, SUM(DATASVCS_Revenue) AS DATASVCS_Revenue
			, SUM(AUDIO_Revenue) + SUM(MMP_Revenue) + SUM(XRAY_Revenue) + SUM(CLEARANCE_Revenue) + SUM(DATASVCS_Revenue) AS TOTAL_Revenue
	FROM MIS_Reports.dbo.BI_DCP_Billing_Check_In_Out
	WHERE WE_Received_DCP = DATEADD(DAY, 7 - DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))), CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
	GROUP BY WE_Received_DCP
			, Date_Received_DCP

	UNION ALL
	SELECT	2 AS Sort
			, WE_Received_DCP
			, WE_Received_DCP
			, SUM(AUDIO_Revenue) AS AUDIO_Revenue
			, SUM(MMP_Revenue) AS MMP_Revenue
			, SUM(XRAY_Revenue) AS XRAY_Revenue
			, SUM(CLEARANCE_Revenue) AS CLEARANCE_Revenue
			, SUM(DATASVCS_Revenue) AS DATASVCS_Revenue
			, SUM(AUDIO_Revenue) + SUM(MMP_Revenue) + SUM(XRAY_Revenue) + SUM(CLEARANCE_Revenue) + SUM(DATASVCS_Revenue) AS TOTAL_Revenue
	FROM MIS_Reports.dbo.BI_DCP_Billing_Check_In_Out
	WHERE WE_Received_DCP = DATEADD(WEEK, -1, DATEADD(DAY, 7 - DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))), CONVERT(DATETIME, CONVERT(DATE, GETDATE()))))
	GROUP BY WE_Received_DCP
) T
ORDER BY Sort
		, Date_Received_DCP


--===============================================================================
-- XM_Completed_Mailing
--===============================================================================
SELECT	Sort
		, WE_MAIL_DATE
		, MAIL_DATE
		, AUDIO_Revenue
		, MMP_Revenue
		, XRAY_Revenue
		, CLEARANCE_Revenue
		, DATASVCS_Revenue
		, TOTAL_Revenue
FROM
(
	SELECT	1 AS Sort
			, WE_MAIL_DATE
			, MAIL_DATE
			, SUM(AUDIO_Revenue) AS AUDIO_Revenue
			, SUM(MMP_Revenue) AS MMP_Revenue
			, SUM(XRAY_Revenue) AS XRAY_Revenue
			, SUM(CLEARANCE_Revenue) AS CLEARANCE_Revenue
			, SUM(DATASVCS_Revenue) AS DATASVCS_Revenue
			, SUM(AUDIO_Revenue) + SUM(MMP_Revenue) + SUM(XRAY_Revenue) + SUM(CLEARANCE_Revenue) + SUM(DATASVCS_Revenue) AS TOTAL_Revenue
	FROM MIS_Reports.dbo.BI_DCP_Billing_Check_In_Out
	WHERE WE_MAIL_DATE = DATEADD(DAY, 7 - DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))), CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
		AND MAIL_COMPLETE = 1
	GROUP BY WE_MAIL_DATE
			, MAIL_DATE

	UNION ALL
	SELECT	2 AS Sort
			, WE_MAIL_DATE
			, WE_MAIL_DATE
			, SUM(AUDIO_Revenue) AS AUDIO_Revenue
			, SUM(MMP_Revenue) AS MMP_Revenue
			, SUM(XRAY_Revenue) AS XRAY_Revenue
			, SUM(CLEARANCE_Revenue) AS CLEARANCE_Revenue
			, SUM(DATASVCS_Revenue) AS DATASVCS_Revenue
			, SUM(AUDIO_Revenue) + SUM(MMP_Revenue) + SUM(XRAY_Revenue) + SUM(CLEARANCE_Revenue) + SUM(DATASVCS_Revenue) AS TOTAL_Revenue
	FROM MIS_Reports.dbo.BI_DCP_Billing_Check_In_Out
	WHERE WE_MAIL_DATE = DATEADD(WEEK, -1, DATEADD(DAY, 7 - DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))), CONVERT(DATETIME, CONVERT(DATE, GETDATE()))))
		AND MAIL_COMPLETE = 1
	GROUP BY WE_MAIL_DATE
)T
ORDER BY  Sort
		, MAIL_DATE

--===============================================================================
-- XM_Revenue_In_DCP
--===============================================================================
SELECT	DCP_Period_Yr
		, DCP_Period
		, SUM(AUDIO_Revenue) AS AUDIO_Revenue
		, SUM(MMP_Revenue) AS MMP_Revenue
		, SUM(XRAY_Revenue) AS XRAY_Revenue
		, SUM(CLEARANCE_Revenue) AS CLEARANCE_Revenue
		, SUM(DATASVCS_Revenue) AS DATASVCS_Revenue
		, SUM(AUDIO_Revenue) + SUM(MMP_Revenue) + SUM(XRAY_Revenue) + SUM(CLEARANCE_Revenue) + SUM(DATASVCS_Revenue) AS TOTAL_Revenue
FROM MIS_Reports.dbo.BI_DCP_Billing_Check_In_Out
WHERE MAIL_COMPLETE = 0
GROUP BY DCP_Period_Yr
		, DCP_Period
ORDER BY DCP_Period_Yr
		, DCP_Period

--===============================================================================
-- XM_Chart
--===============================================================================
SELECT	Period_Yr
		, Period
		, CATEGORY
		, CATEGORY_COLOR
		, TOTAL_Revenue
FROM
(
	SELECT	DCP_Period_Yr	AS Period_Yr
			, DCP_Period	AS Period
			, 'DCP Received' AS CATEGORY
			, 'Red' AS CATEGORY_COLOR
			, SUM(AUDIO_Revenue) + SUM(MMP_Revenue) + SUM(XRAY_Revenue) + SUM(CLEARANCE_Revenue) + SUM(DATASVCS_Revenue) AS TOTAL_Revenue
	FROM MIS_Reports.dbo.BI_DCP_Billing_Check_In_Out
	GROUP BY DCP_Period_Yr
			, DCP_Period

	UNION ALL
	SELECT	Period_Yr
			, Period
			, CATEGORY
			, CATEGORY_COLOR
			, TOTAL_Revenue
	FROM
	(
		SELECT	ROW_NUMBER() OVER (ORDER BY MAIL_Period_Yr DESC, MAIL_Period DESC) AS ROWNO
				, MAIL_Period_Yr	AS Period_Yr
				, MAIL_Period		AS Period
				, 'Mailed' AS CATEGORY
				, 'Green' AS CATEGORY_COLOR
			, SUM(AUDIO_Revenue) + SUM(MMP_Revenue) + SUM(XRAY_Revenue) + SUM(CLEARANCE_Revenue) + SUM(DATASVCS_Revenue) AS TOTAL_Revenue
		FROM MIS_Reports.dbo.BI_DCP_Billing_Check_In_Out
		WHERE MAIL_COMPLETE = 1
		GROUP BY MAIL_Period_Yr
				, MAIL_Period
	) M
	WHERE ROWNO <=12

	UNION ALL
	SELECT	DCP_Period_Yr	AS Period_Yr
			, DCP_Period	AS Period
			, 'Not Mailed' AS CATEGORY
			, 'Navy' AS CATEGORY_COLOR
			, SUM(AUDIO_Revenue) + SUM(MMP_Revenue) + SUM(XRAY_Revenue) + SUM(CLEARANCE_Revenue) + SUM(DATASVCS_Revenue) AS TOTAL_Revenue
	FROM MIS_Reports.dbo.BI_DCP_Billing_Check_In_Out
	WHERE MAIL_COMPLETE = 0
	GROUP BY DCP_Period_Yr
			, DCP_Period
) T
ORDER BY Period_Yr
		, Period
		, CATEGORY