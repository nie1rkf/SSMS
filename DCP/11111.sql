
IF OBJECT_ID('tempdb..#TBL_SORTING') IS NOT NULL
    DROP TABLE #TBL_SORTING

CREATE TABLE #TBL_SORTING
(
	BS_ID	INT
	, GROUPBY	INT
	, SORT_ID	INT
	, BS_Name	VARCHAR(100)
)

INSERT INTO #TBL_SORTING
	SELECT	ID AS ID
			, 1 AS GROUPBY
			, ROW_NUMBER() OVER (ORDER BY ID DESC) AS SORT_ID
			, Name AS BS_Name
	FROM dbo.EXMFLW_BaseStates
	WHERE ID IN (2, 3, 75, 4, 36, 5, 6, 7, 8, 9, 10, 11, 12, 13, 38, 14, 39, 17, 41, 76, 64, 65, 16, 37)
	ORDER BY ID

INSERT INTO #TBL_SORTING
		(BS_ID, GROUPBY, SORT_ID, BS_Name)
	VALUES	  (33, 0, 11, 'Completed')
			, (28, 0, 12, 'Pending Mailing (Mailroom)')
			, (80, 0, 13, 'Mailing Started (Mailroom)')
			, (29, 0, 14, 'Mailing Date Entered (Mailroom)')
			, (30, 0, 15, 'Shipment Preparation Complete')
			, (31, 0, 16, 'Pending Shipment to Client')
			, (66, 0, 20, 'Pending QAQC Review')
			, (78, 0, 21, 'Review Started (QAQC)')
			, (69, 0, 22, 'Counts Reconcilled to Navision (QAQC)')
			, (68, 0, 23, 'Verification of Report Counts Completed (QAQC)')
			, (67, 0, 24, 'Preparation of Reports for Mailing Completed (QAQC)')
			, (18, 0, 25, 'Routed to DCP Mail Coordinator')
			, (73, 0, 26, 'Assigned for Reprocessing (QAQC)')
			, (24, 0, 30, 'Pending Initial Assignment (Clearance Review)')
			, (25, 0, 31, 'Initially Assigned (Clearance Review)')
			, (77, 0, 32, 'Review Started (Clearance Review)')
			, (26, 0, 33, 'Clearance Review Completed')
			, (40, 0, 34, 'Routed to Production Scheduler (Clearance Review)')
			, (27, 0, 35, 'Clearance Reports Generated')
			, (42, 0, 36, 'Routed to Batch Owner (Clearance Review)')
			, (19, 0, 40, 'Pending Initial Assignment (Audio Review)')
			, (20, 0, 41, 'Initially Assigned (Audio Review)')
			, (79, 0, 42, 'Review Started (Audio Review)')
			, (21, 0, 43, 'Audiology Review Completed')
			, (22, 0, 44, 'Mailing Date Entered (Audio Review)')
			, (23, 0, 45, 'Counts Reconcilled to Navision (Audio Review)')


				--SELECT	Batch_ID
				--		, PriorityName
				--		, UserRoleName
				--		, StateName
				--		, BaseStateID
				--		, StateName_Sort
				--		, GROUPBY
				--		, SORT_ID
				--		, CurrentStateDateTime
				--FROM 
				--(
					SELECT	E.Batch_ID
							, P.[Name] AS PriorityName
							, O.UserRoleName
							, BS.Name AS StateName
							, BS.ID AS BaseStateID
							, BS.State_Comparison_Weight AS StateName_Sort
							, SORT.GROUPBY
							, SORT.SORT_ID
							, S.CreatedDateTime AS CurrentStateDateTime
						FROM dbo.EXMFLW_Entities E
							INNER JOIN	
								(
									SELECT	A.EntityID
											, A.CurrentFlowStateID
											, A.CreatedDateTime
									FROM dbo.EXMFLW_EntityStateHistory A
										INNER JOIN
											(
												SELECT	EntityID
														, MAX(CreatedDateTime) AS MAX_CreatedDateTime
												FROM dbo.EXMFLW_EntityStateHistory
												GROUP BY EntityID
											) M ON M.EntityID = A.EntityID
												AND M.MAX_CreatedDateTime = A.CreatedDateTime
								) S ON S.EntityID = E.ID 
							INNER JOIN dbo.EXMFLW_EntityPriorities P ON E.[PriorityID] = P.ID
							INNER JOIN dbo.EXMFLW_FlowStates FS 
								INNER JOIN dbo.EXMFLW_BaseStates BS 
									INNER JOIN #TBL_SORTING SORT ON SORT.BS_ID = BS.ID
										ON BS.ID = FS.BaseStateID
									ON FS.ID = S.CurrentFlowStateID


							LEFT OUTER JOIN	
								(
									SELECT	A1.EntityID
											, UA.SAMAccountName AS UserRoleName
									FROM dbo.EXMFLW_EntityOwnershipHistory A1
										INNER JOIN dbo.EXMFLW_UserAccounts UA ON UA.ID = A1.OwnerUserAccountID
										INNER JOIN
											(
												SELECT	EntityID
														, MAX(OwnerDateTime) AS MAX_OwnerDateTime
												FROM dbo.EXMFLW_EntityOwnershipHistory
												GROUP BY EntityID
											) M1 ON M1.EntityID = A1.EntityID
												AND M1.MAX_OwnerDateTime = A1.OwnerDateTime

								) O ON O.EntityID = E.ID

						WHERE E.Table_Ref = 'BATCH'
							AND E.Batch_ID = '4481090'
					--) X
