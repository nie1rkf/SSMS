	SELECT	WOH.WO_No
			, WOH.[Service Start Date] AS Service_Start_Date
			, WOH.[Service End Date] AS Service_End_Date
			, RSE.RSE_No
			, LEFT(RSE.Tech_Name, CHARINDEX(',', RSE.Tech_Name) - 1) AS Tech_LastName
			, RSE.Tech_Name
			, RSE.RSE_Date
			, RSE.Screening_Start
			, RSE.Screening_Stop
			, RSE.Upload_Date
			, I.TestingDate
			--, B.WO_No
			--, B.BATCH_ID
			--, B.Source_Type
			--, B.Source_Detail
			--, B.Start
			--, B.Stop
			----, H.*
			, i.ImportId
			, I.BatchId
			, I.Tech
			--, CASE WHEN EOD.BATCH_ID IS NOT NULL THEN 1 ELSE 0 END AS Upload
			, CASE WHEN EOD.BATCH_ID IS NOT NULL THEN 1 ELSE 0 END AS EOD
			, CASE WHEN EOJ.WO_No IS NOT NULL THEN 1 ELSE 0 END AS EOJ
	FROM EXM_NAVISION.dbo.uv_WO_Header WOH
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.WO_No
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Cust No]
		INNER JOIN 
			(
				SELECT	[Work Order No_] AS WO_No
						, No_ AS RSE_No
						, Description AS Tech_Name
						, Date AS RSE_Date
						, MIS_Reports.dbo.uf_NAV_TimeClean(screening_start) AS Screening_Start
						, MIS_Reports.dbo.uf_NAV_TimeClean(screening_stop) AS Screening_Stop
						, CASE WHEN MIS_Reports.dbo.uf_NAV_TimeClean(screening_stop) < MIS_Reports.dbo.uf_NAV_TimeClean(screening_start) THEN DATEADD(DAY, 1, Date) ELSE Date END AS Upload_Date
				FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] 
				WHERE Type = 1
					AND Purpose = 'SHIFT'
			) RSE ON RSE.WO_No = WOH.WO_No
	--LEFT OUTER JOIN dbo.BATCH B 
	--		INNER JOIN
	--			(
	--				SELECT	BATCH_ID
	--						, MIN(TEST_DATE + TEST_TIME) AS MIN_TEST_DATE
	--						, MAX(TEST_DATE + TEST_TIME) AS MAX_TEST_DATE
	--						, COUNT(EMPLOYEE_ID) AS TEST_CT
	--						, COUNT(DISTINCT EMPLOYEE_ID) AS EMP_CT
	--				FROM dbo.HEARING
	--				GROUP BY BATCH_ID
	--			) H ON H.BATCH_ID = B.BATCH_ID
	--	ON B.WO_No = WOH.WO_No COLLATE Latin1_General_100_CI_AS
	--		AND B.Start = RSE.RSE_Date
			
	LEFT OUTER JOIN dbo.EXM_FDI_Import I ON I.WorkOrder = WOH.WO_No COLLATE Latin1_General_100_CI_AS
										--AND I.BatchId = B.BATCH_ID
										AND --(CONVERT(DATETIME, CONVERT(DATE, I.TestingDate)) = RSE.Upload_Date
											 CONVERT(DATETIME, CONVERT(DATE, I.TestingDate)) = RSE.RSE_Date
										AND CHARINDEX(LEFT(RSE.Tech_Name, CHARINDEX(',', RSE.Tech_Name) - 1), I.Tech COLLATE Latin1_General_100_CI_AS) > 0
										AND I.ImportStatus = 'Processed'
										AND I.BatchId IS NOT NULL
	LEFT OUTER JOIN -- EOD
		(
			SELECT	DISTINCT BATCH_ID
			FROM dbo.BATCHATTCH
			WHERE AttachmentType = 2
		) EOD ON EOD.BATCH_ID = I.BatchId 
	LEFT OUTER JOIN -- EOJ
		(
			SELECT	DISTINCT B.WO_No
			FROM dbo.BATCHATTCH BA
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = BA.BATCH_ID
			WHERE AttachmentType = 3
		) EOJ ON EOJ.WO_No = WOH.WO_No COLLATE Latin1_General_100_CI_AS
	
	WHERE C.[Company No_] = '113020'
		AND WOH.[Service Start Date] BETWEEN '3/31/2024' AND '4/6/2024'
		AND S.WO_Status NOT IN ('CANCELLED', 'LOST')
		AND WOH.service_type IN ('AUDIO', 'AUDIO NT')
	--AND B.BATCH_ID = '4922207'
	--AND RSE.Date = '2024-03-25 00:00:00.000'
	--AND I.ImportId = 'F8CC1372-C631-40F8-B5DE-08F1D21CF63E'
		ORDER BY WOH.WO_No, RSE.RSE_Date



--SELECT * FROM dbo.EXM_FDI_Import WHERE WorkOrder = '682129' AND BatchId = '4925108' order by TestingDate

--SELECT * FROM dbo.BATCH WHERE WO_No = '682129' order by start --9 BATCHES
--SELECT * FROM dbo.BATCHATTCH WHERE BATCH_ID = '4925108'

--QUINTERO
--QUINTERO
DECLARE @PARM_WEEKOF DATETIME
SET @PARM_WEEKOF = '3/31/2024'



DECLARE @PARM_WEEKEND	DATETIME
SET @PARM_WEEKEND = DATEADD(DAY, 6 , @PARM_WEEKOF)

	SELECT	WOH.CSC
			, RSE.ROM
			, RSE.Tech_Name
			, I.TestingDevice AS Laptop
			, WOH.WO_No
			, C.[Company No_] AS Company_No
			, C.[Company Name] AS Company_Name
			, DATEADD(DAY, -DATEPART(WEEKDAY, S.Service_Start_Date) + 1, S.Service_Start_Date) AS WeekOf
			, S.Service_Start_Date
			, S.Service_End_Date
			, RSE.Service_Days
			, CASE WHEN COALESCE(I.Upload, 0) > RSE.Service_Days THEN RSE.Service_Days ELSE COALESCE(I.Upload, 0) END  AS Upload
			, CASE WHEN RSE.Service_Days = 1 AND COALESCE(EOJ.EOJ, 0) <> 0 THEN 1 ELSE COALESCE(EOD.EOD, 0) END	AS EOD
			, COALESCE(EOJ.EOJ, 0)	AS EOJ
			--, CASE WHEN UPS.ManifestTrackingNumber IS NOT NULL THEN 'Y' ELSE 'N' END AS Label_Issued
			--, CASE WHEN UPS.DeliveryTrackingNumber IS NOT NULL THEN 'Y' ELSE 'N' END AS Label_Used 
			, CASE WHEN B.Date_Received_DCP IS NOT NULL THEN 'Y' ELSE 'N' END	AS DP_Received
			, DMS.DMS
			, CASE WHEN RSE.Service_Days <= COALESCE(I.Upload, 0) 
					AND RSE.Service_Days <= CASE WHEN RSE.Service_Days = 1 AND COALESCE(EOJ.EOJ, 0) <> 0 THEN 1 ELSE COALESCE(EOD.EOD, 0) END
					AND RSE.Service_Days <= COALESCE(EOJ.EOJ, 0)
					AND B.Date_Received_DCP IS NOT NULL
--					AND UPS.DeliveryTrackingNumber IS NOT NULL
--					AND UPS.DeliveryTrackingNumber IS NOT NULL 
					THEN 'Y' ELSE 'N' END AS Completed
	FROM EXM_NAVISION.dbo.uv_WO_Header WOH
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.WO_No
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Cust No]
		-- ROM, Tech and number of Service Days
		INNER JOIN 
			(
				SELECT	R.[Work Order No_] AS WO_No
						, R.Description AS Tech_Name
						, CASE WHEN CHARINDEX(',', R.Description) - 1 > 0 THEN LEFT(R.Description, CHARINDEX(',', R.Description) - 1) ELSE R.Description END AS Tech_LastName
						, CASE	WHEN CHARINDEX(' ', RIGHT(R.Description, LEN(R.Description) - CHARINDEX(',', R.Description) - 1), CHARINDEX(',', RIGHT(R.Description, LEN(R.Description) - CHARINDEX(',', R.Description) - 1)) + 2) > 0 
								THEN LEFT(RIGHT(R.Description, LEN(R.Description) - CHARINDEX(',', R.Description) - 1), CHARINDEX(' ', RIGHT(R.Description, LEN(R.Description) - CHARINDEX(',', R.Description) - 1), CHARINDEX(',', RIGHT(R.Description, LEN(R.Description) - CHARINDEX(',', R.Description) - 1)) + 2) - 1)
								ELSE  RIGHT(R.Description, LEN(R.Description) - CHARINDEX(',', R.Description) - 1) END  AS Tech_FirstName 
						, SUP.[Last Name] + ', ' + SUP.[First Name] AS ROM
						, COUNT(R.Date) AS Service_Days
				FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] R
					INNER JOIN EXM_NAVISION.dbo.Examinetics$Employee E
						LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Employee SUP ON SUP.No_ = E.[Supervisor ID]
					ON E.No_ = R.No_
				WHERE Type = 1
					AND Purpose = 'SHIFT'
					AND R.Description NOT LIKE '%TECH%'
					AND R.Description NOT LIKE '%NURSE%'
				GROUP BY R.[Work Order No_]
						, R.Description
						, SUP.[Last Name] + ', ' + SUP.[First Name]
			) RSE ON RSE.WO_No = WOH.WO_No
		-- Uploaded and created Batches
		LEFT OUTER JOIN
			(
				SELECT	WorkOrder AS WO_No
						, REPLACE(Tech, '[LJ]', '') AS Tech
						, TestingDevice
						, COUNT(BatchId) AS Upload
				FROM dbo.EXM_FDI_Import 
				WHERE ImportStatus = 'Processed'
				GROUP BY WorkOrder
						, REPLACE(Tech, '[LJ]', '')
						, TestingDevice
			) I ON I.WO_No = WOH.WO_No COLLATE Latin1_General_100_CI_AS
				AND CHARINDEX(RSE.Tech_LastName, I.Tech COLLATE Latin1_General_100_CI_AS) > 0
		LEFT OUTER JOIN -- EOD
			(
				SELECT	I.WorkOrder AS WO_No
						, REPLACE(I.Tech, '[LJ]', '') AS Tech
						, COUNT(BA.BATCH_ID) AS EOD
				FROM dbo.EXM_FDI_Import I
					LEFT OUTER JOIN dbo.BATCHATTCH BA ON BA.BATCH_ID = I.BatchId
												AND AttachmentType = 2
				WHERE I.ImportStatus = 'Processed'
					AND BA.BATCH_ID IS NOT NULL
					AND PAGE_ID = 1
				GROUP BY I.WorkOrder
						, REPLACE(I.Tech, '[LJ]', '')
			) EOD ON EOD.WO_No = WOH.WO_No COLLATE Latin1_General_100_CI_AS
				AND CHARINDEX(RSE.Tech_LastName, EOD.Tech COLLATE Latin1_General_100_CI_AS) > 0
		LEFT OUTER JOIN -- EOJ
			(
				SELECT	I.WorkOrder AS WO_No
						, REPLACE(I.Tech, '[LJ]', '') AS Tech
						, COUNT(BA.BATCH_ID) AS EOJ
				FROM dbo.EXM_FDI_Import I
					LEFT OUTER JOIN dbo.BATCHATTCH BA ON BA.BATCH_ID = I.BatchId
												AND AttachmentType = 3
				WHERE I.ImportStatus = 'Processed'
					AND BA.BATCH_ID IS NOT NULL
					AND PAGE_ID = 1
				GROUP BY I.WorkOrder
						, REPLACE(I.Tech, '[LJ]', '')
			) EOJ ON EOJ.WO_No = WOH.WO_No COLLATE Latin1_General_100_CI_AS
				AND CHARINDEX(RSE.Tech_LastName, EOJ.Tech COLLATE Latin1_General_100_CI_AS) > 0
		LEFT OUTER JOIN
			(
				SELECT	WO_No
						, MAX(Date_Received_DCP) AS Date_Received_DCP
				FROM dbo.BATCH
				GROUP BY WO_No
			) B ON B.WO_No = WOH.WO_No COLLATE Latin1_General_100_CI_AS
		LEFT OUTER JOIN -- DMS
			(
				SELECT	I.WorkOrder AS WO_No
						, REPLACE(I.Tech, '[LJ]', '') AS Tech
						, COUNT(*) AS DMS
				FROM dbo.EXM_FDI_Import I
				WHERE CHARINDEX('[LJ]', I.Tech) > 0
				GROUP BY I.WorkOrder
						, REPLACE(I.Tech, '[LJ]', '')
			) DMS ON DMS.WO_No = WOH.WO_No COLLATE Latin1_General_100_CI_AS
				AND CHARINDEX(RSE.Tech_LastName, DMS.Tech COLLATE Latin1_General_100_CI_AS) > 0
		--LEFT OUTER JOIN
		--	(
		--		SELECT	REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(M.ShipperName
		--						, 'SAM', 'SAMANTHA'), 'DOZEREONIS', 'DOZREONIA'), 'PINO', 'ETUALE'), 'WAYNE', 'P WAYNE'), 'LEXI', 'ALEXIS'), 'KYLE BERRIEN', 'STEVEN BERRIEN')
		--						, 'ESETUALELA', 'ESPINOLA') AS Tech_Name
		--				, M.TrackingNumber	AS ManifestTrackingNumber
		--				, D.TrackingNumber	AS DeliveryTrackingNumber
		--		FROM MIS_Reports.dbo.EXM_UPS_QuantumView_Manifest M
		--			LEFT OUTER JOIN MIS_Reports.dbo.EXM_UPS_QuantumView_Delivery D ON D.TrackingNumber = M.TrackingNumber
		--		WHERE M.ManifestDate >= '12/1/2023'
		--			AND M.ShipperNumber = '48521R'
		--			AND M.ShipperAddressLine = '10561 BARKLEY ST SUITE 400'
		--			AND M.PkgDescription = 'Return'
		--	) UPS ON CHARINDEX(RSE.Tech_LastName, UPS.Tech_Name COLLATE Latin1_General_100_CI_AS) > 0
		--		AND CHARINDEX(Tech_FirstName, UPS.Tech_Name COLLATE Latin1_General_100_CI_AS) > 0
	WHERE WOH.[Service Start Date] >= '12/1/2023'
		AND S.WO_Status NOT IN ('CANCELLED', 'LOST')
		AND WOH.service_type IN ('AUDIO', 'AUDIO NT')
		AND  C.[Company No_] = '163412'


