USE [MIS_Reports]
GO

/****** Object:  UserDefinedFunction [dbo].[uf_NAV_WO_ErrorCheck]    Script Date: 1/25/2024 11:35:14 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO















CREATE FUNCTION [dbo].[uf_NAV_WO_ErrorCheck] 
(
    @PARM_WO			VARCHAR(20)
	, @PARM_error		VARCHAR(20)
    , @PARM_servicetype	VARCHAR(20)
)
RETURNS VARCHAR(1028)
AS
-- ==========================================================================================================================
-- Author:		Jps
-- Create date: 01/12/2009
--
-- For a given WO, check all of the standard likely ERROR conditions in rough order of priority and 
-- returns the name of the first error found.  If the name of the error is passed, then only 
-- that error type is evaluated.

-- BADOHSDAYS	= WOL don't match RSE tech days
-- BADTYPE		= Service type does not match AA's primary service type
-- BADUNIT		= No Unit and NUT flag not checked
-- BADUNITDAYS	= WOL don't match RSE unit days
-- HIGHREV		= Work Order Revenue is greater than amount allowed
-- MISSDATA		= Missing Unit (without NUT) or OHS days
-- MISSINGPO	= Customer requires po, po no is missing
-- NOBREAKNOTES = work order with no Break Notes
-- NOCHARGE		= Check for all WOL with CHARGE line and see if there is a Billed Amount
-- EQUIP		= Check for all WOL with a CHARGE line of QNFT and see if there is a EQUIPMENT entry associated with the WO or if there are multiple lines for Equipment and Portacount
-- HCPBINDER	= AUDIO NT work orders have the new charge line HCP BINDER added [schedule count = 1]
-- NOFLOWRATE	= work order with no Flow Rate
-- NOPANEL		= At least one WOL is a panel
-- NOOHS		= No OHS assigned
-- NOOTRATE		= No OT Rate Charge
-- SAFETYSANIFUEL	= If the WO does not have SAFETY SANI FUEL as a CHARGE line
-- SCHDOVER5
-- SRVC>SCHED	= For charge line only, if # Serviced is greater than # Scheduled
-- SSER			= SSER check is required but not checked
-- TBD			= Work Order's TBD checkbox is checked
-- ZEROSCHED	= work order lines that have "Zero" Scheduled for a Panel or Test
-- ==========================================================================================================================
-- ==========================================================================================================================
-- MLaird July 28th 2011 BADUNITDAYS is showing on WO_ErrorCheck Report in SSRS incorrectly.
-- Created New functions for the RSEunitdays. 
-- ==========================================================================================================================
-- ==========================================================================================================================
-- RKF - 9/8/2015 - Added the following
-- ZEROSCHED = work order lines that have "Zero" Scheduled for a Panel or Test
-- ==========================================================================================================================
-- RKF - 9/24/2015 - Added the following
-- NOFLOWRATE = work order with no Flow Rate
-- NOBREAKNOTES = work order with no Break Notes
-- ==========================================================================================================================
-- RKF - 11/11/2015 - Modified the following
-- SSER = Added the dbo.[Examinetics$Comment Line] and dbo.[Examinetics$Work Order Comment] tables 
--		to see if there is actually a SSER comment line even though the WOH.SSER is checked.  
--		If the WOH.SSER is checked but not SSER comment	the WO will appear on the report
-- ==========================================================================================================================
-- RKF - 6/21/2016 - Modified the following
-- NOEQUIP = Added NOEQUIP for any WOs with a QNFT entry in the WO line
-- ==========================================================================================================================
-- ==========================================================================================================================
-- RKF - 7/19/2016 - Added the following
-- NOOTRATE = No OT Rate Charge
-- ==========================================================================================================================
-- ==========================================================================================================================
-- RKF - 7/26/2016 - Modified the following
-- WHD Ticket # 77877
-- Do not include WO as BADOHSDAYS or BADUNITDAYS if WO is marked as TBD
-- ==========================================================================================================================
-- ==========================================================================================================================
-- RKF - 6/8/2017 - Modified the following
-- Modified @VAR_RSEunitdays to retrieve results from a new function 
-- created that reflect the number of RSE Units more accurately
-- ==========================================================================================================================
-- ==========================================================================================================================
-- RKF - 10/15/2019 - Added the following
-- NOREGION	= Added no Region No for WO
-- ==========================================================================================================================
-- ==========================================================================================================================
-- RKF - 10/15/2019 - Added the following
-- NOSVCTYPE = Added No Service Type for WO
-- ==========================================================================================================================
-- ==========================================================================================================================
-- RKF - 5/26/2020 - Added the following
-- NO2391	= Added No Test 2391 for any AUDIO WO
-- ==========================================================================================================================
-- ==========================================================================================================================
-- RKF - 1/26/2021 - Added the following
-- EQUIP	= If the WO does not have the necessary WO line for Equipement or PortaCount for WO's that require it
--			= Also, do WO's have multiple lines for both Equipement and PortaCount
-- ==========================================================================================================================
-- ==========================================================================================================================
-- RKF - 3/252021 - Added the following
-- SAFETYSANIFUEL	= If the WO does not have SAFETY SANI FUEL as a CHARGE line
-- ==========================================================================================================================
-- ==========================================================================================================================
-- RKF - 6/1/2023 - Added the following
-- RTDFEE	= Added if there is no SURCHARGE ROUTED FEE on the WO line if the WO Region is not HUB_HOME
-- ==========================================================================================================================
-- ==========================================================================================================================
-- RKF - 11/7/2023 - Added the following
-- HCPBINDER	= AUDIO NT work orders have the new charge line HCP BINDER added [schedule count = 1]
-- ==========================================================================================================================
-- ==========================================================================================================================
-- RKF - 12/5/2023 - Added the following
-- NTDAYRATE	= AUDIO NT work orders that do not have charge line of DAY- 4SALUX / CONF, DAY- 6SALUX / CONF, DAY- 4SALUX / CONF
-- ==========================================================================================================================

BEGIN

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
	--DECLARE	@VAR_WOLohsactuals	DEC(32,10)
	--DECLARE	@VAR_RSEohsactuals	DEC(32,10)
	DECLARE @VAR_CLIENTID		VARCHAR(20)
/*
-- get general purpose variables
	SET @VAR_WOLunitdays	= COALESCE(dbo.uf_NAV_WOL_TotalDayRates(@PARM_WO), 0)
	SET @VAR_RSEunitdays	= COALESCE(dbo.uf_NAV_RSE_TotalUnitOHSDays(@PARM_WO, 'UNIT'), 0)
	SET @VAR_WOLohsdays		= COALESCE(dbo.uf_NAV_WOL_TotalOHSReq(@PARM_WO), 0)
	SET @VAR_RSEohsdays		= COALESCE(dbo.uf_NAV_RSE_TotalOHSReq(@PARM_WO), 0)
	SET @VAR_WOLohsactuals	= COALESCE(dbo.uf_NAV_WOL_TotalOHSReq_Actual(@PARM_WO), 0)
	SET @VAR_RSEohsactuals	= COALESCE(dbo.uf_NAV_RSE_TotalOHSShifts(@PARM_WO), 0)


	SET @VAR_WOLunitdays	= (SELECT WOL_Unit_Days FROM MIS_Reports.dbo.Tableau_NAV_RPR_WOs WHERE WO_No = @PARM_WO) 
	SET @VAR_RSEunitdays	= (SELECT RSE_Unit_Days FROM MIS_Reports.dbo.Tableau_NAV_RPR_WOs WHERE WO_No = @PARM_WO) 
	SET @VAR_WOLohsdays		= (SELECT WOL_OHS_Days FROM MIS_Reports.dbo.Tableau_NAV_RPR_WOs WHERE WO_No = @PARM_WO) 
	SET @VAR_RSEohsdays		= (SELECT RSE_OHS_Days FROM MIS_Reports.dbo.Tableau_NAV_RPR_WOs WHERE WO_No = @PARM_WO) 
*/

	IF (@PARM_error = 'BADOHSDAYS' OR @PARM_error = 'BADUNIT' OR @PARM_error IS NULL) AND @PARM_servicetype IN ('AUDIO', 'AUDIO NT')
		SELECT	 @VAR_RSEunitdays = CONVERT(DEC(10,1), SUM(RSE_UNIT_Days))
				, @VAR_RSEohsdays = CONVERT(DEC(10,1), SUM(RSE_OHS_Days))
		FROM
		(
			SELECT	WO_No
					, CASE WHEN RSE_Type = 1 THEN SUM(CASE WHEN Shift_Duration <= Contract_Day THEN 0.5 ELSE 1.0 END) ELSE 0 END AS RSE_OHS_Days
					, CASE WHEN RSE_Type = 2 THEN SUM(CASE WHEN Shift_Duration <= Contract_Day THEN 0.5 ELSE 1.0 END) ELSE 0 END AS RSE_UNIT_Days
			FROM
			(
				SELECT	RSE.[Work Order No_] AS WO_No
						, RSE.Type AS RSE_Type
						, RSE.No_ AS RSE_No
						, NULLIF(RSE.Date, '1/1/1753') AS Shift_Day
						, CC.HDAY_Hrs AS Contract_Day
						, SUM(COALESCE(MIS_Reports.dbo.uf_NAV_TimeDuration(RSE.[screening_start], RSE.[screening_stop]), 0)) AS Shift_Duration
				FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
					INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH	ON WOH.No_ = RSE.[Work Order No_]
																			AND WOH.service_type IN ('AUDIO', 'MMP', 'XRAY', 'COTTON DUST')
					INNER JOIN MIS_Reports.dbo.Tableau_DimContracts CC ON CC.Customer_No = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS
				WHERE RSE.[Work Order No_] = @PARM_WO
					AND RSE.Purpose = 'SHIFT'
					AND RSE.No_ <> ''
				GROUP BY RSE.[Work Order No_]
					, RSE.Type
					, RSE.No_
					, RSE.Date
					, CC.HDAY_Hrs
			) A
			GROUP BY WO_No
					, RSE_Type
		) B
		GROUP BY B.WO_No

		SELECT	@VAR_WOLunitdays = CONVERT(DEC(10,1), SUM(WOL_Unit_Days))
				, @VAR_WOLohsdays = CONVERT(DEC(10,1), SUM(WOL_OHS_Days))
		FROM
		(
			SELECT	WO_No
					, CASE	WHEN WO_Status NOT IN ('CANCELLED', 'LOST') AND ((WOL_Item LIKE '%DAY-%' OR WOL_Item = 'XRAY MOBILE' OR WOL_Item LIKE 'COVID SCR%') AND CHARINDEX('NUT', WOL_Item) = 0)
							THEN CASE WHEN WOL_Item LIKE 'HDAY-%' THEN WOL_BestLineItemTotal * .5 ELSE WOL_BestLineItemTotal END ELSE 0 END AS WOL_Unit_Days
					, CASE	WHEN WO_Status NOT IN ('CANCELLED', 'LOST') AND (WOL_Item LIKE '%DAY-%' OR WOL_Item IN ('XRAY MOBILE', 'TECH FEE') OR WOL_Item LIKE 'COVID TECH%') 
							THEN CASE WHEN WOL_Item LIKE 'HDAY-%' THEN (WOL_BestLineItemTotal * Charge_OHS_day) * .5 ELSE WOL_BestLineItemTotal * Charge_OHS_day END ELSE 0 END AS WOL_OHS_Days
			FROM
			(
				SELECT	WOH.No_ AS WO_No
						, S.WO_Status
						, WOL.Type AS WOL_Type
						, WOL.No_ AS WOL_Item
						, COALESCE(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
											CASE	WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
												ELSE CASE WHEN WOL.[Billing Option] = 'BILLABLE' THEN 
														CASE WHEN WOL.[No_ Invoiced] > 0 THEN WOL.[No_ Invoiced] 
															ELSE WOL.[No_ Completed] END END END
										, CASE	WHEN (WOL.[No_ Completed] > 0) THEN WOL.[No_ Completed]
												WHEN (WOL.[No_ Invoiced] > 0) THEN WOL.[No_ Invoiced]
												WHEN (WOL.invoice_ready > 0) THEN WOL.invoice_ready
												WHEN (WOL.[No_ Serviced] > 0) THEN WOL.[No_ Serviced]
												WHEN (WOL.[No_ Scheduled] > 0) THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END) AS WOL_BestLineItemTotal									
						, CHARGE.OHS_day AS Charge_OHS_day
				FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
					INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
					INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
					LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Charge Code] CHARGE ON CHARGE.Code = WOL.No_
				WHERE WOH.No_ = @PARM_WO
					AND  WOL.Type = 'CHARGE'
			) T
		) B	
		GROUP BY B.WO_No


