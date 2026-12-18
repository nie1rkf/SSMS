--USE [DataPipe_PROD]
--GO

--/****** Object:  UserDefinedFunction [dbo].[uf_EXMFLW_SystemOverviewCurrentAssignments]    Script Date: 7/12/2016 7:45:33 AM ******/
--SET ANSI_NULLS ON
--GO

--SET QUOTED_IDENTIFIER ON
--GO





/*===============================================================================================================================================================
MODULE INFORMATION
============================|====================================================================================================================================
	Object Name:            uf_EXMFLW_SystemOverviewCurrentAssignments
	Developer:              Eric D. Deyo
	Initiation Date:        11/26/2014
	Completion Date:        Pending
	Functional Overview:    Returns a list of workflow entities and the status of those entities
============================|====================================================================================================================================
MODIFICATION HISTORY
============================|====================================================================================================================================
	Modification Date:		6/30/2015 12:45 pm
	Developer Name:			Eric D. Deyo
	Ticket #:				WHD #53310	
	Problem/Reason:			Audiology requested that a column be added to various grids in the Hydra application to show whether an entity had any associated comments.
	Observation(s):			N/A 
	Change(s) made:			1.	Added a Subquery as a joined resource in the lower query to provide the counts (if any) of comments on a per-entity basis
							2.	Added a CASE statement to the inner query field list to return either the number of comments or 0
							3.	Added count of comments to the outer query
============================|====================================================================================================================================
	Modification Date:		4/2/2015 10:20 am
	Developer Name:			Eric D. Deyo
	Problem/Reason:			Performance of code is taking a hit with the Regulatory Agency functionality
	Observation(s):			N/A 
	Change(s) made:			1.	Commented out the Call to uf_EXMFLW_EntityRegulatoryAgencyString() until further performance analysis can occur.
============================|====================================================================================================================================
	Modification Date:		3/31/2015 12:21 am
	Developer Name:			Eric D. Deyo
	Problem/Reason:			Users requested thatregulatory agency be added to the data presented
	Observation(s):			N/A 
	Change(s) made:			1.	Added call to scalar function dbo.uf_EXMFLW_EntityRegulatoryAgencyString() to the returned column list under alias of 
								RegulatoryAgencies
============================|====================================================================================================================================
	Modification Date:		3/31/2015 9:16 am
	Developer Name:			Eric D. Deyo
	Problem/Reason:			Refactoring of code (recommended by DBA) to improve performance
	Observation(s):			N/A 
	Change(s) made:			1.	Added Left Join with EXMFLW_UserAccounts
							2.	Changed code that runs correlated subqueries to obtain DisplayName and TYpe from EXMFLW_UserAccounts to make use of joined 
								table instead. 
============================|====================================================================================================================================
	Modification Date:		3/2/2015 2:51pm
	Developer Name:			Eric D. Deyo
	Problem/Reason:			Cindy Bloyer had expressed frustration with the scope of entities displayed for members of the audio review teram when using the Manager 
							Overview UI.  She expressed a preference that when selecting a specific person in the UI, that only entities explicitly owned by that 
							person would be displayed.  The intent of this UI was to provide managers and higher level users the same listing of work that the 
							selected individual sees, which includes entities that they would see because of role/team membership.
	Observation(s):			N/A 
	Change(s) made:			1.	Added a new parameter @bitPi_SuppressRoleOwnedEntities to provide the election of whether to filter role-associated entities.
							2.	Added condition to WHERE clause's check for role-associated entities to make use of new parameter.
============================|====================================================================================================================================
	Modification Date:		12/16/2014 11:14 pm
	Developer Name:			Eric D. Deyo
	Problem/Reason:			DCP Management team has asked that a column be added to the Manager's Overview UI to show the name of the processing segment that 
							the entity is currently sits.
	Observation(s):			N/A 
	Change(s) made:			1.	Added column to show the name of the processing segment that the entity is currently in.
============================|====================================================================================================================================
	Modification Date:		12/4/2014 11:43 pm
	Developer Name:			Eric D. Deyo
	Problem/Reason:			Spawned new table function based upon logic in uf_EXMFLW_CurrentAssignments()
	Observation(s):			N/A 
	Change(s) made:			1.	Created new table function
============================|====================================================================================================================================
	Modification Date:		11/26/2014 2:17 pm
	Developer Name:			Eric D. Deyo
	Problem/Reason:			Audiology Review Team has requested that the soruce type of the batch be added to the Current Assignment grid
	Observation(s):			N/A 
	Change(s) made:			1.	Added Batch.Source_TYpe to the nested inner query
							2.	Added Source_Type to the ultimate SELECT query under column alias "BatchSourceType"
============================|====================================================================================================================================
	Modification Date:		11/24/2014 2:55 pm
	Developer Name:			Eric D. Deyo
	Problem/Reason:			Audiology Review Team has requested that the soruce type of the batch be added to the Current Assignment grid
	Observation(s):			N/A 
	Change(s) made:			1.	Added Batch.Source_TYpe to the nested inner query
							2.	Added Source_Type to the ultimate SELECT query under column alias "BatchSourceType"
============================|====================================================================================================================================
	Modification Date:		8/11/2014 2:57 pm
	Developer Name:			Eric D. Deyo
	Problem/Reason:			User are unable to see existance of Cancelled and Completed entities and it is causing confusion.
	Observation(s):			N/A 
	Change(s) made:			1.	Changed the WHERE clause condition that examines the parameter @bitPi_SuppressTerminalEntities so that the System Overview and 
								Manager Overview can show completed/cancelled entities when selected in UI.
============================|====================================================================================================================================
	Modification Date:		8/10/2014 7:13 pm
	Developer Name:			Eric D. Deyo
	Problem/Reason:			Enhancement request - L. McCale asked if the start and end dates of the batch can be added to the grid
	Observation(s):			N/A 
	Change(s) made:			1.	Added references to [Start] and [Stop] columns from Batch table to inner query, aliased as BatchStartDAte and BatchEndDate respectively
							2.	Added references to aliased BatchStartDAte and BatchEndDate columns to outer query
============================|====================================================================================================================================
	Modification Date:		6/26/2014 2:40 pm
	Developer Name:			Eric D. Deyo
	Problem/Reason:			Manual transitioning of entities should only be done when the entity is explicitly owned by a user, not when owned by a role or group.
	Observation(s):			While the UI will be primarily responsible for enforcing this, it will need to know what type of user owns a specific entity 
	Change(s) made:			1.	Added code to the lower level query to include the type of the owner of an entity.
							2.	Included the new column in the top-level query results.
============================|====================================================================================================================================
	Modification Date:		6/26/2014 2:30 pm
	Developer Name:			Eric D. Deyo
	Problem/Reason:			Enhancement
	Observation(s):			Users must be able to see entities that are assigned to roles/groups they are members of, as well as entities explicitly assigned 
							to them
	Change(s) made:			1.	Added condition to WHERE clause to include entities where the ownerID of an entity is a role that the user is a member of
============================|====================================================================================================================================
	Modification Date:		5/23/2014 9:25 am
	Developer Name:			Eric D. Deyo
	Problem/Reason:			Enhancement
	Observation(s):			Changing identification of states that terminate (end) flow processing
	Change(s) made:			1.	Changed WHERE clause condition that examined flow states abbreviation to checking TerminalFLowState value
============================|====================================================================================================================================
	Modification Date:		5/22/2014 3:15 pm
	Developer Name:			Eric D. Deyo
	Problem/Reason:			Users would like entities that have reached a terminal state to not be displayed
	Observation(s):			None
	Change(s) made:			1.	Added JOIN between EXMFLW_FLowStates and EXMFLW_BaseStates to make the Base State abbreviation available for WHERE clause
							2.	Added WHERE clause to filter out entities where the state is considered a terminal state
============================|====================================================================================================================================
	Modification Date:		5/20/2014 2:00 pm
	Developer Name:			Eric D. Deyo
	Problem/Reason:			Enhancement
	Observation(s):			As the scope of the results returned can needs to be scoped by the processing segment od the person requesting the results,
							modified the code to accept a alue seclaring the processing scope to use.
	Change(s) made:			1.	Added a parameter of @intPi_ProcessingSegmentID to receive the processing segment the results should reflect
							2.	Added a LEFT JOIN to EXMFLW_FlowStates table to allow the filtering based upon the processing segment defining the scope
============================|====================================================================================================================================
	Modification Date:		5/19/2014 11:46 pm
	Developer Name:			Eric D. Deyo
	Problem/Reason:			Users requested that date and time of the current state of each entity be displayed
	Observation(s):			N/A
	Change(s) made:			1.	Modified inner and top most SELECT queries to include the CreatedDateTime from EXMFLW_EntityStateHistory table for each entity.
============================|====================================================================================================================================
	Modification Date:		5/14/2014 9:54 pm
	Developer Name:			Eric D. Deyo
	Problem/Reason:			Users reporting duplication of entries in the Personal Work Queue
	Observation(s):			The structure of the EXMFLW_EntityTimelinessGoals table does not account for the processing segment that a person is working within
	Change(s) made:			1.	Added a condition of Delted = 0 to the join between Entities and EntityTimelinessGoals to eliminate deleted timeliness goal 
								records from causing a cartesian product.
============================|====================================================================================================================================
	Modification Date:		5/10/2014 9:54 pm
	Developer Name:			Eric D. Deyo
	Problem/Reason:			Total tests count for batch entities were not correct
	Observation(s):			Appears that Clinic Visit, Respirator Fit and Clearances are not included in totals
	Change(s) made:			1.	Added WHEN case to include total # of clearances
							2.	Changed the literal for respirator fit from "RESPIRATOR FIT" to "RESPFIT"
							3.	Changed the literal for clinic visit from "CLINICVISIT" to "CVISIT"
============================|====================================================================================================================================
	Modification Date:		5/10/2014 4:38 pm
	Developer Name:			Eric D. Deyo
	Problem/Reason:			No rows being returned for clients without explicit entries in EXM_EntityTimelinessGoals table
	Observation(s):			None
	Change(s) made:			1.	Changed join between EXMFLW_Entities and EXM_EntityTimelinessGoals from INNER JOIN to LEFT JOIN
							2.	Encapsulated columns from EXM_EntityTimelinessGoals inside call to COALESCE() function to provide default values if the join
								returns NULL values for EXM_EntityTimelinessGoals columns.
============================|====================================================================================================================================
	Modification Date:		4/15/2014 1:22 pm
	Developer Name:			Eric D. Deyo
	Problem/Reason:			Linda McCale requested that the Batch ID column be moved left to appear next to the Event ID column
	Observation(s):			None
	Change(s) made:			1.	Reordered columns as requested
============================|====================================================================================================================================
	Modification Date:		4/2/2014 4:00 pm
	Developer Name:			Eric D. Deyo
	Problem/Reason:			Enhancement - users requested the addition of an explicity Priority 
							property for workflow entities
	Observation(s):			None
	Change(s) made:			1.	Added two columns (Priority and PriorityName)
============================|====================================================================================================================================
	Technical debt items:	
============================|====================================================================================================================================
	Date of entry:			3/23/2014
	Developer:				Eric D. Deyo
	Nature of entry:		Need to add code to determine the 'ToDate' date for scalar function uf_EXM_ProcessingDaysElapsed, replace the SetDate()
	Status:					Open
	Date Closed/Name		-
============================|==================================================================================================================================*/

