DECLARE @PARM_START	 DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START = '4/1/2017'
SET @PARM_STOP = '4/30/2017'
--select	Date_Received_DCP
--		, sum(case when coalesce(Questionnaire_Tests_Keyed, 0) = coalesce(Questionnaire_Tests_Imported, 0) then 1 else 0 end) as Key_Imported
--		, sum(case when coalesce(Questionnaire_Tests_Keyed, 0) > 0 and coalesce(Questionnaire_Tests_Imported, 0) = 0 then 1 else 0 end) as Keyed_Only
--		, sum(case when coalesce(Questionnaire_Tests_Keyed, 0) = 0 and coalesce(Questionnaire_Tests_Imported, 0) > 0 then 1 else 0 end) as Imported_Only
--from
--(


--update dbo.BATCH
--set Questionnaire_Tests_Keyed = NULL
--	, Questionnaire_Name_Keyer = NULL
--	, Questionnaire_Date_Keyed = NULL
--where BATCH_ID in (
--select distinct BATCH_ID
SELECT distinct Name_Owner
		, WO_No
		, BATCH_ID
		, Source_Type
		, Source_Detail
		, Company_No
		, Date_Received_DCP
		, Hearing_Tests_Keyed
		, Hearing_Tests_Imported
		, Questionnaire_Name_Keyer
		, Questionnaire_Date_Keyed
		, Questionnaire_Tests_Keyed
		, Questionnaire_Tests_Imported
--select *
FROM
(
	SELECT	Name_Owner
			, WO_No
			, B.BATCH_ID
			, Source_Type
			, Source_Detail
			, Company_No
			--, Start
			--, Stop
			, Date_Received_DCP
			--, Blood_Sample_Tests_Keyed
			--, Blood_Sample_Tests_Imported
			--, Clinic_Visit_Tests_Keyed
			--, Clinic_Visit_Tests_Imported
			--, ECG_Tests_Keyed, ECG_Date_Keyed
			--, ECG_Tests_Imported
			, Hearing_Tests_Keyed
			, Hearing_Tests_Imported
			--, ILOX_Tests_Keyed
			--, ILOX_Tests_Imported
			, Questionnaire_Name_Keyer
			, Questionnaire_Date_Keyed
			, Questionnaire_Tests_Keyed
			, Questionnaire_Tests_Imported
			--, RespFit_Tests_Keyed
			--, RespFit_Tests_Imported
			--, Spirometry_Tests_Keyed
			--, Spirometry_Tests_Imported
			--, Urine_Sample_Tests_Keyed
			--, Urine_Sample_Tests_Imported
			--, Vision_Tests_Keyed
			--, Vision_Tests_Imported
			--, XRay_Tests_Keyed
			--, XRay_Tests_Imported
			--, Resp_Clearance_Tests_Keyed
			--, Resp_Clearance_Tests_Imported
			--, Other_Clearance_Tests_Keyed
			--, Other_Clearance_Tests_Imported
			, E.ID AS EntityID
			, A.CreatedDateTime
	FROM dbo.BATCH B
		INNER JOIN dbo.EXMFLW_Entities E ON E.BATCH_ID = B.Batch_ID
									AND E.EntityTypeID <> 1
		INNER JOIN 
			(
				SELECT	ESH.EntityID
						, MIN(ESH.CreatedDateTime) AS CreatedDateTime
						, FS.BaseStateID
						, BS.Name AS BaseStateName
				FROM dbo.EXMFLW_EntityStateHistory ESH 
					INNER JOIN dbo.EXMFLW_FlowStates FS ON FS.ID = ESH.CurrentFlowStateID
														AND FS.BaseStateID = 75
														AND FS.Deleted = 0
					INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID
														AND BS.Deleted = 0
				GROUP BY ESH.EntityID
						, FS.BaseStateID
						, BS.Name
			) A ON A.EntityID = E.ID
) A

	INNER JOIN
		(
			SELECT	EOH.EntityID
					, EOH.OwnerUserAccountID
					, EOH.OwnerDateTime AS EOH_StartDate
					, COALESCE(LEAD(EOH.OwnerDateTime) OVER (PARTITION BY EOH.EntityID ORDER BY EOH.OwnerDateTime), '1/1/2100') AS EOH_EndDate
					, UA.DisplayName
			FROM dbo.EXMFLW_EntityOwnershipHistory EOH
				INNER JOIN dbo.EXMFLW_UserAccounts UA ON UA.ID = EOH.OwnerUserAccountID
													--AND UA.Type = 1
													AND UA.Deleted = 0
			WHERE CONVERT(DATETIME, CONVERT(DATE, EOH.OwnerDateTime)) BETWEEN @PARM_START AND @PARM_STOP

		) H ON H.EntityID = A.EntityID
			AND A.CreatedDateTime BETWEEN H.EOH_StartDate AND H.EOH_EndDate
WHERE Questionnaire_Name_Keyer = 'fbohannon'
and BATCH_ID = '4452800'
--and Questionnaire_Tests_Imported is not null
--)
--and coalesce(Questionnaire_Tests_Keyed, 0) + coalesce(Questionnaire_Tests_Imported, 0) > 0
--and BATCH_ID = '4449894'
--) t
--group by Date_Received_DCP
--ORDER BY Date_Received_DCP