-- ==========================================================================================================================
-- BADOHSDAYS = WOL don't match RSE tech days
	IF (@PARM_error = 'BADOHSDAYS' OR @PARM_error IS NULL) AND @PARM_servicetype IN ('AUDIO', 'AUDIO NT')
		IF (@VAR_WOLohsdays <> @VAR_RSEohsdays)
			AND (	SELECT [Final Screening Times TBD]
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header]
					WHERE No_ = @PARM_WO) <> 1

			INSERT INTO @TBL_WO_ERRS
				SELECT 'BADOHSDAYS'
/*
-- ==========================================================================================================================
-- BADTYPE = service type does not match AA's primary service type (NOT LONGER CAN BE USED WITH TEAM NAMES)
	IF (@PARM_error = 'BADTYPE' OR @PARM_error IS NULL) AND @PARM_servicetype = 'AUDIO'
	BEGIN
		IF ((	SELECT	TOP (1) WOH.service_type
				FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
					INNER JOIN EXM_NAVISION.dbo.[Examinetics$User Setup] USR ON USR.[User ID] = WOH.[Account Administrator]
				WHERE WOH.[No_] = @PARM_WO
					AND LTRIM(RTRIM(service_type)) <> LTRIM(RTRIM(default_service_type))) IS NOT NULL)

 		INSERT INTO @TBL_WO_ERRS
			SELECT 'BADTYPE'
	END
*/
-- ==========================================================================================================================
-- BADUNIT = no Unit and NUT flag not checked
	IF (@PARM_error = 'BADUNIT' OR @PARM_error IS NULL) AND @PARM_servicetype IN ('AUDIO', 'AUDIO NT')
	BEGIN
		IF ((	-- missing a Unit assignment
				SELECT	TOP (1) No_
				FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry]
				WHERE [Work Order No_] = @PARM_WO
					AND [Type] = 2
					AND No_ = '') IS NOT NULL)
			OR
			((	-- no Units at all
				SELECT	CASE WHEN (NUT_program = 0 AND Units = 0) OR (NUT_program <> 0 AND Units <> 0) THEN 1 ELSE 0 END AS unit_err
				FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] AS WOH
					LEFT OUTER JOIN 
						(
							SELECT	[Work Order No_] AS WO_no
									, SUM(CASE WHEN [No_] <> '' THEN 1 ELSE 0 END) AS Units
							FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry]
							WHERE [Work Order No_] = @PARM_WO
								AND [Type] = 2
							GROUP BY [Work Order No_]
						) WOU ON WOH.No_ = WOU.WO_no
				WHERE WOH.[No_] = @PARM_WO) <> 0)

 		INSERT INTO @TBL_WO_ERRS
			SELECT 'BADUNIT'
	END

