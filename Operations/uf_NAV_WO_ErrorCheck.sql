DECLARE @PARM_WO			VARCHAR(20)
DECLARE @PARM_error			VARCHAR(20)
DECLARE @PARM_servicetype	VARCHAR(20)
SET @PARM_WO			= '420839'
--SET @PARM_error			= 'BADUNITDAYS'
SET @PARM_servicetype	= 'AUDIO'

	DECLARE @TBL_WO_ERRS TABLE
	(
		WO_ERRS	VARCHAR(20)
	)

-- ==========================================================================================================================
	DECLARE @VAR_Result			VARCHAR(1028)
	DECLARE	@VAR_WOLunitdays	DEC(32,10)
	DECLARE	@VAR_RSEunitdays	DEC(32,10)
	DECLARE	@VAR_WOLohsdays		DEC(32,10)
	DECLARE	@VAR_RSEohsdays		DEC(32,10)
	DECLARE	@VAR_WOLohsactuals	DEC(32,10)
	DECLARE	@VAR_RSEohsactuals	DEC(32,10)
	DECLARE @VAR_CLIENTID		VARCHAR(20)


	DECLARE @VAR_work			varchar(256)

-- get general purpose variables
	SET @VAR_WOLunitdays	= COALESCE(dbo.uf_NAV_WOL_TotalDayRates(@PARM_WO), 0)
	SET @VAR_RSEunitdays	= COALESCE(dbo.uf_NAV_RSE_TotalChargedHours(@PARM_WO), 0)
	SET @VAR_WOLohsdays		= COALESCE(dbo.uf_NAV_WOL_TotalOHSReq(@PARM_WO), 0)
	SET @VAR_RSEohsdays		= COALESCE(dbo.uf_NAV_RSE_TotalOHSReq(@PARM_WO), 0)
	SET @VAR_WOLohsactuals	= COALESCE(dbo.uf_NAV_WOL_TotalOHSReq_Actual(@PARM_WO), 0)
	SET @VAR_RSEohsactuals	= COALESCE(dbo.uf_NAV_RSE_TotalOHSShifts(@PARM_WO), 0)

