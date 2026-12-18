IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
	DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	ORG9_ID	VARCHAR(12)
)

--INSERT INTO #TBL_TEMP
--	VALUES 
--  ('247182'), ('245406'), ('245421'), ('245414'), ('245399'), ('245408'), ('244548'), ('244518'), ('244516'), ('244520'), ('244567'), ('244563'), ('245170'), ('245124'), ('245128'), ('244635')
--, ('244647'), ('244745'), ('244681'), ('244675'), ('244633'), ('244645'), ('244638'), ('244743'), ('246496'), ('244458'), ('244450'), ('245451'), ('244470'), ('244629'), ('244614'), ('244612')
--, ('158324'), ('155781'), ('244754'), ('244760'), ('245367'), ('245372'), ('245351'), ('245342'), ('245389'), ('158296'), ('158301'), ('158314'), ('244515'), ('158286'), ('244700'), ('244702')
--, ('244511'), ('244509'), ('244698'), ('158323'), ('158304'), ('217736'), ('221979'), ('244550'), ('244544'), ('244556'), ('244540'), ('244542'), ('244536'), ('244538'), ('246498')

INSERT INTO #TBL_TEMP
	SELECT ORG_ID
	FROM DataPipe_PROD.dbo.EXM_ORGINFO
	WHERE COMPANY = '100813'
		AND (ORG_NAME LIKE 'SW%' OR ORG_NAME LIKE 'CEM%')

SELECT Customer_No
		, Customer_Name
		, Service_Type
		, SUM(Amount) AS Xray_Amount
FROM
(
	SELECT	WOH.No_	AS WO_No
			--, CASE WHEN C.HIERARCHY LIKE '%140004%' OR C.HIERARCHY LIKE '%217300%' THEN 'Southwest AGG'
			--		WHEN C.HIERARCHY LIKE '%256037&' OR C.HIERARCHY LIKE '%248331&' 
			--			OR C.HIERARCHY LIKE '%248334&' OR C.HIERARCHY LIKE '%248333&' 
			--			OR C.HIERARCHY LIKE '%256037&' OR C.HIERARCHY LIKE '%248337&' 
			--			OR C.HIERARCHY LIKE '%248338&' OR C.HIERARCHY LIKE '%233088&' THEN 'Southwest RM'
			--		WHEN C.HIERARCHY LIKE '%248376&' OR C.HIERARCHY LIKE '%248377&'	THEN 'Southwest Cement' END AS Location
			, WOH.[Customer No_] AS Customer_No			
			, WOH.[Customer Name] AS	Customer_Name
			, WOH.[Service Start Date]	AS Service_Start_Date
			, WOH.[Service End Date]	AS Service_End_Date
			, WOH.service_type			AS Service_Type
			, wol.No_					AS Test_No
			, wol.Type					AS Test_Type
			, wol.Description			AS Description
			, wol.Amount				AS Amount
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
												AND C.[Company No_] = '100813'
		INNER JOIN dbo.[Examinetics$Work Order Line] WOL on WOL.[Work Order No_] = WOH.No_
														AND WOL.No_ = '2410'

		--INNER JOIN  #TBL_TEMP T ON T.ORG9_ID = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS
	WHERE WOH.[Service Start Date] BETWEEN '1/1/2017' and '9/8/2017'
		AND WOH.service_type = 'PROSVCS'
) X
GROUP BY Customer_No
		, Customer_Name
		, Service_Type
ORDER BY Customer_Name


SELECT	O1.NAVISION_PARENT_ORG_ID AS Region_ID
		, (SELECT ORG_NAME FROM DataPipe_PROD.dbo.EXM_ORGINFO WHERE ORG_ID = O1.NAVISION_PARENT_ORG_ID) AS Region_Name
		, T.District_ID
		, T.District
		, T.Customer_No
		, T.Customer_Name
		, T.WO_No
		, CASE WHEN T.Unit_Days = .5 THEN 1 ELSE 0 END AS HALF_Unit_Days
		, CASE WHEN T.Unit_Days > .5 THEN 1 ELSE 0 END AS FULL_Unit_Days
		, T.Unit_Days
FROM
(
	SELECT	X.NAVISION_PARENT_ORG_ID AS District_ID
			, O.ORG_NAME AS District
			, X.Customer_No
			, X.Customer_Name
			, X.WO_No
			, CASE WHEN X.Unit_Days = .5 THEN 1 ELSE 0 END AS HALF_Unit_Days
			, CASE WHEN X.Unit_Days > .5 THEN 1 ELSE 0 END AS FULL_Unit_Days
			, X.Unit_Days
	FROM
	(
		SELECT	O.NAVISION_PARENT_ORG_ID
				, WOH.[Customer No_] AS Customer_No
				, WOH.[Customer Name] AS	Customer_Name
				, WOH.No_	AS WO_No
				, COALESCE(MIS_Reports.dbo.uf_NAV_RSE_TotalUnitOHSDays(woh.No_, 'UNIT'), 0) AS Unit_Days
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN  #TBL_TEMP T 
				INNER JOIN DataPipe_PROD.dbo.EXM_ORGINFO O ON O.ORG_ID = T.ORG9_ID
				ON T.ORG9_ID = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS
		WHERE WOH.[Service Start Date] BETWEEN '1/1/2017' and '9/8/2017'
			AND WOH.service_type in ('audio', 'mmp')
			--AND WOH.[Customer No_] = '245421'
	) X
		INNER JOIN DataPipe_PROD.dbo.EXM_ORGINFO O ON O.ORG_ID = X.NAVISION_PARENT_ORG_ID 
	--GROUP BY Customer_No
	--		, Customer_Name
) T
	INNER JOIN DataPipe_PROD.dbo.EXM_ORGINFO O1 ON O1.ORG_ID = T.District_ID 
ORDER BY Customer_Name


--SELECT *
--FROM DataPipe_PROD.dbo.EXM_CustomerHierarchy3
--WHERE Company = '100813'
--	AND INACTIVE = 0
--	AND HIERARCHY LIKE '%140005%'
/*
-- AGG
'140004', 'MM-SW-NTXOK-N TX/OKLAHOMA DIST', '58 N TX/ OK Dist AGG (TXI)'
'217300', 'MM-SW-AR-ARKANSAS DISTRICT', '78 Ark Dist (Some RM) AGG (TXI)  S & G'

-- RM
'256037', 'MM-SW-MIDCENTRAL READY MIX', '39 Mid Central Ready Mix'
'248331', 'MM-SW-DFW-NTRM DISTRICT', '41 DFW DIST (RM) NTRM (TXI)'
'248334', 'MM-SW-LARM', '42 Northeast Dist (RM) NE LARM (TXI RM) NE ARK (TXI RM)'
'248333', 'MM-SW-NE-ETRM', '42 Northeast Dist (RM) NE ETRM (TXI) NE NERM (TXI)'
'256037', 'SW-MCRM', '43 South Metro'
'248337', 'MM-SW-CTRM', '43 South Metro MCRM (TXI)'
'248338', 'MM-SW-CTL-SERM', '44 Central SouthEast SERM (TXI) MCRM (TXI)'
'233088', 'MM-SW-RM REGION', '45 SW RM Region (TXI)'

-- CEM
'248376', 'MM-CEM-TX-TEXAS DISTRICT', '61 Texas Dist CEM (TXI)'
'248377', 'MM-CEM-MISC-MISC DISTRICT', '63 Misc CEM (TXI)'
*/