-- ==========================================================================================================================
-- BADUNITDAYS = WOL don't match RSE unit days
	IF (@PARM_error = 'BADUNITDAYS' OR @PARM_error IS NULL) AND @PARM_servicetype IN ('AUDIO', 'AUDIO NT')
		IF @VAR_WOLunitdays <> @VAR_RSEunitdays
			AND (	SELECT [Final Screening Times TBD]
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header]
					WHERE No_ = @PARM_WO) <> 1

			INSERT INTO @TBL_WO_ERRS
				SELECT 'BADUNITDAYS'
/*
-- ==========================================================================================================================
WHD # 194077 - 2/26/2016 - Per Randi - Please remove "HIGHREV" and MISSDATA from the WO_ErrorCheck Report. 
-- ==========================================================================================================================
-- ==========================================================================================================================
-- HIGHREV = Work Order Revenue is greater than amount allowed
	IF (@PARM_error = 'HIGHREV' OR @PARM_error IS NULL) AND @PARM_servicetype = 'AUDIO'
	BEGIN
		IF (@VAR_WOLohsdays * 3000 < dbo.uf_NAV_WO_RPRRevenue(@PARM_WO, 1, 0))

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
		FROM EXM_NAVISION.dbo.[Examinetics$Work Order Customers] WOC
			INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH ON WOH.[No_] = WOC.[Work Order No_]
			INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOC.[Work Order No_]
			INNER JOIN EXM_NAVISION.dbo.[Examinetics$Contract] CON ON CON.contract_no = (dbo.uf_NAV_Contract_ForDate(WOC.[Customer No_],WOH.[Service Start Date]))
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
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Customers] WOC 
						INNER JOIN EXM_NAVISION.dbo.[Examinetics$Contact] C on c.No_ = WOC.[Customer No_]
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
-- RKF - 10/28/2020 - Randi decided the CSC's needed this any longer and is no longer relevent
-- ==========================================================================================================================
-- NO2391
	IF (@PARM_error = 'NO2391' OR @PARM_error IS NULL) AND @PARM_servicetype = 'AUDIO'
	BEGIN
		IF (SELECT DISTINCT WOH.No_
			FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
				LEFT OUTER JOIN 
					(
						SELECT DISTINCT [Work Order No_] AS WO_No
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] 
						WHERE Type = 'Test'
							AND No_ = '2391'
					) WOL ON WOL.WO_No = WOH.No_
				LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Comment] WOC ON WOC.[Document No_] = WOH.No_
															AND WOC.Code NOT IN ('SYSTEM')
															AND WOC.Comment LIKE '%consent form received%'
			WHERE WOH.No_ = @PARM_WO
			 	AND WOL.WO_No IS NULL
				AND WOC.Comment IS NULL) IS NOT NULL

 		INSERT INTO @TBL_WO_ERRS
			SELECT 'NO2391'
	END
*/
-- ==========================================================================================================================
	-- DAYRATE
	IF (@PARM_error = 'NTDAYRATE' OR @PARM_error IS NULL) AND @PARM_servicetype IN ('AUDIO NT')
	BEGIN
		IF (SELECT DISTINCT WOH.No_
			FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
				INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
			WHERE WOH.No_ = @PARM_WO
				AND WOH.service_type = 'AUDIO NT'
				AND WOL.[Type] = 'CHARGE' 
				AND WOL.No_ IN ('DAY- 4SALUX / CONF', 'DAY- 6SALUX / CONF', 'DAY- 8SALUX / CONF')) IS NULL
 
 		INSERT INTO @TBL_WO_ERRS
			SELECT 'NTDAYRATE'
	END