/*
-- ==========================================================================================================================
-- BADOHSDAYS = WOL don't match RSE tech days
	IF (@PARM_error = 'BADOHSDAYS' OR @PARM_error IS NULL) AND @PARM_servicetype = 'AUDIO'
		IF (@VAR_WOLohsactuals <> @VAR_RSEohsactuals)
			AND (	SELECT [Final Screening Times TBD]
					FROM EXAM_PROD.dbo.[Examinetics$Work Order Header]
					WHERE No_ = @PARM_WO) <> 1

			INSERT INTO @TBL_WO_ERRS
				SELECT 'BADOHSDAYS'

-- ==========================================================================================================================
-- BADTYPE = service type does not match AA's primary service type
	IF (@PARM_error = 'BADTYPE' OR @PARM_error IS NULL) AND @PARM_servicetype = 'AUDIO'
	BEGIN
		IF ((	SELECT	TOP (1) WOH.service_type
				FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
					INNER JOIN EXAM_PROD.dbo.[Examinetics$User Setup] USR ON USR.[User ID] = WOH.[Account Administrator]
				WHERE WOH.[No_] = @PARM_WO
					AND LTRIM(RTRIM(service_type)) <> LTRIM(RTRIM(default_service_type))) IS NOT NULL)

 		INSERT INTO @TBL_WO_ERRS
			SELECT 'BADTYPE'
	END

-- ==========================================================================================================================
-- BADUNIT = no Unit and NUT flag not checked
	IF (@PARM_error = 'BADUNIT' OR @PARM_error IS NULL) AND @PARM_servicetype = 'AUDIO'
	BEGIN
		IF ((	-- missing a Unit assignment
				SELECT	TOP (1) No_
				FROM EXAM_PROD.dbo.[Examinetics$Resource Schedule Entry]
				WHERE [Work Order No_] = @PARM_WO
					AND [Type] = 2
					AND No_ = '') IS NOT NULL)
			OR
			((	-- no Units at all
				SELECT	CASE WHEN (NUT_program = 0 AND Units = 0) OR (NUT_program <> 0 AND Units <> 0) THEN 1 ELSE 0 END AS unit_err
				FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] AS WOH
					LEFT OUTER JOIN 
						(
							SELECT	[Work Order No_] AS WO_no
									, SUM(CASE WHEN [No_] <> '' AND [Type] = 2 THEN 1 ELSE 0 END) AS Units
							FROM EXAM_PROD.dbo.[Examinetics$Resource Schedule Entry]
							WHERE [Work Order No_] = @PARM_WO
							GROUP BY [Work Order No_]
						) WOU ON WOH.No_ = WOU.WO_no
				WHERE WOH.[No_] = @PARM_WO) <> 0)

 		INSERT INTO @TBL_WO_ERRS
			SELECT 'BADUNIT'
	END

-- ==========================================================================================================================
-- BADUNITDAYS = WOL don't match RSE unit days
	IF (@PARM_error = 'BADUNITDAYS' OR @PARM_error IS NULL) AND @PARM_servicetype = 'AUDIO'
		IF @VAR_WOLunitdays <> @VAR_RSEunitdays
			AND (	SELECT [Final Screening Times TBD]
					FROM EXAM_PROD.dbo.[Examinetics$Work Order Header]
					WHERE No_ = @PARM_WO) <> 1

			INSERT INTO @TBL_WO_ERRS
				SELECT 'BADUNITDAYS'

-- ==========================================================================================================================
-- HIGHREV = Work Order Revenue is greater than amount allowed
	IF (@PARM_error = 'HIGHREV' OR @PARM_error IS NULL) AND @PARM_servicetype = 'AUDIO'
	BEGIN
		IF (@VAR_WOLohsactuals * 3000 < dbo.uf_NAV_WO_RPRRevenue(@PARM_WO, 1, 0))

 		INSERT INTO @TBL_WO_ERRS
			SELECT 'HIGHREV'
	END

-- ==========================================================================================================================
-- MISSDATA
	IF (@PARM_error = 'MISSDATA' OR @PARM_error IS NULL) AND @PARM_servicetype = 'AUDIO'
		IF (@VAR_WOLunitdays = 0 OR @VAR_WOLohsdays = 0)

			INSERT INTO @TBL_WO_ERRS
				SELECT 'MISSDATA'

*/
/*
-- ==========================================================================================================================
WHD # 68446 - 2/26/2016 - Per Randi - Please remove "Missing PO" from the WO_ErrorCheck Report. 
-- ==========================================================================================================================
-- MISSINGPO = Customer requires po, po no is missing
	IF (@PARM_error = 'MISSINGPO' OR @PARM_error IS NULL) AND @PARM_servicetype = 'AUDIO'
    BEGIN
    IF (SELECT TOP (1)[Work Order No_] 
		FROM EXAM_PROD.dbo.[Examinetics$Work Order Customers] WOC
			INNER JOIN EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH ON WOH.[No_] = WOC.[Work Order No_]
			INNER JOIN EXAM_PROD.dbo.uv_WO_Status S ON S.WO_No = WOC.[Work Order No_]
			INNER JOIN EXAM_PROD.dbo.[Examinetics$Contract] CON ON CON.contract_no = (dbo.uf_NAV_Contract_ForDate(WOC.[Customer No_],WOH.[Service Start Date]))
		WHERE WOH.service_type IN ('AUDIO','MMP')
			AND S.WO_Status IN ('VERBAL','BOOKED','COMMUNICATED','SERVICED','REPORTED', 'SCHEDULED')
			AND WOC.customer_po = ''
			AND CON.facility_po = 1
			AND WOC.[Work Order No_] = @PARM_WO) IS NOT NULL

 		INSERT INTO @TBL_WO_ERRS
			SELECT 'MISSINGPO'
   END
*/
/*
-- RKF - 09/03/2015 - OK to have multiple Facilities on the same work order
-- ==========================================================================================================================
-- MULTI_WOs = work order has two Facilities
	IF (@PARM_error = 'MULTI_WOs' OR @PARM_error IS NULL)
	BEGIN
		DECLARE @CT	INT

		SET @CT = (	SELECT	COUNT(WOC.[Customer No_]) AS CT
					FROM EXAM_PROD.dbo.[Examinetics$Work Order Customers] WOC 
						INNER JOIN EXAM_PROD.dbo.[Examinetics$Contact] C on c.No_ = WOC.[Customer No_]
					WHERE C.Inactive = 0
						AND WOC.[Work Order No_] = @PARM_WO)
		IF @CT > 1
		BEGIN
 			INSERT INTO @TBL_WO_ERRS
			SELECT 'MULTI_WOs'
		END
	END
*/
/*
-- ==========================================================================================================================
-- NOBREAKNOTES
	IF (@PARM_error = 'NOBREAKNOTES' OR @PARM_error IS NULL) AND @PARM_servicetype = 'AUDIO'
	BEGIN
		IF (SELECT DISTINCT WOH.No_
			FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
				INNER JOIN EXAM_PROD.dbo.[Examinetics$Resource Schedule Entry] RSE ON RSE.[Work Order No_] = WOH.No_
			WHERE WOH.[Final Screening Times TBD] = 0
				AND RSE.break_notes = ''
				AND WOH.No_ = @PARM_WO) IS NOT NULL
 
 		INSERT INTO @TBL_WO_ERRS
			SELECT 'NOBREAKNOTES'
	END

-- ==========================================================================================================================
-- NOCHARGE = Check for all WOL with CHARGE line and see if there is a Billed Amount
	IF (@PARM_error = 'NOCHARGE' OR @PARM_error IS NULL) AND @PARM_servicetype = 'AUDIO'
	BEGIN
		IF ((	SELECT TOP (1) No_	
				FROM EXAM_PROD.dbo.[Examinetics$Work Order Line] 
				WHERE [Work Order No_] = @PARM_WO 
					AND [Type] = 'CHARGE' 
					AND CHARINDEX('DAY-', No_, 1) > 0) IS NULL)
			OR
			((	SELECT	TOP 1 No_
				FROM EXAM_PROD.dbo.[Examinetics$Work Order Line]
				WHERE [Work Order No_] = @PARM_WO
					AND Type = 'CHARGE'
					AND [Billing Option] = 'BILLABLE'
					AND CHARINDEX('DAY-', No_, 1) = 0
					AND Amount = 0) IS NOT NULL)

			INSERT INTO @TBL_WO_ERRS
				SELECT 'NOCHARGE'
	END

-- ==========================================================================================================================
-- NOEQUIP = Check for all WOL with a CHARGE line of QNFT
-- and see if there is a EQUIPMENT entry associated with the WO
	IF (@PARM_error = 'NOEQUIP' OR @PARM_error IS NULL) AND @PARM_servicetype = 'AUDIO'
	BEGIN
		DECLARE @VAR_QNFT VARCHAR(20)
		
		SET @VAR_QNFT = (	SELECT	DISTINCT T.WO_No
							FROM
							(
								SELECT	W.[Work Order No_] AS WO_No
								FROM EXAM_PROD.dbo.[Examinetics$Work Order Line] W
									INNER JOIN EXAM_PROD.dbo.Examinetics$panel P ON P.panel_no = W.No_
									INNER JOIN EXAM_PROD.dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
									INNER JOIN EXAM_PROD.dbo.Examinetics$test T ON T.test_no = PL.test_no
								WHERE  W.[No_ Scheduled] > 0 
									AND W.[Billing Option] = 'BILLABLE'
									AND W.TYPE = 'PANEL'
									AND T.dp_table = 'RESPFIT'
									AND T.abbrev = 'QNFT'

								UNION ALL
								SELECT	W.[Work Order No_] AS WO_No
								FROM EXAM_PROD.dbo.[Examinetics$Work Order Line] W
									INNER JOIN EXAM_PROD.dbo.Examinetics$test T ON T.test_no = W.No_
								WHERE W.[No_ Scheduled] > 0 
									AND W.[Billing Option] = 'BILLABLE'
									AND W.TYPE = 'PANEL'
									AND T.dp_table = 'RESPFIT'
									AND T.abbrev = 'QNFT'
							) T
							WHERE T.WO_No = @PARM_WO)

				IF @VAR_QNFT IS NOT NULL
					SET @VAR_CLIENTID = (SELECT TOP 1 C.[Company No_]
										FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
											INNER JOIN EXAM_PROD.dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
										WHERE WOH.No_ = @VAR_QNFT)

					IF (SELECT	TOP 1 [Work Order No_]
						FROM EXAM_PROD.dbo.[Examinetics$Work Order Line]
						WHERE [Work Order No_] = @VAR_QNFT
							AND No_ = 'EQUIPMENT') IS NULL
							AND @VAR_CLIENTID <> '102457' -- Do not include BNSF
			 			INSERT INTO @TBL_WO_ERRS
						SELECT 'NOEQUIP'
	END

-- ==========================================================================================================================
-- NOFLOWRATE
	IF (@PARM_error = 'NOFLOWRATE' OR @PARM_error IS NULL) AND @PARM_servicetype = 'AUDIO'
	BEGIN
		IF (SELECT DISTINCT [Work Order No_]
			FROM EXAM_PROD.dbo.[Examinetics$Work Order Line]
			WHERE (Type = 'PANEL' AND No_ NOT IN ('00010', '00014', '00023', '00024'))
												--Panel # 00010 RespCLR - Paper Questionnaire 
												--Panel # 00014 RespCLR - Client Form 
												--Panel # 00023 RespCLR - Questionnaire Only - RUSH/Same Day 
												--Panel # 00024 RespCLR - Online Questionnaire 
				AND flowrate = ''
				AND [Work Order No_] = @PARM_WO) IS NOT NULL
 
 		INSERT INTO @TBL_WO_ERRS
			SELECT 'NOFLOWRATE'
	END

-- ==========================================================================================================================
-- NOPANEL = at least one WOL is a panel
	IF (@PARM_error = 'NOPANEL' OR @PARM_error IS NULL) AND @PARM_servicetype = 'AUDIO'
		IF ((	SELECT TOP (1) [Type]
				FROM EXAM_PROD.dbo.[Examinetics$Work Order Line]
				WHERE [Work Order No_] = @PARM_WO
					AND [Type] = 'PANEL') IS NULL)

			INSERT INTO @TBL_WO_ERRS
				SELECT 'NOPANEL'

-- ==========================================================================================================================
-- NOOHS = no OHS assigned
	IF (@PARM_error = 'NOOHS' OR @PARM_error IS NULL) AND @PARM_servicetype = 'AUDIO'
	BEGIN
		IF ((	-- missing an OHS assignment
				SELECT	TOP (1) No_
				FROM EXAM_PROD.dbo.[Examinetics$Resource Schedule Entry]
				WHERE [Work Order No_] = @PARM_WO
					AND [Type] = 1
					AND No_ = '') IS NOT NULL)
			OR
			((	-- no OHS's at all
				SELECT	TOP (1) No_
				FROM EXAM_PROD.dbo.[Examinetics$Resource Schedule Entry]
				WHERE [Work Order No_] = @PARM_WO
					AND [Type] = 1) IS NULL)

 		INSERT INTO @TBL_WO_ERRS
			SELECT 'NOOHS'
	END
*/
-- ==========================================================================================================================
-- NOOTRATE = No OT Rate Charge
	IF (@PARM_error = 'NOOTRATE' OR @PARM_error IS NULL) AND @PARM_servicetype = 'AUDIO'
	BEGIN
		IF (SELECT	DISTINCT A.WO_No
			FROM
			(
				SELECT	RSE.[Work Order No_] AS WO_No
						, RSE.Date AS DTE
						, DATEADD(MINUTE, DATEPART(minute, screening_start), DATEADD(HOUR, DATEPART(HOUR, screening_start), 0)) AS Screening_Start
						, DATEADD(MINUTE, DATEPART(minute, screening_stop), DATEADD(HOUR, DATEPART(HOUR, screening_stop), 0)) AS Screening_Stop
						, DATEPART(HOUR, break_time) + (DATEPART(MINUTE, break_time) / 60.0) + (DATEPART(SECOND, break_time) / 3600.0) AS Break_Time
				FROM EXAM_PROD.dbo.[Examinetics$Resource Schedule Entry] RSE
				WHERE RSE.Type = 1
					AND RSE.Purpose = 'SHIFT'
					AND RSE.[Work Order No_] = @PARM_WO
			) A
			WHERE ((DATEDIFF(MINUTE, A.Screening_Start, A.Screening_Stop) / 60.0) - A.Break_Time) - 8  > 0) IS NOT NULL
		BEGIN
			IF( SELECT	DISTINCT C.WO_No
				FROM
				(
					SELECT	WO_No
							, SUM(Shift_Dur) AS Shift_Dur
					FROM
					(
						SELECT	A.WO_No
								, A.DTE
								, ((DATEDIFF(MINUTE, A.Screening_Start, A.Screening_Stop) / 60.0) - A.Break_Time) - 8 AS Shift_Dur
						FROM
						(
							SELECT	RSE.[Work Order No_] AS WO_No
									, RSE.Date AS DTE
									, DATEADD(MINUTE, DATEPART(minute, screening_start), DATEADD(HOUR, DATEPART(HOUR, screening_start), 0)) AS Screening_Start
									, DATEADD(MINUTE, DATEPART(minute, screening_stop), DATEADD(HOUR, DATEPART(HOUR, screening_stop), 0)) AS Screening_Stop
									, DATEPART(HOUR, break_time) + (DATEPART(MINUTE, break_time) / 60.0) + (DATEPART(SECOND, break_time) / 3600.0) AS Break_Time
							FROM EXAM_PROD.dbo.[Examinetics$Resource Schedule Entry] RSE
							WHERE RSE.Type = 1
								AND RSE.Purpose = 'SHIFT'
								AND RSE.[Work Order No_] = @PARM_WO
						) A
						WHERE ((DATEDIFF(MINUTE, A.Screening_Start, A.Screening_Stop) / 60.0) - A.Break_Time) - 8  > 0
					) B
					GROUP BY WO_No
				) C
					LEFT OUTER JOIN EXAM_PROD.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = C.WO_No
																					AND WOL.Type = 'CHARGE'
																					AND WOL.No_ = 'OT RATE'
				WHERE C.WO_No = @PARM_WO
					AND (WOL.No_ IS NULL OR WOL.[No_ Scheduled] < C.Shift_Dur)) IS NOT NULL
 
 			INSERT INTO @TBL_WO_ERRS
				SELECT 'NOOTRATE'
		END
	END
