--select sum(CT) as ct
--		, avg(CreateToKey_Elapse_Days) as CreateToKey_Elapse_Days
--		, avg(KeyToSentToAudioReview_Elapse_Days) as KeyToSentToAudioReview_Elapse_Days
--		, avg(SentToAudioReviewToStartAudioReview_Elapse_Days) as SentToAudioReviewToStartAudioReview_Elapse_Days
--		, avg(StartAudioReviewToCompleted_Elapse_Days) as StartAudioReviewToCompleted_Elapse_Days
--from
--(
select WO_No, BATCH_ID, CT
		, dbo.uf_EXM_ProcessingDaysElapsed(Batch_Date_Created, KeyedDate) as CreateToKey_Elapse_Days
		, dbo.uf_EXM_ProcessingDaysElapsed(KeyedDate, SentToAudioReview) as KeyToSentToAudioReview_Elapse_Days
		, dbo.uf_EXM_ProcessingDaysElapsed(SentToAudioReview, StartAudioReview) as SentToAudioReviewToStartAudioReview_Elapse_Days
		, dbo.uf_EXM_ProcessingDaysElapsed(StartAudioReview, Completed) as StartAudioReviewToCompleted_Elapse_Days
from
(
	select WO_No, BATCH_ID, COUNT(*) AS CT, Batch_Date_Created, KeyedDate, SentToAudioReview, StartAudioReview, Completed
	from
	(
		SELECT X.WO_No, X.BATCH_ID, ID.Employee_id
				, CONVERT(DATETIME, CONVERT(DATE, X.Batch_Date_Created)) AS Batch_Date_Created
				, CONVERT(DATETIME, CONVERT(DATE, ID.CreatedDate)) AS KeyedDate
				, CONVERT(DATETIME, CONVERT(DATE, A.EOH_CreatedDateTime)) AS SentToAudioReview
				, CONVERT(DATETIME, CONVERT(DATE, B.EOH_CreatedDateTime)) AS StartAudioReview
				, CONVERT(DATETIME, CONVERT(DATE, C.EOH_CreatedDateTime)) AS Completed
				, dbo.uf_EXM_ProcessingDaysElapsed(X.Batch_Date_Created, ID.createdDate) as DCP_Elapse_Days	
		FROM dbo.EXM_Hearing_Test_ID ID
			INNER JOIN
				(
					SELECT B.WO_No, h.BATCH_ID, H.EMPLOYEE_ID, H.TEST_DATE, H.TEST_TIME, B.Date_Created AS Batch_Date_Created
					FROM dbo.HEARING H
						INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
					WHERE B.WO_No IN (
					select WOH.No_ COLLATE Latin1_General_100_CI_AS
					from EXM_NAVISION.dbo.[Examinetics$Work Order Header] woh
						inner join EXM_NAVISION.dbo.Examinetics$Contact c on c.No_ = woh.[Customer No_]
					where c.[Company No_] = '110543'
						and woh.[Service Start Date] = '1/1/2022'
						and woh.[Service End Date] = '3/31/2022'
						and woh.service_type = 'DATASVCS'
						AND WOH.[Account Administrator] = 'JESSICA.BUTLER')
				) X ON X.EMPLOYEE_ID = ID.Employee_id
					AND X.TEST_DATE = ID.Record_Date
					AND X.TEST_TIME = ID.Record_Time
			LEFT OUTER JOIN
				(
					SELECT	DISTINCT E.Batch_ID
							, EOH.CreatedDateTime AS EOH_CreatedDateTime
							, BS.ID AS BaseStateID
							, BS.Name AS BaseStateName
					FROM DataPipe_PROD.dbo.EXMFLW_Entities E
						INNER JOIN DataPipe_PROD.dbo.EXMFLW_EntityStateHistory EOH
								INNER JOIN DataPipe_PROD.dbo.EXMFLW_FlowStates FS
										INNER JOIN DataPipe_PROD.dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID
									ON FS.ID = EOH.CurrentFlowStateID
							ON E.ID = EOH.EntityID
					WHERE E.EntityTypeID = 2
						AND BS.ID = 19
				) A ON A.Batch_ID = X.BATCH_ID
			LEFT OUTER JOIN
				(
					SELECT	DISTINCT E.Batch_ID
							, EOH.CreatedDateTime AS EOH_CreatedDateTime
							, BS.ID AS BaseStateID
							, BS.Name AS BaseStateName
					FROM DataPipe_PROD.dbo.EXMFLW_Entities E
						INNER JOIN DataPipe_PROD.dbo.EXMFLW_EntityStateHistory EOH
								INNER JOIN DataPipe_PROD.dbo.EXMFLW_FlowStates FS
										INNER JOIN DataPipe_PROD.dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID
									ON FS.ID = EOH.CurrentFlowStateID
							ON E.ID = EOH.EntityID
					WHERE E.EntityTypeID = 2
						AND BS.ID = 20
				) B ON B.Batch_ID = X.BATCH_ID
			LEFT OUTER JOIN
				(
					SELECT	DISTINCT E.Batch_ID
							, EOH.CreatedDateTime AS EOH_CreatedDateTime
							, BS.ID AS BaseStateID
							, BS.Name AS BaseStateName
					FROM DataPipe_PROD.dbo.EXMFLW_Entities E
						INNER JOIN DataPipe_PROD.dbo.EXMFLW_EntityStateHistory EOH
								INNER JOIN DataPipe_PROD.dbo.EXMFLW_FlowStates FS
										INNER JOIN DataPipe_PROD.dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID
									ON FS.ID = EOH.CurrentFlowStateID
							ON E.ID = EOH.EntityID
					WHERE E.EntityTypeID = 2
						AND BS.ID = 33
				) C ON C.Batch_ID = X.BATCH_ID
	) T
	GROUP BY WO_No, BATCH_ID, Batch_Date_Created, KeyedDate, SentToAudioReview, StartAudioReview, Completed
) T1
--where dbo.uf_EXM_ProcessingDaysElapsed(Batch_Date_Created, KeyedDate) < 3
--) t2