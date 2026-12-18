DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME

SET @PARM_START	= '1/2/2022'
SET @PARM_STOP	= '12/31/2022'

INSERT INTO MIS_Reports.dbo.Tableau_PricingYOYContracts
	SELECT	DISTINCT WOH.[Customer No_] AS Customer_No
			, MIS_Reports.dbo.uf_NAV_Contract_ForDate (WOH.[Customer No_], WOH.[Service Start Date])  AS Contract_No
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
		AND WOH.service_type IN ('AUDIO', 'COTTON DUST', 'MMP', 'XRAY')
		AND S.WO_Status NOT IN ('CANCELLED', 'LOST')


