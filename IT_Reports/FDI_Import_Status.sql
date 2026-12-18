DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME
DECLARE @PARM_ImportType	VARCHAR(20)

SET @PARM_START			= CONVERT(DATE, DATEADD(d, - 7, GETDATE()))
SET @PARM_STOP			= CONVERT(DATE, GETDATE())
SET @PARM_ImportType	= 'MobileCapture'

SELECT	I.Importid
		, I.ParticipantCount 
		, I.WorkOrder
		, A.BatchId
		, I.ImportStatus 
		, I.Exception 
		, I.HasExceptions 
		, I.ImportType 
		, I.OriginalImportDate
		, I.LastImportDate 
		, I.OriginalCompleted 
		, I.Completed 
		, I.TestingDate
		, COALESCE(fH.HearingCount	    , 0)	AS Hearing	
		, COALESCE(fR.RespFitCount		, 0)	AS RespFit  
		, COALESCE(fX.XrayCount			, 0)	AS Xray
		, CONVERT(VARCHAR(5), COALESCE(fVT.VisionTitmusCount, 0)) + ' / '
			+ CONVERT(VARCHAR(5), COALESCE(fVK.VisionKeyStoneCount, 0)) + ' / '
			+ CONVERT(VARCHAR(5), 0) + ' / '
			--+ CONVERT(VARCHAR(5), COALESCE(fVS.VisionSnellenCount, 0)) + ' / '
			+ CONVERT(VARCHAR(5), COALESCE(fVF.VisionFarnsworthCount, 0)) AS Vision_TKSF
		, COALESCE(fC.CertificationCount, 0)	AS Certs
		, COALESCE(fCV.CVisitCount 		, 0)	AS CVisit 		
		, COALESCE(fS.SpiroCount 		, 0)	AS Spiro 		
		, COALESCE(fQCS.QCSCount  , 0)			AS QCS_Inbound
		, C.[Company Name]						AS Company_Name
		, WOH.[Customer Name]					AS Customer_Name
		, COALESCE(NULLIF(WOH.[Service City], '') + ', ', '') + COALESCE(NULLIF(WOH.[Service State], '') + ' ', '') + COALESCE(NULLIF(WOH.[Service Post Code], ''), '') AS CSZ
		, I.Tech
		, I.Unit

FROM dbo.EXM_FDI_Import I
	LEFT OUTER JOIN
		(
			SELECT	ImportId
					, BatchId
			FROM
			(
				SELECT	ImportId
						, BatchId
				FROM dbo.EXM_FDI_Batches

				UNION 
				SELECT	ImportId
						, BatchId
				FROM dbo.EXM_FDI_Import
				WHERE BatchId <> 'MULTIPLE'
			) FDI_B
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = FDI_B.BatchId
		) A ON A.ImportId = I.ImportId

	INNER JOIN EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = I.WorkOrder COLLATE SQL_Latin1_General_CP1_CI_AS
	INNER JOIN EXAM_PROD.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]

	--==========================================================================
	-- FDI Hearing Table
	--==========================================================================
	LEFT OUTER JOIN
		(
			SELECT	importid
					, COUNT(*) AS HearingCount
			FROM dbo.EXM_FDI_Hearing
			GROUP BY importid
		) fH ON fH.importid = I.importid 																																																							   
	--==========================================================================
	-- FDI RespFit Table
	--==========================================================================
	LEFT OUTER JOIN
		(
			SELECT	importid
					, COUNT(*) AS RespFitCount
			FROM dbo.EXM_FDI_RespFit
			GROUP BY importid
		) fR ON fR.importid = I.importid 																																																							   
	--==========================================================================
	-- FDI Xray Table
	--==========================================================================
	LEFT OUTER JOIN
		(
			SELECT	importid
					, COUNT(*) AS XrayCount
			FROM dbo.EXM_FDI_Xray_WorksheetParticipant
			GROUP BY importid
		) fX ON fX.importid = I.importid 																																																							   
	--==========================================================================
	-- FDI Vision Tables
	--==========================================================================
	LEFT OUTER JOIN
		(
			SELECT	importid
					, COUNT(*) AS VisionTitmusCount
			FROM dbo.EXM_FDI_VisionTitmus
			GROUP BY importid
		) fVT ON fVT.importid = I.importid 	
	LEFT OUTER JOIN
		(
			SELECT	importid
					, COUNT(*) AS VisionKeyStoneCount
			FROM dbo.EXM_FDI_VisionKeyStone
			GROUP BY importid
		) fVK ON fVK.importid = I.importid 	
	--LEFT OUTER JOIN
	--	(
	--		SELECT	importid
	--				, COUNT(*) AS VisionSnellenCount
	--		FROM dbo.EXM_FDI_VisionSnellen
	--		GROUP BY importid
	--	) fVS ON fVS.importid = I.importid 	
	LEFT OUTER JOIN
		(
			SELECT	importid
					, COUNT(*) AS VisionFarnsworthCount
			FROM dbo.EXM_FDI_Farnsworth
			GROUP BY importid
		) fVF ON fVF.importid = I.importid 	
	--==========================================================================
	-- FDI Certifications Table
	--==========================================================================
	LEFT OUTER JOIN
		(
			SELECT	importid
					, COUNT(*) AS CertificationCount
			FROM dbo.EXM_FDI_Certification
			GROUP BY importid
		) fC ON fC.importid = I.importid 	
	--==========================================================================
	-- FDI CVISIT Table
	--==========================================================================
	LEFT OUTER JOIN
		(
			SELECT	importid
					, COUNT(*) AS CVisitCount
			FROM dbo.EXM_FDI_CVISIT
			GROUP BY importid
		) fCV ON fCV.importid =	I.importid 																																																						   
	--==========================================================================
	-- FDI Spiro Table
	--==========================================================================
	LEFT OUTER JOIN
		(
			SELECT	importid
					, COUNT(*) AS SpiroCount
			FROM dbo.EXM_FDI_Spiro
			GROUP BY importid
		) fS ON fS.importid = I.importid 
	--==========================================================================
	-- FDI QCS_INBOUND Table
	--==========================================================================
	LEFT OUTER JOIN
		(
			SELECT	importid
					, COUNT(*) as QCSCount
			FROM dbo.EXM_FDI_QCS_INBOUND
			GROUP BY importid
		) fQCS ON fQCS.importid = I.importid 
WHERE I.LastImportDate BETWEEN @PARM_START AND @PARM_STOP + CONVERT(DATETIME, '23:59:59.997')
	AND I.ImportType IN (@PARM_ImportType)
ORDER BY I.LastImportDate DESC
