DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME
DECLARE @PARM_UNIT	VARCHAR(20)

SET @PARM_START	= '6/1/2014'
SET @PARM_STOP	= '12/31/2020'
SET @PARM_UNIT	= 'UN10053'

SELECT	DISTINCT RSE.Date			AS DTE
		, RSE.[Work Order No_]		AS WO_No
		, RSE.No_					AS Unit_No
		, C.[Company No_]			AS Comp_No
		, C.[Company Name]			AS Company_Name
		, WOH.[Customer No_]		AS Cust_No
		, WOH.[Customer Name]		AS Cust_Name
		, C.set_code				AS SetCode
		, WOH.[Service Address]		AS Cust_Addr
		, WOH.[Service City]		AS Cust_City
		, WOH.[Service State]		AS Cust_State
		, WOH.[Service Post Code]	AS Cust_Zip
		, RSE.start_actual			AS Actual_Start
		, RSE.stop_actual			AS Actual_Stop
		, RSE.break_time			AS Break_Time
		, RSE.break_notes			AS Break_Notes
		, RSE.screening_start		AS Screening_Start
		, RSE.screening_stop		AS Screening_Stop
		, RSE.mileage				AS Mileage
		, STUFF((	SELECT DISTINCT '|' + Description
					FROM dbo.[Examinetics$Resource Schedule Entry] 
					WHERE [Work Order No_] = RSE.[Work Order No_]
						AND Type = 1
					FOR XML PATH('')),1,1,''
				) AS OHSs
		, STUFF((	SELECT DISTINCT '|' + Description
					FROM dbo.[Examinetics$Work Order Line] 
					WHERE [Work Order No_] = RSE.[Work Order No_]
						AND Type <> 'CHARGE'
						AND No_ NOT IN ('2391', '1810')
					FOR XML PATH('')),1,1,''
				) AS Panel

FROM dbo.[Examinetics$Resource Schedule Entry] RSE
	INNER JOIN dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		ON WOH.No_ = RSE.[Work Order No_]
WHERE RSE.Date BETWEEN @PARM_START AND @PARM_STOP
	AND RSE.Type = 2
	AND RSE.No_ = @PARM_UNIT
ORDER BY RSE.Date
		, RSE.start_actual
