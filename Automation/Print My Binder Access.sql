select DISTINCT CON.[Company No_]
		, CON.[Company Name]
		, WOH.[Customer No_], WOH.[Customer Name]
		, C.Name, C.[E-Mail]
		, CASE WHEN O.UserName IS NOT NULL THEN 'X' END AS Portal_Access
from dbo.[Examinetics$Work Order Header] woh
	INNER JOIN dbo.[Examinetics$Contact] cON ON CON.No_ = WOH.[Customer No_]
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	inner join dbo.[Examinetics$Customer] cus 
			left outer join dbo.[Examinetics$Contact] c on c.No_ = cus.[Site Contact No_]
												AND C.Inactive = 0
		on cus.No_ = woh.[Customer No_]
	LEFT OUTER JOIN
		(
			SELECT OA.OrgID, U.UserName
			FROM XMReportPortal_PROD.dbo.UserOrgAccess OA
					INNER JOIN XMReportPortal_PROD.dbo.aspnet_Users U ON U.UserID = OA.UserID
		) O ON O.OrgID = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS
			AND O.UserName = C.[E-Mail] COLLATE Latin1_General_100_CI_AS
where YEAR(woh.[Service Start Date]) = 2024
	and woh.service_type IN ('AUDIO', 'AUDIO NT')
	AND S.WO_Status NOT IN ('LOST', 'CANCELLED')
	AND CASE WHEN O.UserName IS NOT NULL THEN 'X' END IS NULL