-- ==========================================================================================================================
	-- HCPBINDER
	IF (@PARM_error = 'HCPBINDER' OR @PARM_error IS NULL) AND @PARM_servicetype IN ('AUDIO NT')
	BEGIN
		IF (SELECT DISTINCT WOH.No_
			FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
				INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
			WHERE WOH.No_ = @PARM_WO
				AND WOH.service_type = 'AUDIO NT'
				AND WOL.[Type] = 'CHARGE' 
				AND WOL.No_ = 'HCP BINDER') IS NULL
 
 		INSERT INTO @TBL_WO_ERRS
			SELECT 'HCPBINDER'
	END

-- ==========================================================================================================================
-- NOBREAKNOTES
	IF (@PARM_error = 'NOBREAKNOTES' OR @PARM_error IS NULL) AND @PARM_servicetype IN ('AUDIO', 'AUDIO NT')
	BEGIN
		IF (SELECT DISTINCT WOH.No_
			FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
				INNER JOIN EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE ON RSE.[Work Order No_] = WOH.No_
			WHERE WOH.[Final Screening Times TBD] = 0
				AND RSE.break_notes = ''
				AND WOH.No_ = @PARM_WO) IS NOT NULL
 
 		INSERT INTO @TBL_WO_ERRS
			SELECT 'NOBREAKNOTES'
	END