/*
CREATE FUNCTION [dbo].[uf_EXMFLW_SystemOverviewCurrentAssignments](
	@vchPi_EventID						VarChar(20),
	@vchPi_BatchID						VarChar(20),
	@vchPi_ClientID						VarChar(20),
	@vchPi_EntityType					VarChar(100),
	@vchPi_UserID						Varchar(20),
	@dtmPi_FromDate						DateTime,
	@dtmPi_ToDate						DateTime,
	@intPi_ProcessingSegmentID			Int,
	@bitPi_SuppressTerminalEntities		Bit,
	@bitPi_SuppressRoleOwnedEntities	Bit)
RETURNS TABLE 
AS
RETURN 
(	
*/
DECLARE	@vchPi_EventID						VarChar(20)
DECLARE	@vchPi_BatchID						VarChar(20)
DECLARE	@vchPi_ClientID						VarChar(20)
DECLARE	@vchPi_EntityType					VarChar(100)
DECLARE	@vchPi_UserID						Varchar(20)
DECLARE	@dtmPi_FromDate						DateTime
DECLARE	@dtmPi_ToDate						DateTime
DECLARE	@intPi_ProcessingSegmentID			Int
DECLARE	@bitPi_SuppressTerminalEntities		Bit
DECLARE	@bitPi_SuppressRoleOwnedEntities	Bit

