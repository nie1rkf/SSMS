SELECT	CASE WHEN PMD.ID IS NULL THEN 'NEW' ELSE 'Exists' END						AS Status
		, UDT.ObservationBatteryID													AS PanelNumber
		, UDT.ObservationBatteryText												AS PanelName
		, COALESCE(PMD.[ParentBatteryID], '')										AS ParentBatteryID
		, COALESCE(PMD.[CorrectedBatteryID], '')									AS CorrectedBatteryID
		, COALESCE(CONVERT(VARCHAR(5), PMD.[SaveToDatapipe]), '0=No, 1=Yes')		AS SaveToDatapipe
		, COALESCE(CONVERT(VARCHAR(5), PMD.[OnOrderForm]), '0=No, Yes')			AS OnOrderForm
		, COALESCE(CONVERT(VARCHAR(5), PMD.[WriteIn]), '0=No, 1=Yes')				AS WriteIn
		, COALESCE(CONVERT(VARCHAR(5), PMD.[ExtraPanel]), '0=No, 1=Yes')			AS ExtraPanel
		, COALESCE(CONVERT(VARCHAR(5), PMD.[Error]), '0=No, 1=Yes')					AS Error
		, COALESCE(CONVERT(VARCHAR(5), PMD.[Hide]), '0=No, 1=Yes')					AS Hide
		, COALESCE(CONVERT(VARCHAR(5), PMD.[UseComments]), '0=No, 1=Yes')			AS UseComments
		, COALESCE(PMD.[PanelType], '"Blood","Blood|Urine","Commentary","Urine"')	AS PanelType
		, COALESCE(CONVERT(VARCHAR(15), PMD.[DataPipePanelID]),'' )					AS DataPipePanelID
		, COALESCE(PMD.[Note],'')													AS Note
		, COALESCE(PT.[KnownTests], UDT.KnownTests)									AS KnownTestCOUNT
		, COALESCE(PT.[MandatoryTestCOUNT], UDT.KnownTests)							AS MandatoryTestCOUNT
		, COALESCE(CONVERT(VARCHAR(15), PT.[SaveToDataPipeTests]), '')				AS SaveToDataPipeTests
		, COALESCE(CONVERT(VARCHAR(10), PMD.[Start], 121), '(if not "1900-01-01")')	AS Start
		, COALESCE(CONVERT(VARCHAR(10), PMD.[Stop], 121), '(if not "9999-12-31")')	AS Stop
FROM 
(
	SELECT	ObservationBatteryID
			, ObservationBatteryText
			, COUNT(*)	AS KnownTests
	FROM dbo.LabCorp_UnDocumentedTests
	GROUP BY ObservationBatteryID
			, ObservationBatteryText
) UDT 
	LEFT OUTER JOIN dbo.LabCorp_PanelMetaData PMD
		INNER JOIN
			(
				SELECT	PanelMetaDataID
						, COUNT(*)	AS KnownTests
						, SUM(CONVERT(INT, Mandatory))	AS MandatoryTestCOUNT 
						, SUM(CONVERT(INT, TMD.SaveToDatapipe)) AS SaveToDataPipeTests
						FROM dbo.Labcorp_Panel_Test PT1
							INNER JOIN dbo.LabCorp_TestMetaData TMD ON TMD.ID = PT1.TestMetaDataID
																	AND GETDATE() BETWEEN PT1.Start AND PT1.Stop 
																	AND GETDATE() BETWEEN TMD.Start AND TMD.Stop
				GROUP BY PanelMetaDataID
			) PT ON PT.PanelMetaDataID = PMD.ID
		ON PMD.BatteryID = UDT.ObservationBatteryID
		AND GETDATE() BETWEEN PMD.Start AND PMD.Stop 

DECLARE @PARM_PanelNo VARCHAR(20)
SET @PARM_PanelNo = '071563'


SELECT  CASE WHEN TMD.ID IS NULL THEN 'NEW' ELSE 'Exists' END AS Status 
                , UDT.ObservationBatteryID AS PanelNumber
                , UDT.ObservationBatteryText AS PanelName
                , UDT.ObservationID AS TestNumber
                , UDT.ObservationText AS TestName
                , COALESCE(CONVERT(VARCHAR(20), TMD.[SaveToDatapipe]), '0=No, 1 = Yes') AS SaveToDatapipe
                , COALESCE(CONVERT(VARCHAR(20), TMD.[Hide]), '0=No, 1 = Yes' ) AS Hide
                , COALESCE(TMD.[DatapipeSampleType], '"BloodSample" or "UrineSample"') AS DatapipeSampleType
                , COALESCE(TMD.[DataPipeTestID], '') AS DataPipeTestID
                , COALESCE(TMD.[Note], '') AS Note
                , COALESCE(CONVERT(VARCHAR(20), TMD.[Translation]), '0=No, 1 = Yes' ) AS Translation
                        --, pt.Precedence  as Precedence
                , COALESCE(CONVERT(VARCHAR(10), TMD.[Start], 121), '(if not "1900-01-01")') AS Start
                , COALESCE(CONVERT(VARCHAR(10), TMD.[Stop] , 121), '(if not "9999-12-31")') AS Stop
                , COALESCE((SELECT DISTINCT '[(' + PMD.BatteryText+ ':'  + PMD.BatteryID + ' (Precedence:' + CONVERT(VARCHAR(15), PT.Precedence) + ')]'  AS "data()" 
                                        FROM dbo.LabCorp_PanelMetaData PMD 
                                                INNER JOIN dbo.Labcorp_Panel_Test PT ON PT.PanelMetaDataID = PMD.ID
																					AND GETDATE() BETWEEN PT.Start AND PT.Stop 
                                                INNER JOIN dbo.LabCorp_TestMetaData TMD2 ON TMD2.ID = PT.TestMetaDataID 
																					AND GETDATE() BETWEEN TMD2.Start AND TMD2.Stop 
                                        WHERE TMD2.ObservationID = TMD.ObservationID 
                                            AND PMD.Error = 0 
                                            AND GETDATE() BETWEEN PMD.Start AND PMD.Stop 
                                        ORDER BY 1
                                        FOR XML PATH('')), '') AS OtherPanels
FROM dbo.LabCorp_UnDocumentedTests UDT
        LEFT OUTER JOIN dbo.LabCorp_TestMetaData TMD ON TMD.ObservationID = UDT.ObservationID 
                                                      AND GETDATE() BETWEEN TMD.Start AND TMD.Stop 
            
WHERE UDT.ObservationBatteryID = @PARM_PanelNo
ORDER BY UDT.ObservationBatteryText      
        , CASE WHEN TMD.ID IS NOT NULL THEN 1 ELSE 2 END
        , UDT.ObservationText