-- ==========================================================================================================================
-- NOCHARGE = Check for all WOL with CHARGE line and see if there is a Billed Amount
	IF (@PARM_error = 'NOCHARGE' OR @PARM_error IS NULL) AND @PARM_servicetype IN ('AUDIO', 'AUDIO NT')
	BEGIN
		IF ((	SELECT TOP (1) WOL.No_	
				FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line]  WOL
					INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header]  WOH ON WOH.No_ = WOL.[Work Order No_]
				WHERE WOL.[Work Order No_] = @PARM_WO 
					AND WOL.[Type] = 'CHARGE' 
					AND (CHARINDEX('DAY-', WOL.No_, 1) > 0
						OR WOH.NUT_program = 1)) IS NULL)
			OR
			((	SELECT	TOP 1 No_
				FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line]
				WHERE [Work Order No_] = @PARM_WO
					AND Type = 'CHARGE'
					AND No_ <> 'NOTE'
					AND [Billing Option] = 'BILLABLE'
					--AND CHARINDEX('DAY-', No_, 1) = 0
					AND Amount = 0) IS NOT NULL)

			INSERT INTO @TBL_WO_ERRS
				SELECT 'NOCHARGE'
	END

-- ==========================================================================================================================
-- NOEQUIP = Check for all WOL with a CHARGE line of QNFT
-- and see if there is a EQUIPMENT entry associated with the WO
	IF (@PARM_error = 'NOEQUIP' OR @PARM_error IS NULL) AND @PARM_servicetype IN ('AUDIO', 'AUDIO NT')
	BEGIN
		DECLARE @VAR_QNFT VARCHAR(20)
		
		SET @VAR_QNFT = (	SELECT	DISTINCT T.WO_No
							FROM
							(
								SELECT	W.[Work Order No_] AS WO_No
								FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
									INNER JOIN EXM_NAVISION.dbo.Examinetics$panel P ON P.panel_no = W.No_
									INNER JOIN EXM_NAVISION.dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
									INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = PL.test_no
								WHERE  W.[No_ Scheduled] > 0 
									--AND W.[Billing Option] = 'BILLABLE'
									AND W.TYPE = 'PANEL'
									AND T.dp_table = 'RESPFIT'
									AND T.abbrev = 'QNFT'

								UNION ALL
								SELECT	W.[Work Order No_] AS WO_No
								FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
									INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = W.No_
								WHERE W.[No_ Scheduled] > 0 
									--AND W.[Billing Option] = 'BILLABLE'
									AND W.TYPE = 'PANEL'
									AND T.dp_table = 'RESPFIT'
									AND T.abbrev = 'QNFT'
							) T
							WHERE T.WO_No = @PARM_WO)

				IF @VAR_QNFT IS NOT NULL
					SET @VAR_CLIENTID = (SELECT TOP 1 C.[Company No_]
										FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
											INNER JOIN EXM_NAVISION.dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
										WHERE WOH.No_ = @VAR_QNFT)

					IF (SELECT	TOP 1 [Work Order No_]
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line]
						WHERE [Work Order No_] = @VAR_QNFT
							AND No_ IN ('EQUIPMENT', 'PORTACOUNT')) IS NULL
							AND @VAR_CLIENTID <> '102457' -- Do not include BNSF
			 			
						OR
						(	SELECT	TOP 1 WOL.[Work Order No_]
							FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
								INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
							WHERE WOL.[Work Order No_] = @PARM_WO
								AND WOL.No_ IN ('EQUIPMENT', 'PORTACOUNT')
							GROUP BY  WOL.[Work Order No_]
							HAVING COUNT(*) > 1) IS NOT NULL

					INSERT INTO @TBL_WO_ERRS
						SELECT 'EQUIP'
	END

