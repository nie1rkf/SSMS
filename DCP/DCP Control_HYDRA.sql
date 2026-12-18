DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_OWNER		INT

SET @PARM_START	= '6/8/2014'
SET @PARM_STOP	= '6/14/2014'
SET @PARM_OWNER	= 4
--SET @PARM_OWNER	= 9999

DECLARE @TBL_EXMFLW TABLE
(
	EntityID				INT
	, TABLE_REF				VARCHAR(128)
	, BATCH_ID				VARCHAR(20)
	, UA_ID					INT
	, UA_NAME				VARCHAR(250)
	, LNF_NAME				VARCHAR(250)
	, STARTDTE				DATETIME
	, ENDDATE				DATETIME
)

INSERT INTO @TBL_EXMFLW
	SELECT	EntityID
			, TABLE_REF
			, BATCH_ID
			, UA_ID
			, UA_NAME
			, LNF_NAME
			, STARTDTE
			, ENDDATE
	FROM
	(
		SELECT	DISTINCT 
				E.ID								AS EntityID
				, ET.Table_Ref						AS TABLE_REF
				, E.Batch_ID						AS BATCH_ID
				, EOH.OwnerUserAccountID			AS UA_ID
				, UA.DisplayName					AS UA_NAME
				, UA.LastName + ', ' + UA.FirstName	AS LNF_NAME
				, UA.Type							AS UA_TYPE
				, UA.ProcessingSegmentID			AS UA_ProcessingSegmentID
				, CONVERT(DATETIME, CONVERT(VARCHAR(10), EOH.StartDate, 101))	AS STARTDTE
				, CONVERT(DATETIME, CONVERT(VARCHAR(10), EOH.EndDate, 101))		AS ENDDATE
		FROM dbo.EXMFLW_Entities E
			INNER JOIN dbo.EXMFLW_EntityStateHistory ESH ON ESH.EntityID = E.ID
			INNER JOIN dbo.EXMFLW_EntityTypes ET ON ET.ID = E.EntityTypeID
			LEFT OUTER JOIN 
				(
					SELECT	EntityID
							, OwnerUserAccountID
							, CreatedDateTime AS StartDate
							, LEAD(DATEADD(s, -1, CreatedDateTime)) OVER (PARTITION BY EntityID ORDER BY CreatedDateTime) AS EndDate
					FROM dbo.EXMFLW_EntityOwnershipHistory
				) EOH ON EOH.EntityID = E.ID
					AND (ESH.CreatedDateTime BETWEEN StartDate AND EndDate 
						OR (ESH.CreatedDateTime >= StartDate AND EndDate IS NULL))
			LEFT OUTER JOIN dbo.EXMFLW_UserAccounts UA ON UA.ID = EOH.OwnerUserAccountID
	) T
	WHERE ((T.STARTDTE >= @PARM_START AND T.ENDDATE <= @PARM_STOP)
		OR (T.STARTDTE >= @PARM_START AND T.ENDDATE IS NULL))
		AND (T.UA_ID IN (@PARM_OWNER) OR  9999 IN (@PARM_OWNER))
		AND T.UA_TYPE = 1
		AND T.UA_ProcessingSegmentID = 1

-- SELECT * FROM @TBL_EXMFLW

SELECT	BATCH_ID
		, CASE WHEN COALESCE(SUM(K_HEARING), 0) + COALESCE(SUM(I_HEARING), 0) > 0 THEN 'ADP' ELSE 'MMP' END AS BATCH_TYPE
		, UA_ID
		, UA_NAME
		, LNF_NAME
		, DTE
		, SUM(MMP_Total_Participants)		AS MMP_Total_Participants
		, SUM(Hearing_Total_Participants)	AS Hearing_Total_Participants
		, SUM(K_BLOOD			) AS K_BLOOD
		, SUM(K_CVISIT			) AS K_CVISIT
		, SUM(K_ECG				) AS K_ECG		
		, SUM(K_HEARING			) AS K_HEARING
		, SUM(K_ILOX			) AS K_ILOX	
		, SUM(K_QUESTIONNAIRE	) AS K_QUESTIONNAIRE
		, SUM(K_RESPFIT			) AS K_RESPFIT	
		, SUM(K_SPIRO			) AS K_SPIRO
		, SUM(K_URINE			) AS K_URINE
		, SUM(K_VISION			) AS K_VISION
		, SUM(K_XRAY			) AS K_XRAY		
		, SUM(K_CLEARANCE		) AS K_CLEARANCE
		, SUM(I_BLOOD			) AS I_BLOOD
		, SUM(I_CVISIT			) AS I_CVISIT
		, SUM(I_ECG				) AS I_ECG		
		, SUM(I_HEARING			) AS I_HEARING
		, SUM(I_ILOX			) AS I_ILOX	
		, SUM(I_QUESTIONNAIRE	) AS I_QUESTIONNAIRE
		, SUM(I_RESPFIT			) AS I_RESPFIT	
		, SUM(I_SPIRO			) AS I_SPIRO
		, SUM(I_URINE			) AS I_URINE
		, SUM(I_VISION			) AS I_VISION
		, SUM(I_XRAY			) AS I_XRAY		
		, SUM(I_CLEARANCE		) AS I_CLEARANCE
