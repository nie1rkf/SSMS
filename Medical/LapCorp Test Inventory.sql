USE Imports

SELECT	PNL.[ID]
		, PNL.BatteryID				AS PanelNumber
		, PNL.BatteryText			AS PanelName
		, PNLi.[ParentBatteryID]	AS ParentBatteryID 
		, PNLi.[CorrectedBatteryID]
		, PNLi.[SaveToDatapipe]
		, PNLi.[OnOrderForm]
		, PNLi.[WriteIn]
		, PNLi.[ExtraPanel]
		, PNLi.[Error]
		, PNLi.[Hide]
		, PNLi.[UseComments]
		, PNLi.[PanelType]
		, PNLi.[DataPipePanelID]
		, PNLi.[Note]
		, PNLi.[KnownTestCount]
		, PNLi.[MandatoryTestCount]
		, PNLi.[SaveToDataPipeTests]
		, PNLi.[Start]
		, PNLi.[Stop]
		, CNT.RC AS Received
		, CNT.LastRec
		, CNT.ObservationBatteryID
FROM dbo.LabCorp_PanelMetaData PNL
	LEFT OUTER JOIN dbo.LabCorp_PanelInfo PNLI ON PNLI.PanelNumber = PNL.BatteryID
	FULL OUTER JOIN 
		(
			SELECT	ObservationBatteryID
					, MAX(CONVERT(DATE, SpecimenCollectedDate)) AS LastRec  
					, COUNT(*) AS RC
			FROM LabCorp_Observations2 
			WHERE CurrentRec = 'Y' 
			GROUP BY ObservationBatteryID
		) CNT ON CNT.ObservationBatteryID = PNL.BatteryID
ORDER BY SaveToDatapipe desc
		, PanelName


select * From LabCorp_TestInfo WHERE CHARINDEX('BENZENE', TestName) > 0  --TestNumber = '790400'
--select * from LabCorp_UnDocumentedTests