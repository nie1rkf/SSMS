DECLARE @PARM_CLIENTID		VARCHAR(12)
DECLARE @PARM_FACILITYID	VARCHAR(12)

SET @PARM_CLIENTID = '102372'


DECLARE @TBL_2013 TABLE
(
	WO_No			VARCHAR(20)
	, ORG2_ID		VARCHAR(20)
	, ORG2_NAME		VARCHAR(30)
	, ORG9_ID		VARCHAR(20)
	, ORG9_NAME		VARCHAR(30)
	, CITY			VARCHAR(30)
	, ST			VARCHAR(10)
	, START_DATE	DATETIME
	, SERVICE_TYPE	VARCHAR(20)
	, STATUS		VARCHAR(20)
)

INSERT INTO @TBL_2013
	SELECT	WOH.No_
			, C.[Company No_]
			, C.[Company Name]
			, WOH.[Customer No_]
			, WOH.[Customer Name]
			, WOH.[Service City]
			, WOH.[Service State]
			, WOH.[Service Start Date]
			, WOH.service_type
			, WOH.[status] 
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.[Examinetics$Customer] C ON C.No_ = WOH.[Customer No_]
	WHERE (C.[Company No_] = @PARM_CLIENTID OR @PARM_CLIENTID IS NULL)
		AND (WOH.[Customer No_] = @PARM_FACILITYID OR @PARM_FACILITYID IS NULL)
		AND WOH.[Service Start Date] BETWEEN '01/01/2013' AND '12/31/2013' 
		AND WOH.service_type IN ('AUDIO','MMP','XRAY') 
		AND WOH.Cancelled = 0 
		AND Lost = 0 


SELECT	T.ORG2_ID	
		, T.ORG2_NAME	
		, T.ORG9_ID	
		, T.ORG9_NAME	
		, T.CITY
		, T.ST
		, T.WO_No As 'Prior WO'
		, WOH.No_ As 'Current WO'
		, T.SERVICE_TYPE AS 'Prior Service Type'
		, WOH.service_type AS 'Current Service Type'
		, T.START_DATE As 'Prior Date'
		, WOH.[Service Start Date] As 'Current Date'
		, T.STATUS As 'Prior Status'
		, WOH.[Status] As 'Current Status'
FROM @TBL_2013 T 
	LEFT JOIN [Examinetics$Work Order Header] WOH ON WOH.[prior work order no_] = T.WO_No
WHERE WOH.[Service Start Date] BETWEEN '01/01/2014' AND '12/31/2014' 
	AND WOH.service_type IN ('AUDIO','MMP','XRAY')
ORDER BY T.ORG2_NAME
		, T.ORG9_NAME	
		, T.START_DATE