--SET	@vchPi_UserID = 18
SET @dtmPi_FromDate	= '20160501'
SET @dtmPi_ToDate	= '20160701'
SET @bitPi_SuppressTerminalEntities = 0
SET @vchPi_EventID = '308345'

	SELECT	EventID
			, Batch_ID
			, BatchStartDate
			, BatchEndDate
			, ClientID
			, ClientName
			, [PriorityID]
			, PriorityName
			, TestType
			, TestCount
			, EntityID
			, BaseWorkflowID
			, OwnerUserAccountID
			, UserRoleName
			, OwnerType
			, StateName
			, CurrentStateDateTime
			, EntityCreatedDateTime
			, COALESCE(ElapsedNumber, 0) AS ElapsedNumber
			, ElapsedText
			, CurrentFlowStateID
			, EntityTypeID
			, COALESCE(GoalNumber, 0) AS GoalNumber
			, GoalText
			, (GoalNumber - ElapsedNumber) AS RemainingNumber
			, BatchSourceType
			, ProcessingSegmentName
			, Comment_Flag
			--dbo.uf_EXMFLW_EntityRegulatoryAgencyString(Batch_ID, TestType, Null, Null) AS RegulatoryAgencies
		FROM 
		(
			SELECT	COALESCE(B.WO_No, 'B' + E.Batch_ID) AS EventID
					, B.Company_No AS ClientID
					, O2.ORG_NAME AS ClientName
					, E.[PriorityID]
					, CONVERT(VARCHAR(20), P.PrecedenceOrder) + ' - ' + P.[Name] AS PriorityName
					, E.Table_Ref AS TestType
					, CASE WHEN E.Table_Ref = 'BATCH' THEN COALESCE(B.Blood_Sample_Tests_Expected, 0) + COALESCE(B.Clinic_Visit_Tests_Expected, 0) 
							+ COALESCE(B.ECG_Tests_Expected, 0) + COALESCE(B.Hearing_Tests_Expected, 0) + COALESCE(B.ILOX_Tests_Expected, 0)
							+ COALESCE(B.Questionnaire_Tests_Expected, 0) + COALESCE(B.RespFit_Tests_Expected, 0) + COALESCE(B.Spirometry_Tests_Expected, 0)
							+ COALESCE(B.Urine_Sample_Tests_Expected, 0) + COALESCE(B.Vision_Tests_Expected, 0) + COALESCE(B.XRay_Tests_Expected, 0)
							+ COALESCE(B.Resp_Clearance_Tests_Expected, 0) + COALESCE(B.Other_Clearance_Tests_Expected, 0)
						WHEN E.Table_Ref = 'BLOODSAMPLE'	THEN COALESCE(B.Blood_Sample_Tests_Expected, 0)
						WHEN E.Table_Ref = 'CVISIT'			THEN COALESCE(B.Clinic_Visit_Tests_Expected, 0)
						WHEN E.Table_Ref = 'ECG'			THEN COALESCE(B.ECG_Tests_Expected, 0)
						WHEN E.Table_Ref = 'HEARING'		THEN COALESCE(B.Hearing_Tests_Expected, 0)
						WHEN E.Table_Ref = 'ILOX'			THEN COALESCE(B.ILOX_Tests_Expected, 0)
						WHEN E.Table_Ref = 'QUESTIONNAIRE'	THEN COALESCE(B.Questionnaire_Tests_Expected, 0)
						WHEN E.Table_Ref = 'RESPFIT'		THEN COALESCE(B.RespFit_Tests_Expected, 0)
						WHEN E.Table_Ref = 'SPIROMETRY'		THEN COALESCE(B.Spirometry_Tests_Expected, 0)
						WHEN E.Table_Ref = 'URINESAMPLE'	THEN COALESCE(B.Urine_Sample_Tests_Expected, 0)
						WHEN E.Table_Ref = 'VISION'			THEN COALESCE(B.Vision_Tests_Expected, 0)
						WHEN E.Table_Ref = 'XRAY'			THEN COALESCE(B.XRay_Tests_Expected, 0)
						WHEN E.Table_Ref = 'EXM_CLEARANCE'	THEN (COALESCE(B.Resp_Clearance_Tests_Expected, 0) + COALESCE(B.Other_Clearance_Tests_Expected, 0))
						ELSE 0 END AS TestCount
					, E.ID AS EntityID
					, E.Batch_ID
					, B.[Start] AS BatchStartDate
					, B.[Stop] AS BatchEndDate
					, B.Source_Type AS BatchSourceType
					, E.BaseWorkflowID
					, O.OwnerUserAccountID
					, UA.Displayname AS UserRoleName
					, UA.[Type] AS OwnerType
					, BS.Name AS StateName
					, COALESCE(NULLIF(WOH.[Service End Date], '1/1/1753'), B.Stop) AS EntityCreatedDateTime
					, dbo.uf_EXM_ProcessingDaysElapsed(COALESCE(NULLIF(WOH.[Service End Date], '1/1/1753'), B.Stop), GETDATE()) AS ElapsedNumber
					, CONVERT(VARCHAR, dbo.uf_EXM_ProcessingDaysElapsed(COALESCE(NULLIF(WOH.[Service End Date], '1/1/1753'), B.Stop), GETDATE())) + ' ' + COALESCE(ETG.TargetGoalUnits, 'Days')  AS ElapsedText
					, COALESCE(ETG.TargetGoalUnits, 'Days') AS TargetGoalUnits
					, S.CurrentFlowStateID
					, E.EntityTypeID
					, COALESCE(ETG.TargetGoal, 20) AS GoalNumber
					, CONVERT(VARCHAR, COALESCE(ETG.TargetGoal, 20)) + ' ' + COALESCE(ETG.TargetGoalUnits, 'Days') AS GoalText
					, S.CreatedDateTime AS CurrentStateDateTime
					, PS.Name AS ProcessingSegmentName
					, CASE WHEN UC.CommentTotal IS NOT NULL THEN UC.CommentTotal ELSE 0 END AS Comment_Flag
			FROM dbo.EXMFLW_Entities E
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = E.Batch_ID
				LEFT OUTER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = B.Company_No
				INNER JOIN 
					(
						SELECT	A.EntityID
								, A.OwnerUserAccountID
						FROM dbo.EXMFLW_EntityOwnershipHistory A
							INNER JOIN
								(
									SELECT EntityID
											, MAX(ID) AS MAX_ID
									FROM dbo.EXMFLW_EntityOwnershipHistory
									WHERE Deleted = 0
									GROUP BY EntityID
								) M ON M.MAX_ID = A.ID
					) O ON O.EntityID = E.ID
				INNER JOIN
					(
						SELECT	A.EntityID
								, A.CurrentFlowStateID
								, A.CreatedDateTime
						FROM dbo.EXMFLW_EntityStateHistory A
							INNER JOIN
								(
									SELECT	EntityID
											, MAX(ID) AS MAX_ID
									FROM dbo.EXMFLW_EntityStateHistory
									WHERE Deleted = 0
									GROUP BY EntityID
								) M ON M.MAX_ID = A.ID
					) S ON S.EntityID = E.ID 
				LEFT JOIN dbo.EXMFLW_EntityPriorities P ON P.ID = E.[PriorityID]
				LEFT JOIN dbo.EXMFLW_EntityTimelinessGoals ETG ON ETG.Org2_ID = B.Company_No
														AND ETG.EntityTypeID = E.EntityTypeID
														AND ETG.Deleted = 0
				INNER JOIN dbo.EXMFLW_FlowStates FS ON FS.ID = S.CurrentFlowStateID
				INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID  --AND BS.Abbreviation NOT IN ('WFLW-COMPL')
				LEFT JOIN dbo.EXMFLW_ProcessingSegments PS ON PS.ID = FS.ProcessingSegmentID
				LEFT JOIN EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH ON B.WO_No = WOH.[No_] COLLATE SQL_Latin1_General_CP1_CI_AS
				LEFT JOIN dbo.EXMFLW_UserAccounts UA ON UA.ID = O.OwnerUserAccountID
				LEFT JOIN
					(
						SELECT EntityID, SUM(CommentCount) AS CommentTotal
						FROM
						(	
							SELECT	EntityID
									, COUNT(EntityID) AS CommentCount
							FROM dbo.EXMFLW_EntityOwnershipHistory EOH
							WHERE Notes_Comments IS NOT NULL
							GROUP BY EntityID

							UNION
							SELECT	EntityID
									, COUNT(EntityID) AS CommentCount
							FROM dbo.EXMFLW_EntityPriorityHistory EPH
							WHERE Notes_Comments IS NOT NULL
							GROUP BY EntityID

							UNION
							SELECT	EntityID
									, COUNT(EntityID) AS CommentCount
							FROM EXMFLW_EntityBaseFlowHistory EFH
							WHERE Notes_Comments IS NOT NULL
							GROUP BY EntityID

							UNION
							SELECT	EntityID
									, COUNT(EntityID) AS CommentCount
							FROM dbo.EXMFLW_EntityComments EC
							GROUP BY EntityID

							UNION
							SELECT	EntityID
									, COUNT(EntityID) AS CommentCount
							FROM dbo.EXMFLW_EntityStateHistory ESH
							WHERE Notes_Comments IS NOT NULL
							GROUP BY EntityID
						) X
						GROUP BY EntityID
					) UC ON UC.EntityID = E.ID
			WHERE (O.OwnerUserAccountID = @vchPi_UserID 
					OR (O.OwnerUserAccountID IN (	SELECT DISTINCT RoleID 
													FROM dbo.EXMFLW_UsersRoles
													WHERE UserID = COALESCE(@vchPi_UserID, -1)
												)
							AND @bitPi_SuppressRoleOwnedEntities = 0)
					OR @vchPi_UserID IS NULL)
				AND (FS.ProcessingSegmentID = @intPi_ProcessingSegmentID OR @intPi_ProcessingSegmentID IS NULL OR BS.Abbreviation = 'WFLW-CR-HOLD')
				AND ((@bitPi_SuppressTerminalEntities = 1 AND FS.TerminalFlowState = 0) OR @bitPi_SuppressTerminalEntities = 0)
				AND (E.Batch_ID = @vchPi_BatchID OR @vchPi_BatchID IS NULL)
				AND (B.Company_No = @vchPi_ClientID OR @vchPi_ClientID IS NULL)	
				AND (B.Start < @dtmPi_ToDate and B.Stop >= @dtmPi_FromDate)
		) X
		WHERE (X.EventID = @vchPi_EventID OR @vchPi_EventID IS NULL)
			AND (X.TestType = @vchPi_EntityType OR @vchPi_EntityType IS NULL)