/*
-- ==========================================================================================================================
-- SCHDOVER5
	IF (@PARM_error = 'SCHDOVER5' OR @PARM_error IS NULL) AND @PARM_servicetype = 'AUDIO'
	BEGIN
		IF (SELECT TOP (1)[Work Order No_]
			FROM EXAM_PROD.dbo.[Examinetics$Work Order Line] WOL
			WHERE [Work Order No_] = @PARM_WO
				AND [No_ Scheduled] > 5 
				AND Type = 'CHARGE'
				AND No_ LIKE '%Day%') IS NOT NULL
 
 		INSERT INTO @TBL_WO_ERRS
			SELECT 'SCHDOVER5'
	END

-- ==========================================================================================================================
-- WHD ticket 68746 - Per Randi request - eliminate TBD and SSER
-- WHD ticket 71218 - Per Randi request - add back in TBD and SSER
-- ==========================================================================================================================
-- SSER = SSER check is required but not checked
	IF (@PARM_error = 'SSER' OR @PARM_error IS NULL) AND @PARM_servicetype IN ('AUDIO','MMP')
	BEGIN
	IF (SELECT DISTINCT WOH.No_
		FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXAM_PROD.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
																		AND WOL.type = 'PANEL' 
			INNER JOIN EXAM_PROD.dbo.[Examinetics$panel_line] PL ON PL.panel_no = WOL.No_
			INNER JOIN EXAM_PROD.dbo.[Examinetics$test] T ON T.test_no = PL.test_no
															AND T.service_type NOT IN ('AUDIO' , '')
			LEFT OUTER JOIN EXAM_PROD.dbo.[Examinetics$Comment Line] C ON C.No_ = WOH.[Customer No_]
																		AND C.Role = 'SSER'
			LEFT OUTER JOIN EXAM_PROD.dbo.[Examinetics$Work Order Comment] WOC ON WOC.[Document No_] = WOH.No_
																		AND WOC.Code = 'SSER'
		WHERE WOH.service_type IN ('AUDIO','MMP') 
			AND (WOH.sser = 0 
				OR (WOH.sser = 1 AND (C.[Line No_] IS NULL AND WOC.[Document No_] IS NULL)))
			AND WOH.No_ = @PARM_WO) IS NOT NULL 

 		INSERT INTO @TBL_WO_ERRS
			SELECT 'SSER'
	END

-- ==========================================================================================================================
-- TBD - Work Order's TBD checkbox is checked
	IF (@PARM_error = 'TBD' OR @PARM_error IS NULL)
	BEGIN
		IF (SELECT [No_]
			FROM EXAM_PROD.dbo.[Examinetics$Work Order Header]
			WHERE [Final Screening Times TBD] = 1
				AND No_ = @PARM_WO) IS NOT NULL
 
 		INSERT INTO @TBL_WO_ERRS
			SELECT 'TBD'
	END

-- ==========================================================================================================================
-- WHD # 68453 - 2/26/2016 - Per Randi - All panels for Respirator Clearances only should not flag under the code "ZEROSCHD". 
-- ==========================================================================================================================
-- NOTSCHED
	IF (@PARM_error = 'ZEROSCHED' OR @PARM_error IS NULL) AND @PARM_servicetype = 'AUDIO'
	BEGIN
		SET @VAR_CLIENTID = (SELECT TOP 1 C.[Company No_]
							FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
								INNER JOIN EXAM_PROD.dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
							WHERE WOH.No_ = @PARM_WO)

		IF (SELECT DISTINCT [Work Order No_]
			FROM EXAM_PROD.dbo.[Examinetics$Work Order Line]
			WHERE [No_ Scheduled] = 0
				AND Type IN ('TEST', 'PANEL') --, 'PANEL')
				AND (Type = 'PANEL' AND No_ NOT IN ('00010', '00014', '00023', '00024'))
													--Panel # 00010 RespCLR - Paper Questionnaire 
													--Panel # 00014 RespCLR - Client Form 
													--Panel # 00023 RespCLR - Questionnaire Only - RUSH/Same Day 
													--Panel # 00024 RespCLR - Online Questionnaire 
				AND [Work Order No_] = @PARM_WO) IS NOT NULL
				AND @VAR_CLIENTID <> '102457' -- Do not include BNSF
 
 		INSERT INTO @TBL_WO_ERRS
			SELECT 'ZEROSCHED'
	END

-- report result
	SET @VAR_Result = (
							SELECT	STUFF(
										(	SELECT ', ' + WO_ERRS
											FROM @TBL_WO_ERRS 
											FOR XML PATH('')),1,1,''
										) )
*/
SELECT *
FROM @TBL_WO_ERRS