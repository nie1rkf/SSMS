	DECLARE	@VAR_CurrentUser	VARCHAR(25)	-- Current User
	DECLARE	@VAR_ORG1_ID		VARCHAR(12)	-- Examinetics
	DECLARE	@VAR_ORG2_ID		VARCHAR(12)	-- 111225
	DECLARE @VAR_ServiceStart	DATETIME	-- Service Start Date
	DECLARE @VAR_ServiceEnd		DATETIME	-- Service Stop Date
	DECLARE @VAR_ServiceType	VARCHAR(20)	-- Service Type



	SET @VAR_CurrentUser	= 'BNSF_CHS'	-- For MOD_USER_NAME
	SET @VAR_ORG1_ID		= 'EXAMINETICS'	-- Default ORG1_ID
	SET @VAR_ORG2_ID		= '102457'		-- Default ORG2_ID
	SET @VAR_ServiceStart	= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
	SET @VAR_ServiceEnd		= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
	SET @VAR_ServiceType	= 'DATASVCS'
/*
IF OBJECT_ID('tempdb..#TBL_WO') IS NOT NULL
	DROP TABLE #TBL_WO

CREATE TABLE #TBL_WO
(
	WO_No VARCHAR(20)
)

INSERT INTO #TBL_WO 
	EXEC dbo.up_EXM_WorkorderInsert @VAR_ORG2_ID, @VAR_ServiceStart, @VAR_ServiceEnd, @VAR_ServiceType	

*/

DECLARE @CT AS INT
SET @CT = (SELECT COUNT(*) AS CT
			FROM dbo.EXMCDF_DataImport_CHS_BNSF_AUDIO T
				LEFT OUTER JOIN 
					(
						SELECT	EMPLOYEE_ID
								, TEST_DATE
								, TEST_TIME
								, TEST_TYPE
								, (
									SELECT	LEFT_500HZ	AS [L500]
											, LEFT_1KHZ	AS [L1K]
											, LEFT_2KHZ	AS [L2K]
											, LEFT_3KHZ	AS [L3K]
											, LEFT_4KHZ	AS [L4K]
											, LEFT_6KHZ	AS [L6K]
											, LEFT_8KHZ	AS [L8K]
											, RIGHT_500HZ	AS [R500]
											, RIGHT_1KHZ	AS [R1K]
											, RIGHT_2KHZ	AS [R2K]
											, RIGHT_3KHZ	AS [R3K]
											, RIGHT_4KHZ	AS [R4K]
											, RIGHT_6KHZ	AS [R6K]
											, RIGHT_8KHZ	AS [R8K]
									FROM [MERCATOR\ALPHA].DATAPIPE_PROD.dbo.HEARING B
									WHERE B.EMPLOYEE_ID = A.EMPLOYEE_ID
										AND B.TEST_DATE = A.TEST_DATE
										AND B.TEST_TIME = A.TEST_TIME
									FOR XML PATH('')
										, TYPE
								) AS THRESHOLD_STRING
						FROM [MERCATOR\ALPHA].DATAPIPE_PROD.dbo.HEARING A
					) H ON H.EMPLOYEE_ID = T.EMPLOYEE_ID
						AND H.TEST_DATE = T.TEST_DATE
						AND H.TEST_TIME = T.TEST_TIME
						AND H.TEST_TYPE = LEFT(T.TEST_TYPE, 1)
						AND CONVERT(VARCHAR(MAX), H.THRESHOLD_STRING) = CONVERT(VARCHAR(MAX), T.REV_THRESHOLD_STRING)
			WHERE H.EMPLOYEE_ID IS NOT NULL
				AND T.LOG_ID = 134)
select @CT