FROM
(
	SELECT	F.TABLE_REF	
			, F.BATCH_ID
			, F.UA_ID
			, F.UA_NAME
			, F.LNF_NAME
			, CONVERT(DATETIME, CONVERT(VARCHAR(10), STARTDTE, 101)) AS DTE
			, CASE WHEN F.Table_Ref = 'BATCH'			THEN COALESCE(B.MMP_Total_Participants, 0)		END AS MMP_Total_Participants
			, CASE WHEN F.Table_Ref = 'BATCH'			THEN COALESCE(B.Hearing_Total_Participants, 0)	END AS Hearing_Total_Participants
			, CASE WHEN F.Table_Ref = 'BLOODSAMPLE'		THEN B.Blood_Sample_Tests_Keyed			END AS K_BLOOD
			, CASE WHEN F.Table_Ref = 'CVISIT'			THEN B.Clinic_Visit_Tests_Keyed			END AS K_CVISIT
			, CASE WHEN F.Table_Ref = 'ECG'				THEN B.ECG_Tests_Keyed					END AS K_ECG		
			, CASE WHEN F.Table_Ref = 'HEARING'			THEN B.Hearing_Tests_Keyed				END AS K_HEARING
			, CASE WHEN F.Table_Ref = 'ILOX'			THEN B.ILOX_Tests_Keyed					END AS K_ILOX	
			, CASE WHEN F.Table_Ref = 'QUESTIONNAIRE'	THEN B.Questionnaire_Tests_Keyed		END AS K_QUESTIONNAIRE
			, CASE WHEN F.Table_Ref = 'RESPFIT'			THEN B.RespFit_Tests_Keyed				END AS K_RESPFIT	
			, CASE WHEN F.Table_Ref = 'SPIROMETRY'		THEN B.Spirometry_Tests_Keyed			END AS K_SPIRO
			, CASE WHEN F.Table_Ref = 'URINESAMPLE'		THEN B.Urine_Sample_Tests_Keyed			END AS K_URINE
			, CASE WHEN F.Table_Ref = 'VISION'			THEN B.Vision_Tests_Keyed				END AS K_VISION
			, CASE WHEN F.Table_Ref = 'XRAY'			THEN B.XRay_Tests_Keyed					END AS K_XRAY		
			, CASE WHEN F.Table_Ref = 'EXM_CLEARANCE'	THEN B.Resp_Clearance_Tests_Keyed
															+ B.Other_Clearance_Tests_Keyed		END AS K_CLEARANCE
			, CASE WHEN F.Table_Ref = 'BLOODSAMPLE'		THEN B.Blood_Sample_Tests_Imported		END AS I_BLOOD
			, CASE WHEN F.Table_Ref = 'CVISIT'			THEN B.Clinic_Visit_Tests_Imported		END AS I_CVISIT
			, CASE WHEN F.Table_Ref = 'ECG'				THEN B.ECG_Tests_Imported				END AS I_ECG		
			, CASE WHEN F.Table_Ref = 'HEARING'			THEN B.Hearing_Tests_Imported			END AS I_HEARING
			, CASE WHEN F.Table_Ref = 'ILOX'			THEN B.ILOX_Tests_Imported				END AS I_ILOX	
			, CASE WHEN F.Table_Ref = 'QUESTIONNAIRE'	THEN B.Questionnaire_Tests_Imported		END AS I_QUESTIONNAIRE
			, CASE WHEN F.Table_Ref = 'RESPFIT'			THEN B.RespFit_Tests_Imported			END AS I_RESPFIT	
			, CASE WHEN F.Table_Ref = 'SPIROMETRY'		THEN B.Spirometry_Tests_Imported		END AS I_SPIRO
			, CASE WHEN F.Table_Ref = 'URINESAMPLE'		THEN B.Urine_Sample_Tests_Imported		END AS I_URINE
			, CASE WHEN F.Table_Ref = 'VISION'			THEN B.Vision_Tests_Imported			END AS I_VISION
			, CASE WHEN F.Table_Ref = 'XRAY'			THEN B.XRay_Tests_Imported				END AS I_XRAY		
			, CASE WHEN F.Table_Ref = 'EXM_CLEARANCE'	THEN B.Resp_Clearance_Tests_Imported 
															+ B.Other_Clearance_Tests_Imported	END AS I_CLEARANCE
	FROM @TBL_EXMFLW F
		INNER JOIN dbo.BATCH B ON B.BATCH_ID = F.BATCH_ID
) T
GROUP BY BATCH_ID
		, UA_ID
		, UA_NAME
		, LNF_NAME
		, DTE