-- ==========================================================================================================================
-- NOFLOWRATE
	IF (@PARM_error = 'NOFLOWRATE' OR @PARM_error IS NULL) AND @PARM_servicetype IN ('AUDIO', 'AUDIO NT')
	BEGIN
		IF (SELECT DISTINCT [Work Order No_]
			FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line]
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
	IF (@PARM_error = 'NOPANEL' OR @PARM_error IS NULL) AND @PARM_servicetype IN ('AUDIO', 'AUDIO NT')
		IF ((	SELECT TOP (1) [Type]
				FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line]
				WHERE [Work Order No_] = @PARM_WO
					AND [Type] = 'PANEL') IS NULL)

			INSERT INTO @TBL_WO_ERRS
				SELECT 'NOPANEL'

-- ==========================================================================================================================
-- NOOHS = no OHS assigned
	IF (@PARM_error = 'NOOHS' OR @PARM_error IS NULL) AND @PARM_servicetype IN ('AUDIO', 'AUDIO NT')
	BEGIN
		IF ((	-- missing an OHS assignment
				SELECT	TOP (1) No_
				FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry]
				WHERE [Work Order No_] = @PARM_WO
					AND [Type] = 1
					AND No_ = '') IS NOT NULL)
			OR
			((	-- no OHS's at all
				SELECT	TOP (1) No_
				FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry]
				WHERE [Work Order No_] = @PARM_WO
					AND [Type] = 1) IS NULL)

 		INSERT INTO @TBL_WO_ERRS
			SELECT 'NOOHS'
	END

-- ==========================================================================================================================
-- NOSVCTYPE = no Service Type Assigned
	IF (@PARM_error = 'NOSVCTYPE' OR @PARM_error IS NULL)
	BEGIN
		IF (SELECT	DISTINCT WOH.No_
			FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
				INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			WHERE WOH.No_ = @PARM_WO
				AND WOH.service_type = ''
				AND S.WO_Status NOT IN ('LOST', 'CANCELLED')) IS NOT NULL

 		INSERT INTO @TBL_WO_ERRS
			SELECT 'NOSVCTYPE'
	END

-- ==========================================================================================================================
-- NOOTRATE = No OT Rate Charge
	IF (@PARM_error = 'NOOTRATE' OR @PARM_error IS NULL) AND @PARM_servicetype IN ('AUDIO', 'AUDIO NT')
	BEGIN
		IF (SELECT	DISTINCT A.WO_No
			FROM
			(
				SELECT	RSE.[Work Order No_] AS WO_No
						, RSE.Date AS DTE
						, DATEADD(MINUTE, DATEPART(minute, screening_start), DATEADD(HOUR, DATEPART(HOUR, screening_start), 0)) AS Screening_Start
						, DATEADD(MINUTE, DATEPART(minute, screening_stop), DATEADD(HOUR, DATEPART(HOUR, screening_stop), 0)) AS Screening_Stop
						, DATEPART(HOUR, break_time) + (DATEPART(MINUTE, break_time) / 60.0) + (DATEPART(SECOND, break_time) / 3600.0) AS Break_Time
				FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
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
							FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
							WHERE RSE.Type = 1
								AND RSE.Purpose = 'SHIFT'
								AND RSE.[Work Order No_] = @PARM_WO
						) A
						WHERE ((DATEDIFF(MINUTE, A.Screening_Start, A.Screening_Stop) / 60.0) - A.Break_Time) - 8  > 0
					) B
					GROUP BY WO_No
				) C
					LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = C.WO_No
																					AND WOL.Type = 'CHARGE'
																					AND WOL.No_ = 'OT RATE'
				WHERE C.WO_No = @PARM_WO
					AND (WOL.No_ IS NULL OR WOL.[No_ Scheduled] < C.Shift_Dur)) IS NOT NULL
 
 			INSERT INTO @TBL_WO_ERRS
				SELECT 'NOOTRATE'
		END
	END