/*
--INSERT INTO dbo.[Examinetics$Work Order Header]
--	([No_], [Creation Date], [Status], [Open], [Requested], [Verbal], [Written], [Booked], [Communicated], [Serviced], [Reported], [Invoiced], [Collected], [Closed], [Cancelled], [Lost]
--	, [Account Administrator], [Service Address], [Service Address 2], [Service City], [Service State], [Service Post Code], [Service Start Date], [Service End Date]
--	, [No_ Series], [Customer No_], [Customer Name], [Primary Unit No_], [Resources Requested], [Equipment Requested], [Reason Code], [Time Zone], [Unit Schedule Approval ID], [Unit Schedule Approval Date]
--	, [Months to Reschedule], [Communication Sent], [Potential Revenue], [Prior Work Order No_], [Review Customer Comments], [Final Screening Times TBD]
--	, [Status_Date], [Modified_Date], [Modified_By], [Req_Spanish], [Source], [opportunity_key], [CDT_done], [service_type]
--	, [date_started], [date_requested], [date_verbal], [date_written], [date_booked], [date_communicated], [date_serviced], [date_reported], [date_invoiced], [date_collected], [date_closed], [date_cancelled], [date_lost]
--	, [NUT_program], [min_unit_required], [required_days], [required_techs], [TEMP_backlogwo], [prior_provider], [BoundRes], [Travel Records], [Travel Needs Booking]
--	, [region_no], [mgr_override], [New Customer], [department_code], [salesperson_code], [invoice_ready], [need_call_confirm], [finance_override], [invoiced_manual], [do_not_copy], [checked_date], [checked_user]
--	, [sser], [sser_userid], [sser_date], [variance], [travel_no], [travel_employee_no], [tech_assign_override], [tech_assign_reason_code], [travel_needs_booking], [tech_assign_mgr_code], [travel_status]
--	, [received_date], [plan_approved_by], [plan_approved_date], [plan_approved_resource], [storage_box], [warning_flag], [warning_reason], [warning_chkd_date], [warning_chkd_by])
SELECT	'450013' /*(SELECT WO_No FROM #TBL_WO)*/ AS No_
		, W.[Creation Date]
		, W.[Status]
		, W.[Open]
		, W.[Requested]
		, W.[Verbal]
		, W.[Written]
		, W.[Booked]
		, W.[Communicated]
		, W.[Serviced]
		, W.[Reported]
		, W.[Invoiced]
		, W.[Collected]
		, W.[Closed]
		, W.[Cancelled]
		, W.[Lost]
		, W.[Account Administrator]
		, C.Address					AS [Service Address]
		, C.[Address 2]				AS [Service Address 2]
		, C.City					AS [Service City]
		, C.County					AS [Service State]
		, C.[Post Code]				AS [Service Post Code]
		, CONVERT(DATETIME, CONVERT(DATE, GETDATE())) AS [Service Start Date]
		, CONVERT(DATETIME, CONVERT(DATE, GETDATE())) AS [Service End Date]
		, W.[No_ Series]			AS [No_ Series]
		, C.No_						AS [Customer No_]
		, C.Name					AS [Customer Name]
		, W.[Primary Unit No_]		AS [Primary Unit No_]
		, W.[Resources Requested]	AS [Resources Requested]
		, W.[Equipment Requested]	AS [Equipment Requested]
		, W.[Reason Code]			AS [Reason Code]
		, C.[Time Zone]				AS [Time Zone]
		, W.[Unit Schedule Approval ID]	AS [Unit Schedule Approval ID]
		, W.[Unit Schedule Approval Date]	AS [Unit Schedule Approval Date]
		, W.[Months to Reschedule]	AS [Months to Reschedule]
		, W.[Communication Sent]	AS [Communication Sent]
		, W.[Potential Revenue]		AS [Potential Revenue]
		, W.[Prior Work Order No_]		AS [Prior Work Order No_]
		, W.[Review Customer Comments]	AS [Review Customer Comments]
		, W.[Final Screening Times TBD]	AS [Final Screening Times TBD]
		, W.[Status_Date]			AS [Status_Date]
		, W.[Modified_Date]			AS [Modified_Date]
		, W.[Modified_By]			AS [Modified_By]
		, W.[Req_Spanish]			AS [Req_Spanish]
		, C.[Source]				AS [Source]
		, W.[opportunity_key]		AS [opportunity_key]
		, W.[CDT_done]				AS [CDT_done]
		, W.[service_type]			AS [service_type]
		, W.[date_started]			AS [date_started]
		, W.[date_requested]		AS [date_requested]
		, W.[date_verbal]			AS [date_verbal]
		, W.[date_written]			AS [date_written]
		, W.[date_booked]			AS [date_booked]
		, W.[date_communicated]		AS [date_communicated]
		, W.[date_serviced]			AS [date_serviced]
		, W.[date_reported]			AS [date_reported]
		, W.[date_invoiced]			AS [date_invoiced]
		, W.[date_collected]		AS [date_collected]
		, W.[date_closed]			AS [date_closed]
		, W.[date_cancelled]		AS [date_cancelled]
		, W.[date_lost]				AS [date_lost]
		, W.[NUT_program]			AS [NUT_program]
		, W.[min_unit_required]		AS [min_unit_required]
		, W.[required_days]			AS [required_days]
		, W.[required_techs]		AS [required_techs]
		, W.[TEMP_backlogwo]		AS [TEMP_backlogwo]
		, W.[prior_provider]		AS [prior_provider]
		, W.[BoundRes]				AS [BoundRes]
		, W.[Travel Records]		AS [Travel Records]
		, W.[Travel Needs Booking]	AS [Travel Needs Booking]
		, (SELECT [region_no]
			FROM EXAM_PROD.dbo.Examinetics$region_mgmt 
			WHERE date_start <= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
				AND (NULLIF(date_stop, '1/1/1753') IS NULL OR date_stop > CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
				AND name = 'BNSF')	AS [region_no]
		, W.[mgr_override]			AS [mgr_override]

		, 'EXISTING'				AS [New Customer]
		, W.[department_code]		AS [department_code]
		, W.[salesperson_code]		AS [salesperson_code]
		, W.[invoice_ready]			AS [invoice_ready]
		, W.[need_call_confirm]		AS [need_call_confirm]
		, W.[finance_override]		AS [finance_override]
		, W.[invoiced_manual]		AS [invoiced_manual]
		, W.[do_not_copy]			AS [do_not_copy]
		, W.[checked_date]			AS [checked_date]
		, W.[checked_user]			AS [checked_user]
		, W.[sser]					AS [sser]
		, W.[sser_userid]			AS [sser_userid]
		, W.[sser_date]				AS [sser_date]
		, W.[variance]				AS [variance]
		, W.[travel_no]				AS [travel_no]
		, W.[travel_employee_no]	AS [travel_employee_no]
		, W.[tech_assign_override]	AS [tech_assign_override]
		, W.[tech_assign_reason_code]	AS [tech_assign_reason_code]
		, W.[travel_needs_booking]	AS [travel_needs_booking]
		, W.[tech_assign_mgr_code]	AS [tech_assign_mgr_code]
		, W.[travel_status]			AS [travel_status]
		, W.[received_date]			AS [received_date]
		, W.[plan_approved_by]		AS [plan_approved_by]
		, W.[plan_approved_date]	AS [plan_approved_date]
		, W.[plan_approved_resource]	AS [plan_approved_resource]
		, W.[storage_box]			AS [storage_box]
		, W.[warning_flag]			AS [warning_flag]
		, W.[warning_reason]		AS [warning_reason]
		, W.[warning_chkd_date]		AS [warning_chkd_date]
		, W.[warning_chkd_by]		AS [warning_chkd_by]
	FROM dbo.vw_EXM_WO_DEFAULTS W
		CROSS JOIN EXAM_PROD.dbo.Examinetics$Contact C
	WHERE W.Service_Type = 'DATASVCS'
		AND C.No_ = @VAR_ORG2_ID
*/
/*
INSERT INTO dbo.[Examinetics$Work Order Customers]
	([Work Order No_], [Customer No_], [Customer Name], [Bill-to Customer No_], [Bill-to Customer Name], [Blank Cards Required], [Spanish Cards Required], [Confirm_Sent], [Prep_Sent]
	, [Prep_Note], [Questionnaires], [Confirm_Letter], [Communicate_To], [Sent_AA], [Customer_PO], [Confirm_Call], [Caller_ID], [Date_Call_Checked]
	, [wo_disposition_date], [wo_disposition_userid], [general_hq], [worker_hq], [dot_book], [hear_hist], [med_hist], [hear_quest], [span_rc_quest], [span_oc_quest], [post_confirm])
	SELECT	(SELECT WO_No FROM #TBL_WO)		AS [Work Order No_]
			, CUS.No_						AS [Customer No_]
			, CUS.Name						AS [Customer Name]
			, CUS.[Bill-to Customer No_]	AS [Bill-to Customer No_]
			, BILL.Name						AS [Bill-to Customer Name]
			, 0								AS [Blank Cards Required]
			, 0								AS [Spanish Cards Required]
			, '1753-01-01 00:00:00.000'		AS [Confirm_Sent]
			, '1753-01-01 00:00:00.000'		AS [Prep_Sent]
			, ''							AS [Prep_Note]
			, 0								AS [Questionnaires]
			, 0								AS [Confirm_Letter]
			, 'SITECONTACT'					AS [Communicate_To]
			, '1753-01-01 00:00:00.000'		AS [Sent_AA]
			, CT.PO_Number					AS [Customer_PO]
			, '1753-01-01 00:00:00.000'		AS [Confirm_Call]
			, ''							AS [Caller_ID]
			, '1753-01-01 00:00:00.000'		AS [Date_Call_Checked]
			, '1753-01-01 00:00:00.000'		AS [wo_disposition_date]
			, ''							AS [wo_disposition_userid]
			, 0								AS [general_hq]
			, 0								AS [worker_hq]
			, 0								AS [dot_book]
			, 0								AS [hear_hist]
			, 0								AS [med_hist]
			, 0								AS [hear_quest]
			, 0								AS [span_rc_quest]
			, 0								AS [span_oc_quest]
			, '1753-01-01 00:00:00.000'		AS [post_confirm]
	FROM dbo.Examinetics$Customer CUS
		INNER JOIN dbo.Examinetics$Contact BILL ON BILL.No_ = CUS.[Bill-to Customer No_]
		LEFT OUTER JOIN 
			(
				SELECT customer_no
						, global_po_no AS PO_Number
				FROM dbo.[Examinetics$Contract]
				WHERE CONVERT(DATETIME, CONVERT(DATE, GETDATE())) BETWEEN [start_date] AND [end_date]
			) CT ON CT.customer_no = CUS.No_
	WHERE CUS.No_ = @VAR_ORG2_ID
*/

--	SELECT *
--	FROM dbo.[Examinetics$Work Order Customers]
--	WHERE [Work Order No_] = '450013'

--INSERT INTO dbo.[Examinetics$Work Order Line]
--	([Work Order No_], [Line No_], [Type], [No_], [Shift Code], [Quantity], [Unit of Measure], [Price], [Amount], [Service Order No_], [Service Order Line]
--	, [Customer No_], [Customer Name], [No_ Sold], [No_ Scheduled], [No_ Serviced], [Description], [Billing Option], [No_ Completed], [Shift Date], [Date Completed]
--	, [Invoice No_], [No_ Invoiced], [flowrate], [department_code], [gl_account_no], [division_code], [invoice_description], [check_price], [invoice_ready], [no_received], [received_date], [dcp_override])
	SELECT	'450013' /*(SELECT WO_No FROM #TBL_WO)*/	AS [Work Order No_]
			, (SELECT MAX([Line No_]) FROM EXAM_PROD.dbo.[Examinetics$No_ Series Line] WHERE [Series Code] = 'WO' AND [Open] = 1) AS [Line No_]
			, 'TEST'						AS [Type]
			, '5036'						AS [No_]
			, ''							AS [Shift Code]
			, 0								AS [Quantity]
			, ''							AS [Unit of Measure]
			, 3.95							AS [Price]
			, @CT * 3.95					AS [Amount]
			, ''							AS [Service Order No_]
			, 0								AS [Service Order Line]
			, C.No_							AS [Customer No_]
			, C.Name						AS [Customer Name]
			, 0								AS [No_ Sold]
			, @CT							AS [No_ Scheduled]
			, @CT							AS [No_ Serviced]
			, 'CHS Submitted Audio'			AS [Description]
			, 'BILLABLE'					AS [Billing Option]
			, 0								AS [No_ Completed]
			, '1753-01-01 00:00:00.000'		AS [Shift Date]
			, '1753-01-01 00:00:00.000'		AS [Date Completed]
			, ''							AS [Invoice No_]
			, 0								AS [No_ Invoiced]
			, ''							AS [flowrate]
			, '240'							AS [department_code]
			, '4110'						AS [gl_account_no]
			, '20'							AS [division_code]
			, 0								AS [invoice_description]
			, 0								AS [check_price]
			, 0								AS [invoice_ready]
			, 0								AS [no_received]
			, '1753-01-01 00:00:00.000'		AS [received_date]
			, 0								AS [dcp_override]
	FROM EXAM_PROD.dbo.Examinetics$Contact C
	WHERE C.No_ = @VAR_ORG2_ID

--SELECT *
--FROM EXAM_PROD.dbo.[Examinetics$Work Order Line]
--WHERE [Work Order No_] = '450013'
	
	
	
	
	--SELECT *
	--FROM dbo.Examinetics$Customer C
	--WHERE C.No_ = '102457'

	--SELECT *
	--FROM dbo.Examinetics$Contact
	--WHERE No_ = '210459'

	--SELECT *
	--FROM dbo.[Examinetics$Contract]
	--WHERE customer_no = '102457'

