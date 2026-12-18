IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;
IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_FINAL'))
DROP TABLE #TBL_FINAL;

select	'2017 Existing Customer Business' as Category
		, 2017 as Yr
		, c.[Company No_] as Company_No
		, c.[Company Name] as Company_Name
		, woh.[Customer No_] as Customer_No
		, woh.[Customer Name] as Customer_Name
		, woh.No_						as [WO_No]
		, s.WO_Status					as [WO_Status]
		, woh.[Reason Code]				as [Reason_Code]
		, woh.service_type				as [service_type]
		, woh.[New Customer]			as [New_Customer]
		, woh.[Months to Reschedule]	as [Months_to_Reschedule]
		, s.Service_Date				as [Service_Date]
		, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) AS [RPR_revenue]
into #tbl_temp
from dbo.[Examinetics$Work Order Header] woh
	inner join dbo.Examinetics$Contact c on c.No_ = woh.[Customer No_]
	inner join dbo.uv_WO_Status s on s.WO_No = woh.No_
where year(s.Service_Date) in (2017)
	AND C.[Company No_] NOT IN ('100000', '100001', '100010')

insert into #tbl_temp
select	'2017 Existing Customer Business' as Category -- '2018 New Customer Business' 
		, 2018 as Yr
		, c.[Company No_] as Company_No
		, c.[Company Name] as Company_Name
		, woh.[Customer No_] as Customer_No
		, woh.[Customer Name] as Customer_Name
		, woh.No_ as WO_No
		, s.WO_Status
		, woh.[Reason Code] as Reason_Code
		, woh.service_type
		, woh.[New Customer] as New_Customer
		, woh.[Months to Reschedule]
		, s.Service_Date				as [Service_Date]
		, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) AS [2018_RPR_revenue]
from dbo.[Examinetics$Work Order Header] woh
	inner join dbo.Examinetics$Contact c on c.No_ = woh.[Customer No_]
	inner join dbo.uv_WO_Status s on s.WO_No = woh.No_
where year([Service End Date]) = 2018
	AND C.[Company No_] NOT IN ('100000', '100001', '100010')

SELECT *
into #tbl_FINAL
FROM
(
	select		COALESCE(A.Category		, B.Category		) AS Category
			,	COALESCE(A.Company_No	, B.Company_No		) AS Company_No
			,	COALESCE(A.Company_Name	, B.Company_Name	) AS Company_Name
			,	COALESCE(A.Customer_No	, B.Customer_No		) AS Customer_No
			,	COALESCE(A.Customer_Name, B.Customer_Name	) AS Customer_Name
			, A.[WO_No]					AS [2017_WO_No]
			, A.[WO_Status]				AS [2017_WO_Status]
			, A.[Reason_Code]			AS [2017_Reason_Code]
			, A.[service_type]			AS [2017_service_type]
			, A.[New_Customer]			AS [2017_New_Customer]
			, A.[Months_to_Reschedule]	AS [2017_Months_to_Reschedule]
			, A.[Service_Date]			AS [2017_Service_Date]
			, A.[RPR_revenue]			AS [2017_RPR_revenue]
			, CASE WHEN A.[WO_No] IS NULL THEN 1 ELSE ROW_NUMBER() OVER (PARTITION BY A.[WO_No]	ORDER BY B.[WO_No]) END AS [2017_ROW_NO]
			, B.[WO_No]					AS [2018_WO_No]
			, B.[WO_Status]				AS [2018_WO_Status]
			, B.[Reason_Code]			AS [2018_Reason_Code]
			, B.[service_type]			AS [2018_service_type]
			, B.[New_Customer]			AS [2018_New_Customer]
			, B.[Months_to_Reschedule]	AS [2018_Months_to_Reschedule]
			, B.[Service_Date]			AS [2018_Service_Date]
			, B.[RPR_revenue]			AS [2018_RPR_revenue]
			, CASE WHEN B.[WO_No] IS NULL THEN 1 ELSE ROW_NUMBER() OVER (PARTITION BY B.[WO_No]	ORDER BY A.[WO_No]) END AS [2018_ROW_NO]
		
	from
	(
		select * 
		from #tbl_temp t
		where yr = 2017
	) a
		full outer join
	(
		select * 
		from #tbl_temp t
		where yr = 2018
	) b on b.Customer_No = a.Customer_No
	--where b.WO_No = '441118'
) X


--SELECT * FROM #tbl_FINAL
--WHERE Customer_No = '248711' --AND [2017_WO_No] = '453548'
--ORDER BY [2017_ROW_NO]

UPDATE #tbl_FINAL
SET [2017_WO_No]					= NULL
	, [2017_WO_Status]				= NULL
	, [2017_Reason_Code]			= NULL
	, [2017_service_type]			= NULL
	, [2017_New_Customer]			= NULL
	, [2017_Months_to_Reschedule]	= NULL
	, [2017_Service_Date]			= NULL
	, [2017_RPR_revenue]			= NULL
WHERE [2017_ROW_NO] <> 1					

UPDATE #tbl_FINAL
SET [2018_WO_No]					= NULL
	, [2018_WO_Status]				= NULL
	, [2018_Reason_Code]			= NULL
	, [2018_service_type]			= NULL
	, [2018_New_Customer]			= NULL
	, [2018_Months_to_Reschedule]	= NULL
	, [2018_Service_Date]			= NULL
	, [2018_RPR_revenue]			= NULL
WHERE [2018_ROW_NO] <> 1					


--SELECT *
--FROM 
--(
--SELECT	SUM([2017_RPR_revenue])
----		, SUM([2018_RPR_revenue])
----SELECT *
--FROM #tbl_FINAL
--WHERE [2017_WO_Status] NOT IN ('LOST', 'VERBAL', 'REQUESTED', 'OPEN', 'CANCELLED')
--		--OR [2018_WO_Status] NOT IN ('LOST', 'VERBAL', 'REQUESTED', 'OPEN', 'CANCELLED'))
--	AND COALESCE([2017_RPR_revenue], 0) > 0
----) A
----FULL OUTER JOIN
----(
--SELECT SUM([RPR_revenue])
----SELECT *
--FROM #tbl_temp
--WHERE Yr = 2017
--	AND WO_Status NOT IN ('LOST', 'VERBAL', 'REQUESTED', 'OPEN', 'CANCELLED')
--) B ON B.Customer_No = A.Customer_No


--SELECT	SUM([2018_RPR_revenue])
----SELECT *
--FROM #tbl_FINAL
--WHERE [2018_WO_Status] NOT IN ('LOST', 'VERBAL', 'REQUESTED', 'OPEN', 'CANCELLED')
--		--OR [2018_WO_Status] NOT IN ('LOST', 'VERBAL', 'REQUESTED', 'OPEN', 'CANCELLED'))
--	AND COALESCE([2018_RPR_revenue], 0) > 0

SELECT * FROM #tbl_FINAL --WHERE [2017_ROW_NO] < 75

--SELECT * FROM #tbl_FINAL WHERE [2017_ROW_NO] >= 75

--SELECT SUM([RPR_revenue])
----SELECT *
--FROM #tbl_temp
--WHERE Yr = 2018
--	AND WO_Status NOT IN ('LOST', 'VERBAL', 'REQUESTED', 'OPEN', 'CANCELLED')

---- 686608
---- 40700