-- ==========================================================================================================================
-- NOSERVICE = no Service Type Assigned
	IF (@PARM_error = 'NOREGION' OR @PARM_error IS NULL)
	BEGIN
		IF (SELECT	DISTINCT WOH.No_
			FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
				INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			WHERE WOH.No_ = @PARM_WO
				AND WOH.region_no = ''
				AND S.WO_Status NOT IN ('LOST', 'CANCELLED')) IS NOT NULL

 		INSERT INTO @TBL_WO_ERRS
			SELECT 'NOREGION'
	END

-- ==========================================================================================================================
-- RTDFEE = no SURCHARGE ROUTED
	IF (@PARM_error = 'RTDFEE' OR @PARM_error IS NULL) AND @PARM_servicetype IN ('AUDIO', 'AUDIO NT')
	BEGIN
		IF (SELECT DISTINCT WOH.No_
			FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
				INNER JOIN EXM_NAVISION.dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
				INNER JOIN EXM_NAVISION.dbo.Examinetics$region_mgmt RM ON RM.region_no = WOH.region_no
																	AND RM.type <> 'HUB_HOME'
				INNER JOIN EXM_NAVISION.dbo.[Examinetics$Contract] CTR ON CTR.contract_no = WOH.contract_no
																AND CTR.contract_type NOT IN ('CLIENT CONTRACT', 'TC-M')
				LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Comment] COM ON COM.[Document No_] = WOH.No_
																				AND COM.Code = 'YOY'
																				AND CHARINDEX('waive', COM.Comment) > 0
				LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Comment Line] FIN ON FIN.No_ = C.[Company No_]
																				AND FIN.Role = 'FINANCE'
																				AND CHARINDEX('waive', FIN.Comment) > 0
				-- WOL_OHS_Days & WOL_Unit_Days
				LEFT OUTER JOIN
					(
							SELECT	WO_No
									, CONVERT(DEC(10, 1), SUM(CASE	WHEN WOL_Item LIKE '%DAY-%' AND CHARINDEX('NUT', WOL_Item) = 0
											THEN WOL_BestLineItemTotal * Charge_Unit_day ELSE 0 END)) AS Unit_Days
									, CONVERT(DEC(10, 1), SUM(CASE	WHEN WOL_Item = 'TECH FEE' THEN Tech_Fee_Days ELSE 0 END)) AS Tech_Fee_Days
									, CONVERT(DEC(10, 1), SUM(CASE	WHEN WOL_Item = 'SURCHARGE ROUTED' THEN WOL_BestLineItemTotal ELSE 0 END)) AS RTD_FEE
							FROM
							(
								SELECT	WOH.No_ AS WO_No
										, WOL.No_ AS WOL_Item
										, COALESCE(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
															CASE	WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
																ELSE CASE WHEN WOL.[Billing Option] = 'BILLABLE' THEN 
																		CASE WHEN WOL.[No_ Invoiced] > 0 THEN WOL.[No_ Invoiced] 
																			ELSE WOL.[No_ Completed] END END END
														, CASE	WHEN (WOL.[No_ Completed] > 0) THEN WOL.[No_ Completed]
																WHEN (WOL.[No_ Invoiced] > 0) THEN WOL.[No_ Invoiced]
																WHEN (WOL.invoice_ready > 0) THEN WOL.invoice_ready
																WHEN (WOL.[No_ Serviced] > 0) THEN WOL.[No_ Serviced]
																WHEN (WOL.[No_ Scheduled] > 0) THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END) AS WOL_BestLineItemTotal									
										, CHARGE.OHS_day AS Charge_OHS_day
										, CHARGE.days	AS Charge_Unit_day
										, COALESCE(P.Tech_Fee_Days, 0) AS Tech_Fee_Days
								FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
									INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
									INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
									LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Charge Code] CHARGE ON CHARGE.Code = WOL.No_
									LEFT OUTER JOIN
										(
											SELECT contract_no AS Contract_No
													, minimum / price AS Tech_Fee_Days
											FROM EXM_NAVISION.dbo.Examinetics$Pricing 
											WHERE product_no = 'TECH FEE'
										) P ON P.Contract_No = WOH.contract_no
								WHERE WOL.Type = 'CHARGE'
									AND S.WO_Status <> 'LOST'
							) T
						GROUP BY T.WO_No
					) U ON U.WO_No = WOH.No_
			WHERE WOH.No_ = @PARM_WO
				AND U.Unit_Days + U.Tech_Fee_Days <> U.RTD_FEE
				AND COM.Comment IS NULL
				AND FIN.Comment IS NULL) IS NOT NULL

 		INSERT INTO @TBL_WO_ERRS
			SELECT 'RTD FEE'
	END

