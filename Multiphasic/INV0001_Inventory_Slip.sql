
DECLARE @PARM_EVENTID	VARCHAR(20)
DECLARE @PARM_BATCHID	VARCHAR(20)

SET @PARM_EVENTID = '652502'
SET @PARM_BATCHID = '4921811'


SELECT	CON.[Company No_]				AS Client_No
		, CON.[Company Name]			AS Client_Name
		, CASE WHEN COMP.City = '' THEN NULL ELSE COMP.City + ', ' + COMP.County END	AS Client_Location
		, WOH.[Customer No_]			AS Facility_No
		, WOH.[Customer Name]			AS Facility_Name
		, B.Start						AS Start
		, B.Stop						AS Stop
		, B.Source_Type					AS Source_Type
		, B.Source_Detail				AS Source_Detail
		, WOH.[Primary Unit No_]		AS Prime_Unit
		, B.BATCH_ID					AS Batch_ID
		, WOH.No_						AS WO_No
		, B.Name_Owner					AS DCP_Name
		, B.MMP_Total_Participants		AS Participants_No
		, WOH.[Service Address]			AS Cust_Address
		, WOH.[Service City] + ', ' + WOH.[Service State] + ' ' + WOH.[Service Post Code] AS Cust_CSZ
		, STE.No_						AS SiteCoord_No
		, STE.Name						AS SiteCoord_Name
		, STE.Address + COALESCE(' ' + NULLIF(STE.[Address 2], ''), '')	AS SiteCoord_Addr
		, NULLIF(STE.City + ', ' + STE.County + ' ' + STE.[Post Code], ',') AS SiteCoord_CSZ
		, STE.[Phone No_]				AS SiteCoord_Phone
		, STE.[E-Mail]					AS SiteCoord_Email
	
		, RPT.No_						AS ReportsTo_No
		, RPT.Name						AS ReportsTo_Name
		, RPT.Address + COALESCE(' ' + NULLIF(RPT.[Address 2], ''), '')	AS ReportsTo_Addr
		, NULLIF(RPT.City + ', ' + RPT.County + ' ' + RPT.[Post Code], ',') AS ReportsTo_CSZ
		, RPT.[Phone No_]				AS ReportsTo_Phone
		, RPT.[E-Mail]					AS ReportsTo_Email
		, STUFF((SELECT DISTINCT ';' + BATCH_ID
					FROM DataPipe_PROD.dbo.BATCH 
					WHERE WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
					FOR XML PATH('')),1,1,'') AS BATCH_LIST
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.Examinetics$Customer CON
			INNER JOIN dbo.Examinetics$Customer COMP ON COMP.No_ = CON.[Company No_]
		ON CON.[No_] = WOH.[Customer No_]
	LEFT OUTER JOIN dbo.Examinetics$Customer CUS
			INNER JOIN dbo.Examinetics$Customer STE ON STE.No_ = CUS.[Site Contact No_]
			INNER JOIN dbo.Examinetics$Customer RPT ON RPT.No_ = CUS.[Report-To Contact No_]
		ON CUS.No_ = WOH.[Customer No_]
	INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.WO_No = WOH.No_ COLLATE SQL_Latin1_General_CP1_CI_AS
WHERE WO_No = @PARM_EVENTID
	AND B.BATCH_ID = @PARM_BATCHID


