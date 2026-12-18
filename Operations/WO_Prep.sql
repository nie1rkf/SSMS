DECLARE @PARM_SentCSC	VARCHAR(5)
DECLARE @PARM_Service	VARCHAR(20)
DECLARE @PARM_Blanks	VARCHAR(5)

SET @PARM_SentCSC	= 'N'
SET @PARM_Service	= 'ALL'
SET @PARM_Blanks	= 'Y'

SELECT	WOH.No_																	AS WO_No
		, WOC.[Customer No_]													AS CUST_No
		, WOC.[Customer Name]													AS CUST_Name
		, WOH.[Account Administrator]											AS WO_CSC
		, S.WO_Status															AS WO_Status
		, WOH.service_type														AS WO_ServiceType
		, CONVERT(VARCHAR(8), S.Service_Start_Date, 1)							AS WO_SvcStart
		, CONVERT(VARCHAR(8), S.Service_End_Date, 1)							AS WO_SvcEnd
		, S.Service_Start_Date													AS WO_SvcStartDate
		, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0)					AS RPR_Revenue

		, CONVERT(VARCHAR(8), NULLIF(WOC.Sent_AA, '1/1/1753'), 1)				AS Sent_AA
		, WOC.[Blank Cards Required]											AS CUST_Blanks
        , WOC.[Spanish Cards Required]											AS CUST_Spanish_PrePrint
		, WOC.Questionnaires													AS CUST_RC_Quests
		, WOC.Prep_Note															AS CUST_Prep_Note
		, WOC.Confirm_Letter													AS CUST_Confirm_Letter
		, CONVERT(VARCHAR(8), NULLIF(WOC.Confirm_Sent, '1/1/1753'), 1)			AS CUST_Confirm_Sent
		, CONVERT(VARCHAR(8), NULLIF(WOC.Prep_Sent, '1/1/1753'), 1)				AS CUST_Prep_Sent
		, CONVERT(VARCHAR(8), NULLIF(WOC.wo_disposition_date, '1/1/1753'), 1)	AS CUST_WO_Disposition_Date
		, CONVERT(VARCHAR(8), NULLIF(WOC.Confirm_Call, '1/1/1753'), 1)			AS CUST_Confirm_Call
		, WOC.general_hq														AS CUST_General_HQ
		, WOC.worker_hq															AS CUST_Worker_HQ
		, WOC.dot_book															AS CUST_DOT_Book
		, WOC.hear_hist															AS CUST_Hearing_Bklt
		, WOC.med_hist															AS CUST_OC_Med_Quest
		, WOC.span_oc_quest														AS CUST_Spanish_OC_Quest
		, WOC.span_rc_quest														AS CUST_Spanish_RC_Quest
		, WOC.hear_quest														AS CUST_Spanish_Hear_Bklt
		, CONVERT(VARCHAR(8), NULLIF(Cust.CAL_sent, '1/1/1753'), 1)				AS CUST_CALsent
		, CONVERT(VARCHAR(8), NULLIF(Cust.CAL_agreed, '1/1/1753'), 1)			AS CUST_CALagreed
        , Cust.CAL_inherited													AS CUST_CALinherited
        , Cust.[conversion_progress]											AS CUST_Conv
        , Cust.set_code															AS CUST_setcode
        , WOH.[Final Screening Times TBD]										AS WO_TBD
        , CONVERT(VARCHAR(8), WOH.date_verbal, 1)								AS Date_Verbal
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN dbo.[Examinetics$Work Order Customers] WOC ON WOC.[Work Order No_] = WOH.No_
	INNER JOIN dbo.Examinetics$Customer Cust ON Cust.No_ = WOC.[Customer No_]
WHERE S.Service_Date >= DATEADD(DAY , 1 - DATEPART(WEEKDAY, DATEADD(DAY, 1, GETDATE())), DATEADD(DAY, 1, GETDATE()))
	AND (WOH.service_type = @PARM_Service OR (@PARM_Service = 'ALL' AND WOH.service_type IN ('AUDIO', 'AUDIO NT','MMP', 'XRAY')))
	AND S.WO_Status IN ('BOOKED', 'SCHEDULED')
	AND Cust.set_code NOT LIKE 'XM%'
	AND ((@PARM_SentCSC = 'N' AND NULLIF(WOC.Sent_AA, '1/1/1753') IS NULL) OR @PARM_SentCSC = 'Y')
	AND ((((WOC.[Blank Cards Required] > 0 OR WOC.Questionnaires > 0 OR NULLIF(WOC.Confirm_Letter, '') IS NOT NULL) AND @PARM_Blanks = 'Y') OR @PARM_Blanks <> 'Y')
		OR WOC.general_hq > 0
		OR WOC.worker_hq > 0
		OR WOC.dot_book > 0
		OR WOC.hear_hist > 0
		OR WOC.med_hist > 0
		OR WOC.span_oc_quest > 0
		OR WOC.span_rc_quest > 0
		OR WOC.hear_quest > 0)










	
ORDER BY WOH.[Service Start Date]
		, WOH.[Account Administrator]