-- ==========================================================================================================================
-- SAFETYSANIFUEL = no SAFETY SANI FUEL charge line
	IF (@PARM_error = 'SAFETYSANIFUEL' OR @PARM_error IS NULL)
	BEGIN
		IF (SELECT DISTINCT WOH.No_
			FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
				LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
																			AND WOL.Type = 'CHARGE'
																			AND WOL.No_ = 'SAFETY SANI FUEL'
			WHERE WOH.No_ = @PARM_WO
				AND WOL.[Work Order No_] IS NULL) IS NOT NULL
 
		INSERT INTO @TBL_WO_ERRS
			SELECT 'SAFETYSANIFUEL'
	END
-- ==========================================================================================================================
-- SCHDOVER5
	IF (@PARM_error = 'SCHDOVER5' OR @PARM_error IS NULL) AND @PARM_servicetype IN ('AUDIO', 'AUDIO NT')
	BEGIN
		IF (SELECT TOP (1)[Work Order No_]
			FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL
			WHERE [Work Order No_] = @PARM_WO
				AND [No_ Scheduled] > 5 
				AND Type = 'CHARGE'
				AND No_ LIKE '%Day%') IS NOT NULL
 
 		INSERT INTO @TBL_WO_ERRS
			SELECT 'SCHDOVER5'
	END

-- ========================================================================================================================================================
-- WHD ticket 68746 - Per Randi request - eliminate TBD and SSER
-- WHD ticket 71218 - Per Randi request - add back in TBD and SSER
-- WHD ticket 184157 - Per Charilee request - eliminate TEST 2391 Vitals: Temperature Check from the SSER list.  Units should alway be carrying thermometers
-- ========================================================================================================================================================
-- SSER = SSER check is required but not checked
	IF (@PARM_error = 'SSER' OR @PARM_error IS NULL) AND @PARM_servicetype IN ('AUDIO', 'AUDIO NT','MMP')
	BEGIN
	IF (SELECT DISTINCT WOH.No_
		FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN
				(
					SELECT WOL.[Work Order No_] AS WO_No
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL 
						INNER JOIN EXM_NAVISION.dbo.Examinetics$panel P ON P.panel_no = WOL.No_
						INNER JOIN EXM_NAVISION.dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
						INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = PL.test_no
																	AND T.service_type NOT IN ('AUDIO' , '')
					WHERE WOL.Type = 'PANEL'

					UNION
					SELECT WOL.[Work Order No_] AS WO_No
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL 
						INNER JOIN EXM_NAVISION.dbo.[Examinetics$test] T ON T.test_no = WOL.No_
																	AND T.service_type NOT IN ('AUDIO' , '')
																	AND T.test_no <> '2391'
					WHERE WOL.Type = 'TEST'
				) WOL ON WOL.WO_No = WOH.No_
			LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Comment Line] C ON C.No_ = WOH.[Customer No_]
																		AND C.Role = 'SSER'
			LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Comment] WOC ON WOC.[Document No_] = WOH.No_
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
			FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header]
			WHERE [Final Screening Times TBD] = 1
				AND No_ = @PARM_WO) IS NOT NULL
 
 		INSERT INTO @TBL_WO_ERRS
			SELECT 'TBD'
	END
/*
-- ==========================================================================================================================
-- WHD # 68453 - 2/26/2016 - Per Randi - All panels for Respirator Clearances only should not flag under the code "ZEROSCHD". 
-- ==========================================================================================================================
-- NOTSCHED
	IF (@PARM_error = 'ZEROSCHED' OR @PARM_error IS NULL) AND @PARM_servicetype = 'AUDIO'
	BEGIN
		SET @VAR_CLIENTID = (SELECT TOP 1 C.[Company No_]
							FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
								INNER JOIN EXM_NAVISION.dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
							WHERE WOH.No_ = @PARM_WO)

		IF (SELECT DISTINCT [Work Order No_]
			FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line]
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
*/
-- report result
	SET @VAR_Result = (
							SELECT	STUFF(
										(	SELECT ', ' + WO_ERRS
											FROM @TBL_WO_ERRS 
											FOR XML PATH('')),1,1,''
										) )
-- report result
	RETURN (LTRIM(RTRIM(@VAR_Result)))
END





























GO


