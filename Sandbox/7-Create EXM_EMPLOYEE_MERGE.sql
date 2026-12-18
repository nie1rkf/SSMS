USE [DataPipe_PROD]
GO

/****** Object:  StoredProcedure [dbo].[EXM_EMPLOYEE_MERGE]    Script Date: 6/24/2015 10:30:53 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO




-- =============================================
-- Author:		Greg Godwin 
-- Create date: July 11, 2012
-- Description:	Merge an EMPLOYEE_ID to 
--				another EMPLOYEE_ID on all relevant tables.
--              
--		Source employee record is copied to DATAPIPE_DELETED 
--			database and then deleted after merge is complete.
--
--		When a duplicate record does not exist for the
--			destination EMPLOYEE_ID sourced records are copied
--			to the Destination EMPLOYEE record. When this would result 
--			in a duplicate record due to identical test dates and test times,
--			times are incremented to the closest unduplicated time in minutes 
--
--		Logs of transactions are kept in EXM_MERGE_LOG, EXM_EMPLOYEE_MERGE_LOG
--			and EXM_TABLE_MERGE_LOG
--
--	ERROR CODES:
--	1		= ERROR: Source ID does not exist in Personnel. This transaction has been rolled back
--	2		= ERROR: Destination ID does not exist in Personnel. This transaction has been rolled back
--	4		= ERROR: Employees are in different companies. This transaction has been rolled back
--	8		= ERROR: You may not merge an employee record into itself. This transaction has been rolled back
--	16		= An Onclear questionnaire is in progress.
--	32		= The destination EMPLOYEE_ID already exists for one of the OnClear QOrders that would be moved.
--	64		= There has been an error updating the OnClear Records
--	128		= There has been an error deleting the employee data. This transaction has been rolled back

 
-- =============================================
--	Modification History
--		12/4/2013 (Eric D. Deyo)
--			1.	Enabled references to column T2 in the CVisit section
--		11/7/2012 (Eric D. Deyo)
--			1.	Added code to update the Review_Issue_ID column in the EXM_MedicalReviewFindings table with the new Issue_ID value from the EXM_MedicalReviewIssues table. 
--			2.	Added code to check for presense of #REVIEW_ISSUE_KEYS table and to DROP TABLE if it is found.
--			3.	Added code to CREATE TABLE #REVIEW_ISSUE_KEYS
--			4.	Added code to TRUNCATE and populate #REVIEW_ISSUE_KEYS
--			5.	Added code to update EXM_MedicalReviewFindings from #REVIEW_ISSUE_KEYS
--		2012mmdd Greg Godwin
--			1.  Added warning for conflicting schedules
--			2.  Added merge of Scheduling tables
--		20130401 Greg Godwin
--			1.  Fixed error caused when incremented test_time also conficts with 
--				another source test_time or incremented test_time.
--		9/10/2013 (Eric D. Deyo)
--			1.	Added two UPDATE statements immediately following the INSERTS to update the employee ID fields in the Field Data Import (FDI) tables
--				that handle XRay evaluation processing
--		20131121	Greg Godwin
--			1.  Added Mod_Usr_Name and Mod_Date_Time to UPDATE statements affecting Datapipe tables.
--		20140709	Greg Godwin
--			1.  Added new columns ([Questionnaire_Date_Time] and [Client_Oriented_Comments]) for EXM_CLEARANCE.
--		20140911 Greg Godwin	
--			1.	Added Check for OnClear status.  If in process, prevent merge. 
--				If found but not in process, update IDs.
--		20150624 Randy Frain
--			1.  Added code to include the EXM_VisionOther table
--			2.  Added code to include the EXMPGM_Pers_PersonnelGroup table
--			3.  Added code to include the EXMPGM_Exam_Cycle table
--			4.  Added code to include the EXMPGM_Required_Exam table

-- =============================================

alter PROCEDURE [dbo].[EXM_EMPLOYEE_MERGE] (
	-- Add the parameters for the stored procedure here
	@SourceID varchar(25),  -- employee_ID to merge into
	@DestinID varchar(25),  -- merge into this EMPLOYEE_ID
	@SuppressResultSets varchar(10) = null  -- Optional - any value will suppress run-time result-sets.
	)
AS
BEGIN

set xact_abort on

print 'START: ' + convert(varchar(24), getdate(), 121)

-- SET NOCOUNT ON added to prevent extra result sets from
-- interfering with SELECT statements.
SET NOCOUNT ON;

DECLARE	@ErrorCode				INT
		, @Duplicate			INT
		, @Run_DATE				DATETIME
		, @MERGE_ID				INT
		, @EMPLOYEE_MERGE_ID	INT
		, @TABLE_NAME			VARCHAR(128)
		, @TEST_DATE			DATETIME
		, @TEST_TIME			DATETIME
		, @START_DATE			DATETIME
		, @END_DATE				DATETIME

SET @ErrorCode = 0
SET @Run_DATE = GETDATE()

SET @SuppressResultSets = COALESCE(@SuppressResultSets, 'NO')


if not exists (select 1 from dbo.personnel where employee_id = @SourceID) 
	begin
		Print 'ERROR: Source ID does not exist in Personnel. This transaction has been rolled back'
		set @ErrorCode = @ErrorCode + 1
	end
if not exists (select 1 from dbo.personnel where employee_id = @DestinID)
	begin
		Print 'ERROR: Destination ID does not exist in Personnel. This transaction has been rolled back'
		set @ErrorCode = @ErrorCode + 2
	end

if (select org2_id from dbo.personnel where employee_id = @DestinID) <> (select org2_id from dbo.personnel where employee_id = @SourceID) 
	begin
		Print 'ERROR: Employees are in different companies. This transaction has been rolled back'
		set @ErrorCode = @ErrorCode + 4
	end

if (@DestinID = @SourceID) 
	begin
		Print 'ERROR: You may not merge an employee record into itself. This transaction has been rolled back'
		set @ErrorCode = @ErrorCode + 8
	end

if exists 
	(select 1
		from onclear_prod.dbo.qorderparticipants	qop
		join onclear_prod.dbo.participantques		PQ on qop.ParticipantID = PQ.ParticipantID 
								and qop.QOrderID = PQ.QOrderID 
								and coalesce(qop.IsNewEmployee, 0) = 0 
		where coalesce(status, 'unknown') not in ('Submitted','New')
		and coalesce(qop.IsNewEmployee, 0) = 0 
		and qop.ParticipantID = @SourceID)
begin
	print 'Stop the merge. An Onclear questionnaire is in progress. '
		Print 'ERROR: You may not merge an employee for whom there is an online clearance in process. This transaction has been rolled back'
		set @ErrorCode = @ErrorCode + 16

END 
							 

if exists 
(select 1 from 
	(select qp.ParticipantID, qp.QOrderID 
		from onclear_prod.dbo.qorderparticipants QP
		join onclear_prod.dbo.participantques	 PQ on QP.ParticipantID = PQ.ParticipantID 
														and QP.QOrderID = PQ.QOrderID 
		where coalesce(IsNewEmployee, 0) = 0 
				and qp.ParticipantID = @SourceID  
				and coalesce(PQ.status, 'unknown') in ('Submitted','New')
		) Src
	join 
	(select qp.ParticipantID , qp.QOrderID  
		from onclear_prod.dbo.qorderparticipants QP
		where coalesce(IsNewEmployee, 0) = 0
		and ParticipantID = @DestinID ) DST
	on  src.QOrderID = dst.QOrderID 
	)


begin
	print 'Stop the merge. The destination EMPLOYEE_ID already exists for one of the OnClear QOrders that would be moved.'
		Print 'ERROR: You may not merge these employees at this time. This transaction has been rolled back'
		set @ErrorCode = @ErrorCode + 32

END 


if @ErrorCode <> 0 
	begin
		print 'Error Code: ' + convert(varchar(16), @ErrorCode)
		return @ErrorCode
	end

-- WARNINGS 
-----------------------------------------------------------------------------------------------------------------------------
---- DECLARE	@SourceID varchar(25);	set @SourceID = '1867631'; DECLARE	@DestinID varchar(25);	set @DestinID = '1912854'
--if exists (select 1 from dbo.ExmSchd_PersonnelRequiredExams S_SCHD
--				join dbo.ExmSchd_PersonnelRequiredExams D_SCHD on S_SCHD.employee_id = @SourceID
--													and D_SCHD.employee_id = @DestinID
--													and  S_SCHD.ExamType = D_SCHD.ExamType 
--			)
--	begin
--		Print 'WARNING: '
--	end


-- DECLARE	@SourceID varchar(25);	set @SourceID = '1867631'; DECLARE	@DestinID varchar(25);	set @DestinID = '1912854'
if exists (select 1 from dbo.ExmSchd_Personnel S_SCHD
				join dbo.ExmSchd_Personnel D_SCHD on S_SCHD.employee_id = @SourceID
													and D_SCHD.employee_id = @DestinID
													and  S_SCHD.ExamType = D_SCHD.ExamType 
				where	S_SCHD.ScheduledDate <> D_SCHD.ScheduledDate
						or S_SCHD.Workorder_No <> D_SCHD.Workorder_No
			)
	begin
		Print 'WARNING: Both employee records have scheduled tests. Please ensure changes are communicated to the client.'
	end
-----------------------------------------------------------------------------------------------------------------------------

-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302' 
------------------------------------------------------------------
	if exists (select  * from tempdb.dbo.sysobjects o	where o.xtype in ('U')  and o.id = object_id(N'tempdb..#TEST_ROWS'))				DROP TABLE #TEST_ROWS;
	if exists (select  * from tempdb.dbo.sysobjects o	where o.xtype in ('U')  and o.id = object_id(N'tempdb..#REVIEW_ISSUE_KEYS'))		DROP TABLE #REVIEW_ISSUE_KEYS;

-- MRG Table cleanup
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_BLOODSAMPLE'))			DROP TABLE #MRG_BLOODSAMPLE;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_BLOODATTCH'))			DROP TABLE #MRG_BLOODATTCH;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_BLOODITEM'))			DROP TABLE #MRG_BLOODITEM;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_BLOODNOTE'))			DROP TABLE #MRG_BLOODNOTE;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_BLOODRESULT'))			DROP TABLE #MRG_BLOODRESULT;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_BLOODWORKFLOW'))		DROP TABLE #MRG_BLOODWORKFLOW;

	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_CVISIT'))				DROP TABLE #MRG_CVISIT;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_CVISATTCH'))			DROP TABLE #MRG_CVISATTCH;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_CVISDIAGNOSIS'))		DROP TABLE #MRG_CVISDIAGNOSIS;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_CVISITEM'))				DROP TABLE #MRG_CVISITEM;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_CVISNOTE'))				DROP TABLE #MRG_CVISNOTE;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_CVISSERVICE'))			DROP TABLE #MRG_CVISSERVICE;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_CVISVITAL'))			DROP TABLE #MRG_CVISVITAL;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_CVISWORKFLOW'))			DROP TABLE #MRG_CVISWORKFLOW;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_EXM_CVisit'))			DROP TABLE #MRG_EXM_CVisit;

	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_CVISMEDPROB'))			DROP TABLE #MRG_CVISMEDPROB;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_CVMPROBATTCH'))			DROP TABLE #MRG_CVMPROBATTCH;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_CVMPROBITEM'))			DROP TABLE #MRG_CVMPROBITEM;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_CVMPROBNOTE'))			DROP TABLE #MRG_CVMPROBNOTE;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_CVMPROBWORKFLOW'))		DROP TABLE #MRG_CVMPROBWORKFLOW;

	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_ECG'))					DROP TABLE #MRG_ECG;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_ECGATTCH'))				DROP TABLE #MRG_ECGATTCH;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_ECGITEM'))				DROP TABLE #MRG_ECGITEM;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_ECGNOTE'))				DROP TABLE #MRG_ECGNOTE;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_ECGVITALS'))			DROP TABLE #MRG_ECGVITALS;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_ECGWORKFLOW'))			DROP TABLE #MRG_ECGWORKFLOW;

	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_HEARING'))				DROP TABLE #MRG_HEARING;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_EXM_Hearing'))			DROP TABLE #MRG_EXM_Hearing;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_EXM_Hearing_TEST_ID'))	DROP TABLE #MRG_EXM_Hearing_TEST_ID;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_HEARATTCH'))			DROP TABLE #MRG_HEARATTCH;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_HEARDIAGNOSIS'))		DROP TABLE #MRG_HEARDIAGNOSIS;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_HEARITEM'))				DROP TABLE #MRG_HEARITEM;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_HEARJOB'))				DROP TABLE #MRG_HEARJOB;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_HEARNOTE'))				DROP TABLE #MRG_HEARNOTE;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_HEARPOSITION'))			DROP TABLE #MRG_HEARPOSITION;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_HEARTASK'))				DROP TABLE #MRG_HEARTASK;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_HEARWORKFLOW'))			DROP TABLE #MRG_HEARWORKFLOW;

	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_ILOX'))					DROP TABLE #MRG_ILOX;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_ILOXATTCH'))			DROP TABLE #MRG_ILOXATTCH;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_ILOXDIAGNOSIS'))		DROP TABLE #MRG_ILOXDIAGNOSIS;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_ILOXITEM'))				DROP TABLE #MRG_ILOXITEM;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_ILOXNOTE'))				DROP TABLE #MRG_ILOXNOTE;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_ILOXWORKFLOW'))			DROP TABLE #MRG_ILOXWORKFLOW;

	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_QUESTIONNAIRE'))		DROP TABLE #MRG_QUESTIONNAIRE;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_QUESASK'))				DROP TABLE #MRG_QUESASK;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_QUESATTCH'))			DROP TABLE #MRG_QUESATTCH;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_QUESITEM'))				DROP TABLE #MRG_QUESITEM;

	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_RESPFIT'))				DROP TABLE #MRG_RESPFIT;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_RESPFITATTCH'))			DROP TABLE #MRG_RESPFITATTCH;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_RESPFITITEM'))			DROP TABLE #MRG_RESPFITITEM;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_RESPFITNOTE'))			DROP TABLE #MRG_RESPFITNOTE;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_RESPFITWORKFLOW'))		DROP TABLE #MRG_RESPFITWORKFLOW;

	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_SPIROMETRY'))			DROP TABLE #MRG_SPIROMETRY;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_SPIROATTCH'))			DROP TABLE #MRG_SPIROATTCH;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_SPIRODIAGNOSIS'))		DROP TABLE #MRG_SPIRODIAGNOSIS;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_SPIROEFFORT'))			DROP TABLE #MRG_SPIROEFFORT;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_SPIROITEM'))			DROP TABLE #MRG_SPIROITEM;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_SPIRONOTE'))			DROP TABLE #MRG_SPIRONOTE;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_SPIROWORKFLOW'))		DROP TABLE #MRG_SPIROWORKFLOW;

	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_URINESAMPLE'))			DROP TABLE #MRG_URINESAMPLE;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_URINEATTCH'))			DROP TABLE #MRG_URINEATTCH;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_URINEITEM'))			DROP TABLE #MRG_URINEITEM;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_URINENOTE'))			DROP TABLE #MRG_URINENOTE;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_URINERESULT'))			DROP TABLE #MRG_URINERESULT;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_URINEWORKFLOW'))		DROP TABLE #MRG_URINEWORKFLOW;

	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_VISION'))				DROP TABLE #MRG_VISION;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_EXM_Vision'))			DROP TABLE #MRG_EXM_Vision;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_EXM_VisionOther'))		DROP TABLE #MRG_EXM_VisionOther;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_VISNATTCH'))			DROP TABLE #MRG_VISNATTCH;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_VISNDIAGNOSIS'))		DROP TABLE #MRG_VISNDIAGNOSIS;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_VISNITEM'))				DROP TABLE #MRG_VISNITEM;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_VISNNOTE'))				DROP TABLE #MRG_VISNNOTE;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_VISNWORKFLOW'))			DROP TABLE #MRG_VISNWORKFLOW;

	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_XRAY'))					DROP TABLE #MRG_XRAY;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_XRAYATTCH'))			DROP TABLE #MRG_XRAYATTCH;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_XRAYBODYPART'))			DROP TABLE #MRG_XRAYBODYPART;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_XRAYDIAGNOSIS'))		DROP TABLE #MRG_XRAYDIAGNOSIS;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_XRAYITEM'))				DROP TABLE #MRG_XRAYITEM;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_XRAYNOTE'))				DROP TABLE #MRG_XRAYNOTE;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_XRAYWORKFLOW'))			DROP TABLE #MRG_XRAYWORKFLOW;

	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_EXM_Clearance'))		DROP TABLE #MRG_EXM_Clearance;

	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_PERSJOB'))				DROP TABLE #MRG_PERSJOB;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_PERSPOSITION'))			DROP TABLE #MRG_PERSPOSITION;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_PERSTASK'))				DROP TABLE #MRG_PERSTASK;

	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_PERSATTCH'))			DROP TABLE #MRG_PERSATTCH;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_PERSITEM'))				DROP TABLE #MRG_PERSITEM;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_PERSNOTE'))				DROP TABLE #MRG_PERSNOTE;

	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_EXM_ResultAbnormalStatus'))		DROP TABLE #MRG_EXM_ResultAbnormalStatus;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_EXM_OptionsXref'))				DROP TABLE #MRG_EXM_OptionsXref;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_EXM_VendorTestRef'))			DROP TABLE #MRG_EXM_VendorTestRef;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_EXM_MEDICALREVIEWISSUES'))		DROP TABLE #MRG_EXM_MEDICALREVIEWISSUES;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	and o.id = object_id(N'tempdb..#MRG_EXM_MEDICALREVIEWFINDINGS'))	DROP TABLE #MRG_EXM_MEDICALREVIEWFINDINGS;

-- see of the #MRG_EXMPGM tables exist, drop them
	if exists (select  * from tempdb.dbo.sysobjects o	where o.xtype in ('U')  and o.id = object_id(N'tempdb..#EXMPGM_ROWS'))						DROP TABLE #EXMPGM_ROWS;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	AND o.id = object_id(N'tempdb..#MRG_EXMPGM_Exam_Cycle'))			DROP TABLE #MRG_EXMPGM_Exam_Cycle;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	AND o.id = object_id(N'tempdb..#MRG_EXMPGM_Pers_PersonnelGroup'))	DROP TABLE #MRG_EXMPGM_Pers_PersonnelGroup;
	if exists (select  * from tempdb.dbo.sysobjects o   where o.xtype in ('U')	AND o.id = object_id(N'tempdb..#MRG_EXMPGM_Required_Exam'))			DROP TABLE #MRG_EXMPGM_Required_Exam;

------------------------------------------------------------------
-- Create new Temp tables
Select * into #MRG_BLOODSAMPLE		from BLOODSAMPLE		where 1=2
Select * into #MRG_BLOODATTCH		from BLOODATTCH			where 1=2
Select * into #MRG_BLOODITEM		from BLOODITEM			where 1=2
Select * into #MRG_BLOODNOTE		from BLOODNOTE			where 1=2
Select * into #MRG_BLOODRESULT		from BLOODRESULT		where 1=2
Select * into #MRG_BLOODWORKFLOW	from BLOODWORKFLOW		where 1=2

Select * into #MRG_CVISIT			from CVISIT				where 1=2
Select * into #MRG_CVISATTCH		from CVISATTCH			where 1=2
Select * into #MRG_CVISDIAGNOSIS	from CVISDIAGNOSIS		where 1=2
Select * into #MRG_CVISITEM			from CVISITEM			where 1=2
Select * into #MRG_CVISNOTE			from CVISNOTE			where 1=2
Select * into #MRG_CVISSERVICE		from CVISSERVICE		where 1=2
Select * into #MRG_CVISVITAL		from CVISVITAL			where 1=2
Select * into #MRG_CVISWORKFLOW		from CVISWORKFLOW		where 1=2
Select * into #MRG_EXM_CVisit		from EXM_CVisit			where 1=2

Select * into #MRG_CVISMEDPROB		from CVISMEDPROB		where 1=2
Select * into #MRG_CVMPROBATTCH		from CVMPROBATTCH		where 1=2
Select * into #MRG_CVMPROBITEM		from CVMPROBITEM		where 1=2
Select * into #MRG_CVMPROBNOTE		from CVMPROBNOTE		where 1=2
Select * into #MRG_CVMPROBWORKFLOW	from CVMPROBWORKFLOW	where 1=2

Select * into #MRG_ECG				from ECG				where 1=2
Select * into #MRG_ECGATTCH			from ECGATTCH			where 1=2
Select * into #MRG_ECGITEM			from ECGITEM			where 1=2
Select * into #MRG_ECGNOTE			from ECGNOTE			where 1=2
Select * into #MRG_ECGVITALS		from ECGVITALS			where 1=2
Select * into #MRG_ECGWORKFLOW		from ECGWORKFLOW		where 1=2

Select * into #MRG_HEARING			from HEARING			where 1=2
Select * into #MRG_EXM_Hearing		from EXM_Hearing		where 1=2
--Select *, convert(datetime,null) as 'ALT_TEST_TIME' into #MRG_EXM_Hearing_TEST_ID from EXM_Hearing_TEST_ID where 1=2
Select convert(int, id) 'id', Employee_id, Record_Date, Record_Time, convert(datetime,null) as 'ALT_RECORD_TIME' into #MRG_EXM_Hearing_TEST_ID from EXM_Hearing_TEST_ID where 1=2

Select * into #MRG_HEARATTCH		from HEARATTCH			where 1=2
Select * into #MRG_HEARDIAGNOSIS	from HEARDIAGNOSIS		where 1=2
Select * into #MRG_HEARITEM			from HEARITEM			where 1=2
Select * into #MRG_HEARJOB			from HEARJOB			where 1=2
Select * into #MRG_HEARNOTE			from HEARNOTE			where 1=2
Select * into #MRG_HEARPOSITION		from HEARPOSITION		where 1=2
Select * into #MRG_HEARTASK			from HEARTASK			where 1=2
Select * into #MRG_HEARWORKFLOW		from HEARWORKFLOW		where 1=2

Select * into #MRG_ILOX				from ILOX				where 1=2
Select * into #MRG_ILOXATTCH		from ILOXATTCH			where 1=2
Select * into #MRG_ILOXDIAGNOSIS	from ILOXDIAGNOSIS		where 1=2
Select * into #MRG_ILOXITEM			from ILOXITEM			where 1=2
Select * into #MRG_ILOXNOTE			from ILOXNOTE			where 1=2
Select * into #MRG_ILOXWORKFLOW		from ILOXWORKFLOW		where 1=2

Select * into #MRG_QUESTIONNAIRE	from QUESTIONNAIRE		where 1=2
Select * into #MRG_QUESASK			from QUESASK			where 1=2
Select * into #MRG_QUESATTCH		from QUESATTCH			where 1=2
Select * into #MRG_QUESITEM			from QUESITEM			where 1=2

Select * into #MRG_RESPFIT			from RESPFIT			where 1=2
Select * into #MRG_RESPFITATTCH		from RESPFITATTCH		where 1=2
Select * into #MRG_RESPFITITEM		from RESPFITITEM		where 1=2
Select * into #MRG_RESPFITNOTE		from RESPFITNOTE		where 1=2
Select * into #MRG_RESPFITWORKFLOW	from RESPFITWORKFLOW	where 1=2

Select * into #MRG_SPIROMETRY		from SPIROMETRY			where 1=2
Select * into #MRG_SPIROATTCH		from SPIROATTCH			where 1=2
Select * into #MRG_SPIRODIAGNOSIS	from SPIRODIAGNOSIS		where 1=2
Select * into #MRG_SPIROEFFORT		from SPIROEFFORT		where 1=2
Select * into #MRG_SPIROITEM		from SPIROITEM			where 1=2
Select * into #MRG_SPIRONOTE		from SPIRONOTE			where 1=2
Select * into #MRG_SPIROWORKFLOW	from SPIROWORKFLOW		where 1=2

Select * into #MRG_URINESAMPLE		from URINESAMPLE		where 1=2
Select * into #MRG_URINEATTCH		from URINEATTCH			where 1=2
Select * into #MRG_URINEITEM		from URINEITEM			where 1=2
Select * into #MRG_URINENOTE		from URINENOTE			where 1=2
Select * into #MRG_URINERESULT		from URINERESULT		where 1=2
Select * into #MRG_URINEWORKFLOW	from URINEWORKFLOW		where 1=2

Select * into #MRG_VISION			from VISION				where 1=2
Select * into #MRG_EXM_Vision		from EXM_Vision			where 1=2
Select * into #MRG_EXM_VisionOther	from EXM_VisionOther	where 1=2
Select * into #MRG_VISNATTCH		from VISNATTCH			where 1=2
Select * into #MRG_VISNDIAGNOSIS	from VISNDIAGNOSIS		where 1=2
Select * into #MRG_VISNITEM			from VISNITEM			where 1=2
Select * into #MRG_VISNNOTE			from VISNNOTE			where 1=2
Select * into #MRG_VISNWORKFLOW		from VISNWORKFLOW		where 1=2

Select * into #MRG_XRAY				from XRAY				where 1=2
Select * into #MRG_XRAYATTCH		from XRAYATTCH			where 1=2
Select * into #MRG_XRAYBODYPART		from XRAYBODYPART		where 1=2
Select * into #MRG_XRAYDIAGNOSIS	from XRAYDIAGNOSIS		where 1=2
Select * into #MRG_XRAYITEM			from XRAYITEM			where 1=2
Select * into #MRG_XRAYNOTE			from XRAYNOTE			where 1=2
Select * into #MRG_XRAYWORKFLOW		from XRAYWORKFLOW		where 1=2

Select * into #MRG_EXM_Clearance	from EXM_Clearance		where 1=2

Select * into #MRG_PERSJOB			from PERSJOB			where 1=2
Select * into #MRG_PERSPOSITION		from PERSPOSITION		where 1=2
Select * into #MRG_PERSTASK			from PERSTASK			where 1=2

Select * into #MRG_PERSATTCH		from PERSATTCH			where 1=2
Select * into #MRG_PERSITEM			from PERSITEM			where 1=2
Select * into #MRG_PERSNOTE			from PERSNOTE			where 1=2

Select * into #MRG_EXM_ResultAbnormalStatus		from EXM_ResultAbnormalStatus	where 1=2
Select * into #MRG_EXM_OptionsXref				from EXM_OptionsXref			where 1=2
Select * into #MRG_EXM_VendorTestRef			from EXM_VendorTestRef			where 1=2
Select * into #MRG_EXM_MEDICALREVIEWISSUES		from EXM_MEDICALREVIEWISSUES	where 1=2
Select * into #MRG_EXM_MEDICALREVIEWFINDINGS	from EXM_MEDICALREVIEWFINDINGS	where 1=2

-- create #MRG_EXMPGM tables
Select * into #MRG_EXMPGM_Exam_Cycle			from EXMPGM_Exam_Cycle			where 1=2
Select * into #MRG_EXMPGM_Pers_PersonnelGroup	from EXMPGM_Pers_PersonnelGroup	where 1=2
Select * into #MRG_EXMPGM_Required_Exam			from EXMPGM_Required_Exam		where 1=2

------------------------------------------------------------------
CREATE TABLE #TEST_ROWS 
(
	INSERT_ID			INT IDENTITY(1,1) 
	, TABLE_NAME		VARCHAR(40)
	, DateTimeConflict	BIT
	, DUPLICATE			BIT
	, EMPLOYEE_ID		VARCHAR(25)
	, TEST_DATE			DATETIME
	, TEST_TIME			DATETIME
	, ALT_TEST_TIME		DATETIME
	, Has_BATCHID		BIT
)

CREATE TABLE #REVIEW_ISSUE_KEYS
(	EMPLOYEE_ID				VARCHAR(25)
	, TEST_DATE				DATETIME
	, TEST_TIME				DATETIME
	, REVIEW_CATEGORY_ID	INT
	, TYPE_ID				INT
	, OLD_ISSUE_ID			INT
	, NEW_ISSUE_ID			INT
)

-- new #EXMPGM_ROWS table to use similar as the #TEST_ROWS table
CREATE TABLE #EXMPGM_ROWS 
(
	INSERT_ID			INT IDENTITY(1,1) 
	, TABLE_NAME		VARCHAR(40)
	, DateTimeConflict	BIT
	, DUPLICATE			BIT
	, EMPLOYEE_ID		VARCHAR(25)
	, START_DATE		DATETIME
	, END_DATE			DATETIME
	, ALT_START_DATE	DATETIME
)

		--   -----------------------------------
		-- 01 ------- BLOODSAMPLE ---------------x
		-- 02 ------- CVISIT --------------------x
		-- 03 ------- CVISMEDPROB ---------------x
		-- 04 ------- ECG -----------------------x
		-- 05 ------- HEARING -------------------x
		-- 06 ------- ILOX ----------------------x
		-- 07 ------- IMMUNIZATION --------------0
		-- 08 ------- NOISEEXP ------------------0
		-- 09 ------- PPEUSE --------------------0
		-- 10 ------- QUESTIONNAIRE -------------x
		-- 11 ------- RESPFIT -------------------x
		-- 12 ------- SPIROMETRY ----------------x
		-- 13 ------- SPUTUMSAMPLE --------------0
		-- 14 ------- URINESAMPLE ---------------x
		-- 15 ------- VISION --------------------x
		-- 16 ------- XRAY ----------------------x
		-- 17 ------- DIRECT TO PERSONNEL -------x
		-- 18 ------- PERSONNEL -----------------x
		--    -----------------------------------

		insert into dbo.EXM_MERGE_LOG (MERGE_TYPE, IS_COMPLETE, MOD_USR_NAME, MOD_USR_DATE, HostName)
		values ('Employee Merge', 0, SYSTEM_USER, getdate(), Host_Name())
		set @MERGE_ID = scope_identity()
		-- select * from EXM_MERGE_LOG

		-- DECLARE	@Merge_ID int; set @Merge_ID = 1; declare @SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302' 

		insert into dbo.EXM_EMPLOYEE_MERGE_LOG (MERGE_ID, Source_EMPLOYEE_ID, Destin_EMPLOYEE_ID
				, Source_ORG0_ID, Destin_ORG0_ID
				, Source_ORG1_ID, Destin_ORG1_ID
				, Source_ORG2_ID, Destin_ORG2_ID
				, Source_ORG3_ID, Destin_ORG3_ID
				, Source_ORG4_ID, Destin_ORG4_ID
				, Source_ORG5_ID, Destin_ORG5_ID
				, Source_ORG6_ID, Destin_ORG6_ID
				, Source_ORG7_ID, Destin_ORG7_ID
				, Source_ORG8_ID, Destin_ORG8_ID
				, Source_ORG9_ID, Destin_ORG9_ID)
		select @MERGE_ID, S.EMPLOYEE_ID, D.EMPLOYEE_ID
				, S.Org0_id, D.org0_id
				, S.Org1_id, D.org1_id
				, S.Org2_id, D.org2_id
				, S.Org3_id, D.org3_id
				, S.Org4_id, D.org4_id
				, S.Org5_id, D.org5_id
				, S.Org6_id, D.org6_id
				, S.Org7_id, D.org7_id
				, S.Org8_id, D.org8_id
				, S.org9_id, D.org9_id
			from personnel S
				join personnel D on S.employee_id = @sourceID and D.employee_id = @DestinID

		set @EMPLOYEE_MERGE_ID =  scope_identity()
		-- select * from EXM_EMPLOYEE_MERGE_LOG

		print '  Begin BLOOD: ' + convert(varchar(24), getdate(), 121)

		---------------------------------------------------------------------------------------------------
		------------------------------ BLOODSAMPLE --------------------------------------------------------
		---------------------------------------------------------------------------------------------------

		--   85   BLOODSAMPLE                         1773965396   PERSONNEL       2  PERSONNEL / BLOODSAMPLE                                      BLOODSAMPLE / PERSONNEL                                     
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302' 

		truncate table #TEST_ROWS 
				
							INSERT #TEST_ROWS(TABLE_NAME, DateTimeConflict, DUPLICATE,EMPLOYEE_ID, TEST_DATE, TEST_TIME, Has_BATCHID) 
								Select 'BLOODSAMPLE'
										, case when exists (select 1 from bloodsample Dest where Dest.EMPLOYEE_ID = @DestinID and 
												Dest.Test_Date + Dest.Test_Time = T1.Test_Date + T1.Test_Time) then 1 else 0 end 'DateTimeConflict'
										, 0 as 'DUPLICATE', @SourceID as 'EMPLOYEE_ID', TEST_DATE, TEST_TIME, '1' as Has_BATCHID
									from 
									(Select TEST_DATE, TEST_TIME
											--, MOD_USR_NAME, MOD_DATE_TIME
											, BINARY_CHECKSUM(PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, INSTRUMENT_ID, LAB_ID
											, ESTAB_NUM, ESTAB_ID
											--, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID
											--, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID
											--, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID
											--, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME
											, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, convert(Nvarchar(max), REVIEW_NOTE)) 'CHKSUM'
										from BLOODSAMPLE where employee_ID = @SourceID
									except 
									Select  TEST_DATE, TEST_TIME
											--, MOD_USR_NAME, MOD_DATE_TIME
											, BINARY_CHECKSUM(PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, INSTRUMENT_ID, LAB_ID
											, ESTAB_NUM, ESTAB_ID
											--, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID
											--, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID
											--, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID
											--, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME
											, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, convert(Nvarchar(max), REVIEW_NOTE)) 'CHKSUM'
										from BLOODSAMPLE where employee_ID = @DestinID) T1
									UNION 
								Select 'BLOODSAMPLE'
										, case when exists (select 1 from bloodsample Dest where Dest.EMPLOYEE_ID = @DestinID and 
												Dest.Test_Date + Dest.Test_Time = T2.Test_Date + T2.Test_Time) then 1 else 0 end 'DateTimeConflict'
										, 1 as 'DUPLICATE', @SourceID as 'EMPLOYEE_ID', TEST_DATE, TEST_TIME, '1' as Has_BATCHID
									from 
									(Select TEST_DATE, TEST_TIME
											--, MOD_USR_NAME, MOD_DATE_TIME
											, BINARY_CHECKSUM(PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, INSTRUMENT_ID, LAB_ID
											, ESTAB_NUM, ESTAB_ID
											--, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID
											--, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID
											--, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID
											--, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME
											, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, convert(Nvarchar(max), REVIEW_NOTE)) 'CHKSUM'
										from BLOODSAMPLE where employee_ID = @SourceID
										INTERSECT  
									Select  TEST_DATE, TEST_TIME
											--, MOD_USR_NAME, MOD_DATE_TIME
											, BINARY_CHECKSUM(PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, INSTRUMENT_ID, LAB_ID
											, ESTAB_NUM, ESTAB_ID
											--, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID
											--, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID
											--, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID
											--, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME
											, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, convert(Nvarchar(max), REVIEW_NOTE)) 'CHKSUM'
										from BLOODSAMPLE where employee_ID = @DestinID) T2 

		--select * from #TEST_ROWS

		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
		declare TEST_Cursor cursor for select TEST_DATE, TEST_TIME
		 from #TEST_ROWS where duplicate = 1

		open TEST_Cursor

		-----------------------------------------------------------------------------------------------------
		-- FOR TESTING
		--insert into BLOODATTCH values ('1927305', '2002-04-11 00:00:00.000', '1900-01-01 00:00:00.000', '1', 'test', getdate(), 'test sourcefile', 'test desc', null )
		-----------------------------------------------------------------------------------------------------

		fetch next from TEST_Cursor into @TEST_DATE, @TEST_TIME
		while @@Fetch_status = 0 
			begin 
				set @Duplicate = 1 
		--  A     dbo.EXM_ResultAbnormalStatus		
					-- PRINT  'CHECK EXM_ResultAbnormalStatus'
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
		-- BLOODRESULT, CVISIT, ECG, HEARING, ILOX, RESPFIT, SPIROMETRY, URINERESULT, VISION, XRAY
							 select 1 --, source.*, destin.* 
								from EXM_ResultAbnormalStatus source
								left outer join EXM_ResultAbnormalStatus Destin on 
														source.test_date = destin.test_date
														and source.test_time = destin.test_time
														and source.Table_Ref = Destin.Table_Ref
														and source.Column_Ref = Destin.Column_Ref
														and source.Other_Key3 = Destin.Other_Key3
														and source.Other_Key4 = Destin.Other_Key4
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and source.Table_Ref = 'BLOODRESULT'
											and ((DESTIN.employee_id is null) or 
												( 
													BINARY_CHECKSUM(source.StatusDescription, source.created, source.created_by)
													<> BINARY_CHECKSUM(DESTIN.StatusDescription, DESTIN.created, DESTIN.created_by)
												 )))
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE and test_time = @Test_time 

								set @Duplicate = 0
							end


		--  E     dbo.EXM_OptionsXref	
		-- select distinct table_ref from dbo.EXM_OptionsXref order by table_ref
		-- BLOODRESULT, CVISIT, ECG, HEARING, ILOX, RESPFIT, SPIROMETRY, URINERESULT, VISION, XRAY
					-- PRINT  'CHECK EXM_OptionsXref'
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
		-- select distinct table_ref from EXM_OptionsXref 
							 select 1 --, source.*, destin.* 
								from EXM_OptionsXref source
								left outer join EXM_OptionsXref Destin on 
														source.test_date = destin.test_date
														and source.test_time = destin.test_time
														and source.Table_Ref = Destin.Table_Ref
														and source.OPTION_TYPE = Destin.OPTION_TYPE
														and source.OPTION_ID = Destin.OPTION_ID
														and coalesce(source.Other_Key2, '') = coalesce(Destin.Other_Key2, '')
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and source.Table_Ref = 'BLOODRESULT'
											and ((DESTIN.employee_id is null) or 
												( 
													BINARY_CHECKSUM(source.created, source.created_by, source.notes, 
													source.date_start, source.date_stop, source.owner)
													<> BINARY_CHECKSUM(DESTIN.created, DESTIN.created_by, DESTIN.notes, 
													DESTIN.date_start, DESTIN.date_stop, DESTIN.owner)
												)) )
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE and test_time = @Test_time 

								set @Duplicate = 0
							end



				--   1    BLOODATTCH                          2073058421   BLOODSAMPLE     3  PERSONNEL / BLOODSAMPLE / BLOODATTCH                         BLOODATTCH / BLOODSAMPLE / PERSONNEL                        
		--		select EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH
		--		from BLOODATTCH WHERE employee_ID = @SourceID 
					-- PRINT  'CHECK BLOODATTCH'
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
							 select 1  --, source.*, destin.* 
								from BLOODATTCH source
								left outer join BLOODATTCH Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid
														and source.test_date = destin.test_date
														and source.test_time = destin.test_time
		--												and source.page_id =   destin.page_id
														and BINARY_CHECKSUM(source.FILE_SOURCE, source.DESCRIPTION)
														= BINARY_CHECKSUM(DESTIN.FILE_SOURCE, DESTIN.DESCRIPTION)
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and (
													(DESTIN.employee_id is null) 
												or 
													(
														BINARY_CHECKSUM(convert(varbinary(max), source.INTERNAL_ATTCH))
														<> BINARY_CHECKSUM(convert(varbinary(max), DESTIN.INTERNAL_ATTCH))
													)
												)
							)
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE and test_time = @Test_time 

								set @Duplicate = 0
							end

				--   2    BLOODITEM                           2105058535   BLOODSAMPLE     3  PERSONNEL / BLOODSAMPLE / BLOODITEM                          BLOODITEM / BLOODSAMPLE / PERSONNEL                         
					-- PRINT  'CHECK BLOODITEM'
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								select 1 
								from BLOODITEM source
								left outer join BLOODITEM Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid												and source.test_date		= destin.test_date
														and source.test_time		= destin.test_time
														and source.ITEM_ID			=   destin.ITEM_ID
														and source.MASTER_FORM_ID	=   destin.MASTER_FORM_ID
														and source.USER_FORM_ID		=   destin.USER_FORM_ID	
														and source.EFFECTIVE_DATE	=   destin.EFFECTIVE_DATE
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) or 
												(
													BINARY_CHECKSUM(source.DATA_VALUE) <> BINARY_CHECKSUM(destin.DATA_VALUE)
												)))
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE  and test_time = @Test_time 

								set @Duplicate = 0
							end
				--   3    BLOODNOTE                           21575115     BLOODSAMPLE     3  PERSONNEL / BLOODSAMPLE / BLOODNOTE                          BLOODNOTE / BLOODSAMPLE / PERSONNEL                         
					-- PRINT  'CHECK BLOODNOTE'
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
							select 1 
								from BLOODNOTE source
								left outer join BLOODNOTE Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid
														and source.test_date = destin.test_date
														and source.test_time = destin.test_time
														and source.CREATE_DATE =   destin.CREATE_DATE
														and source.CREATE_TIME =   destin.CREATE_TIME
														and source.USR_NAME_ID =   destin.USR_NAME_ID
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) or 
												(  
													BINARY_CHECKSUM(convert(varchar(max), source.NOTE), source.NOTE_TYPE)
													<> BINARY_CHECKSUM(convert(varchar(max), destin.NOTE), destin.NOTE_TYPE)
												)))
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE  and test_time = @Test_time 

								set @Duplicate = 0
							end		
				--   4    BLOODRESULT                         117575457    BLOODSAMPLE     3  PERSONNEL / BLOODSAMPLE / BLOODRESULT                        BLOODRESULT / BLOODSAMPLE / PERSONNEL                       
					-- PRINT  'CHECK BLOODRESULT'
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
							select 1 --, * 
								from BLOODRESULT source
								left outer join BLOODRESULT Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid
														and source.test_date = destin.test_date
														and source.test_time = destin.test_time
														and source.TEST_ID =   destin.TEST_ID
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) or 
												(
													BINARY_CHECKSUM(source.TEST_RESULT, convert(varchar(max), source.NOTE))		
													<> BINARY_CHECKSUM(DESTIN.TEST_RESULT, convert(varchar(max), DESTIN.NOTE))		
												)))
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE  and test_time = @Test_time 

								set @Duplicate = 0
							end
				--   5    BLOODWORKFLOW                       565577053    BLOODSAMPLE     3  PERSONNEL / BLOODSAMPLE / BLOODWORKFLOW                      BLOODWORKFLOW / BLOODSAMPLE / PERSONNEL                     
					-- PRINT  'CHECK BLOODWORKFLOW'
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
							select 1 
								from BLOODWORKFLOW source
								left outer join BLOODWORKFLOW Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid
														and source.test_date = destin.test_date
														and source.test_time = destin.test_time
														and source.WORKFLOW_ID =   destin.WORKFLOW_ID
														and source.MASTER_FORM_ID =   destin.MASTER_FORM_ID
														and source.ORDER_NUM =   destin.ORDER_NUM
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) or 
												(
													BINARY_CHECKSUM(source.GROUP_ACTION, source.USR_NAME_ID, 
													source.CURRENT_RECORD, convert(varchar(max), source.NOTE), 
													source.GROUP_ID)
													<> 
													BINARY_CHECKSUM(DESTIN.GROUP_ACTION, DESTIN.USR_NAME_ID, 
													DESTIN.CURRENT_RECORD, convert(varchar(max), DESTIN.NOTE), 
													DESTIN.GROUP_ID)
												)))
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE  and test_time = @Test_time 

								set @Duplicate = 0
							end


		--  R     dbo.EXM_VendorTestRef
					-- PRINT  'CHECK EXM_VendorTestRef'
		--		select EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH
		--		from EXM_VendorTestRef WHERE employee_ID = @SourceID 
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
							 select 1  , source.*, destin.* 
								from EXM_VendorTestRef source
									join dbo.EXMCDF_Record_Type RT on source.TestRecordType_ID = RT.ID
								left outer join EXM_VendorTestRef Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid
														and source.record_date = destin.record_date
														and source.record_time = destin.record_time
														and source.TestRecordType_ID =   destin.TestRecordType_ID
														and source.Vendor_ID =   destin.Vendor_ID
														and source.RefType_ID =   destin.RefType_ID
									where	RT.Name = 'BLOODSAMPLE'
											and source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.record_date = @TEST_DATE 
											and source.record_time = @TEST_TIME
											and (
													(DESTIN.employee_id is null) 
												or 
													(
														BINARY_CHECKSUM(source.REF_STR)
														<> BINARY_CHECKSUM(DESTIN.REF_STR)
													)
												)
							)
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE and test_time = @Test_time 

								set @Duplicate = 0
							end


				fetch next from TEST_Cursor into @TEST_DATE, @TEST_TIME

			end 								 

		close TEST_Cursor
		deallocate TEST_Cursor

		if @SuppressResultSets = 'NO'
			begin
				select * from #Test_ROWS
			end 
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
		while exists (
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
				select 1 from #TEST_ROWS  
--									join BLOODSAMPLE TEST on 
--											TEST.EMPLOYEE_ID = @DestinID
--											and #TEST_ROWS.TEST_DATE = TEST.TEST_DATE 
--											and coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME) = TEST.TEST_TIME
								where duplicate = 0 and datetimeconflict = 1
									and (#TEST_ROWS.TEST_DATE + coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME)
											in (select TR2.test_Date + coalesce(TR2.ALT_TEST_TIME, TR2.TEST_TIME) from #TEST_ROWS TR2
												where Insert_ID <> #TEST_ROWS.Insert_ID	)
										or #TEST_ROWS.TEST_DATE + coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME)
											in (select test_Date + test_time from BLOODSAMPLE 
													where EMPLOYEE_ID = @DestinID)
										)
						)
			begin
				update #TEST_ROWS
					set ALT_TEST_TIME = dateadd(Minute, 1, coalesce(ALT_TEST_TIME, TEST_TIME))
					from #TEST_ROWS where duplicate = 0 and DateTimeConflict = 1 
--									and (#TEST_ROWS.TEST_DATE + coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME)
--											in (select TR2.test_Date + coalesce(TR2.ALT_TEST_TIME, TR2.TEST_TIME) from #TEST_ROWS TR2
--												where Insert_ID <> #TEST_ROWS.Insert_ID	)
--										or #TEST_ROWS.TEST_DATE + coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME)
--											in (select test_Date + test_time from BLOODSAMPLE 
--													where EMPLOYEE_ID = @DestinID)
--										)
			END -- while

		if @SuppressResultSets = 'NO'
			begin
				select * from #Test_ROWS
			end 

			insert into dbo.EXM_TABLE_MERGE_LOG (EMPLOYEE_MERGE_ID, MERGE_ID, TABLE_NAME, Is_Duplicate, DateTimeConflict, Test_Date, Original_Test_Time, Modified_Test_Time)
				select @EMPLOYEE_MERGE_ID, @MERGE_ID, TABLE_NAME, DUPLICATE, DateTimeConflict, TEST_DATE, TEST_TIME, ALT_TEST_TIME
				from #Test_ROWS

			insert into  #MRG_BLOODSAMPLE (EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, INSTRUMENT_ID, LAB_ID, ESTAB_NUM, ESTAB_ID, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
				select @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE,  coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
				, MOD_USR_NAME, MOD_DATE_TIME, PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, INSTRUMENT_ID
				, LAB_ID, ESTAB_NUM, ESTAB_ID, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID
				, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID
				, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID
				, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE
				from BLOODSAMPLE TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.test_date = tr.test_date
											and TEST.test_time = tr.test_time
											and tr.duplicate = 0 	
			------------------------------------------------------------------------------------
			--   1    BLOODATTCH                          2073058421   BLOODSAMPLE     3  PERSONNEL / BLOODSAMPLE / BLOODATTCH                         BLOODATTCH / BLOODSAMPLE / PERSONNEL                        
			INSERT INTO #MRG_BLOODATTCH (EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME', PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH
			from dbo.BLOODATTCH TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.test_date = tr.test_date
											and TEST.test_time = tr.test_time
											and tr.duplicate = 0 	
			--   2    BLOODITEM                           2105058535   BLOODSAMPLE     3  PERSONNEL / BLOODSAMPLE / BLOODITEM                          BLOODITEM / BLOODSAMPLE / PERSONNEL                         
			INSERT INTO #MRG_BLOODITEM (EMPLOYEE_ID, TEST_DATE, TEST_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE
			from dbo.BLOODITEM TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.test_date = tr.test_date
											and TEST.test_time = tr.test_time
											and tr.duplicate = 0 	

			--   3    BLOODNOTE                           21575115     BLOODSAMPLE     3  PERSONNEL / BLOODSAMPLE / BLOODNOTE                          BLOODNOTE / BLOODSAMPLE / PERSONNEL                         
			INSERT INTO #MRG_BLOODNOTE (EMPLOYEE_ID, TEST_DATE, TEST_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE, NOTE_TYPE)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE, NOTE_TYPE
			from dbo.BLOODNOTE TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.test_date = tr.test_date
											and TEST.test_time = tr.test_time
											and tr.duplicate = 0 	

			--   4    BLOODRESULT                         117575457    BLOODSAMPLE     3  PERSONNEL / BLOODSAMPLE / BLOODRESULT                        BLOODRESULT / BLOODSAMPLE / PERSONNEL                       
			INSERT INTO #MRG_BLOODRESULT (EMPLOYEE_ID, TEST_DATE, TEST_TIME, TEST_ID, MOD_USR_NAME, MOD_DATE_TIME, TEST_RESULT, NOTE)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, TEST_ID, MOD_USR_NAME, MOD_DATE_TIME, TEST_RESULT, NOTE
			from dbo.BLOODRESULT TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.test_date = tr.test_date
											and TEST.test_time = tr.test_time
											and tr.duplicate = 0 	

			--   5    BLOODWORKFLOW                       565577053    BLOODSAMPLE     3  PERSONNEL / BLOODSAMPLE / BLOODWORKFLOW                      BLOODWORKFLOW / BLOODSAMPLE / PERSONNEL                     
			INSERT INTO #MRG_BLOODWORKFLOW (EMPLOYEE_ID, TEST_DATE, TEST_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, NOTE, GROUP_ID)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, NOTE, GROUP_ID
			from dbo.BLOODWORKFLOW TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.test_date = tr.test_date
											and TEST.test_time = tr.test_time
											and tr.duplicate = 0 	

			--  A     dbo.EXM_ResultAbnormalStatus		3  PERSONNEL / BLOODSAMPLE / EXM_ResultAbnormalStatus                         EXM_ResultAbnormalStatus / BLOODSAMPLE / PERSONNEL                        
			INSERT INTO #MRG_EXM_ResultAbnormalStatus (Table_Ref, Employee_ID, Test_Date, Test_Time, Column_Ref, Other_Key3, Other_Key4, StatusDescription, created, created_by, MOD_DATE_TIME, MOD_USR_NAME)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT Table_Ref, @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, Column_Ref, Other_Key3, Other_Key4, StatusDescription, created, created_by, MOD_DATE_TIME, MOD_USR_NAME
			from dbo.EXM_ResultAbnormalStatus TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.test_date = tr.test_date
											and TEST.test_time = tr.test_time
											and tr.duplicate = 0 	
						where test.Table_REF = 'BLOODRESULT'


		--  E     dbo.EXM_OptionsXref	
			INSERT INTO #MRG_EXM_OptionsXref (EMPLOYEE_ID, TEST_DATE, TEST_TIME, option_type, option_id, table_ref, BATCH_ID, other_key2, created, created_by, MOD_DATE_TIME, MOD_USR_NAME, notes, date_start, date_stop, owner)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT  @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, option_type, option_id, table_ref, BATCH_ID, other_key2, created, created_by, MOD_DATE_TIME, MOD_USR_NAME, notes, date_start, date_stop, owner
			from dbo.EXM_OptionsXref TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.test_date = tr.test_date
											and TEST.test_time = tr.test_time
											and tr.duplicate = 0 	
						where test.Table_REF = 'BLOODRESULT'


		--  R     dbo.EXM_VendorTestRef	
			INSERT INTO #MRG_EXM_VendorTestRef (TestRecordType_ID, EMPLOYEE_ID, RECORD_DATE, RECORD_TIME, Vendor_ID, RefType_ID, REF_STR, MOD_DATE_TIME, MOD_USR_NAME)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT  TestRecordType_ID, @DestinID as 'EMPLOYEE_ID', TEST.RECORD_DATE, TEST.RECORD_TIME, Vendor_ID, RefType_ID, REF_STR, MOD_DATE_TIME, MOD_USR_NAME
			from dbo.EXM_VendorTestRef TEST
						join dbo.EXMCDF_Record_Type RT on TEST.TestRecordType_ID = RT.ID
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.RECORD_DATE = tr.test_date
											and TEST.RECORD_TIME = tr.test_time
											and tr.duplicate = 0 	
					where RT.Name = 'BLOODSAMPLE'
	

			update dbo.EXM_TABLE_MERGE_LOG
				set Inserted = 1 
				where 
-- fixed 20121218 the error here would have caused other merge log records to be updated.  
				EMPLOYEE_MERGE_ID = @EMPLOYEE_MERGE_ID and	-- added 20121218 
				MERGE_ID = @MERGE_ID and					-- added 20121218
				TABLE_NAME = 'BLOODSAMPLE' and 
				IS_Duplicate = 0 and 
				Test_Date + coalesce(Modified_Test_Time, Original_Test_Time) in 
				(select Test_Date + test_time from #MRG_BLOODSAMPLE where employee_id = @DestinID)

		print '  End BLOOD: ' + convert(varchar(24), getdate(), 121)

		---------------------------------------------------------------------------------------------------
		------------------------------ CVISIT -------------------------------------------------------------
		---------------------------------------------------------------------------------------------------

		print '  Begin CVISIT: ' + convert(varchar(24), getdate(), 121)

		--   86   CVISIT                              26483173     PERSONNEL       2  PERSONNEL / CVISIT                                           CVISIT / PERSONNEL                                          
		truncate table #TEST_ROWS 
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
			
							INSERT #TEST_ROWS(TABLE_NAME, DateTimeConflict, DUPLICATE,EMPLOYEE_ID, TEST_DATE, TEST_TIME, Has_BATCHID) 
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								Select 'CVISIT'
										, case when exists (select 1 from CVISIT Dest where Dest.EMPLOYEE_ID = @DestinID and 
												Dest.VISIT_Date + Dest.VISIT_Time = T1.VISIT_Date + T1.VISIT_Time) then 1 else 0 end 'DateTimeConflict'
										, 0 as 'DUPLICATE', @SourceID as 'EMPLOYEE_ID', VISIT_Date, VISIT_Time, '1' as Has_BATCHID
									from 
									(Select --EMPLOYEE_ID, 
											VISIT_DATE, VISIT_TIME
											--, MOD_USR_NAME, MOD_DATE_TIME
											, BINARY_CHECKSUM(RETURN_VISIT, OCC_VISIT, PURPOSE_ID, DISPOSITION_ID
											--, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID
											--, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID
											, REPORT_ESTAB_NUM, REPORT_ESTAB_ID, CASE_NUMBER, PRIMARY_PROVIDER_ID
											, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, FOLLOWUP_PROVIDER_ID
											, TEMP_F, WEIGHT, WEIGHT_UNIT_ID, SMOKER, TEMP_C, HEIGHT, HEIGHT_UNIT_ID
											, BMI, PHYSICAL_TIME
											, convert(varchar(max),ALLERGIES) , convert(varchar(max),MEDICATION)
											--, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME
											, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, convert(varchar(max),REVIEW_NOTE) 
											, T0, T1, T2
											) 'CHKSUM'
										from CVISIT where employee_ID = @SourceID
									except 
									Select  --EMPLOYEE_ID, 
											VISIT_DATE, VISIT_TIME
											--, MOD_USR_NAME, MOD_DATE_TIME
											, BINARY_CHECKSUM(RETURN_VISIT, OCC_VISIT, PURPOSE_ID, DISPOSITION_ID
											--, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID
											--, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID
											, REPORT_ESTAB_NUM, REPORT_ESTAB_ID, CASE_NUMBER, PRIMARY_PROVIDER_ID
											, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, FOLLOWUP_PROVIDER_ID
											, TEMP_F, WEIGHT, WEIGHT_UNIT_ID, SMOKER, TEMP_C, HEIGHT, HEIGHT_UNIT_ID
											, BMI, PHYSICAL_TIME
											, convert(varchar(max),ALLERGIES) , convert(varchar(max),MEDICATION)
											--, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME
											, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, convert(varchar(max),REVIEW_NOTE) 
											, T0, T1, T2
											) 'CHKSUM'
										from CVISIT where employee_ID = @DestinID) T1
									UNION 
								Select 'CVISIT'
										, case when exists (select 1 from CVISIT Dest where Dest.EMPLOYEE_ID = @DestinID and 
												Dest.VISIT_Date + Dest.VISIT_Time = T2.VISIT_Date + T2.VISIT_Time) then 1 else 0 end 'DateTimeConflict'
										, 1 as 'DUPLICATE', @SourceID as 'EMPLOYEE_ID', VISIT_Date, VISIT_Time, '1' as Has_BATCHID
									from 
									(Select --EMPLOYEE_ID, 
											VISIT_DATE, VISIT_TIME
											--, MOD_USR_NAME, MOD_DATE_TIME
											, BINARY_CHECKSUM(RETURN_VISIT, OCC_VISIT, PURPOSE_ID, DISPOSITION_ID
											--, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID
											--, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID
											, REPORT_ESTAB_NUM, REPORT_ESTAB_ID, CASE_NUMBER, PRIMARY_PROVIDER_ID
											, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, FOLLOWUP_PROVIDER_ID
											, TEMP_F, WEIGHT, WEIGHT_UNIT_ID, SMOKER, TEMP_C, HEIGHT, HEIGHT_UNIT_ID
											, BMI, PHYSICAL_TIME
											, convert(varchar(max),ALLERGIES) , convert(varchar(max),MEDICATION)
											--, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME
											, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, convert(varchar(max),REVIEW_NOTE) 
											, T0, T1, T2
											) 'CHKSUM'
										from CVISIT where employee_ID = @SourceID
										INTERSECT  
									Select  --EMPLOYEE_ID, 
											VISIT_DATE, VISIT_TIME
											--, MOD_USR_NAME, MOD_DATE_TIME
											, BINARY_CHECKSUM(RETURN_VISIT, OCC_VISIT, PURPOSE_ID, DISPOSITION_ID
											--, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID
											--, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID
											, REPORT_ESTAB_NUM, REPORT_ESTAB_ID, CASE_NUMBER, PRIMARY_PROVIDER_ID
											, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, FOLLOWUP_PROVIDER_ID
											, TEMP_F, WEIGHT, WEIGHT_UNIT_ID, SMOKER, TEMP_C, HEIGHT, HEIGHT_UNIT_ID
											, BMI, PHYSICAL_TIME
											, convert(varchar(max),ALLERGIES) , convert(varchar(max),MEDICATION)
											--, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME
											, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, convert(varchar(max),REVIEW_NOTE) 
											, T0, T1, T2
											) 'CHKSUM'
										from CVISIT where employee_ID = @DestinID) T2 

		--select * from #TEST_ROWS

		declare TEST_Cursor cursor for select TEST_DATE, TEST_TIME
		 from #TEST_ROWS where duplicate = 1

		open TEST_Cursor

		fetch next from TEST_Cursor into @TEST_DATE, @TEST_TIME
		while @@Fetch_status = 0 
			begin 
								set @Duplicate = 1

		--  A     dbo.EXM_ResultAbnormalStatus		
					-- PRINT  'CHECK EXM_ResultAbnormalStatus'
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
							 select 1 --, source.*, destin.* 
								from EXM_ResultAbnormalStatus source
								left outer join EXM_ResultAbnormalStatus Destin on 
														source.test_date = destin.test_date
														and source.test_time = destin.test_time
														and source.Table_Ref = Destin.Table_Ref
														and source.Column_Ref = Destin.Column_Ref
														and source.Other_Key3 = Destin.Other_Key3
														and source.Other_Key4 = Destin.Other_Key4
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and source.Table_Ref = 'CVISIT'
											and ((DESTIN.employee_id is null) or 
												(
													BINARY_CHECKSUM(source.StatusDescription) 
													<> BINARY_CHECKSUM(destin.StatusDescription)
												)))
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE and test_time = @Test_time 

								set @Duplicate = 0
							end


		--  E     dbo.EXM_OptionsXref	
		-- select distinct table_ref from dbo.EXM_OptionsXref order by table_ref
		--	BLOODRESULT CVISIT ECG SPIROMETRY URINERESULT VISION XRAY
					-- PRINT  'CHECK EXM_OptionsXref'
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
		-- select distinct table_ref from EXM_OptionsXref 
		-- BLOODRESULT, CVISIT, ECG, ILOX, RESPFIT, SPIROMETRY, URINERESULT, VISION, XRAY,
							 select 1 --, source.*, destin.* 
								from EXM_OptionsXref source
								left outer join EXM_OptionsXref Destin on 
														source.test_date = destin.test_date
														and source.test_time = destin.test_time
														and source.Table_Ref = Destin.Table_Ref
														and source.OPTION_TYPE = Destin.OPTION_TYPE
														and source.OPTION_ID = Destin.OPTION_ID
														and coalesce(source.Other_Key2, '') = coalesce(Destin.Other_Key2, '')
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and source.Table_Ref = 'CVISIT'
											and ((DESTIN.employee_id is null) or 
												(
													BINARY_CHECKSUM(source.created, source.created_by, 
													source.notes, source.date_start, 
													source.date_stop, source.owner)
													<> BINARY_CHECKSUM(destin.created, destin.created_by, 
													destin.notes, destin.date_start, 
													destin.date_stop, destin.owner)
												)) )
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE and test_time = @Test_time 

								set @Duplicate = 0
							end

		--   6    CVISATTCH                           789577851    CVISIT          3  PERSONNEL / CVISIT / CVISATTCH                               CVISATTCH / CVISIT / PERSONNEL                              
					-- PRINT  'CHECK CVISATTCH'
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
							 select 1 -- , source.*, destin.* 
								from CVISATTCH source
								left outer join CVISATTCH Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid
														and source.VISIT_date = destin.VISIT_date
														and source.VISIT_time = destin.VISIT_time
		--												and source.page_id =   destin.page_id
														and BINARY_CHECKSUM(source.FILE_SOURCE, source.DESCRIPTION)
														= BINARY_CHECKSUM(DESTIN.FILE_SOURCE, DESTIN.DESCRIPTION)

									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.VISIT_date = @TEST_DATE 
											and source.VISIT_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) or 
												(
													BINARY_CHECKSUM(convert(varbinary(max), source.INTERNAL_ATTCH))
													<> BINARY_CHECKSUM(convert(varbinary(max), destin.INTERNAL_ATTCH))
												)))
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE and test_time = @Test_time 

								set @Duplicate = 0
							end

		--   7    CVISDIAGNOSIS                       821577965    CVISIT          3  PERSONNEL / CVISIT / CVISDIAGNOSIS                           CVISDIAGNOSIS / CVISIT / PERSONNEL                          
					-- PRINT  'CHECK CVISDIAGNOSIS'
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
							 select 1 -- , source.*, destin.* 
								from CVISDIAGNOSIS source
								left outer join CVISDIAGNOSIS Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid
														and source.VISIT_date = destin.VISIT_date
														and source.VISIT_time = destin.VISIT_time
														and source.DIAGNOSIS_id =   destin.DIAGNOSIS_id
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.VISIT_date = @TEST_DATE 
											and source.VISIT_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) ))
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE and test_time = @Test_time 

								set @Duplicate = 0
							end
		--   8    CVISITEM                            1269579561   CVISIT          3  PERSONNEL / CVISIT / CVISITEM                                CVISITEM / CVISIT / PERSONNEL                               
					-- PRINT  'CHECK CVISITEM'
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								select 1 
								from CVISITEM source
								left outer join CVISITEM Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid												
														and source.VISIT_date		= destin.VISIT_date
														and source.VISIT_time		= destin.VISIT_time
														and source.ITEM_ID			=   destin.ITEM_ID
														and source.MASTER_FORM_ID	=   destin.MASTER_FORM_ID
														and source.USER_FORM_ID		=   destin.USER_FORM_ID	
														and source.EFFECTIVE_DATE	=   destin.EFFECTIVE_DATE
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.VISIT_date = @TEST_DATE 
											and source.VISIT_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) or 
												(
													BINARY_CHECKSUM(source.DATA_VALUE) <> BINARY_CHECKSUM(destin.DATA_VALUE)
												)))
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE  and test_time = @Test_time 

								set @Duplicate = 0
							end
		--   9    CVISNOTE                            1397580017   CVISIT          3  PERSONNEL / CVISIT / CVISNOTE                                CVISNOTE / CVISIT / PERSONNEL                               
					-- PRINT  'CHECK CVISNOTE'
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								select 1 
								from CVISNOTE source
								left outer join CVISNOTE Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid
														and source.VISIT_date = destin.VISIT_date
														and source.VISIT_time = destin.VISIT_time
														and source.CREATE_DATE =   destin.CREATE_DATE
														and source.CREATE_TIME =   destin.CREATE_TIME
														and source.USR_NAME_ID =   destin.USR_NAME_ID
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.VISIT_date = @TEST_DATE 
											and source.VISIT_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) or 
												(
													BINARY_CHECKSUM(convert(varchar(max), source.NOTE), source.NOTE_TYPE)
													<> BINARY_CHECKSUM(convert(varchar(max), destin.NOTE), destin.NOTE_TYPE)
												)) )
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE  and test_time = @Test_time 

								set @Duplicate = 0
							end		
		--   10   CVISSERVICE                         1429580131   CVISIT          3  PERSONNEL / CVISIT / CVISSERVICE                             CVISSERVICE / CVISIT / PERSONNEL                            
					-- PRINT  'CHECK CVISSERVICE'
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								select 1 
								from CVISSERVICE source
								left outer join CVISSERVICE Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid
														and source.VISIT_date = destin.VISIT_date
														and source.VISIT_time = destin.VISIT_time
														and source.ESTAB_NUM =   destin.ESTAB_NUM
														and source.ESTAB_ID =   destin.ESTAB_ID
														and source.SERVICE_ID =   destin.SERVICE_ID
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.VISIT_date = @TEST_DATE 
											and source.VISIT_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) or 
												( 
													BINARY_CHECKSUM(source.QUANTITY, 
													source.SERVICE_TIME, source.PROVIDER_ID, 
													source.BILLING_STATUS, convert(varchar(max), source.NOTE))
													<> BINARY_CHECKSUM(DESTIN.QUANTITY, 
													DESTIN.SERVICE_TIME, DESTIN.PROVIDER_ID, 
													DESTIN.BILLING_STATUS, convert(varchar(max), DESTIN.NOTE))
												)))
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE  and test_time = @Test_time 

								set @Duplicate = 0
							end
		--   11   CVISVITAL                           1477580302   CVISIT          3  PERSONNEL / CVISIT / CVISVITAL                               CVISVITAL / CVISIT / PERSONNEL                              
					-- PRINT  'CHECK CVISVITAL'
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								select 1 --, *
								from CVISVITAL source
								left outer join CVISVITAL Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid
														and source.VISIT_date = destin.VISIT_date
														and source.VISIT_time = destin.VISIT_time
														and source.VITAL_time = destin.VITAL_time
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.VISIT_date = @TEST_DATE 
											and source.VISIT_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) or 
												(
													BINARY_CHECKSUM(
													source.PULSE, source.BP_LEFT_SYSTOLIC, 
													source.BP_LEFT_DIASTOLIC, source.CONDITION, 
													source.RESPIRATION, source.BP_RIGHT_SYSTOLIC, 
													source.BP_RIGHT_DIASTOLIC, source.POSITION)
													<> BINARY_CHECKSUM(
													DESTIN.PULSE, DESTIN.BP_LEFT_SYSTOLIC, 
													DESTIN.BP_LEFT_DIASTOLIC, DESTIN.CONDITION, 
													DESTIN.RESPIRATION, DESTIN.BP_RIGHT_SYSTOLIC, 
													DESTIN.BP_RIGHT_DIASTOLIC, DESTIN.POSITION)
												)) )
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE  and test_time = @Test_time 

								set @Duplicate = 0
							end


		--   12   CVISWORKFLOW                        1509580416   CVISIT          3  PERSONNEL / CVISIT / CVISWORKFLOW                            CVISWORKFLOW / CVISIT / PERSONNEL                           
					-- PRINT  'CHECK CVISWORKFLOW'
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								select 1 --, *
								from CVISWORKFLOW source
								left outer join CVISWORKFLOW Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid
														and source.VISIT_date = destin.VISIT_date
														and source.VISIT_time = destin.VISIT_time
														and source.WORKFLOW_ID =   destin.WORKFLOW_ID
														and source.MASTER_FORM_ID =   destin.MASTER_FORM_ID
														and source.ORDER_NUM =   destin.ORDER_NUM
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.VISIT_date = @TEST_DATE 
											and source.VISIT_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) or 
												(
													BINARY_CHECKSUM(source.GROUP_ACTION, source.USR_NAME_ID, 
													source.CURRENT_RECORD, convert(varchar(max), source.NOTE), source.GROUP_ID)
													<> BINARY_CHECKSUM(DESTIN.GROUP_ACTION, DESTIN.USR_NAME_ID, 
													DESTIN.CURRENT_RECORD, convert(varchar(max), DESTIN.NOTE), DESTIN.GROUP_ID)
												)) )
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE  and test_time = @Test_time 

								set @Duplicate = 0
							end

		--   22   EXM_CVisit                          278344106    CVISIT          3  PERSONNEL / CVISIT / EXM_CVisit                              EXM_CVisit / CVISIT / PERSONNEL                             
					-- PRINT  'CHECK EXM_CVisit'
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								select 1 --, *
								from EXM_CVisit source
								left outer join EXM_CVisit Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid
														and source.VISIT_date = destin.VISIT_date
														and source.VISIT_time = destin.VISIT_time
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.VISIT_date = @TEST_DATE 
											and source.VISIT_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) or 
												(
													BINARY_CHECKSUM(source.Frame_Size, source.Body_Mass_Index, source.Ideal_Weight_Index, 
													source.Ideal_Weight_Difference, source.Ideal_Weight_Difference_Percent, 
													source.Systolic_Calculated, source.Diastolic_Calculated, 
													source.BP_Calculated_Unit_ID, source.Pulse_Calculated, 
													source.Pulse_Calculated_Unit_ID, source.Respiration_Calculated, 
													source.Condition_Calculated, source.Position_Calculated)
													<> BINARY_CHECKSUM(DESTIN.Frame_Size, DESTIN.Body_Mass_Index, DESTIN.Ideal_Weight_Index, 
													DESTIN.Ideal_Weight_Difference, DESTIN.Ideal_Weight_Difference_Percent, 
													DESTIN.Systolic_Calculated, DESTIN.Diastolic_Calculated, 
													DESTIN.BP_Calculated_Unit_ID, DESTIN.Pulse_Calculated, 
													DESTIN.Pulse_Calculated_Unit_ID, DESTIN.Respiration_Calculated, 
													DESTIN.Condition_Calculated, DESTIN.Position_Calculated)
													)) )
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE  and test_time = @Test_time 

								set @Duplicate = 0
							end




		--  R     dbo.EXM_VendorTestRef
					-- PRINT  'CHECK EXM_VendorTestRef'
		--		select EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH
		--		from EXM_VendorTestRef WHERE employee_ID = @SourceID 
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
							 select 1  --, source.*, destin.* 
								from EXM_VendorTestRef source
									join dbo.EXMCDF_Record_Type RT on source.TestRecordType_ID = RT.ID
								left outer join EXM_VendorTestRef Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid
														and source.record_date = destin.record_date
														and source.record_time = destin.record_time
														and source.TestRecordType_ID =   destin.TestRecordType_ID
														and source.Vendor_ID =   destin.Vendor_ID
														and source.RefType_ID =   destin.RefType_ID
									where	RT.Name = 'CVISIT'
											and source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.record_date = @TEST_DATE 
											and source.record_time = @TEST_TIME
											and (
													(DESTIN.employee_id is null) 
												or 
													(
														BINARY_CHECKSUM(source.REF_STR)
														<> BINARY_CHECKSUM(DESTIN.REF_STR)
													)
												)
							)
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE and test_time = @Test_time 

								set @Duplicate = 0
							end

				fetch next from TEST_Cursor into @TEST_DATE, @TEST_TIME

			end 								 

		close TEST_Cursor
		deallocate TEST_Cursor

		if @SuppressResultSets = 'NO'
			begin
				select * from #Test_ROWS
			end 
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
		while exists (select 1 from #TEST_ROWS  
--									join CVISIT TEST on 
--											TEST.EMPLOYEE_ID = @DestinID
--											and #TEST_ROWS.TEST_DATE = TEST.VISIT_DATE 
--											and coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME) = TEST.VISIT_TIME
								where duplicate = 0 and datetimeconflict = 1
									and (#TEST_ROWS.TEST_DATE + coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME)
											in (select TR2.test_Date + coalesce(TR2.ALT_TEST_TIME, TR2.TEST_TIME) from #TEST_ROWS TR2
												where Insert_ID <> #TEST_ROWS.Insert_ID	)
										or #TEST_ROWS.TEST_DATE + coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME)
											in (select VISIT_Date + VISIT_time from CVISIT 
													where EMPLOYEE_ID = @DestinID)
										)
					)
			begin
				update #TEST_ROWS
					set ALT_TEST_TIME = dateadd(Minute, 1, coalesce(ALT_TEST_TIME, TEST_TIME))
					from #TEST_ROWS where duplicate = 0 and DateTimeConflict = 1 
--									and (#TEST_ROWS.TEST_DATE + coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME)
--											in (select TR2.test_Date + coalesce(TR2.ALT_TEST_TIME, TR2.TEST_TIME) from #TEST_ROWS TR2
--												where Insert_ID <> #TEST_ROWS.Insert_ID	)
--										or #TEST_ROWS.TEST_DATE + coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME)
--											in (select VISIT_Date + VISIT_time from CVISIT 
--													where EMPLOYEE_ID = @DestinID)
--										)

			END -- while

		if @SuppressResultSets = 'NO'
			begin
				select * from #Test_ROWS
			end 

			insert into dbo.EXM_TABLE_MERGE_LOG (EMPLOYEE_MERGE_ID, MERGE_ID, TABLE_NAME, Is_Duplicate, DateTimeConflict, Test_Date, Original_Test_Time, Modified_Test_Time)
				select @EMPLOYEE_MERGE_ID, @MERGE_ID, TABLE_NAME, DUPLICATE, DateTimeConflict, TEST_DATE, TEST_TIME, ALT_TEST_TIME
				from #Test_ROWS


		--   86   CVISIT                              26483173     PERSONNEL       2  PERSONNEL / CVISIT                                           CVISIT / PERSONNEL                                          
			insert into  #MRG_CVISIT (EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, MOD_USR_NAME, MOD_DATE_TIME, RETURN_VISIT, OCC_VISIT, PURPOSE_ID, DISPOSITION_ID, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, REPORT_ESTAB_NUM, REPORT_ESTAB_ID, CASE_NUMBER, PRIMARY_PROVIDER_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, FOLLOWUP_PROVIDER_ID, TEMP_F, WEIGHT, WEIGHT_UNIT_ID, SMOKER, TEMP_C, HEIGHT, HEIGHT_UNIT_ID, BMI, PHYSICAL_TIME, ALLERGIES, MEDICATION, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE, T0, T1, T2
								)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
				select @DestinID as 'EMPLOYEE_ID', TEST.VISIT_DATE,  coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'VISIT_TIME'
						, MOD_USR_NAME, MOD_DATE_TIME, RETURN_VISIT, OCC_VISIT, PURPOSE_ID, DISPOSITION_ID
						, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID
						, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID
						, REPORT_ESTAB_NUM, REPORT_ESTAB_ID, CASE_NUMBER, PRIMARY_PROVIDER_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE
						, FOLLOWUP_PROVIDER_ID, TEMP_F, WEIGHT, WEIGHT_UNIT_ID, SMOKER, TEMP_C, HEIGHT, HEIGHT_UNIT_ID, BMI
						, PHYSICAL_TIME, ALLERGIES, MEDICATION, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME
						, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE, T0, T1, T2
				from CVISIT TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.VISIT_date = tr.test_date
											and TEST.VISIT_time = tr.test_time
											and tr.duplicate = 0 	
			------------------------------------------------------------------------------------

		--   6    CVISATTCH                           789577851    CVISIT          3  PERSONNEL / CVISIT / CVISATTCH                               CVISATTCH / CVISIT / PERSONNEL                              
			INSERT INTO #MRG_CVISATTCH (EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.VISIT_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME', PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH
			from dbo.CVISATTCH TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.VISIT_DATE = tr.test_date
											and TEST.VISIT_TIME = tr.test_time
											and tr.duplicate = 0 	

		--   7    CVISDIAGNOSIS                       821577965    CVISIT          3  PERSONNEL / CVISIT / CVISDIAGNOSIS                           CVISDIAGNOSIS / CVISIT / PERSONNEL                          
			INSERT INTO #MRG_CVISDIAGNOSIS (EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, DIAGNOSIS_ID, MOD_USR_NAME, MOD_DATE_TIME)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.VISIT_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, DIAGNOSIS_ID, MOD_USR_NAME, MOD_DATE_TIME
			from dbo.CVISDIAGNOSIS TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.VISIT_DATE = tr.test_date
											and TEST.VISIT_TIME = tr.test_time
											and tr.duplicate = 0 
		--   8    CVISITEM                            1269579561   CVISIT          3  PERSONNEL / CVISIT / CVISITEM                                CVISITEM / CVISIT / PERSONNEL                               
			INSERT INTO #MRG_CVISITEM (EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.VISIT_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE
			from dbo.CVISITEM TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.VISIT_DATE = tr.test_date
											and TEST.VISIT_TIME = tr.test_time
											and tr.duplicate = 0 	

		--   9    CVISNOTE                            1397580017   CVISIT          3  PERSONNEL / CVISIT / CVISNOTE                                CVISNOTE / CVISIT / PERSONNEL                               
			INSERT INTO #MRG_CVISNOTE (EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE, NOTE_TYPE)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.VISIT_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE, NOTE_TYPE
			from dbo.CVISNOTE TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.VISIT_DATE = tr.test_date
											and TEST.VISIT_TIME = tr.test_time
											and tr.duplicate = 0 	

		--   10   CVISSERVICE                         1429580131   CVISIT          3  PERSONNEL / CVISIT / CVISSERVICE                             CVISSERVICE / CVISIT / PERSONNEL                            
			INSERT INTO #MRG_CVISSERVICE (EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, ESTAB_NUM, ESTAB_ID, SERVICE_ID, MOD_USR_NAME, MOD_DATE_TIME, QUANTITY, SERVICE_TIME, PROVIDER_ID, BILLING_STATUS, NOTE)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.VISIT_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, ESTAB_NUM, ESTAB_ID, SERVICE_ID, MOD_USR_NAME, MOD_DATE_TIME, QUANTITY, SERVICE_TIME, PROVIDER_ID, BILLING_STATUS, NOTE
			from dbo.CVISSERVICE TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.VISIT_DATE = tr.test_date
											and TEST.VISIT_TIME = tr.test_time
											and tr.duplicate = 0 	
		--   11   CVISVITAL                           1477580302   CVISIT          3  PERSONNEL / CVISIT / CVISVITAL                               CVISVITAL / CVISIT / PERSONNEL                              
			INSERT INTO #MRG_CVISVITAL (EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, VITAL_TIME, MOD_USR_NAME, MOD_DATE_TIME, PULSE, BP_LEFT_SYSTOLIC, BP_LEFT_DIASTOLIC, CONDITION, RESPIRATION, BP_RIGHT_SYSTOLIC, BP_RIGHT_DIASTOLIC, POSITION)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.VISIT_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, VITAL_TIME, MOD_USR_NAME, MOD_DATE_TIME, PULSE, BP_LEFT_SYSTOLIC, BP_LEFT_DIASTOLIC, CONDITION, RESPIRATION, BP_RIGHT_SYSTOLIC, BP_RIGHT_DIASTOLIC, POSITION
			from dbo.CVISVITAL TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.VISIT_DATE = tr.test_date
											and TEST.VISIT_TIME = tr.test_time
											and tr.duplicate = 0 	

		--   12   CVISWORKFLOW                        1509580416   CVISIT          3  PERSONNEL / CVISIT / CVISWORKFLOW                            CVISWORKFLOW / CVISIT / PERSONNEL                           
			INSERT INTO #MRG_CVISWORKFLOW (EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, NOTE, GROUP_ID)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.VISIT_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, NOTE, GROUP_ID
			from dbo.CVISWORKFLOW TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.VISIT_DATE = tr.test_date
											and TEST.VISIT_TIME = tr.test_time
											and tr.duplicate = 0 	

		--   22   EXM_CVisit                          278344106    CVISIT          3  PERSONNEL / CVISIT / EXM_CVisit                              EXM_CVisit / CVISIT / PERSONNEL                             
			INSERT INTO #MRG_EXM_CVisit (EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, BATCH_ID, MOD_USR_NAME, MOD_DATE_TIME, Frame_Size, Body_Mass_Index, Ideal_Weight_Index, Ideal_Weight_Difference, Ideal_Weight_Difference_Percent, Systolic_Calculated, Diastolic_Calculated, BP_Calculated_Unit_ID, Pulse_Calculated, Pulse_Calculated_Unit_ID, Respiration_Calculated, Condition_Calculated, Position_Calculated)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.VISIT_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, BATCH_ID, MOD_USR_NAME, MOD_DATE_TIME, Frame_Size, Body_Mass_Index, Ideal_Weight_Index, Ideal_Weight_Difference, Ideal_Weight_Difference_Percent, Systolic_Calculated, Diastolic_Calculated, BP_Calculated_Unit_ID, Pulse_Calculated, Pulse_Calculated_Unit_ID, Respiration_Calculated, Condition_Calculated, Position_Calculated
			from dbo.EXM_CVisit TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.VISIT_DATE = tr.test_date
											and TEST.VISIT_TIME = tr.test_time
											and tr.duplicate = 0 	

			--  A     dbo.EXM_ResultAbnormalStatus		
			INSERT INTO #MRG_EXM_ResultAbnormalStatus (Table_Ref, Employee_ID, TEST_DATE, TEST_TIME, Column_Ref, Other_Key3, Other_Key4, StatusDescription, created, created_by, MOD_DATE_TIME, MOD_USR_NAME)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT Table_Ref, @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, Column_Ref, Other_Key3, Other_Key4, StatusDescription, created, created_by, MOD_DATE_TIME, MOD_USR_NAME
			from dbo.EXM_ResultAbnormalStatus TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.TEST_DATE = tr.test_date
											and TEST.TEST_TIME = tr.test_time
											and tr.duplicate = 0 	
						where test.Table_REF = 'CVISIT'

		--  E     dbo.EXM_OptionsXref	
			INSERT INTO #MRG_EXM_OptionsXref (EMPLOYEE_ID, TEST_DATE, TEST_TIME, option_type, option_id, table_ref, BATCH_ID, other_key2, created, created_by, MOD_DATE_TIME, MOD_USR_NAME, notes, date_start, date_stop, owner)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, option_type, option_id, table_ref, BATCH_ID, other_key2, created, created_by, MOD_DATE_TIME, MOD_USR_NAME, notes, date_start, date_stop, owner
			from dbo.EXM_OptionsXref TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.test_date = tr.test_date
											and TEST.test_time = tr.test_time
											and tr.duplicate = 0 	
						where test.Table_REF = 'CVISIT'

		--  R     dbo.EXM_VendorTestRef	
			INSERT INTO #MRG_EXM_VendorTestRef (TestRecordType_ID, EMPLOYEE_ID, RECORD_DATE, RECORD_TIME, Vendor_ID, RefType_ID, REF_STR, MOD_DATE_TIME, MOD_USR_NAME)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT  TestRecordType_ID, @DestinID as 'EMPLOYEE_ID', TEST.RECORD_DATE, TEST.RECORD_TIME, Vendor_ID, RefType_ID, REF_STR, MOD_DATE_TIME, MOD_USR_NAME
			from dbo.EXM_VendorTestRef TEST
						join dbo.EXMCDF_Record_Type RT on TEST.TestRecordType_ID = RT.ID
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.RECORD_DATE = tr.test_date
											and TEST.RECORD_TIME = tr.test_time
											and tr.duplicate = 0 	
					where RT.Name = 'CVISIT'
	
			update dbo.EXM_TABLE_MERGE_LOG
				set Inserted = 1 
				where 
-- fixed 20121218 the error here would have caused other merge log records to be updated.  
				EMPLOYEE_MERGE_ID = @EMPLOYEE_MERGE_ID and	-- added 20121218 
				MERGE_ID = @MERGE_ID and					-- added 20121218
				TABLE_NAME = 'CVISIT' and 
				IS_Duplicate = 0 and 
				Test_Date + coalesce(Modified_Test_Time, Original_Test_Time) in 
				(select VISIT_Date + VISIT_time from #MRG_CVISIT where employee_id = @DestinID)


		print '  End CVISIT: ' + convert(varchar(24), getdate(), 121)

		---------------------------------------------------------------------------------------------------
		------------------------------ CVISMEDPROB --------------------------------------------------------
		---------------------------------------------------------------------------------------------------

		print '  Begin CVISMEDPROB: ' + convert(varchar(24), getdate(), 121)

		--   87   CVISMEDPROB                         458484712    PERSONNEL       2  PERSONNEL / CVISMEDPROB                                      CVISMEDPROB / PERSONNEL                                     
		truncate table #TEST_ROWS 
				
							INSERT #TEST_ROWS(TABLE_NAME, DateTimeConflict, DUPLICATE,EMPLOYEE_ID, TEST_DATE, TEST_TIME, Has_BATCHID) 
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								Select 'CVISMEDPROB'
										, case when exists (select 1 from CVISMEDPROB Dest where Dest.EMPLOYEE_ID = @DestinID and 
												Dest.VISIT_Date + Dest.VISIT_Time = T1.VISIT_Date + T1.VISIT_Time) then 1 else 0 end 'DateTimeConflict'
										, 0 as 'DUPLICATE', @SourceID as 'EMPLOYEE_ID', VISIT_Date, VISIT_Time, '1' as Has_BATCHID
									from 
									(Select -- EMPLOYEE_ID, 
											VISIT_DATE, VISIT_TIME
											, BINARY_CHECKSUM(PROBLEM_ID
											-- , MOD_USR_NAME, MOD_DATE_TIME
											, IS_CVISIT, IDENTIFIED_DATE, RESOLVED_DATE, LONG_TERM
											, OCCUPATIONAL, convert(varchar(max), DESCRIPTION) 
											, convert(varchar(max), SOAP_SUBJECTIVE) , convert(varchar(max), SOAP_OBJECTIVE) 
											, convert(varchar(max), SOAP_ASSESSMENT) , convert(varchar(max), SOAP_PLAN) 
											, convert(varchar(max), DISPOSITION), FOLLOWUP_DUE_DATE
											, PROVIDER_EMPLOYEE_ID, FOLLOWUP_DONE_DATE
											--, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME
											, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, convert(varchar(max), REVIEW_NOTE)) 'CHKSUM'
										from CVISMEDPROB where employee_ID = @SourceID
									except 
									Select -- EMPLOYEE_ID, 
											VISIT_DATE, VISIT_TIME
											, BINARY_CHECKSUM(PROBLEM_ID
											-- , MOD_USR_NAME, MOD_DATE_TIME
											, IS_CVISIT, IDENTIFIED_DATE, RESOLVED_DATE, LONG_TERM
											, OCCUPATIONAL, convert(varchar(max), DESCRIPTION) 
											, convert(varchar(max), SOAP_SUBJECTIVE) , convert(varchar(max), SOAP_OBJECTIVE) 
											, convert(varchar(max), SOAP_ASSESSMENT) , convert(varchar(max), SOAP_PLAN) 
											, convert(varchar(max), DISPOSITION), FOLLOWUP_DUE_DATE
											, PROVIDER_EMPLOYEE_ID, FOLLOWUP_DONE_DATE
											--, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME
											, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, convert(varchar(max), REVIEW_NOTE)) 'CHKSUM'
										from CVISMEDPROB where employee_ID = @DestinID) T1
									UNION 
								Select 'CVISMEDPROB'
										, case when exists (select 1 from CVISMEDPROB Dest where Dest.EMPLOYEE_ID = @DestinID and 
												Dest.VISIT_Date + Dest.VISIT_Time = T2.VISIT_Date + T2.VISIT_Time) then 1 else 0 end 'DateTimeConflict'
										, 1 as 'DUPLICATE', @SourceID as 'EMPLOYEE_ID', VISIT_Date, VISIT_Time, '1' as Has_BATCHID
									from 
									(Select -- EMPLOYEE_ID, 
											VISIT_DATE, VISIT_TIME
											, BINARY_CHECKSUM(PROBLEM_ID
											-- , MOD_USR_NAME, MOD_DATE_TIME
											, IS_CVISIT, IDENTIFIED_DATE, RESOLVED_DATE, LONG_TERM
											, OCCUPATIONAL, convert(varchar(max), DESCRIPTION) 
											, convert(varchar(max), SOAP_SUBJECTIVE) , convert(varchar(max), SOAP_OBJECTIVE) 
											, convert(varchar(max), SOAP_ASSESSMENT) , convert(varchar(max), SOAP_PLAN) 
											, convert(varchar(max), DISPOSITION), FOLLOWUP_DUE_DATE
											, PROVIDER_EMPLOYEE_ID, FOLLOWUP_DONE_DATE
											--, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME
											, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, convert(varchar(max), REVIEW_NOTE)) 'CHKSUM'
										from CVISMEDPROB where employee_ID = @SourceID
										INTERSECT  
									Select -- EMPLOYEE_ID, 
											VISIT_DATE, VISIT_TIME
											, BINARY_CHECKSUM(PROBLEM_ID
											-- , MOD_USR_NAME, MOD_DATE_TIME
											, IS_CVISIT, IDENTIFIED_DATE, RESOLVED_DATE, LONG_TERM
											, OCCUPATIONAL, convert(varchar(max), DESCRIPTION) 
											, convert(varchar(max), SOAP_SUBJECTIVE) , convert(varchar(max), SOAP_OBJECTIVE) 
											, convert(varchar(max), SOAP_ASSESSMENT) , convert(varchar(max), SOAP_PLAN) 
											, convert(varchar(max), DISPOSITION), FOLLOWUP_DUE_DATE
											, PROVIDER_EMPLOYEE_ID, FOLLOWUP_DONE_DATE
											--, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME
											, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, convert(varchar(max), REVIEW_NOTE)) 'CHKSUM'
										from CVISMEDPROB where employee_ID = @DestinID) T2 

		--select * from #TEST_ROWS

		declare TEST_Cursor cursor for select TEST_DATE, TEST_TIME
		 from #TEST_ROWS where duplicate = 1

		open TEST_Cursor

		fetch next from TEST_Cursor into @TEST_DATE, @TEST_TIME
		while @@Fetch_status = 0 
			begin 
								set @Duplicate = 1

		--   13   CVMPROBATTCH                        1557580587   CVISMEDPROB     3  PERSONNEL / CVISMEDPROB / CVMPROBATTCH                       CVMPROBATTCH / CVISMEDPROB / PERSONNEL                      
					-- PRINT  'CHECK CVMPROBATTCH'
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
							 select 1 -- , source.*, destin.* 
								from CVMPROBATTCH source
								left outer join CVMPROBATTCH Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid
														and source.VISIT_date = destin.VISIT_date
														and source.VISIT_time = destin.VISIT_time
														and source.PROBLEM_id =   destin.PROBLEM_id
		--												and source.page_id =   destin.page_id
														and BINARY_CHECKSUM(source.FILE_SOURCE, source.DESCRIPTION)
														= BINARY_CHECKSUM(DESTIN.FILE_SOURCE, DESTIN.DESCRIPTION)
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.VISIT_date = @TEST_DATE 
											and source.VISIT_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) or 
												(
													BINARY_CHECKSUM(convert(varbinary(max), source.INTERNAL_ATTCH))
													<> BINARY_CHECKSUM(convert(varbinary(max), DESTIN.INTERNAL_ATTCH))
												)))
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE and test_time = @Test_time 

								set @Duplicate = 0
							end

		--   14   CVMPROBITEM                         1589580701   CVISMEDPROB     3  PERSONNEL / CVISMEDPROB / CVMPROBITEM                        CVMPROBITEM / CVISMEDPROB / PERSONNEL                       
					-- PRINT  'CHECK CVMPROBITEM'
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								select 1 
								from CVMPROBITEM source
								left outer join CVMPROBITEM Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid												
														and source.VISIT_date		= destin.VISIT_date
														and source.VISIT_time		= destin.VISIT_time
														and source.PROBLEM_id =   destin.PROBLEM_id
														and source.ITEM_ID			=   destin.ITEM_ID
														and source.MASTER_FORM_ID	=   destin.MASTER_FORM_ID
														and source.USER_FORM_ID		=   destin.USER_FORM_ID	
														and source.EFFECTIVE_DATE	=   destin.EFFECTIVE_DATE
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.VISIT_date = @TEST_DATE 
											and source.VISIT_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) or 
												(
													BINARY_CHECKSUM(source.DATA_VALUE) <> BINARY_CHECKSUM(destin.DATA_VALUE)
												)))
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE  and test_time = @Test_time 

								set @Duplicate = 0
							end
		--   15   CVMPROBNOTE                         1621580815   CVISMEDPROB     3  PERSONNEL / CVISMEDPROB / CVMPROBNOTE                        CVMPROBNOTE / CVISMEDPROB / PERSONNEL                       
					-- PRINT  'CHECK CVMPROBNOTE'
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								select 1 
								from CVMPROBNOTE source
								left outer join CVMPROBNOTE Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid
														and source.VISIT_date = destin.VISIT_date
														and source.VISIT_time = destin.VISIT_time
														and source.PROBLEM_id =   destin.PROBLEM_id
														and source.CREATE_DATE =   destin.CREATE_DATE
														and source.CREATE_TIME =   destin.CREATE_TIME
														and source.USR_NAME_ID =   destin.USR_NAME_ID
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.VISIT_date = @TEST_DATE 
											and source.VISIT_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) or 
												(
													BINARY_CHECKSUM(convert(varchar(max), source.NOTE), source.NOTE_TYPE)
													<> BINARY_CHECKSUM(convert(varchar(max), destin.NOTE), destin.NOTE_TYPE) 
												)) )
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE  and test_time = @Test_time 

								set @Duplicate = 0
							end		


		--   16   CVMPROBWORKFLOW                     1653580929   CVISMEDPROB     3  PERSONNEL / CVISMEDPROB / CVMPROBWORKFLOW                    CVMPROBWORKFLOW / CVISMEDPROB / PERSONNEL                   
					-- PRINT  'CHECK CVMPROBWORKFLOW'
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								select 1 --, *
								from CVMPROBWORKFLOW source
								left outer join CVMPROBWORKFLOW Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid
														and source.VISIT_date = destin.VISIT_date
														and source.VISIT_time = destin.VISIT_time
														and source.PROBLEM_id =   destin.PROBLEM_id
														and source.WORKFLOW_ID =   destin.WORKFLOW_ID
														and source.MASTER_FORM_ID =   destin.MASTER_FORM_ID
														and source.ORDER_NUM =   destin.ORDER_NUM
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.VISIT_date = @TEST_DATE 
											and source.VISIT_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) or 
												(
													BINARY_CHECKSUM(source.GROUP_ACTION, source.USR_NAME_ID, 
													source.CURRENT_RECORD, convert(varchar(max), source.NOTE), source.GROUP_ID)
													<> BINARY_CHECKSUM(DESTIN.GROUP_ACTION, DESTIN.USR_NAME_ID, 
													DESTIN.CURRENT_RECORD, convert(varchar(max), DESTIN.NOTE), DESTIN.GROUP_ID)
												)) )
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE  and test_time = @Test_time 

								set @Duplicate = 0
							end



		--  R     dbo.EXM_VendorTestRef
					-- PRINT  'CHECK EXM_VendorTestRef'
		--		select EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH
		--		from EXM_VendorTestRef WHERE employee_ID = @SourceID 
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
							 select 1  --, source.*, destin.* 
								from EXM_VendorTestRef source
									join dbo.EXMCDF_Record_Type RT on source.TestRecordType_ID = RT.ID
								left outer join EXM_VendorTestRef Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid
														and source.record_date = destin.record_date
														and source.record_time = destin.record_time
														and source.TestRecordType_ID =   destin.TestRecordType_ID
														and source.Vendor_ID =   destin.Vendor_ID
														and source.RefType_ID =   destin.RefType_ID
									where	RT.Name = 'CVISMEDPROB'
											and source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.record_date = @TEST_DATE 
											and source.record_time = @TEST_TIME
											and (
													(DESTIN.employee_id is null) 
												or 
													(
														BINARY_CHECKSUM(source.REF_STR)
														<> BINARY_CHECKSUM(DESTIN.REF_STR)
													)
												)
							)
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE and test_time = @Test_time 

								set @Duplicate = 0
							end


				fetch next from TEST_Cursor into @TEST_DATE, @TEST_TIME

			end 								 

		close TEST_Cursor
		deallocate TEST_Cursor

		if @SuppressResultSets = 'NO'
			begin
				select * from #Test_ROWS
			end 
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
		while exists (select 1 from #TEST_ROWS  
--									join CVISMEDPROB TEST on 
--											TEST.EMPLOYEE_ID = @DestinID
--											and #TEST_ROWS.TEST_DATE = TEST.VISIT_DATE 
--											and coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME) = TEST.VISIT_TIME
								where duplicate = 0 and datetimeconflict = 1
									and (#TEST_ROWS.TEST_DATE + coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME)
											in (select TR2.test_Date + coalesce(TR2.ALT_TEST_TIME, TR2.TEST_TIME) from #TEST_ROWS TR2
												where Insert_ID <> #TEST_ROWS.Insert_ID	)
										or #TEST_ROWS.TEST_DATE + coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME)
											in (select VISIT_DATE + VISIT_TIME from CVISMEDPROB 
													where EMPLOYEE_ID = @DestinID)
										)

)
			begin
				update #TEST_ROWS
					set ALT_TEST_TIME = dateadd(Minute, 1, coalesce(ALT_TEST_TIME, TEST_TIME))
					from #TEST_ROWS where duplicate = 0 and DateTimeConflict = 1 
--									and (#TEST_ROWS.TEST_DATE + coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME)
--											in (select TR2.test_Date + coalesce(TR2.ALT_TEST_TIME, TR2.TEST_TIME) from #TEST_ROWS TR2
--												where Insert_ID <> #TEST_ROWS.Insert_ID	)
--										or #TEST_ROWS.TEST_DATE + coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME)
--											in (select VISIT_DATE + VISIT_TIME from CVISMEDPROB 
--													where EMPLOYEE_ID = @DestinID)
--										)

--						and test_date + coalesce(ALT_TEST_TIME, TEST_TIME) in 
--							(select VISIT_DATE + VISIT_TIME from CVISMEDPROB
--								where employee_id = @Destinid and VISIT_DATE = #TEST_ROWS.TEST_DATE)
			END -- while

		if @SuppressResultSets = 'NO'
			begin
				select * from #Test_ROWS
			end 

			insert into dbo.EXM_TABLE_MERGE_LOG (EMPLOYEE_MERGE_ID, MERGE_ID, TABLE_NAME, Is_Duplicate, DateTimeConflict, Test_Date, Original_Test_Time, Modified_Test_Time)
				select @EMPLOYEE_MERGE_ID, @MERGE_ID, TABLE_NAME, DUPLICATE, DateTimeConflict, TEST_DATE, TEST_TIME, ALT_TEST_TIME
				from #Test_ROWS


		--   87   CVISMEDPROB                         458484712    PERSONNEL       2  PERSONNEL / CVISMEDPROB                                      CVISMEDPROB / PERSONNEL                                     
			insert into  #MRG_CVISMEDPROB (EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, PROBLEM_ID, MOD_USR_NAME, MOD_DATE_TIME, IS_CVISIT, IDENTIFIED_DATE, RESOLVED_DATE, LONG_TERM, OCCUPATIONAL, DESCRIPTION, SOAP_SUBJECTIVE, SOAP_OBJECTIVE, SOAP_ASSESSMENT, SOAP_PLAN, DISPOSITION, FOLLOWUP_DUE_DATE, PROVIDER_EMPLOYEE_ID, FOLLOWUP_DONE_DATE, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			select @DestinID as 'EMPLOYEE_ID', TEST.VISIT_DATE,  coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'VISIT_TIME'
			, PROBLEM_ID, MOD_USR_NAME, MOD_DATE_TIME, IS_CVISIT, IDENTIFIED_DATE, RESOLVED_DATE, LONG_TERM, OCCUPATIONAL, DESCRIPTION, SOAP_SUBJECTIVE, SOAP_OBJECTIVE, SOAP_ASSESSMENT, SOAP_PLAN, DISPOSITION, FOLLOWUP_DUE_DATE, PROVIDER_EMPLOYEE_ID, FOLLOWUP_DONE_DATE, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE
			from CVISMEDPROB TEST
					join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
										and TEST.VISIT_date = tr.test_date
										and TEST.VISIT_time = tr.test_time
										and tr.duplicate = 0 	
			------------------------------------------------------------------------------------

		--   13   CVMPROBATTCH                        1557580587   CVISMEDPROB     3  PERSONNEL / CVISMEDPROB / CVMPROBATTCH                       CVMPROBATTCH / CVISMEDPROB / PERSONNEL                      
			INSERT INTO #MRG_CVMPROBATTCH (EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, PROBLEM_ID, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.VISIT_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, PROBLEM_ID, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH
			from dbo.CVMPROBATTCH TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.VISIT_DATE = tr.test_date
											and TEST.VISIT_TIME = tr.test_time
											and tr.duplicate = 0 	

		--   14   CVMPROBITEM                         1589580701   CVISMEDPROB     3  PERSONNEL / CVISMEDPROB / CVMPROBITEM                        CVMPROBITEM / CVISMEDPROB / PERSONNEL                       
			INSERT INTO #MRG_CVMPROBITEM (EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, PROBLEM_ID, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.VISIT_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, PROBLEM_ID, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE
			from dbo.CVMPROBITEM TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.VISIT_DATE = tr.test_date
											and TEST.VISIT_TIME = tr.test_time
											and tr.duplicate = 0 	

		--   15   CVMPROBNOTE                         1621580815   CVISMEDPROB     3  PERSONNEL / CVISMEDPROB / CVMPROBNOTE                        CVMPROBNOTE / CVISMEDPROB / PERSONNEL                       
			INSERT INTO #MRG_CVMPROBNOTE (EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, PROBLEM_ID, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE, NOTE_TYPE)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.VISIT_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, PROBLEM_ID, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE, NOTE_TYPE
			from dbo.CVMPROBNOTE TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.VISIT_DATE = tr.test_date
											and TEST.VISIT_TIME = tr.test_time
											and tr.duplicate = 0 	

		--   16   CVMPROBWORKFLOW                     1653580929   CVISMEDPROB     3  PERSONNEL / CVISMEDPROB / CVMPROBWORKFLOW                    CVMPROBWORKFLOW / CVISMEDPROB / PERSONNEL                   
			INSERT INTO #MRG_CVMPROBWORKFLOW (EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, PROBLEM_ID, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, NOTE, GROUP_ID)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.VISIT_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, PROBLEM_ID, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, NOTE, GROUP_ID
			from dbo.CVMPROBWORKFLOW TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.VISIT_DATE = tr.test_date
											and TEST.VISIT_TIME = tr.test_time
											and tr.duplicate = 0 	


		--  R     dbo.EXM_VendorTestRef	
			INSERT INTO #MRG_EXM_VendorTestRef (TestRecordType_ID, EMPLOYEE_ID, RECORD_DATE, RECORD_TIME, Vendor_ID, RefType_ID, REF_STR, MOD_DATE_TIME, MOD_USR_NAME)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT  TestRecordType_ID, @DestinID as 'EMPLOYEE_ID', TEST.RECORD_DATE, TEST.RECORD_TIME, Vendor_ID, RefType_ID, REF_STR, MOD_DATE_TIME, MOD_USR_NAME
			from dbo.EXM_VendorTestRef TEST
						join dbo.EXMCDF_Record_Type RT on TEST.TestRecordType_ID = RT.ID
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.RECORD_DATE = tr.test_date
											and TEST.RECORD_TIME = tr.test_time
											and tr.duplicate = 0 	
					where RT.Name = 'CVISMEDPROB'


			update dbo.EXM_TABLE_MERGE_LOG
				set Inserted = 1 
				where 
-- fixed 20121218 the error here would have caused other merge log records to be updated.  
				EMPLOYEE_MERGE_ID = @EMPLOYEE_MERGE_ID and	-- added 20121218 
				MERGE_ID = @MERGE_ID and					-- added 20121218
				TABLE_NAME = 'CVISMEDPROB' and 
				IS_Duplicate = 0 and 
				Test_Date + coalesce(Modified_Test_Time, Original_Test_Time) in 
				(select VISIT_Date + VISIT_time from #MRG_CVISMEDPROB where employee_id = @DestinID)


		print '  End CVISMEDPROB: ' + convert(varchar(24), getdate(), 121)

		---------------------------------------------------------------------------------------------------
		------------------------------ ECG ----------------------------------------------------------------
		---------------------------------------------------------------------------------------------------
		print '  Begin ECG: ' + convert(varchar(24), getdate(), 121)


		--   88   ECG                                 602485225    PERSONNEL       2  PERSONNEL / ECG                                              ECG / PERSONNEL                                             
		truncate table #TEST_ROWS 
				
							INSERT #TEST_ROWS(TABLE_NAME, DateTimeConflict, DUPLICATE,EMPLOYEE_ID, TEST_DATE, TEST_TIME, Has_BATCHID) 
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								Select 'ECG'
										, case when exists (select 1 from ECG Dest where Dest.EMPLOYEE_ID = @DestinID and 
												Dest.TEST_DATE + Dest.TEST_TIME = T1.TEST_DATE + T1.TEST_TIME) then 1 else 0 end 'DateTimeConflict'
										, 0 as 'DUPLICATE', @SourceID as 'EMPLOYEE_ID', TEST_DATE, TEST_TIME, '1' as Has_BATCHID
									from 
									(Select -- EMPLOYEE_ID, 
											TEST_DATE, TEST_TIME
											--, MOD_USR_NAME, MOD_DATE_TIME
											, BINARY_CHECKSUM(RESPIRATOR_OK, INSTRUMENT_ID, CLINIC_ID
											--, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID
											--, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID
											, TEMP_F, WEIGHT, WEIGHT_UNIT_ID, TOBACCO_USE
											, TEMP_C, HEIGHT, HEIGHT_UNIT_ID, PHYSICAL_TIME
											, P_DURATION, QRS, P_AXIS, VR, QT, QRS_AXIS, PR, QTC, T_AXIS
											, convert(varchar(max), MEDICATION), convert(varchar(max), INTERPRETATION) 
											, PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE
											--, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME
											, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK
											, convert(varchar(max), REVIEW_NOTE)) 'CHKSUM'
										from ECG where employee_ID = @SourceID
									except 
									Select -- EMPLOYEE_ID, 
											TEST_DATE, TEST_TIME
											--, MOD_USR_NAME, MOD_DATE_TIME
											, BINARY_CHECKSUM(RESPIRATOR_OK, INSTRUMENT_ID, CLINIC_ID
											--, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID
											--, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID
											, TEMP_F, WEIGHT, WEIGHT_UNIT_ID, TOBACCO_USE
											, TEMP_C, HEIGHT, HEIGHT_UNIT_ID, PHYSICAL_TIME
											, P_DURATION, QRS, P_AXIS, VR, QT, QRS_AXIS, PR, QTC, T_AXIS
											, convert(varchar(max), MEDICATION), convert(varchar(max), INTERPRETATION) 
											, PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE
											--, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME
											, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK
											, convert(varchar(max), REVIEW_NOTE)) 'CHKSUM'
										from ECG where employee_ID = @DestinID) T1
									UNION 
								Select 'ECG'
										, case when exists (select 1 from ECG Dest where Dest.EMPLOYEE_ID = @DestinID and 
												Dest.TEST_DATE + Dest.TEST_TIME = T2.TEST_DATE + T2.TEST_TIME) then 1 else 0 end 'DateTimeConflict'
										, 1 as 'DUPLICATE', @SourceID as 'EMPLOYEE_ID', TEST_DATE, TEST_TIME, '1' as Has_BATCHID
									from 
									(Select -- EMPLOYEE_ID, 
											TEST_DATE, TEST_TIME
											--, MOD_USR_NAME, MOD_DATE_TIME
											, BINARY_CHECKSUM(RESPIRATOR_OK, INSTRUMENT_ID, CLINIC_ID
											--, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID
											--, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID
											, TEMP_F, WEIGHT, WEIGHT_UNIT_ID, TOBACCO_USE
											, TEMP_C, HEIGHT, HEIGHT_UNIT_ID, PHYSICAL_TIME
											, P_DURATION, QRS, P_AXIS, VR, QT, QRS_AXIS, PR, QTC, T_AXIS
											, convert(varchar(max), MEDICATION), convert(varchar(max), INTERPRETATION) 
											, PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE
											--, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME
											, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK
											, convert(varchar(max), REVIEW_NOTE)) 'CHKSUM'
										from ECG where employee_ID = @SourceID
										INTERSECT  
									Select -- EMPLOYEE_ID, 
											TEST_DATE, TEST_TIME
											--, MOD_USR_NAME, MOD_DATE_TIME
											, BINARY_CHECKSUM(RESPIRATOR_OK, INSTRUMENT_ID, CLINIC_ID
											--, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID
											--, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID
											, TEMP_F, WEIGHT, WEIGHT_UNIT_ID, TOBACCO_USE
											, TEMP_C, HEIGHT, HEIGHT_UNIT_ID, PHYSICAL_TIME
											, P_DURATION, QRS, P_AXIS, VR, QT, QRS_AXIS, PR, QTC, T_AXIS
											, convert(varchar(max), MEDICATION), convert(varchar(max), INTERPRETATION) 
											, PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE
											--, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME
											, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK
											, convert(varchar(max), REVIEW_NOTE)) 'CHKSUM'
										from ECG where employee_ID = @DestinID) T2 

		--select * from #TEST_ROWS

		declare TEST_Cursor cursor for select TEST_DATE, TEST_TIME
		 from #TEST_ROWS where duplicate = 1

		open TEST_Cursor

		fetch next from TEST_Cursor into @TEST_DATE, @TEST_TIME
		while @@Fetch_status = 0 
			begin 
								set @Duplicate = 1

		--  A     dbo.EXM_ResultAbnormalStatus		
		-- select distinct table_ref from dbo.EXM_ResultAbnormalStatus order by table_ref
		--	BLOODRESULT CVISIT ECG SPIROMETRY URINERESULT VISION XRAY
					-- PRINT  'CHECK EXM_ResultAbnormalStatus'
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
							 select 1 --, source.*, destin.* 
								from EXM_ResultAbnormalStatus source
								left outer join EXM_ResultAbnormalStatus Destin on 
														source.test_date = destin.test_date
														and source.test_time = destin.test_time
														and source.Table_Ref = Destin.Table_Ref
														and source.Column_Ref = Destin.Column_Ref
														and source.Other_Key3 = Destin.Other_Key3
														and source.Other_Key4 = Destin.Other_Key4
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and source.Table_Ref = 'ECG'
											and ((DESTIN.employee_id is null) or 
												(
													BINARY_CHECKSUM(source.StatusDescription) 
													<> BINARY_CHECKSUM(destin.StatusDescription) 
												)) )
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE and test_time = @Test_time 

								set @Duplicate = 0
							end


		--  E     dbo.EXM_OptionsXref	
		-- select distinct table_ref from dbo.EXM_OptionsXref order by table_ref
		--	BLOODRESULT CVISIT ECG SPIROMETRY URINERESULT VISION XRAY
					-- PRINT  'CHECK EXM_OptionsXref'
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
		-- select distinct table_ref from EXM_OptionsXref 
		-- BLOODRESULT, CVISIT, ECG, ILOX, RESPFIT, SPIROMETRY, URINERESULT, VISION, XRAY,
							 select 1 --, source.*, destin.* 
								from EXM_OptionsXref source
								left outer join EXM_OptionsXref Destin on 
														source.test_date = destin.test_date
														and source.test_time = destin.test_time
														and source.Table_Ref = Destin.Table_Ref
														and source.OPTION_TYPE = Destin.OPTION_TYPE
														and source.OPTION_ID = Destin.OPTION_ID
														and coalesce(source.Other_Key2, '') = coalesce(Destin.Other_Key2, '')
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and source.Table_Ref = 'ECG'
											and ((DESTIN.employee_id is null) or 
												(
													BINARY_CHECKSUM(source.created, source.created_by, 
													source.notes, source.date_start, source.date_stop, source.owner)
													<> BINARY_CHECKSUM(DESTIN.created, DESTIN.created_by, 
													DESTIN.notes, DESTIN.date_start, DESTIN.date_stop, DESTIN.owner)
												)) )
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE and test_time = @Test_time 

								set @Duplicate = 0
							end



		--   17   ECGATTCH                            2099048      ECG             3  PERSONNEL / ECG / ECGATTCH                                   ECGATTCH / ECG / PERSONNEL                                  
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
							 select 1 -- , source.*, destin.* 
								from ECGATTCH source
								left outer join ECGATTCH Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid
														and source.TEST_DATE = destin.TEST_DATE
														and source.TEST_TIME = destin.TEST_TIME
		--												and source.page_id =   destin.page_id
														and BINARY_CHECKSUM(source.FILE_SOURCE, source.DESCRIPTION)
														= BINARY_CHECKSUM(DESTIN.FILE_SOURCE, DESTIN.DESCRIPTION)
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.TEST_DATE = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) or 
												(
													BINARY_CHECKSUM(convert(varbinary(max), source.INTERNAL_ATTCH))
													<> BINARY_CHECKSUM(convert(varbinary(max), DESTIN.INTERNAL_ATTCH))
												)))
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE and test_time = @Test_time 

								set @Duplicate = 0
							end

		--   18   ECGITEM                             34099162     ECG             3  PERSONNEL / ECG / ECGITEM                                    ECGITEM / ECG / PERSONNEL                                   
					-- PRINT  'CHECK ECGITEM'
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								select 1 
								from ECGITEM source
								left outer join ECGITEM Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid												
														and source.TEST_DATE		= destin.TEST_DATE
														and source.TEST_TIME		= destin.TEST_TIME
														and source.ITEM_ID			=   destin.ITEM_ID
														and source.MASTER_FORM_ID	=   destin.MASTER_FORM_ID
														and source.USER_FORM_ID		=   destin.USER_FORM_ID	
														and source.EFFECTIVE_DATE	=   destin.EFFECTIVE_DATE
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.TEST_DATE = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) or 
												(
													BINARY_CHECKSUM(source.DATA_VALUE) <> BINARY_CHECKSUM(destin.DATA_VALUE)
												)))
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE  and test_time = @Test_time 

								set @Duplicate = 0
							end

		--   19   ECGNOTE                             66099276     ECG             3  PERSONNEL / ECG / ECGNOTE                                    ECGNOTE / ECG / PERSONNEL                                   
					-- PRINT  'CHECK ECGNOTE'
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								select 1 
								from ECGNOTE source
								left outer join ECGNOTE Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid
														and source.TEST_DATE = destin.TEST_DATE
														and source.TEST_TIME = destin.TEST_TIME
														and source.CREATE_DATE =   destin.CREATE_DATE
														and source.CREATE_TIME =   destin.CREATE_TIME
														and source.USR_NAME_ID =   destin.USR_NAME_ID
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.TEST_DATE = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) or 
												(
													BINARY_CHECKSUM(convert(varchar(max), source.NOTE), source.NOTE_TYPE)
													<> BINARY_CHECKSUM(convert(varchar(max), destin.NOTE), destin.NOTE_TYPE)
												)) )
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE  and test_time = @Test_time 

								set @Duplicate = 0
							end		


		--   20   ECGVITALS                           98099390     ECG             3  PERSONNEL / ECG / ECGVITALS                                  ECGVITALS / ECG / PERSONNEL                                 
					-- PRINT  'CHECK ECGVITALS'
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								select 1 
								from ECGVITALS source
								left outer join ECGVITALS Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid
														and source.TEST_DATE = destin.TEST_DATE
														and source.TEST_TIME = destin.TEST_TIME
														and source.VITAL_TIME =   destin.VITAL_TIME
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.TEST_DATE = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) or 
												(
													BINARY_CHECKSUM(source.PULSE, source.BP_LEFT_SYSTOLIC, 
													source.BP_LEFT_DIASTOLIC, source.CONDITION, source.RESPIRATION, 
													source.BP_RIGHT_SYSTOLIC, source.BP_RIGHT_DIASTOLIC, source.POSITION)
													<> BINARY_CHECKSUM(DESTIN.PULSE, DESTIN.BP_LEFT_SYSTOLIC, 
													DESTIN.BP_LEFT_DIASTOLIC, DESTIN.CONDITION, DESTIN.RESPIRATION, 
													DESTIN.BP_RIGHT_SYSTOLIC, DESTIN.BP_RIGHT_DIASTOLIC, DESTIN.POSITION)
												)) )
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE  and test_time = @Test_time 

								set @Duplicate = 0
							end		


		--   21   ECGWORKFLOW                         130099504    ECG             3  PERSONNEL / ECG / ECGWORKFLOW                                ECGWORKFLOW / ECG / PERSONNEL                               
					-- PRINT  'CHECK ECGWORKFLOW'
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								select 1 --, *
								from ECGWORKFLOW source
								left outer join ECGWORKFLOW Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid
														and source.TEST_DATE = destin.TEST_DATE
														and source.TEST_TIME = destin.TEST_TIME
														and source.WORKFLOW_ID =   destin.WORKFLOW_ID
														and source.MASTER_FORM_ID =   destin.MASTER_FORM_ID
														and source.ORDER_NUM =   destin.ORDER_NUM
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.TEST_DATE = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) or 
												(
													BINARY_CHECKSUM(source.GROUP_ACTION, source.USR_NAME_ID, source.CURRENT_RECORD, 
													convert(varchar(max), source.NOTE), source.GROUP_ID)
													<> BINARY_CHECKSUM(DESTIN.GROUP_ACTION, DESTIN.USR_NAME_ID, DESTIN.CURRENT_RECORD, 
													convert(varchar(max), DESTIN.NOTE), DESTIN.GROUP_ID)
												)) )
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE  and test_time = @Test_time 

								set @Duplicate = 0
							end


		--  R     dbo.EXM_VendorTestRef
					-- PRINT  'CHECK EXM_VendorTestRef'
		--		select EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH
		--		from EXM_VendorTestRef WHERE employee_ID = @SourceID 
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
							 select 1  --, source.*, destin.* 
								from EXM_VendorTestRef source
									join dbo.EXMCDF_Record_Type RT on source.TestRecordType_ID = RT.ID
								left outer join EXM_VendorTestRef Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid
														and source.record_date = destin.record_date
														and source.record_time = destin.record_time
														and source.TestRecordType_ID =   destin.TestRecordType_ID
														and source.Vendor_ID =   destin.Vendor_ID
														and source.RefType_ID =   destin.RefType_ID
									where	RT.Name = 'ECG'
											and source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.record_date = @TEST_DATE 
											and source.record_time = @TEST_TIME
											and (
													(DESTIN.employee_id is null) 
												or 
													(
														BINARY_CHECKSUM(source.REF_STR)
														<> BINARY_CHECKSUM(DESTIN.REF_STR)
													)
												)
							)
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE and test_time = @Test_time 

								set @Duplicate = 0
							end


				fetch next from TEST_Cursor into @TEST_DATE, @TEST_TIME

			end 								 

		close TEST_Cursor
		deallocate TEST_Cursor

		if @SuppressResultSets = 'NO'
			begin
				select * from #Test_ROWS
			end 

		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
		while exists (select 1 from #TEST_ROWS  
--									join ECG TEST on 
--											TEST.EMPLOYEE_ID = @DestinID
--											and TR.TEST_DATE = TEST.TEST_DATE 
--											and coalesce(tr.ALT_TEST_TIME, tr.TEST_TIME) = TEST.TEST_TIME
								where duplicate = 0 and datetimeconflict = 1
									and (#TEST_ROWS.TEST_DATE + coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME)
											in (select TR2.test_Date + coalesce(TR2.ALT_TEST_TIME, TR2.TEST_TIME) from #TEST_ROWS TR2
												where Insert_ID <> #TEST_ROWS.Insert_ID	)										or #TEST_ROWS.TEST_DATE + coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME)
											in (select test_Date + test_time from ECG 
													where EMPLOYEE_ID = @DestinID)
										)
					)
			begin
				update #TEST_ROWS
					set ALT_TEST_TIME = dateadd(Minute, 1, coalesce(ALT_TEST_TIME, TEST_TIME))
					from #TEST_ROWS where duplicate = 0 and DateTimeConflict = 1 
--									and (#TEST_ROWS.TEST_DATE + coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME)
--											in (select TR2.test_Date + coalesce(TR2.ALT_TEST_TIME, TR2.TEST_TIME) from #TEST_ROWS TR2
--												where Insert_ID <> #TEST_ROWS.Insert_ID	)										or #TEST_ROWS.TEST_DATE + coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME)
--											in (select test_Date + test_time from ECG 
--													where EMPLOYEE_ID = @DestinID)
--										)

--						and test_date + coalesce(ALT_TEST_TIME, TEST_TIME) in 
--							(select test_date + test_time from ECG
--								where employee_id = @Destinid and test_Date = #TEST_ROWS.TEST_DATE)
			END -- while

		if @SuppressResultSets = 'NO'
			begin
				select * from #Test_ROWS
			end 

			insert into dbo.EXM_TABLE_MERGE_LOG (EMPLOYEE_MERGE_ID, MERGE_ID, TABLE_NAME, Is_Duplicate, DateTimeConflict, Test_Date, Original_Test_Time, Modified_Test_Time)
				select @EMPLOYEE_MERGE_ID, @MERGE_ID, TABLE_NAME, DUPLICATE, DateTimeConflict, TEST_DATE, TEST_TIME, ALT_TEST_TIME
				from #Test_ROWS

		--   88   ECG                                 602485225    PERSONNEL       2  PERSONNEL / ECG                                              ECG / PERSONNEL                                             
			insert into  #MRG_ECG (EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, RESPIRATOR_OK, INSTRUMENT_ID, CLINIC_ID, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, TEMP_F, WEIGHT, WEIGHT_UNIT_ID, TOBACCO_USE, TEMP_C, HEIGHT, HEIGHT_UNIT_ID, PHYSICAL_TIME, P_DURATION, QRS, P_AXIS, VR, QT, QRS_AXIS, PR, QTC, T_AXIS, MEDICATION, INTERPRETATION, PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			select @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE,  coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, MOD_USR_NAME, MOD_DATE_TIME, RESPIRATOR_OK, INSTRUMENT_ID, CLINIC_ID, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, TEMP_F, WEIGHT, WEIGHT_UNIT_ID, TOBACCO_USE, TEMP_C, HEIGHT, HEIGHT_UNIT_ID, PHYSICAL_TIME, P_DURATION, QRS, P_AXIS, VR, QT, QRS_AXIS, PR, QTC, T_AXIS, MEDICATION, INTERPRETATION, PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE
			from ECG TEST
					join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
										and TEST.TEST_DATE = tr.test_date
										and TEST.TEST_TIME = tr.test_time
										and tr.duplicate = 0 	
			------------------------------------------------------------------------------------

		--   17   ECGATTCH                            2099048      ECG             3  PERSONNEL / ECG / ECGATTCH                                   ECGATTCH / ECG / PERSONNEL                                  
			INSERT INTO #MRG_ECGATTCH (EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH
			from dbo.ECGATTCH TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.TEST_DATE = tr.test_date
											and TEST.TEST_TIME = tr.test_time
											and tr.duplicate = 0 	

		--   18   ECGITEM                             34099162     ECG             3  PERSONNEL / ECG / ECGITEM                                    ECGITEM / ECG / PERSONNEL                                   
			INSERT INTO #MRG_ECGITEM (EMPLOYEE_ID, TEST_DATE, TEST_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE
			from dbo.ECGITEM TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.TEST_DATE = tr.test_date
											and TEST.TEST_TIME = tr.test_time
											and tr.duplicate = 0 	

		--   19   ECGNOTE                             66099276     ECG             3  PERSONNEL / ECG / ECGNOTE                                    ECGNOTE / ECG / PERSONNEL                                   
			INSERT INTO #MRG_ECGNOTE (EMPLOYEE_ID, TEST_DATE, TEST_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE, NOTE_TYPE)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE, NOTE_TYPE
			from dbo.ECGNOTE TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.TEST_DATE = tr.test_date
											and TEST.TEST_TIME = tr.test_time
											and tr.duplicate = 0 	

		--   20   ECGVITALS                           98099390     ECG             3  PERSONNEL / ECG / ECGVITALS                                  ECGVITALS / ECG / PERSONNEL                                 
			INSERT INTO #MRG_ECGVITALS (EMPLOYEE_ID, TEST_DATE, TEST_TIME, VITAL_TIME, MOD_USR_NAME, MOD_DATE_TIME, PULSE, BP_LEFT_SYSTOLIC, BP_LEFT_DIASTOLIC, CONDITION, RESPIRATION, BP_RIGHT_SYSTOLIC, BP_RIGHT_DIASTOLIC, POSITION)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, VITAL_TIME, MOD_USR_NAME, MOD_DATE_TIME, PULSE, BP_LEFT_SYSTOLIC, BP_LEFT_DIASTOLIC, CONDITION, RESPIRATION, BP_RIGHT_SYSTOLIC, BP_RIGHT_DIASTOLIC, POSITION
			from dbo.ECGVITALS TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.TEST_DATE = tr.test_date
											and TEST.TEST_TIME = tr.test_time
											and tr.duplicate = 0 	


		--   21   ECGWORKFLOW                         130099504    ECG             3  PERSONNEL / ECG / ECGWORKFLOW                                ECGWORKFLOW / ECG / PERSONNEL                               
			INSERT INTO #MRG_ECGWORKFLOW (EMPLOYEE_ID, TEST_DATE, TEST_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, NOTE, GROUP_ID)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, NOTE, GROUP_ID
			from dbo.ECGWORKFLOW TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.TEST_DATE = tr.test_date
											and TEST.TEST_TIME = tr.test_time
											and tr.duplicate = 0 	

			--  A     dbo.EXM_ResultAbnormalStatus		
			INSERT INTO #MRG_EXM_ResultAbnormalStatus (Table_Ref, Employee_ID, TEST_DATE, TEST_TIME, Column_Ref, Other_Key3, Other_Key4, StatusDescription, created, created_by, MOD_DATE_TIME, MOD_USR_NAME)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT Table_Ref, @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, Column_Ref, Other_Key3, Other_Key4, StatusDescription, created, created_by, MOD_DATE_TIME, MOD_USR_NAME
			from dbo.EXM_ResultAbnormalStatus TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.TEST_DATE = tr.test_date
											and TEST.TEST_TIME = tr.test_time
											and tr.duplicate = 0 	
						where test.Table_REF = 'ECG'


		--  E     dbo.EXM_OptionsXref	
			INSERT INTO #MRG_EXM_OptionsXref (EMPLOYEE_ID, TEST_DATE, TEST_TIME, option_type, option_id, table_ref, BATCH_ID, other_key2, created, created_by, MOD_DATE_TIME, MOD_USR_NAME, notes, date_start, date_stop, owner)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, option_type, option_id, table_ref, BATCH_ID, other_key2, created, created_by, MOD_DATE_TIME, MOD_USR_NAME, notes, date_start, date_stop, owner
			from dbo.EXM_OptionsXref TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.test_date = tr.test_date
											and TEST.test_time = tr.test_time
											and tr.duplicate = 0 	
						where test.Table_REF = 'ECG'


		--  R     dbo.EXM_VendorTestRef	
			INSERT INTO #MRG_EXM_VendorTestRef (TestRecordType_ID, EMPLOYEE_ID, RECORD_DATE, RECORD_TIME, Vendor_ID, RefType_ID, REF_STR, MOD_DATE_TIME, MOD_USR_NAME)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT  TestRecordType_ID, @DestinID as 'EMPLOYEE_ID', TEST.RECORD_DATE, TEST.RECORD_TIME, Vendor_ID, RefType_ID, REF_STR, MOD_DATE_TIME, MOD_USR_NAME
			from dbo.EXM_VendorTestRef TEST
						join dbo.EXMCDF_Record_Type RT on TEST.TestRecordType_ID = RT.ID
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.RECORD_DATE = tr.test_date
											and TEST.RECORD_TIME = tr.test_time
											and tr.duplicate = 0 	
					where RT.Name = 'ECG'
	

			update dbo.EXM_TABLE_MERGE_LOG
				set Inserted = 1 
				where 
-- fixed 20121218 the error here would have caused other merge log records to be updated.  
				EMPLOYEE_MERGE_ID = @EMPLOYEE_MERGE_ID and	-- added 20121218 
				MERGE_ID = @MERGE_ID and					-- added 20121218
				TABLE_NAME = 'ECG' and 
				IS_Duplicate = 0 and 
				Test_Date + coalesce(Modified_Test_Time, Original_Test_Time) in 
				(select Test_Date + test_time from #MRG_ECG where employee_id = @DestinID)


		print '  End ECG: ' + convert(varchar(24), getdate(), 121)

		---------------------------------------------------------------------------------------------------
		------------------------------ HEARING ------------------------------------------------------------
		---------------------------------------------------------------------------------------------------
		print '  Begin HEARING: ' + convert(varchar(24), getdate(), 121)

		--   95   HEARING                             1002486650   PERSONNEL       2  PERSONNEL / HEARING                                          HEARING / PERSONNEL                                         
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '14366060'; DECLARE	@DestinID varchar(25);	set @DestinID = '14367149';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '2353668'; DECLARE	@DestinID varchar(25);	set @DestinID = '2353669';declare @Test_date datetime, @test_Time datetime; set @test_date = '1989-11-29 00:00:00.000';set @test_time = '1900-01-01 07:14:00.000'
--14366060 ,14367149
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '14366060'; DECLARE	@DestinID varchar(25);	set @DestinID = '14367149';declare @Test_date datetime, @test_Time datetime;declare @Duplicate int; declare @SuppressResultSets varchar(10); set @SuppressResultSets = 'NO'
		truncate table #TEST_ROWS 
				
							INSERT #TEST_ROWS(TABLE_NAME, DateTimeConflict, DUPLICATE,EMPLOYEE_ID, TEST_DATE, TEST_TIME, Has_BATCHID) 
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '2353668'; DECLARE	@DestinID varchar(25);	set @DestinID = '2353669';declare @Test_date datetime, @test_Time datetime; set @test_date = '1989-11-29 00:00:00.000';set @test_time = '1900-01-01 07:14:00.000'
								Select 'HEARING'
										, case when exists (select 1 from HEARING Dest where Dest.EMPLOYEE_ID = @DestinID and 
												Dest.TEST_DATE + Dest.TEST_TIME = T1.TEST_DATE + T1.TEST_TIME) then 1 else 0 end 'DateTimeConflict'
										, case when S_CHKSUM = D_CHKSUM then 1 else 0 end as 'DUPLICATE'

										, @SourceID as 'EMPLOYEE_ID', TEST_DATE, TEST_TIME, '1' as Has_BATCHID

									from 
									(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '2353668'; DECLARE	@DestinID varchar(25);	set @DestinID = '2353669';declare @Test_date datetime, @test_Time datetime; set @test_date = '1989-11-29 00:00:00.000';set @test_time = '1900-01-01 07:14:00.000'
										Select s.EMPLOYEE_ID, 
											s.TEST_DATE, s.TEST_TIME
											--, MOD_USR_NAME, MOD_DATE_TIME
											, binary_checksum(s.ESTAB_NUM, s.ESTAB_ID
											--, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID
											--, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID
											-- , s.TEST_TYPE
											, s.PROTECTION_USED, s.INSTRUMENT_ID, s.NOISE_EXPOSURE, s.UNPROTECTED_EXPOSURE, s.PROVIDER_ID
											, s.VENDOR_ID, convert(varchar(max), s.TEST_NOTES) , s.LEFT_250HZ, s.LEFT_500HZ
											, s.LEFT_750HZ, s.LEFT_1KHZ, s.LEFT_2KHZ, s.LEFT_3KHZ
											, s.LEFT_4KHZ, s.LEFT_6KHZ
												, case 
												when s.LEFT_8KHZ not in (91,92,93,94,96,97,98) then s.LEFT_8KHZ
												when s.LEFT_8KHZ in  (91,92,93,94,96,97,98)
													and D.LEFT_8KHZ not in (91,92,93,94,96,97,98) then D.LEFT_8KHZ 
												when s.LEFT_8KHZ in  (91,92,93,94,96,97,98)
													and D.LEFT_8KHZ in (91,92,93,94,96,97,98) then 92 end 
											, s.LEFT_1KHZRT, s.RIGHT_250HZ, s.RIGHT_500HZ, s.RIGHT_750HZ
											, s.RIGHT_1KHZ, s.RIGHT_2KHZ, s.RIGHT_3KHZ, s.RIGHT_4KHZ, s.RIGHT_6KHZ
												, case 
												when s.RIGHT_8KHZ not in (91,92,93,94,96,97,98) then s.RIGHT_8KHZ
												when s.RIGHT_8KHZ in  (91,92,93,94,96,97,98)
													and D.RIGHT_8KHZ not in (91,92,93,94,96,97,98) then D.RIGHT_8KHZ 
												when s.RIGHT_8KHZ in  (91,92,93,94,96,97,98)
													and D.RIGHT_8KHZ in (91,92,93,94,96,97,98) then 92 end 
											, s.RIGHT_1KHZRT
											, s.LEFT_VOLUME, s.LEFT_PEAK_PRESSURE, s.LEFT_ME_PRESSURE, s.LEFT_TYMP_TYPE, s.LEFT_OSCOPE
											, s.RIGHT_VOLUME, s.RIGHT_PEAK_PRESSURE, s.RIGHT_ME_PRESSURE, s.RIGHT_TYMP_TYPE, s.RIGHT_OSCOPE
											, s.SRT, s.SDISC, s.SDB, s.SHIFT_ESTAB_NUM, s.SHIFT_ESTAB_ID, s.SHIFT_ID
											--, s.WORKFLOW_ID, s.MASTER_FORM_ID, s.BATCH_ID, s.DOUBLE_CHECKED, s.CHK_USR_NAME, s.CHK_DATE_TIME
											, s.REVIEW_USR_NAME_ID, s.REVIEW_DATE, s.REVIEW_LOCK, convert(varchar(max), s.REVIEW_NOTE) , s.T0, s.T1, s.D1) 'S_CHKSUM'

											, binary_checksum(D.ESTAB_NUM, D.ESTAB_ID
											--, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID
											--, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID
											-- , D.TEST_TYPE
											, D.PROTECTION_USED, D.INSTRUMENT_ID, D.NOISE_EXPOSURE, D.UNPROTECTED_EXPOSURE, D.PROVIDER_ID
											, D.VENDOR_ID, convert(varchar(max), D.TEST_NOTES) , D.LEFT_250HZ, D.LEFT_500HZ
											, D.LEFT_750HZ, D.LEFT_1KHZ, D.LEFT_2KHZ, D.LEFT_3KHZ
											, D.LEFT_4KHZ, D.LEFT_6KHZ
												, case 
												when D.LEFT_8KHZ not in (91,92,93,94,96,97,98) then D.LEFT_8KHZ
												when D.LEFT_8KHZ in  (91,92,93,94,96,97,98)
													and S.LEFT_8KHZ not in (91,92,93,94,96,97,98) then S.LEFT_8KHZ 
												when D.LEFT_8KHZ in  (91,92,93,94,96,97,98)
													and S.LEFT_8KHZ in (91,92,93,94,96,97,98) then 92 end 									
											, D.LEFT_1KHZRT, D.RIGHT_250HZ, D.RIGHT_500HZ, D.RIGHT_750HZ
											, D.RIGHT_1KHZ, D.RIGHT_2KHZ, D.RIGHT_3KHZ, D.RIGHT_4KHZ, D.RIGHT_6KHZ
												, case 
												when D.RIGHT_8KHZ not in (91,92,93,94,96,97,98) then D.RIGHT_8KHZ
												when D.RIGHT_8KHZ in  (91,92,93,94,96,97,98)
													and S.RIGHT_8KHZ not in (91,92,93,94,96,97,98) then S.RIGHT_8KHZ 
												when D.RIGHT_8KHZ in  (91,92,93,94,96,97,98)
													and S.RIGHT_8KHZ in (91,92,93,94,96,97,98) then 92 end 
											, D.RIGHT_1KHZRT
											, D.LEFT_VOLUME, D.LEFT_PEAK_PRESSURE, D.LEFT_ME_PRESSURE, D.LEFT_TYMP_TYPE, D.LEFT_OSCOPE
											, D.RIGHT_VOLUME, D.RIGHT_PEAK_PRESSURE, D.RIGHT_ME_PRESSURE, D.RIGHT_TYMP_TYPE, D.RIGHT_OSCOPE
											, D.SRT, D.SDISC, D.SDB, D.SHIFT_ESTAB_NUM, D.SHIFT_ESTAB_ID, D.SHIFT_ID
											--, D.WORKFLOW_ID, D.MASTER_FORM_ID, D.BATCH_ID, D.DOUBLE_CHECKED, D.CHK_USR_NAME, D.CHK_DATE_TIME
											, D.REVIEW_USR_NAME_ID, D.REVIEW_DATE, D.REVIEW_LOCK, convert(varchar(max), D.REVIEW_NOTE) , D.T0, D.T1, D.D1) 'D_CHKSUM'
											-------------------------------------
											, s.LEFT_8KHZ 's.LEFT_8KHZ'
											, case 
											when s.LEFT_8KHZ not in (91,92,93,94,96,97,98) then s.LEFT_8KHZ
											when s.LEFT_8KHZ in  (91,92,93,94,96,97,98)
												and D.LEFT_8KHZ not in (91,92,93,94,96,97,98) then D.LEFT_8KHZ 
											when s.LEFT_8KHZ in  (91,92,93,94,96,97,98)
												and D.LEFT_8KHZ in (91,92,93,94,96,97,98) then 92 end 'ALT_S.LEFT_8KHZ'
											, s.RIGHT_8KHZ 's.RIGHT_8KHZ'
											, case 
											when s.RIGHT_8KHZ not in (91,92,93,94,96,97,98) then s.RIGHT_8KHZ
											when s.RIGHT_8KHZ in  (91,92,93,94,96,97,98)
												and D.RIGHT_8KHZ not in (91,92,93,94,96,97,98) then D.RIGHT_8KHZ 
											when s.RIGHT_8KHZ in  (91,92,93,94,96,97,98)
												and D.RIGHT_8KHZ in (91,92,93,94,96,97,98) then 92 end  'ALT_S.RIGHT_8KHZ'
											, D.LEFT_8KHZ 'D.LEFT_8KHZ'
											, case 
											when D.LEFT_8KHZ not in (91,92,93,94,96,97,98) then D.LEFT_8KHZ
											when D.LEFT_8KHZ in  (91,92,93,94,96,97,98)
												and S.LEFT_8KHZ not in (91,92,93,94,96,97,98) then S.LEFT_8KHZ 
											when D.LEFT_8KHZ in  (91,92,93,94,96,97,98)
												and S.LEFT_8KHZ in (91,92,93,94,96,97,98) then 92 end 	 'ALT_D.LEFT_8KHZ'
											, D.RIGHT_8KHZ 'D.RIGHT_8KHZ'
											, case 
											when D.RIGHT_8KHZ not in (91,92,93,94,96,97,98) then D.RIGHT_8KHZ
											when D.RIGHT_8KHZ in  (91,92,93,94,96,97,98)
												and S.RIGHT_8KHZ not in (91,92,93,94,96,97,98) then S.RIGHT_8KHZ 
											when D.RIGHT_8KHZ in  (91,92,93,94,96,97,98)
												and S.RIGHT_8KHZ in (91,92,93,94,96,97,98) then 92 end  'ALT_D.RIGHT_8KHZ'
										--, 'SOURCE', s.* , 'DESTINATION', D.*
											-------------------------------------
											-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000';SELECT * 
										from HEARING S 
										left outer join HEARING D on S.EMPLOYEE_ID = @SourceID
																	and D.EMPLOYEE_ID = @DestinID
																	and S.TEST_DATE = D.TEST_DATE
																	and S.TEST_TIME = D.TEST_TIME
										where		S.employee_ID = @SourceID
											and coalesce(d.employee_id, @destinid) = @destinid
									) T1



		--select * from #TEST_ROWS

		declare TEST_Cursor cursor for select TEST_DATE, TEST_TIME
		 from #TEST_ROWS where duplicate = 1

		open TEST_Cursor

		fetch next from TEST_Cursor into @TEST_DATE, @TEST_TIME
		while @@Fetch_status = 0 
			begin 
								set @Duplicate = 1

		--  E     dbo.EXM_OptionsXref	
		-- select distinct table_ref from dbo.EXM_OptionsXref order by table_ref
		--	BLOODRESULT CVISIT ECG SPIROMETRY URINERESULT VISION XRAY
					-- PRINT  'CHECK EXM_OptionsXref'
						if @Duplicate = 1 and exists 
							(
		-- select distinct table_ref from kennedy.datapipe_prod.dbo.EXM_OptionsXref order by table_ref
		-- select distinct table_ref from TRUMAN.datapipe_test.dbo.EXM_OptionsXref order by table_ref
		-- select distinct table_ref from TRUMAN.datapipe_dev.dbo.EXM_OptionsXref order by table_ref
		-- BLOODRESULT, CVISIT, ECG, HEARING, ILOX, RESPFIT, SPIROMETRY, URINERESULT, VISION, XRAY
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '2353668'; DECLARE	@DestinID varchar(25);	set @DestinID = '2353669';declare @Test_date datetime, @test_Time datetime; set @test_date = '1989-11-29 00:00:00.000';set @test_time = '1900-01-01 07:14:00.000'
							 select 1 --, source.*, destin.* 
								from EXM_OptionsXref source
								left outer join EXM_OptionsXref Destin on 
														source.test_date = destin.test_date
														and source.test_time = destin.test_time
														and source.Table_Ref = Destin.Table_Ref
														and source.OPTION_TYPE = Destin.OPTION_TYPE
														and source.OPTION_ID = Destin.OPTION_ID
														and coalesce(source.Other_Key2, '') = coalesce(Destin.Other_Key2, '')
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and source.Table_Ref = 'HEARING'
											and ((DESTIN.employee_id is null) or 
												(  
													BINARY_CHECKSUM(source.created, source.created_by, source.notes, 
													source.date_start, source.date_stop, source.owner) <> 
													BINARY_CHECKSUM(destin.created, destin.created_by, destin.notes, 
													destin.date_start, destin.date_stop, destin.owner)
												)) )
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE and test_time = @Test_time 

								set @Duplicate = 0
							end

		----------------------------------------------------
		-- RI EXM_MEDICALREVIEWISSUES
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '2353668'; DECLARE	@DestinID varchar(25);	set @DestinID = '2353669';declare @Test_date datetime, @test_Time datetime; set @test_date = '1989-11-29 00:00:00.000';set @test_time = '1900-01-01 07:14:00.000'
							 select 1  --, source.*, destin.* 
								from EXM_MEDICALREVIEWISSUES source
									join EXM_MEDICALREVIEWFINDINGS SourceFindings on source.employee_id = SourceFindings.employee_id
																				and source.TEST_DATE = SourceFindings.TEST_DATE
																				and source.TEST_TIME = SourceFindings.TEST_TIME
																				and source.REVIEW_CATEGORY_ID = SourceFindings.REVIEW_CATEGORY_ID
																				and source.issue_id = SourceFindings.review_issue_id
								left outer join EXM_MEDICALREVIEWISSUES Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid
														and source.TEST_DATE = destin.TEST_DATE
														and source.TEST_TIME = destin.TEST_TIME
														and source.TYPE_ID = destin.TYPE_ID
														-- *** Level can be null
														and coalesce(source.LEVEL_ID, '') = coalesce(destin.LEVEL_ID, '')
									where	SOURCE.REVIEW_CATEGORY_ID = 15
											and source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and SourceFindings.review_action = 2
											and SourceFindings.review_status = 2
											and ((DESTIN.employee_id is null) or 
												(  
													BINARY_CHECKSUM(source.Clearance_Issue_Result_Name, source.Clearance_Issue_Result, 
													source.Clearance_Print_Flag, source.Clearance_Print_Flag, source.Clearance_Effective_Level_Flag, 
													source.Hearing_Ears_Affected, source.Clearance_Rule_Type)
													<> BINARY_CHECKSUM(destin.Clearance_Issue_Result_Name, destin.Clearance_Issue_Result, 
													destin.Clearance_Print_Flag, destin.Clearance_Print_Flag, destin.Clearance_Effective_Level_Flag, 
													destin.Hearing_Ears_Affected, destin.Clearance_Rule_Type)
												)))
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE and test_time = @Test_time 

								set @Duplicate = 0
							end

--   1	15070705	2353668	1989-11-29 00:00:00.000	1900-01-01 07:14:00.000	15	5	NULL	NULL	NULL	1	0	RIGHT	2012-08-02 13:36:01.000	HOOVER$	NULL	
--		15070714	2353669	1989-11-29 00:00:00.000	1900-01-01 07:14:00.000	15	5	NULL	NULL	NULL	1	0	RIGHT	2012-08-02 13:46:28.000	HOOVER$	NULL

		-- RF EXM_MEDICALREVIEWFINDINGS
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '2353668'; DECLARE	@DestinID varchar(25);	set @DestinID = '2353669';declare @Test_date datetime, @test_Time datetime; set @test_date = '1989-11-29 00:00:00.000';set @test_time = '1900-01-01 07:14:00.000'
							 select 1 --, source.*, sourceIssues.* , destin.*, destinIssues.*
								from EXM_MEDICALREVIEWFINDINGS source
									join EXM_MEDICALREVIEWISSUES sourceIssues
											on source.employee_id = @SourceID
												and source.employee_id = sourceIssues.employee_id
												and source.TEST_DATE = sourceIssues.TEST_DATE
												and source.TEST_TIME = sourceIssues.TEST_TIME
												and source.REVIEW_CATEGORY_ID = sourceIssues.REVIEW_CATEGORY_ID
												and source.review_issue_id = sourceIssues.issue_id
								left outer join EXM_MEDICALREVIEWFINDINGS Destin 
									join EXM_MEDICALREVIEWISSUES DestinIssues
											on Destin.employee_id = DestinIssues.employee_id
												and Destin.TEST_DATE = DestinIssues.TEST_DATE
												and Destin.TEST_TIME = DestinIssues.TEST_TIME
												and Destin.REVIEW_CATEGORY_ID = DestinIssues.REVIEW_CATEGORY_ID
												and Destin.review_issue_id = DestinIssues.issue_id
											on 			source.employee_id = @SourceID
														and destin.employee_id = @destinid
														and source.TEST_DATE = destin.TEST_DATE
														and source.TEST_TIME = destin.TEST_TIME
														and source.Review_Category_ID = destin.Review_Category_ID
														--and source.Review_Issue_ID = destin.Review_Issue_ID
														and sourceIssues.TYPE_ID = DestinIssues.TYPE_ID
														-- *** Level can be null
														and coalesce(sourceIssues.LEVEL_ID, '') = coalesce(DestinIssues.LEVEL_ID, '')
									where	source.Review_Category_ID = 15
											and source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and source.review_action = 2
											and source.review_status = 2
											and ((DESTIN.employee_id is null) or 
												(  
													BINARY_CHECKSUM(SOURCE.Reviewer_Name, SOURCE.Review_Date, SOURCE.Reviewer_Role, SOURCE.Review_Action
													, SOURCE.Review_Status, SOURCE.ReviewComments, SOURCE.Clearance_Effective_Level_Flag
													, SOURCE.Clearance_Not_Reached)
													<> BINARY_CHECKSUM(DESTIN.Reviewer_Name, DESTIN.Review_Date, DESTIN.Reviewer_Role, DESTIN.Review_Action
													, DESTIN.Review_Status, DESTIN.ReviewComments, DESTIN.Clearance_Effective_Level_Flag
													, DESTIN.Clearance_Not_Reached)
												)))
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE and test_time = @Test_time 

								set @Duplicate = 0
							end

		-- DECLARE	@SourceID varchar(25);	set @SourceID = '2353668'; DECLARE	@DestinID varchar(25);	set @DestinID = '2353669';declare @Test_date datetime, @test_Time datetime; set @test_date = '1989-11-29 00:00:00.000';set @test_time = '1900-01-01 07:14:00.000'
		--select * from EXM_MEDICALREVIEWFINDINGS where employee_id in (2353668,2353669) and Review_Category_ID = 15
		--begin transaction
		----update EXM_MEDICALREVIEWFINDINGS set reviewer_name = 'ME' where employee_id = 2353668 and Review_Category_ID = 15 and review_issue_id = 15070705
		--update EXM_MEDICALREVIEWFINDINGS set reviewer_name = 'Examinetics Audiology' where employee_id = 2353668 and Review_Category_ID = 15 and review_issue_id = 15070705
		--commit
		----------------------------------------------------
		--   23   EXM_Hearing                         562869122    HEARING         3  PERSONNEL / HEARING / EXM_Hearing                            EXM_Hearing / HEARING / PERSONNEL                           
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
							 select 1 -- , source.*, destin.* 
								from EXM_Hearing source
								left outer join EXM_Hearing Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid
														and source.TEST_DATE = destin.TEST_DATE
														and source.TEST_TIME = destin.TEST_TIME
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) or 
												(  
													BINARY_CHECKSUM(
													--source.Test_Year, source.Test_Reason, source.Age, 
													--source.Left_Mid_Range_Avg, source.Left_Mid_Range_Avg_Age_Corr, 
													--source.Left_10dB_Change, source.Left_10dB_Change_Age_Corr, 
													--source.Left_25dB_Change, source.Left_25dB_Change_Age_Corr, 
													--source.Left_10dB_Shift, source.Left_10dB_Shift_Age_Corr, 
													--source.Left_25dB_Shift, source.Left_25dB_Shift_Age_Corr, 
													source.Left_10dB_Baseline, source.Left_10dB_Baseline_Age_Corr, 
													source.Left_25dB_Baseline, source.Left_25dB_Baseline_Age_Corr, 
													--source.Left_Impairment, source.Left_Baseline_Eligible, 
													--source.Right_Mid_Range_Avg, source.Right_Mid_Range_Avg_Age_Corr, 
													--source.Right_10dB_Change, source.Right_10dB_Change_Age_Corr, 
													--source.Right_25dB_Change, source.Right_25dB_Change_Age_Corr, 
													--source.Right_10dB_Shift, source.Right_10dB_Shift_Age_Corr, 
													--source.Right_25dB_Shift, source.Right_25dB_Shift_Age_Corr, 
													source.Right_10dB_Baseline, source.Right_10dB_Baseline_Age_Corr, 
													source.Right_25dB_Baseline, source.Right_25dB_Baseline_Age_Corr, 
													--source.Right_Impairment, source.Right_Baseline_Eligible, source.Binaural_Impairment, 
													--source.Impairment_Formula, source.Profile_State, source.Profile_State_Revision_Date, 
													--source.Left_10dB_BL_Revision_Date, source.Left_10dB_BL_Revision_Date_Age_Corr, 
													--source.Left_25dB_BL_Revision_Date, source.Left_25dB_BL_Revision_Date_Age_Corr, 
													--source.Left_10dB_BL_Revision_Name, source.Left_10dB_BL_Revision_Name_Age_Corr, 
													--source.Left_25dB_BL_Revision_Name, source.Left_25dB_BL_Revision_Name_Age_Corr, 
													--source.Left_10dB_BL_Revision_Reason, source.Left_10dB_BL_Revision_Reason_Age_Corr, 
													--source.Left_25dB_BL_Revision_Reason, source.Left_25dB_BL_Revision_Reason_Age_Corr, 
													--source.Right_10dB_BL_Revision_Date, source.Right_10dB_BL_Revision_Date_Age_Corr, 
													--source.Right_25dB_BL_Revision_Date, source.Right_25dB_BL_Revision_Date_Age_Corr, 
													--source.Right_10dB_BL_Revision_Name, source.Right_10dB_BL_Revision_Name_Age_Corr, 
													--source.Right_25dB_BL_Revision_Name, source.Right_25dB_BL_Revision_Name_Age_Corr, 
													--source.Right_10dB_BL_Revision_Reason, source.Right_10dB_BL_Revision_Reason_Age_Corr, 
													--source.Right_25dB_BL_Revision_Reason, source.Right_25dB_BL_Revision_Reason_Age_Corr, 
													source.Left_STS, 
													--source.Left_STS_Change, source.Left_STS_Shift, source.Left_STS_Baseline, 
													--source.Left_STS_Revision_Date, source.Left_STS_Revision_Name, source.Left_STS_Revision_Reason, 
													source.Right_STS, 
													--source.Right_STS_Change, source.Right_STS_Shift, source.Right_STS_Baseline, 
													--source.Right_STS_Revision_Date, source.Right_STS_Revision_Name, source.Right_STS_Revision_Reason, 
													source.Left_PR, 
													--source.Left_PR_Change, source.Left_PR_Shift, source.Left_PR_Baseline, 
													--source.Left_PR_Revision_Date, source.Left_PR_Revision_Name, source.Left_PR_Revision_Reason, 
													source.Right_PR
													--source.Right_PR_Change, source.Right_PR_Shift, source.Right_PR_Baseline, 
													--source.Right_PR_Revision_Date, source.Right_PR_Revision_Name, source.Right_PR_Revision_Reason, 
													--source.Age_Correction_Applied, source.Age_Correction_Factor, source.Date_Created, 
													--source.Date_Work_Relatedness_Evaluation_Received, 
													--source.Left_10dB_Age_Correction_Factor, source.Left_25dB_Age_Correction_Factor, 
													--source.Right_10dB_Age_Correction_Factor, source.Right_25dB_Age_Correction_Factor, 
													--source.Baseline_Revision_Notes, 
													--source.Left_10dB_BL_DateTime, source.Left_25dB_BL_DateTime, 
													--source.Right_10dB_BL_DateTime, source.Right_25dB_BL_DateTime
													)
													<>
													BINARY_CHECKSUM(
													--source.Test_Year, source.Test_Reason, source.Age, 
													--source.Left_Mid_Range_Avg, source.Left_Mid_Range_Avg_Age_Corr, 
													--source.Left_10dB_Change, source.Left_10dB_Change_Age_Corr, 
													--source.Left_25dB_Change, source.Left_25dB_Change_Age_Corr, 
													--source.Left_10dB_Shift, source.Left_10dB_Shift_Age_Corr, 
													--source.Left_25dB_Shift, source.Left_25dB_Shift_Age_Corr, 
													source.Left_10dB_Baseline, source.Left_10dB_Baseline_Age_Corr, 
													source.Left_25dB_Baseline, source.Left_25dB_Baseline_Age_Corr, 
													--source.Left_Impairment, source.Left_Baseline_Eligible, 
													--source.Right_Mid_Range_Avg, source.Right_Mid_Range_Avg_Age_Corr, 
													--source.Right_10dB_Change, source.Right_10dB_Change_Age_Corr, 
													--source.Right_25dB_Change, source.Right_25dB_Change_Age_Corr, 
													--source.Right_10dB_Shift, source.Right_10dB_Shift_Age_Corr, 
													--source.Right_25dB_Shift, source.Right_25dB_Shift_Age_Corr, 
													source.Right_10dB_Baseline, source.Right_10dB_Baseline_Age_Corr, 
													source.Right_25dB_Baseline, source.Right_25dB_Baseline_Age_Corr, 
													--source.Right_Impairment, source.Right_Baseline_Eligible, source.Binaural_Impairment, 
													--source.Impairment_Formula, source.Profile_State, source.Profile_State_Revision_Date, 
													--source.Left_10dB_BL_Revision_Date, source.Left_10dB_BL_Revision_Date_Age_Corr, 
													--source.Left_25dB_BL_Revision_Date, source.Left_25dB_BL_Revision_Date_Age_Corr, 
													--source.Left_10dB_BL_Revision_Name, source.Left_10dB_BL_Revision_Name_Age_Corr, 
													--source.Left_25dB_BL_Revision_Name, source.Left_25dB_BL_Revision_Name_Age_Corr, 
													--source.Left_10dB_BL_Revision_Reason, source.Left_10dB_BL_Revision_Reason_Age_Corr, 
													--source.Left_25dB_BL_Revision_Reason, source.Left_25dB_BL_Revision_Reason_Age_Corr, 
													--source.Right_10dB_BL_Revision_Date, source.Right_10dB_BL_Revision_Date_Age_Corr, 
													--source.Right_25dB_BL_Revision_Date, source.Right_25dB_BL_Revision_Date_Age_Corr, 
													--source.Right_10dB_BL_Revision_Name, source.Right_10dB_BL_Revision_Name_Age_Corr, 
													--source.Right_25dB_BL_Revision_Name, source.Right_25dB_BL_Revision_Name_Age_Corr, 
													--source.Right_10dB_BL_Revision_Reason, source.Right_10dB_BL_Revision_Reason_Age_Corr, 
													--source.Right_25dB_BL_Revision_Reason, source.Right_25dB_BL_Revision_Reason_Age_Corr, 
													source.Left_STS, 
													--source.Left_STS_Change, source.Left_STS_Shift, source.Left_STS_Baseline, 
													--source.Left_STS_Revision_Date, source.Left_STS_Revision_Name, source.Left_STS_Revision_Reason, 
													source.Right_STS, 
													--source.Right_STS_Change, source.Right_STS_Shift, source.Right_STS_Baseline, 
													--source.Right_STS_Revision_Date, source.Right_STS_Revision_Name, source.Right_STS_Revision_Reason, 
													source.Left_PR, 
													--source.Left_PR_Change, source.Left_PR_Shift, source.Left_PR_Baseline, 
													--source.Left_PR_Revision_Date, source.Left_PR_Revision_Name, source.Left_PR_Revision_Reason, 
													source.Right_PR
													--source.Right_PR_Change, source.Right_PR_Shift, source.Right_PR_Baseline, 
													--source.Right_PR_Revision_Date, source.Right_PR_Revision_Name, source.Right_PR_Revision_Reason, 
													--source.Age_Correction_Applied, source.Age_Correction_Factor, source.Date_Created, 
													--source.Date_Work_Relatedness_Evaluation_Received, 
													--source.Left_10dB_Age_Correction_Factor, source.Left_25dB_Age_Correction_Factor, 
													--source.Right_10dB_Age_Correction_Factor, source.Right_25dB_Age_Correction_Factor, 
													--source.Baseline_Revision_Notes, 
													--source.Left_10dB_BL_DateTime, source.Left_25dB_BL_DateTime, 
													--source.Right_10dB_BL_DateTime, source.Right_25dB_BL_DateTime
													)
													)))
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE and test_time = @Test_time 

								set @Duplicate = 0
							end

		----   24   EXM_HearingBaselineRevisionHistory  719393682    HEARING         3  PERSONNEL / HEARING / EXM_HearingBaselineRevisionHistory     EXM_HearingBaselineRevisionHistory / HEARING / PERSONNEL    
		--
		---- Removed: not in use per Eric
		--
		--				if @Duplicate = 1 and exists 
		--					(
		---- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
		--					 select 1 -- , source.*, destin.* 
		--						from EXM_HearingBaselineRevisionHistory source
		--						left outer join EXM_HearingBaselineRevisionHistory Destin on 
		--												source.employee_id = @SourceID
		--												and destin.employee_id = @destinid
		--												and source.TEST_DATE = destin.TEST_DATE
		--												and source.TEST_TIME = destin.TEST_TIME
		--							where	source.employee_id = @SourceID
		--									and coalesce(destin.employee_id, @destinid) = @destinid
		--									and source.test_date = @TEST_DATE 
		--									and source.TEST_TIME = @TEST_TIME
		--									and ((DESTIN.employee_id is null) or 
		--										(
		--											BINARY_CHECKSUM(
		--											source.Change_Scope, 
		--											source.Baseline_Type, 
		--											source.Ear_Affected, 
		--											source.Decibal_Scope, 
		--											source.Age_Corrected, 
		--											source.Date_Time_Changed)
		--											<> BINARY_CHECKSUM(
		--											DESTIN.Change_Scope, 
		--											DESTIN.Baseline_Type, 
		--											DESTIN.Ear_Affected, 
		--											DESTIN.Decibal_Scope, 
		--											DESTIN.Age_Corrected, 
		--											DESTIN.Date_Time_Changed)
		--										)))
		--					begin
		--						update #Test_Rows 
		--							set duplicate = 0 where test_date = @TEST_DATE and test_time = @Test_time 
--
--								set @Duplicate = 0
		--					end

		--   26   HEARATTCH                           1154103152   HEARING         3  PERSONNEL / HEARING / HEARATTCH                              HEARATTCH / HEARING / PERSONNEL                             
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
							 select 1 -- , source.*, destin.* 
								from HEARATTCH source
								left outer join HEARATTCH Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid
														and source.TEST_DATE = destin.TEST_DATE
														and source.TEST_TIME = destin.TEST_TIME
		--												and source.page_id =   destin.page_id
														and BINARY_CHECKSUM(source.FILE_SOURCE, source.DESCRIPTION)
														= BINARY_CHECKSUM(DESTIN.FILE_SOURCE, DESTIN.DESCRIPTION)
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) or 
												(
													BINARY_CHECKSUM(convert(varbinary(max), source.INTERNAL_ATTCH))
													<> BINARY_CHECKSUM(convert(varbinary(max), DESTIN.INTERNAL_ATTCH))
												)))
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE and test_time = @Test_time 

								set @Duplicate = 0
							end

		--   27   HEARDIAGNOSIS                       1186103266   HEARING         3  PERSONNEL / HEARING / HEARDIAGNOSIS                          HEARDIAGNOSIS / HEARING / PERSONNEL                         
					-- PRINT  'CHECK HEARDIAGNOSIS'
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								select 1 
								from HEARDIAGNOSIS source
								left outer join HEARDIAGNOSIS Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid												
														and source.TEST_DATE		= destin.TEST_DATE
														and source.TEST_TIME		= destin.TEST_TIME
														and source.DIAGNOSIS_ID			=   destin.DIAGNOSIS_ID
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and (DESTIN.employee_id is null) )
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE  and test_time = @Test_time 

								set @Duplicate = 0
							end

		--   28   HEARITEM                            1666104976   HEARING         3  PERSONNEL / HEARING / HEARITEM                               HEARITEM / HEARING / PERSONNEL                              
					-- PRINT  'CHECK HEARITEM'
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								select 1 
								from HEARITEM source
								left outer join HEARITEM Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid												
														and source.TEST_DATE		= destin.TEST_DATE
														and source.TEST_TIME		= destin.TEST_TIME
														and source.ITEM_ID			=   destin.ITEM_ID
														and source.MASTER_FORM_ID	=   destin.MASTER_FORM_ID
														and source.USER_FORM_ID		=   destin.USER_FORM_ID	
														and source.EFFECTIVE_DATE	=   destin.EFFECTIVE_DATE
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) or 
												(
													BINARY_CHECKSUM(source.DATA_VALUE) <> BINARY_CHECKSUM(destin.DATA_VALUE)
												)))
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE  and test_time = @Test_time 

								set @Duplicate = 0
							end

		--   29   HEARJOB                             1698105090   HEARING         3  PERSONNEL / HEARING / HEARJOB                                HEARJOB / HEARING / PERSONNEL                               
					-- PRINT  'CHECK HEARJOB'
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								select 1 
								from HEARJOB source
								left outer join HEARJOB Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid												
														and source.TEST_DATE		= destin.TEST_DATE
														and source.TEST_TIME		= destin.TEST_TIME
														and source.JOB_ID			=   destin.JOB_ID
														and source.VALID_START_DATE	=   destin.VALID_START_DATE
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) or 
												(
													BINARY_CHECKSUM(source.PCNT) <> BINARY_CHECKSUM(destin.PCNT)
												)))
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE  and test_time = @Test_time 

								set @Duplicate = 0
							end

		--   30   HEARNOTE                            1730105204   HEARING         3  PERSONNEL / HEARING / HEARNOTE                               HEARNOTE / HEARING / PERSONNEL                              
					-- PRINT  'CHECK HEARNOTE'
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								select 1 
								from HEARNOTE source
								left outer join HEARNOTE Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid
														and source.TEST_DATE = destin.TEST_DATE
														and source.TEST_TIME = destin.TEST_TIME
														and source.CREATE_DATE =   destin.CREATE_DATE
														and source.CREATE_TIME =   destin.CREATE_TIME
														and source.USR_NAME_ID =   destin.USR_NAME_ID
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) or 
												(
													BINARY_CHECKSUM(convert(varchar(max), source.NOTE), source.NOTE_TYPE)
													<> BINARY_CHECKSUM(convert(varchar(max), destin.NOTE), destin.NOTE_TYPE)
												)) )
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE  and test_time = @Test_time 

								set @Duplicate = 0
							end		

		--   31   HEARPOSITION                        1762105318   HEARING         3  PERSONNEL / HEARING / HEARPOSITION                           HEARPOSITION / HEARING / PERSONNEL                          
					-- PRINT  'CHECK HEARPOSITION'
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								select 1 
								from HEARPOSITION source
								left outer join HEARPOSITION Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid												
														and source.TEST_DATE		= destin.TEST_DATE
														and source.TEST_TIME		= destin.TEST_TIME
														and source.POSITION_ID			=   destin.POSITION_ID
														and source.VALID_START_DATE	=   destin.VALID_START_DATE
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) or 
												(
													BINARY_CHECKSUM(source.PCNT) <> BINARY_CHECKSUM(destin.PCNT)
												)))
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE  and test_time = @Test_time 

								set @Duplicate = 0
							end


		--   32   HEARTASK                            1794105432   HEARING         3  PERSONNEL / HEARING / HEARTASK                               HEARTASK / HEARING / PERSONNEL                              
					-- PRINT  'CHECK HEARTASK'
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								select 1 
								from HEARTASK source
								left outer join HEARTASK Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid												
														and source.TEST_DATE		= destin.TEST_DATE
														and source.TEST_TIME		= destin.TEST_TIME
														and source.TASK_ID			=   destin.TASK_ID
														and source.VALID_START_DATE	=   destin.VALID_START_DATE
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) or 
												(
													BINARY_CHECKSUM(source.PCNT) <> BINARY_CHECKSUM(destin.PCNT)
												)))
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE  and test_time = @Test_time 

								set @Duplicate = 0
							end

		--   33   HEARWORKFLOW                        1826105546   HEARING         3  PERSONNEL / HEARING / HEARWORKFLOW                           HEARWORKFLOW / HEARING / PERSONNEL                          
					-- PRINT  'CHECK HEARWORKFLOW'
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								select 1 --, *
								from HEARWORKFLOW source
								left outer join HEARWORKFLOW Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid
														and source.TEST_DATE = destin.TEST_DATE
														and source.TEST_TIME = destin.TEST_TIME
														and source.WORKFLOW_ID =   destin.WORKFLOW_ID
														and source.MASTER_FORM_ID =   destin.MASTER_FORM_ID
														and source.ORDER_NUM =   destin.ORDER_NUM
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) or 
												(  
													BINARY_CHECKSUM(
													source.GROUP_ACTION, source.USR_NAME_ID, source.CURRENT_RECORD
													, convert(varchar(max), source.NOTE), source.GROUP_ID)
													<> BINARY_CHECKSUM(
													DESTIN.GROUP_ACTION, DESTIN.USR_NAME_ID, DESTIN.CURRENT_RECORD, 
													convert(varchar(max), DESTIN.NOTE), DESTIN.GROUP_ID)	
												)) )
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE  and test_time = @Test_time 

								set @Duplicate = 0
							end


		--  R     dbo.EXM_VendorTestRef
					-- PRINT  'CHECK EXM_VendorTestRef'
		--		select EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH
		--		from EXM_VendorTestRef WHERE employee_ID = @SourceID 
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
							 select 1  --, source.*, destin.* 
								from EXM_VendorTestRef source
									join dbo.EXMCDF_Record_Type RT on source.TestRecordType_ID = RT.ID
								left outer join EXM_VendorTestRef Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid
														and source.record_date = destin.record_date
														and source.record_time = destin.record_time
														and source.TestRecordType_ID =   destin.TestRecordType_ID
														and source.Vendor_ID =   destin.Vendor_ID
														and source.RefType_ID =   destin.RefType_ID
									where	RT.Name = 'HEARING'
											and source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.record_date = @TEST_DATE 
											and source.record_time = @TEST_TIME
											and (
													(DESTIN.employee_id is null) 
												or 
													(
														BINARY_CHECKSUM(source.REF_STR)
														<> BINARY_CHECKSUM(DESTIN.REF_STR)
													)
												)
							)
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE and test_time = @Test_time 

								set @Duplicate = 0
							end

				fetch next from TEST_Cursor into @TEST_DATE, @TEST_TIME

			end 								 

		close TEST_Cursor
		deallocate TEST_Cursor

			------------------------------------------------------------------------------------
		if @SuppressResultSets = 'NO'
			begin
				select * from #Test_ROWS
			end 

		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
		while exists (select 1 from #TEST_ROWS  
--									join HEARING TEST on 
--											TEST.EMPLOYEE_ID = @DestinID
--											and (TR.TEST_DATE + coalesce(tr.ALT_TEST_TIME, tr.TEST_TIME)
--											= TEST.TEST_DATE + TEST.TEST_TIME)
								where duplicate = 0 and datetimeconflict = 1
									and (#TEST_ROWS.TEST_DATE + coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME)
											in (select TR2.test_Date + coalesce(TR2.ALT_TEST_TIME, TR2.TEST_TIME) from #TEST_ROWS TR2
												where Insert_ID <> #TEST_ROWS.Insert_ID	)										or #TEST_ROWS.TEST_DATE + coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME)
											in (select test_Date + test_time from HEARING 
													where EMPLOYEE_ID = @DestinID)
										)

									)
									
			begin
				update #TEST_ROWS
					set ALT_TEST_TIME = dateadd(Minute, 1, coalesce(ALT_TEST_TIME, TEST_TIME))
					from #TEST_ROWS where duplicate = 0 and DateTimeConflict = 1 
--									and (#TEST_ROWS.TEST_DATE + coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME)
--											in (select TR2.test_Date + coalesce(TR2.ALT_TEST_TIME, TR2.TEST_TIME) from #TEST_ROWS TR2
--												where Insert_ID <> #TEST_ROWS.Insert_ID	)										or #TEST_ROWS.TEST_DATE + coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME)
--											in (select test_Date + test_time from HEARING 
--													where EMPLOYEE_ID = @DestinID)
--										)

--						and (
--							
--							or test_date + coalesce(ALT_TEST_TIME, TEST_TIME) in 
--								(select test_date + test_time from HEARING
--									where employee_id = @Destinid 
--								--and test_Date = #TEST_ROWS.TEST_DATE
--								)
--							)

			END -- while

		if @SuppressResultSets = 'NO'
			begin
				select * from #Test_ROWS
			end 


		-- declare @EMPLOYEE_MERGE_ID int;set @EMPLOYEE_MERGE_ID = 1; declare @MERGE_ID int;set @MERGE_ID = 1; DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			insert into dbo.EXM_TABLE_MERGE_LOG (EMPLOYEE_MERGE_ID, MERGE_ID, TABLE_NAME, Is_Duplicate, DateTimeConflict, Test_Date, Original_Test_Time, Modified_Test_Time)
				select @EMPLOYEE_MERGE_ID, @MERGE_ID, TABLE_NAME, DUPLICATE, DateTimeConflict, TEST_DATE, TEST_TIME, ALT_TEST_TIME
				from #Test_ROWS



--			insert into #MRG_EXM_HEARING_TEST_ID (id, Employee_id, Record_Date, Record_Time, ALT_RECORD_TIME)
--			select test.id, test.Employee_id, test.Record_Date, test.Record_Time, TR.ALT_TEST_TIME
--			from EXM_HEARING_TEST_ID TEST
--								join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
--													and TEST.RECORD_DATE = tr.test_date
--													and TEST.RECORD_TIME = tr.test_time
--													and tr.duplicate = 0 	



		--   95   HEARING                             1002486650   PERSONNEL       2  PERSONNEL / HEARING                                          HEARING / PERSONNEL                                         
			insert into  #MRG_HEARING (EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, ESTAB_NUM, ESTAB_ID, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, TEST_TYPE, PROTECTION_USED, INSTRUMENT_ID, NOISE_EXPOSURE, UNPROTECTED_EXPOSURE, PROVIDER_ID, VENDOR_ID, TEST_NOTES, LEFT_250HZ, LEFT_500HZ, LEFT_750HZ, LEFT_1KHZ, LEFT_2KHZ, LEFT_3KHZ, LEFT_4KHZ, LEFT_6KHZ, LEFT_8KHZ, LEFT_1KHZRT, RIGHT_250HZ, RIGHT_500HZ, RIGHT_750HZ, RIGHT_1KHZ, RIGHT_2KHZ, RIGHT_3KHZ, RIGHT_4KHZ, RIGHT_6KHZ, RIGHT_8KHZ, RIGHT_1KHZRT, LEFT_VOLUME, LEFT_PEAK_PRESSURE, LEFT_ME_PRESSURE, LEFT_TYMP_TYPE, LEFT_OSCOPE, RIGHT_VOLUME, RIGHT_PEAK_PRESSURE, RIGHT_ME_PRESSURE, RIGHT_TYMP_TYPE, RIGHT_OSCOPE, SRT, SDISC, SDB, SHIFT_ESTAB_NUM, SHIFT_ESTAB_ID, SHIFT_ID, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE, T0, T1, D1 )
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			select @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE,  coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, MOD_USR_NAME, MOD_DATE_TIME, ESTAB_NUM, ESTAB_ID, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, TEST_TYPE, PROTECTION_USED, INSTRUMENT_ID, NOISE_EXPOSURE, UNPROTECTED_EXPOSURE, PROVIDER_ID, VENDOR_ID, TEST_NOTES, LEFT_250HZ, LEFT_500HZ, LEFT_750HZ, LEFT_1KHZ, LEFT_2KHZ, LEFT_3KHZ, LEFT_4KHZ, LEFT_6KHZ, LEFT_8KHZ, LEFT_1KHZRT, RIGHT_250HZ, RIGHT_500HZ, RIGHT_750HZ, RIGHT_1KHZ, RIGHT_2KHZ, RIGHT_3KHZ, RIGHT_4KHZ, RIGHT_6KHZ, RIGHT_8KHZ, RIGHT_1KHZRT, LEFT_VOLUME, LEFT_PEAK_PRESSURE, LEFT_ME_PRESSURE, LEFT_TYMP_TYPE, LEFT_OSCOPE, RIGHT_VOLUME, RIGHT_PEAK_PRESSURE, RIGHT_ME_PRESSURE, RIGHT_TYMP_TYPE, RIGHT_OSCOPE, SRT, SDISC, SDB, SHIFT_ESTAB_NUM, SHIFT_ESTAB_ID, SHIFT_ID, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE, T0, T1, D1
			from HEARING TEST
					join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
										and TEST.TEST_DATE = tr.test_date
										and TEST.TEST_TIME = tr.test_time
										and tr.duplicate = 0 	
			------------------------------------------------------------------------------------
		--   23   EXM_Hearing                         562869122    HEARING         3  PERSONNEL / HEARING / EXM_Hearing                            EXM_Hearing / HEARING / PERSONNEL                           
			INSERT INTO #MRG_EXM_Hearing (EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, Test_Year, Test_Reason, Age, Left_Mid_Range_Avg, Left_Mid_Range_Avg_Age_Corr, Left_10dB_Change, Left_10dB_Change_Age_Corr, Left_25dB_Change, Left_25dB_Change_Age_Corr, Left_10dB_Shift, Left_10dB_Shift_Age_Corr, Left_25dB_Shift, Left_25dB_Shift_Age_Corr, Left_10dB_Baseline, Left_10dB_Baseline_Age_Corr, Left_25dB_Baseline, Left_25dB_Baseline_Age_Corr, Left_Impairment, Left_Baseline_Eligible, Right_Mid_Range_Avg, Right_Mid_Range_Avg_Age_Corr, Right_10dB_Change, Right_10dB_Change_Age_Corr, Right_25dB_Change, Right_25dB_Change_Age_Corr, Right_10dB_Shift, Right_10dB_Shift_Age_Corr, Right_25dB_Shift, Right_25dB_Shift_Age_Corr, Right_10dB_Baseline, Right_10dB_Baseline_Age_Corr, Right_25dB_Baseline, Right_25dB_Baseline_Age_Corr, Right_Impairment, Right_Baseline_Eligible, Binaural_Impairment, Impairment_Formula, Profile_State, Profile_State_Revision_Date, Left_10dB_BL_Revision_Date, Left_10dB_BL_Revision_Date_Age_Corr, Left_25dB_BL_Revision_Date, Left_25dB_BL_Revision_Date_Age_Corr, Left_10dB_BL_Revision_Name, Left_10dB_BL_Revision_Name_Age_Corr, Left_25dB_BL_Revision_Name, Left_25dB_BL_Revision_Name_Age_Corr, Left_10dB_BL_Revision_Reason, Left_10dB_BL_Revision_Reason_Age_Corr, Left_25dB_BL_Revision_Reason, Left_25dB_BL_Revision_Reason_Age_Corr, Right_10dB_BL_Revision_Date, Right_10dB_BL_Revision_Date_Age_Corr, Right_25dB_BL_Revision_Date, Right_25dB_BL_Revision_Date_Age_Corr, Right_10dB_BL_Revision_Name, Right_10dB_BL_Revision_Name_Age_Corr, Right_25dB_BL_Revision_Name, Right_25dB_BL_Revision_Name_Age_Corr, Right_10dB_BL_Revision_Reason, Right_10dB_BL_Revision_Reason_Age_Corr, Right_25dB_BL_Revision_Reason, Right_25dB_BL_Revision_Reason_Age_Corr, Left_STS, Left_STS_Change, Left_STS_Shift, Left_STS_Baseline, Left_STS_Revision_Date, Left_STS_Revision_Name, Left_STS_Revision_Reason, Right_STS, Right_STS_Change, Right_STS_Shift, Right_STS_Baseline, Right_STS_Revision_Date, Right_STS_Revision_Name, Right_STS_Revision_Reason, Left_PR, Left_PR_Change, Left_PR_Shift, Left_PR_Baseline, Left_PR_Revision_Date, Left_PR_Revision_Name, Left_PR_Revision_Reason, Right_PR, Right_PR_Change, Right_PR_Shift, Right_PR_Baseline, Right_PR_Revision_Date, Right_PR_Revision_Name, Right_PR_Revision_Reason, Age_Correction_Applied, Age_Correction_Factor, Date_Created, Date_Work_Relatedness_Evaluation_Received, Left_10dB_Age_Correction_Factor, Left_25dB_Age_Correction_Factor, Right_10dB_Age_Correction_Factor, Right_25dB_Age_Correction_Factor, Baseline_Revision_Notes, Left_10dB_BL_DateTime, Left_25dB_BL_DateTime, Right_10dB_BL_DateTime, Right_25dB_BL_DateTime)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, MOD_USR_NAME, MOD_DATE_TIME, Test_Year, Test_Reason, Age, Left_Mid_Range_Avg, Left_Mid_Range_Avg_Age_Corr, Left_10dB_Change, Left_10dB_Change_Age_Corr, Left_25dB_Change, Left_25dB_Change_Age_Corr, Left_10dB_Shift, Left_10dB_Shift_Age_Corr, Left_25dB_Shift, Left_25dB_Shift_Age_Corr, Left_10dB_Baseline, Left_10dB_Baseline_Age_Corr, Left_25dB_Baseline, Left_25dB_Baseline_Age_Corr, Left_Impairment, Left_Baseline_Eligible, Right_Mid_Range_Avg, Right_Mid_Range_Avg_Age_Corr, Right_10dB_Change, Right_10dB_Change_Age_Corr, Right_25dB_Change, Right_25dB_Change_Age_Corr, Right_10dB_Shift, Right_10dB_Shift_Age_Corr, Right_25dB_Shift, Right_25dB_Shift_Age_Corr, Right_10dB_Baseline, Right_10dB_Baseline_Age_Corr, Right_25dB_Baseline, Right_25dB_Baseline_Age_Corr, Right_Impairment, Right_Baseline_Eligible, Binaural_Impairment, Impairment_Formula, Profile_State, Profile_State_Revision_Date, Left_10dB_BL_Revision_Date, Left_10dB_BL_Revision_Date_Age_Corr, Left_25dB_BL_Revision_Date, Left_25dB_BL_Revision_Date_Age_Corr, Left_10dB_BL_Revision_Name, Left_10dB_BL_Revision_Name_Age_Corr, Left_25dB_BL_Revision_Name, Left_25dB_BL_Revision_Name_Age_Corr, Left_10dB_BL_Revision_Reason, Left_10dB_BL_Revision_Reason_Age_Corr, Left_25dB_BL_Revision_Reason, Left_25dB_BL_Revision_Reason_Age_Corr, Right_10dB_BL_Revision_Date, Right_10dB_BL_Revision_Date_Age_Corr, Right_25dB_BL_Revision_Date, Right_25dB_BL_Revision_Date_Age_Corr, Right_10dB_BL_Revision_Name, Right_10dB_BL_Revision_Name_Age_Corr, Right_25dB_BL_Revision_Name, Right_25dB_BL_Revision_Name_Age_Corr, Right_10dB_BL_Revision_Reason, Right_10dB_BL_Revision_Reason_Age_Corr, Right_25dB_BL_Revision_Reason, Right_25dB_BL_Revision_Reason_Age_Corr, Left_STS, Left_STS_Change, Left_STS_Shift, Left_STS_Baseline, Left_STS_Revision_Date, Left_STS_Revision_Name, Left_STS_Revision_Reason, Right_STS, Right_STS_Change, Right_STS_Shift, Right_STS_Baseline, Right_STS_Revision_Date, Right_STS_Revision_Name, Right_STS_Revision_Reason, Left_PR, Left_PR_Change, Left_PR_Shift, Left_PR_Baseline, Left_PR_Revision_Date, Left_PR_Revision_Name, Left_PR_Revision_Reason, Right_PR, Right_PR_Change, Right_PR_Shift, Right_PR_Baseline, Right_PR_Revision_Date, Right_PR_Revision_Name, Right_PR_Revision_Reason, Age_Correction_Applied, Age_Correction_Factor, Date_Created, Date_Work_Relatedness_Evaluation_Received, Left_10dB_Age_Correction_Factor, Left_25dB_Age_Correction_Factor, Right_10dB_Age_Correction_Factor, Right_25dB_Age_Correction_Factor, Baseline_Revision_Notes, Left_10dB_BL_DateTime, Left_25dB_BL_DateTime, Right_10dB_BL_DateTime, Right_25dB_BL_DateTime
			from dbo.EXM_Hearing TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.TEST_DATE = tr.test_date
											and TEST.TEST_TIME = tr.test_time
											and tr.duplicate = 0 	

		----   24   EXM_HearingBaselineRevisionHistory  719393682    HEARING         3  PERSONNEL / HEARING / EXM_HearingBaselineRevisionHistory     EXM_HearingBaselineRevisionHistory / HEARING / PERSONNEL    
		--	INSERT INTO dbo.EXM_HearingBaselineRevisionHistory (Employee_ID, Test_Date, Test_Time, ID, Change_Scope, Baseline_Type, Ear_Affected, Decibal_Scope, Age_Corrected, Date_Time_Changed)
		--	-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
		--	SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
		--	, ID, Change_Scope, Baseline_Type, Ear_Affected, Decibal_Scope, Age_Corrected, Date_Time_Changed
		--	from dbo.EXM_HearingBaselineRevisionHistory TEST
		--				join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
		--									and TEST.TEST_DATE = tr.test_date
		--									and TEST.TEST_TIME = tr.test_time
		--									and tr.duplicate = 0 	

		--   26   HEARATTCH                           1154103152   HEARING         3  PERSONNEL / HEARING / HEARATTCH                              HEARATTCH / HEARING / PERSONNEL                             
			INSERT INTO #MRG_HEARATTCH (EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH
			from dbo.HEARATTCH TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.TEST_DATE = tr.test_date
											and TEST.TEST_TIME = tr.test_time
											and tr.duplicate = 0 	

		--   27   HEARDIAGNOSIS                       1186103266   HEARING         3  PERSONNEL / HEARING / HEARDIAGNOSIS                          HEARDIAGNOSIS / HEARING / PERSONNEL                         
			INSERT INTO #MRG_HEARDIAGNOSIS (EMPLOYEE_ID, TEST_DATE, TEST_TIME, DIAGNOSIS_ID, MOD_USR_NAME, MOD_DATE_TIME)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, DIAGNOSIS_ID, MOD_USR_NAME, MOD_DATE_TIME
			from dbo.HEARDIAGNOSIS TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.TEST_DATE = tr.test_date
											and TEST.TEST_TIME = tr.test_time
											and tr.duplicate = 0 	

		--   28   HEARITEM                            1666104976   HEARING         3  PERSONNEL / HEARING / HEARITEM                               HEARITEM / HEARING / PERSONNEL                              
			INSERT INTO #MRG_HEARITEM (EMPLOYEE_ID, TEST_DATE, TEST_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE
			from dbo.HEARITEM TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.TEST_DATE = tr.test_date
											and TEST.TEST_TIME = tr.test_time
											and tr.duplicate = 0 	

		--   29   HEARJOB                             1698105090   HEARING         3  PERSONNEL / HEARING / HEARJOB                                HEARJOB / HEARING / PERSONNEL                               
			INSERT INTO #MRG_HEARJOB (EMPLOYEE_ID, TEST_DATE, TEST_TIME, JOB_ID, VALID_START_DATE, MOD_USR_NAME, MOD_DATE_TIME, PCNT)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, JOB_ID, VALID_START_DATE, MOD_USR_NAME, MOD_DATE_TIME, PCNT
			from dbo.HEARJOB TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.TEST_DATE = tr.test_date
											and TEST.TEST_TIME = tr.test_time
											and tr.duplicate = 0 	

		--   30   HEARNOTE                            1730105204   HEARING         3  PERSONNEL / HEARING / HEARNOTE                               HEARNOTE / HEARING / PERSONNEL                              
			INSERT INTO #MRG_HEARNOTE (EMPLOYEE_ID, TEST_DATE, TEST_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE, NOTE_TYPE)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE, NOTE_TYPE
			from dbo.HEARNOTE TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.TEST_DATE = tr.test_date
											and TEST.TEST_TIME = tr.test_time
											and tr.duplicate = 0 	

		--   31   HEARPOSITION                        1762105318   HEARING         3  PERSONNEL / HEARING / HEARPOSITION                           HEARPOSITION / HEARING / PERSONNEL                          
			INSERT INTO #MRG_HEARPOSITION (EMPLOYEE_ID, TEST_DATE, TEST_TIME, POSITION_ID, VALID_START_DATE, MOD_USR_NAME, MOD_DATE_TIME, PCNT)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, POSITION_ID, VALID_START_DATE, MOD_USR_NAME, MOD_DATE_TIME, PCNT
			from dbo.HEARPOSITION TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.TEST_DATE = tr.test_date
											and TEST.TEST_TIME = tr.test_time
											and tr.duplicate = 0 	

		--   32   HEARTASK                            1794105432   HEARING         3  PERSONNEL / HEARING / HEARTASK                               HEARTASK / HEARING / PERSONNEL                              
			INSERT INTO #MRG_HEARTASK (EMPLOYEE_ID, TEST_DATE, TEST_TIME, TASK_ID, VALID_START_DATE, MOD_USR_NAME, MOD_DATE_TIME, PCNT)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, TASK_ID, VALID_START_DATE, MOD_USR_NAME, MOD_DATE_TIME, PCNT
			from dbo.HEARTASK TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.TEST_DATE = tr.test_date
											and TEST.TEST_TIME = tr.test_time
											and tr.duplicate = 0 	

		--   33   HEARWORKFLOW                        1826105546   HEARING         3  PERSONNEL / HEARING / HEARWORKFLOW                           HEARWORKFLOW / HEARING / PERSONNEL                          
			INSERT INTO #MRG_HEARWORKFLOW (EMPLOYEE_ID, TEST_DATE, TEST_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, NOTE, GROUP_ID)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, NOTE, GROUP_ID
			from dbo.HEARWORKFLOW TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.TEST_DATE = tr.test_date
											and TEST.TEST_TIME = tr.test_time
											and tr.duplicate = 0 	

		----------------------------------------------------
			-- RI  EXM_MEDICALREVIEWISSUES

	-- DECLARE	@SourceID varchar(25);	set @SourceID = '2558325'; DECLARE	@DestinID varchar(25);	set @DestinID = '2569514'

			TRUNCATE TABLE #REVIEW_ISSUE_KEYS
--**
			INSERT INTO #REVIEW_ISSUE_KEYS (EMPLOYEE_ID, TEST_DATE, TEST_TIME, REVIEW_CATEGORY_ID, TYPE_ID, OLD_ISSUE_ID)
				SELECT	@DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME', TEST.Review_Category_ID, TEST.Type_ID, TEST.Issue_ID
					from dbo.EXM_MEDICALREVIEWISSUES TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.test_date = tr.test_date
											and TEST.test_time = tr.test_time
											and tr.duplicate = 0 	
					where	test.REVIEW_CATEGORY_ID = 15



			INSERT INTO #MRG_EXM_MEDICALREVIEWISSUES (Employee_ID, Test_Date, Test_Time, Review_Category_ID, Type_ID, Level_ID, Clearance_Issue_Result_Name, 
					Clearance_Issue_Result, Clearance_Print_Flag, Clearance_Effective_Level_Flag, Hearing_Ears_Affected, Date_Created, Name_Creator, Clearance_Rule_Type)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
				SELECT	@DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME', Review_Category_ID, Type_ID, 
						Level_ID, Clearance_Issue_Result_Name, Clearance_Issue_Result, Clearance_Print_Flag, Clearance_Effective_Level_Flag, Hearing_Ears_Affected, 
						Date_Created, Name_Creator, Clearance_Rule_Type
					from dbo.EXM_MEDICALREVIEWISSUES TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.test_date = tr.test_date
											and TEST.test_time = tr.test_time
											and tr.duplicate = 0
					where	TEST.EMPLOYEE_ID = @SourceID
								and test.REVIEW_CATEGORY_ID = 15



----**
--		-- The following 2 UPDATEs are to complete the update of the Hearing Medical Review Issues with the new Issue Key that resulted from the re-INSERT
--		UPDATE #REVIEW_ISSUE_KEYS SET NEW_ISSUE_ID = MRI.ISSUE_ID
--			FROM #REVIEW_ISSUE_KEYS RIK
--					INNER JOIN dbo.EXM_MEDICALREVIEWISSUES MRI ON RIK.EMPLOYEE_ID = MRI.EMPLOYEE_ID 
--																AND RIK.TEST_DATE = MRI.TEST_DATE 
--																AND RIK.TEST_TIME = MRI.TEST_TIME 
--																AND RIK.REVIEW_CATEGORY_ID = MRI.REVIEW_CATEGORY_ID
--																AND RIK.TYPE_ID = MRI.TYPE_ID

--		UPDATE EXM_MedicalReviewFindings SET Review_Issue_ID = RIK.NEW_ISSUE_ID
--			FROM dbo.EXM_MEDICALREVIEWfindingS MRF
--					INNER JOIN #REVIEW_ISSUE_KEYS RIK ON RIK.OLD_ISSUE_ID = MRF.REVIEW_ISSUE_ID 



			-- RF  EXM_MEDICALREVIEWFINDINGS
			INSERT INTO #MRG_EXM_MEDICALREVIEWFINDINGS (Employee_ID, Test_Date, Test_Time, Review_Category_ID, Review_Issue_ID, Reviewer_Name, Review_Date, Reviewer_Role, Review_Action, Review_Status, ReviewComments, Clearance_Effective_Level_Flag, Clearance_Not_Reached, Date_Created, Name_Creator)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, test.Review_Category_ID, Review_Issue_ID, Reviewer_Name, Review_Date, Reviewer_Role, Review_Action, Review_Status, ReviewComments, Clearance_Effective_Level_Flag, Clearance_Not_Reached, Date_Created, Name_Creator
			from dbo.EXM_MEDICALREVIEWFINDINGS TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.test_date = tr.test_date
											and TEST.test_time = tr.test_time
											and tr.duplicate = 0 	
--						JOIN #REVIEW_ISSUE_KEYS RIK ON test.Review_issue_id = RIK.Old_Issue_ID
--													RIK.Employee_ID = TEST.Employee_ID 
--													AND RIK.Test_Date = TEST.Test_Date
--													AND RIK.Test_Time = TEST.Test_Time
--													AND RIK.Review_Category_ID = TEST.Review_Category_ID
--													AND RIK.Type_ID = TEST.Type_ID
						where	TEST.EMPLOYEE_ID = @SourceID
								and test.REVIEW_CATEGORY_ID = 15

		--  E     dbo.EXM_OptionsXref	
			INSERT INTO #MRG_EXM_OptionsXref (EMPLOYEE_ID, TEST_DATE, TEST_TIME, option_type, option_id, table_ref, BATCH_ID, other_key2, created, created_by, MOD_DATE_TIME, MOD_USR_NAME, notes, date_start, date_stop, owner)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, option_type, option_id, table_ref, BATCH_ID, other_key2, created, created_by, MOD_DATE_TIME, MOD_USR_NAME, notes, date_start, date_stop, owner
			from dbo.EXM_OptionsXref TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.test_date = tr.test_date
											and TEST.test_time = tr.test_time
											and tr.duplicate = 0 	
						where	TEST.EMPLOYEE_ID = @SourceID
								and test.Table_REF = 'HEARING'                          


		--  R     dbo.EXM_VendorTestRef	
			INSERT INTO #MRG_EXM_VendorTestRef (TestRecordType_ID, EMPLOYEE_ID, RECORD_DATE, RECORD_TIME, Vendor_ID, RefType_ID, REF_STR, MOD_DATE_TIME, MOD_USR_NAME)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT  TestRecordType_ID, @DestinID as 'EMPLOYEE_ID', TEST.RECORD_DATE, TEST.RECORD_TIME, Vendor_ID, RefType_ID, REF_STR, MOD_DATE_TIME, MOD_USR_NAME
			from dbo.EXM_VendorTestRef TEST
						join dbo.EXMCDF_Record_Type RT on TEST.TestRecordType_ID = RT.ID
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.RECORD_DATE = tr.test_date
											and TEST.RECORD_TIME = tr.test_time
											and tr.duplicate = 0 	
					where RT.Name = 'HEARING'
	
			update dbo.EXM_TABLE_MERGE_LOG
				set Inserted = 1 
				where 
-- fixed 20121218 the error here would have caused other merge log records to be updated.  
				EMPLOYEE_MERGE_ID = @EMPLOYEE_MERGE_ID and	-- added 20121218 
				MERGE_ID = @MERGE_ID and					-- added 20121218
				TABLE_NAME = 'HEARING' and 
				IS_Duplicate = 0 and 
				Test_Date + coalesce(Modified_Test_Time, Original_Test_Time) in 
				(select Test_Date + test_time from #MRG_HEARING where employee_id = @DestinID)

		----------------------------------------------------------------------------
		-- Updates to 8K

				-- LOG L8K --------------------- Destination is 0 source is in (91,92,93,94,96,97,98
				update dbo.EXM_TABLE_MERGE_LOG set updated = coalesce(updated + ' \ ', '') + 'L8K FROM:0 TO:92' 
				-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'; select * 
					from EXM_TABLE_MERGE_LOG
					join #MRG_HEARING D on D.EMPLOYEE_ID = @DestinID
										and D.TEST_DATE = EXM_TABLE_MERGE_LOG.test_date
										and D.TEST_TIME = EXM_TABLE_MERGE_LOG.ORIGINAL_test_time
										and EXM_TABLE_MERGE_LOG.IS_duplicate = 1 
					join Hearing S on S.employee_id = @SourceID
											and S.TEST_DATE = EXM_TABLE_MERGE_LOG.test_date
											and S.TEST_TIME = EXM_TABLE_MERGE_LOG.ORIGINAL_test_time
					where	EXM_TABLE_MERGE_LOG.EMPLOYEE_MERGE_ID = @EMPLOYEE_MERGE_ID
							and EXM_TABLE_MERGE_LOG.TABLE_NAME = 'HEARING'
							and D.EMPLOYEE_ID = @DestinID
							and S.EMPLOYEE_ID = @SourceID
							and D.TEST_DATE = EXM_TABLE_MERGE_LOG.test_date
							and D.TEST_TIME = EXM_TABLE_MERGE_LOG.ORIGINAL_test_time
							and D.LEFT_8KHZ = 0
							and S.LEFT_8KHZ in (91,92,93,94,96,97,98)
				-------------------------------- 
				-- L8K 
				UPDATE #MRG_HEARING
				set LEFT_8KHZ = 92
					-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
				--	select @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE,  coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
				--	, MOD_USR_NAME, MOD_DATE_TIME, ESTAB_NUM, ESTAB_ID, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, TEST_TYPE, PROTECTION_USED, INSTRUMENT_ID, NOISE_EXPOSURE, UNPROTECTED_EXPOSURE, PROVIDER_ID, VENDOR_ID, TEST_NOTES, LEFT_250HZ, LEFT_500HZ, LEFT_750HZ, LEFT_1KHZ, LEFT_2KHZ, LEFT_3KHZ, LEFT_4KHZ, LEFT_6KHZ, LEFT_8KHZ, LEFT_1KHZRT, RIGHT_250HZ, RIGHT_500HZ, RIGHT_750HZ, RIGHT_1KHZ, RIGHT_2KHZ, RIGHT_3KHZ, RIGHT_4KHZ, RIGHT_6KHZ, RIGHT_8KHZ, RIGHT_1KHZRT, LEFT_VOLUME, LEFT_PEAK_PRESSURE, LEFT_ME_PRESSURE, LEFT_TYMP_TYPE, LEFT_OSCOPE, RIGHT_VOLUME, RIGHT_PEAK_PRESSURE, RIGHT_ME_PRESSURE, RIGHT_TYMP_TYPE, RIGHT_OSCOPE, SRT, SDISC, SDB, SHIFT_ESTAB_NUM, SHIFT_ESTAB_ID, SHIFT_ID, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE, T0, T1, D1
				-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'; SELECT * 
					from #MRG_HEARING HEARING
							join #TEST_ROWS TR on HEARING.EMPLOYEE_ID = @DestinID
												and HEARING.TEST_DATE = tr.test_date
												and HEARING.TEST_TIME = tr.test_time
												and tr.duplicate = 1 
						join Hearing Source on source.employee_id = @SourceID
												and Source.TEST_DATE = tr.test_date
												and Source.TEST_TIME = tr.test_time
						where HEARING.EMPLOYEE_ID = @DestinID
								and HEARING.TEST_DATE = tr.test_date
								and HEARING.TEST_TIME = tr.test_time
								and hearing.LEFT_8KHZ = 0
								and source.LEFT_8KHZ in (91,92,93,94,96,97,98)


				-- LOG R8K --------------------- Destination is 0 source is in (91,92,93,94,96,97,98
				update dbo.EXM_TABLE_MERGE_LOG set updated = coalesce(updated + ' \ ', '') + 'R8K FROM:0 TO:92' 
				-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'; select * 
					from EXM_TABLE_MERGE_LOG
					join #MRG_HEARING D on D.EMPLOYEE_ID = @DestinID
										and D.TEST_DATE = EXM_TABLE_MERGE_LOG.test_date
										and D.TEST_TIME = EXM_TABLE_MERGE_LOG.ORIGINAL_test_time
										and EXM_TABLE_MERGE_LOG.IS_duplicate = 1 
					join Hearing S on S.employee_id = @SourceID
											and S.TEST_DATE = EXM_TABLE_MERGE_LOG.test_date
											and S.TEST_TIME = EXM_TABLE_MERGE_LOG.ORIGINAL_test_time
					where	EXM_TABLE_MERGE_LOG.EMPLOYEE_MERGE_ID = @EMPLOYEE_MERGE_ID
							and EXM_TABLE_MERGE_LOG.TABLE_NAME = 'HEARING'
							and D.EMPLOYEE_ID = @DestinID
							and S.EMPLOYEE_ID = @SourceID
							and D.TEST_DATE = EXM_TABLE_MERGE_LOG.test_date
							and D.TEST_TIME = EXM_TABLE_MERGE_LOG.ORIGINAL_test_time
							and D.RIGHT_8KHZ = 0
							and S.RIGHT_8KHZ in (91,92,93,94,96,97,98)
				--------------------------------
				-- R8K
				UPDATE #MRG_HEARING
				set RIGHT_8KHZ = 92
					-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
				--	select @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE,  coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
				--	, MOD_USR_NAME, MOD_DATE_TIME, ESTAB_NUM, ESTAB_ID, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, TEST_TYPE, PROTECTION_USED, INSTRUMENT_ID, NOISE_EXPOSURE, UNPROTECTED_EXPOSURE, PROVIDER_ID, VENDOR_ID, TEST_NOTES, LEFT_250HZ, LEFT_500HZ, LEFT_750HZ, LEFT_1KHZ, LEFT_2KHZ, LEFT_3KHZ, LEFT_4KHZ, LEFT_6KHZ, LEFT_8KHZ, LEFT_1KHZRT, RIGHT_250HZ, RIGHT_500HZ, RIGHT_750HZ, RIGHT_1KHZ, RIGHT_2KHZ, RIGHT_3KHZ, RIGHT_4KHZ, RIGHT_6KHZ, RIGHT_8KHZ, RIGHT_1KHZRT, LEFT_VOLUME, LEFT_PEAK_PRESSURE, LEFT_ME_PRESSURE, LEFT_TYMP_TYPE, LEFT_OSCOPE, RIGHT_VOLUME, RIGHT_PEAK_PRESSURE, RIGHT_ME_PRESSURE, RIGHT_TYMP_TYPE, RIGHT_OSCOPE, SRT, SDISC, SDB, SHIFT_ESTAB_NUM, SHIFT_ESTAB_ID, SHIFT_ID, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE, T0, T1, D1
				-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'; SELECT * 
					from #MRG_HEARING HEARING 
							join #TEST_ROWS TR on HEARING.EMPLOYEE_ID = @DestinID
												and HEARING.TEST_DATE = tr.test_date
												and HEARING.TEST_TIME = tr.test_time
												and tr.duplicate = 1 
						join Hearing Source on source.employee_id = @SourceID
												and Source.TEST_DATE = tr.test_date
												and Source.TEST_TIME = tr.test_time
						where HEARING.EMPLOYEE_ID = @DestinID
								and HEARING.TEST_DATE = tr.test_date
								and HEARING.TEST_TIME = tr.test_time
								and hearing.RIGHT_8KHZ = 0
								and source.RIGHT_8KHZ in (91,92,93,94,96,97,98)

				-- LOG L8K --------------------- D unknown & S known and non-zero
				update dbo.EXM_TABLE_MERGE_LOG set updated =  coalesce(updated + ' \ ', '') + ' L8K FROM:'+ convert(varchar(10), D.LEFT_8KHZ) +' to:'+ convert(varchar(10), S.LEFT_8KHZ) 
				-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'; select * 
					from EXM_TABLE_MERGE_LOG
					join #MRG_HEARING D on D.EMPLOYEE_ID = @DestinID
										and D.TEST_DATE = EXM_TABLE_MERGE_LOG.test_date
										and D.TEST_TIME = EXM_TABLE_MERGE_LOG.ORIGINAL_test_time
										and EXM_TABLE_MERGE_LOG.IS_duplicate = 1 
					join Hearing S on S.employee_id = @SourceID
											and S.TEST_DATE = EXM_TABLE_MERGE_LOG.test_date
											and S.TEST_TIME = EXM_TABLE_MERGE_LOG.ORIGINAL_test_time
					where	EXM_TABLE_MERGE_LOG.EMPLOYEE_MERGE_ID = @EMPLOYEE_MERGE_ID
							and EXM_TABLE_MERGE_LOG.TABLE_NAME = 'HEARING'
							and D.EMPLOYEE_ID = @DestinID
							and S.EMPLOYEE_ID = @SourceID
							and D.TEST_DATE = EXM_TABLE_MERGE_LOG.test_date
							and D.TEST_TIME = EXM_TABLE_MERGE_LOG.ORIGINAL_test_time
							and D.LEFT_8KHZ in (91,92,93,94,96,97,98)
							and S.LEFT_8KHZ not in (0,91,92,93,94,96,97,98)
				--------------------------------


				UPDATE #MRG_HEARING
				set LEFT_8KHZ = Source.LEFT_8KHZ
					-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
				--	select @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE,  coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
				--	, MOD_USR_NAME, MOD_DATE_TIME, ESTAB_NUM, ESTAB_ID, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, TEST_TYPE, PROTECTION_USED, INSTRUMENT_ID, NOISE_EXPOSURE, UNPROTECTED_EXPOSURE, PROVIDER_ID, VENDOR_ID, TEST_NOTES, LEFT_250HZ, LEFT_500HZ, LEFT_750HZ, LEFT_1KHZ, LEFT_2KHZ, LEFT_3KHZ, LEFT_4KHZ, LEFT_6KHZ, LEFT_8KHZ, LEFT_1KHZRT, RIGHT_250HZ, RIGHT_500HZ, RIGHT_750HZ, RIGHT_1KHZ, RIGHT_2KHZ, RIGHT_3KHZ, RIGHT_4KHZ, RIGHT_6KHZ, RIGHT_8KHZ, RIGHT_1KHZRT, LEFT_VOLUME, LEFT_PEAK_PRESSURE, LEFT_ME_PRESSURE, LEFT_TYMP_TYPE, LEFT_OSCOPE, RIGHT_VOLUME, RIGHT_PEAK_PRESSURE, RIGHT_ME_PRESSURE, RIGHT_TYMP_TYPE, RIGHT_OSCOPE, SRT, SDISC, SDB, SHIFT_ESTAB_NUM, SHIFT_ESTAB_ID, SHIFT_ID, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE, T0, T1, D1
				-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'; SELECT * 
					from #MRG_HEARING HEARING
							join #TEST_ROWS TR on HEARING.EMPLOYEE_ID = @DestinID
												and HEARING.TEST_DATE = tr.test_date
												and HEARING.TEST_TIME = tr.test_time
												and tr.duplicate = 1 
						join Hearing Source on source.employee_id = @SourceID
												and Source.TEST_DATE = tr.test_date
												and Source.TEST_TIME = tr.test_time
				where HEARING.EMPLOYEE_ID = @DestinID
						and HEARING.TEST_DATE = tr.test_date
						and HEARING.TEST_TIME = tr.test_time
						and hearing.LEFT_8KHZ in (91,92,93,94,96,97,98)
						and source.LEFT_8KHZ not in (0,91,92,93,94,96,97,98)

				-- LOG R8K --------------------- D unknown & S known and non-zero
				update dbo.EXM_TABLE_MERGE_LOG set updated =  coalesce(updated + ' \ ', '') + ' R8K FROM:'+ convert(varchar(10), D.RIGHT_8KHZ) +' to:'+ convert(varchar(10), S.RIGHT_8KHZ) 
				-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'; select * 
					from EXM_TABLE_MERGE_LOG
					join #MRG_HEARING D on D.EMPLOYEE_ID = @DestinID
										and D.TEST_DATE = EXM_TABLE_MERGE_LOG.test_date
										and D.TEST_TIME = EXM_TABLE_MERGE_LOG.ORIGINAL_test_time
										and EXM_TABLE_MERGE_LOG.IS_duplicate = 1 
					join Hearing S on S.employee_id = @SourceID
											and S.TEST_DATE = EXM_TABLE_MERGE_LOG.test_date
											and S.TEST_TIME = EXM_TABLE_MERGE_LOG.ORIGINAL_test_time
					where	EXM_TABLE_MERGE_LOG.EMPLOYEE_MERGE_ID = @EMPLOYEE_MERGE_ID
							and EXM_TABLE_MERGE_LOG.TABLE_NAME = 'HEARING'
							and D.EMPLOYEE_ID = @DestinID
							and S.EMPLOYEE_ID = @SourceID
							and D.TEST_DATE = EXM_TABLE_MERGE_LOG.test_date
							and D.TEST_TIME = EXM_TABLE_MERGE_LOG.ORIGINAL_test_time
							and D.RIGHT_8KHZ in (91,92,93,94,96,97,98)
							and S.RIGHT_8KHZ not in (0,91,92,93,94,96,97,98)
				--------------------------------

				UPDATE #MRG_HEARING
				set RIGHT_8KHZ = Source.RIGHT_8KHZ
					-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
				--	select @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE,  coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
				--	, MOD_USR_NAME, MOD_DATE_TIME, ESTAB_NUM, ESTAB_ID, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, TEST_TYPE, PROTECTION_USED, INSTRUMENT_ID, NOISE_EXPOSURE, UNPROTECTED_EXPOSURE, PROVIDER_ID, VENDOR_ID, TEST_NOTES, LEFT_250HZ, LEFT_500HZ, LEFT_750HZ, LEFT_1KHZ, LEFT_2KHZ, LEFT_3KHZ, LEFT_4KHZ, LEFT_6KHZ, LEFT_8KHZ, LEFT_1KHZRT, RIGHT_250HZ, RIGHT_500HZ, RIGHT_750HZ, RIGHT_1KHZ, RIGHT_2KHZ, RIGHT_3KHZ, RIGHT_4KHZ, RIGHT_6KHZ, RIGHT_8KHZ, RIGHT_1KHZRT, LEFT_VOLUME, LEFT_PEAK_PRESSURE, LEFT_ME_PRESSURE, LEFT_TYMP_TYPE, LEFT_OSCOPE, RIGHT_VOLUME, RIGHT_PEAK_PRESSURE, RIGHT_ME_PRESSURE, RIGHT_TYMP_TYPE, RIGHT_OSCOPE, SRT, SDISC, SDB, SHIFT_ESTAB_NUM, SHIFT_ESTAB_ID, SHIFT_ID, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE, T0, T1, D1
				-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'; SELECT * 
					from #MRG_HEARING HEARING 
							join #TEST_ROWS TR on HEARING.EMPLOYEE_ID = @DestinID
												and HEARING.TEST_DATE = tr.test_date
												and HEARING.TEST_TIME = tr.test_time
												and tr.duplicate = 1 
						join Hearing Source on source.employee_id = @SourceID
												and Source.TEST_DATE = tr.test_date
												and Source.TEST_TIME = tr.test_time
				where HEARING.EMPLOYEE_ID = @DestinID
						and HEARING.TEST_DATE = tr.test_date
						and HEARING.TEST_TIME = tr.test_time
						and hearing.RIGHT_8KHZ in (91,92,93,94,96,97,98)
						and source.RIGHT_8KHZ not in (0,91,92,93,94,96,97,98)

		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
		--select * from hearing where employee_id = @Destinid

		-- ^ Updates to 8K ^
		----------------------------------------------------------------------------

			update dbo.EXM_TABLE_MERGE_LOG
				set Inserted = 1 
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'; select * from EXM_TABLE_MERGE_LOG
				where 
-- fixed 20121218 the error here would have caused other merge log records to be updated.  
				EMPLOYEE_MERGE_ID = @EMPLOYEE_MERGE_ID and	-- added 20121218 
				MERGE_ID = @MERGE_ID and					-- added 20121218
				TABLE_NAME = 'HEARING' and 
				IS_Duplicate = 0 and 
				Test_Date + coalesce(Modified_Test_Time, Original_Test_Time) in 
				(select Test_Date + test_time from #MRG_HEARING where employee_id = @DestinID)

		print '  End HEARING: ' + convert(varchar(24), getdate(), 121)

		---------------------------------------------------------------------------------------------------
		------------------------------ ILOX ---------------------------------------------------------------
		---------------------------------------------------------------------------------------------------
		print '  Begin ILOX: ' + convert(varchar(24), getdate(), 121)

			--   96   ILOX                                1051202845   PERSONNEL       2  PERSONNEL / ILOX                                             ILOX / PERSONNEL                                            
			truncate table #TEST_ROWS 
				
				
							INSERT #TEST_ROWS(TABLE_NAME, DateTimeConflict, DUPLICATE,EMPLOYEE_ID, TEST_DATE, TEST_TIME, Has_BATCHID) 
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								Select 'ILOX'
										, case when exists (select 1 from ILOX Dest where Dest.EMPLOYEE_ID = @DestinID and 
												Dest.TEST_DATE + Dest.TEST_TIME = T1.TEST_DATE + T1.TEST_TIME) then 1 else 0 end 'DateTimeConflict'
										, 0 as 'DUPLICATE', @SourceID as 'EMPLOYEE_ID', TEST_DATE, TEST_TIME, '1' as Has_BATCHID
									from 
									(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
										Select  -- EMPLOYEE_ID, 
												TEST_DATE, TEST_TIME
												-- , MOD_USR_NAME, MOD_DATE_TIME
												, BINARY_CHECKSUM(ESTAB_NUM, ESTAB_ID
												--, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID
												--, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID
												, PROVIDER_EMPLOYEE_ID, INSTRUMENT_ID, FILM_NEG_YES, FILM_NEG_NO_1, FILM_NEG_NO_2
												, READING_A, READING_B, READING_P, FILM_QUAL_1, FILM_QUAL_2, FILM_QUAL_3, FILM_QUAL_UR
												, FILM_QUAL_OVEREXP, FILM_QUAL_IMPROP_POS, FILM_QUAL_UNDINFLATE, FILM_QUAL_UNDEREXP
												, FILM_QUAL_PCONTRAST, FILM_QUAL_MOTTLE, FILM_QUAL_ARTIFACTS, FILM_QUAL_PPROCESS
												, FILM_QUAL_OTHER, C_2A_PARE_ABNORMAL
												, C_2B_PRI_P, C_2B_PRI_Q, C_2B_PRI_R, C_2B_PRI_S, C_2B_PRI_T, C_2B_PRI_U
												, C_2B_SEC_P, C_2B_SEC_Q, C_2B_SEC_R, C_2B_SEC_S, C_2B_SEC_T, C_2B_SEC_U
												, C_2B_ZONER_UP, C_2B_ZONER_MID, C_2B_ZONER_LO, C_2B_ZONEL_UP, C_2B_ZONEL_MID
												, C_2B_ZONEL_LO, C_2B_PROF_0N, C_2B_PROF_00, C_2B_PROF_01, C_2B_PROF_10
												, C_2B_PROF_11, C_2B_PROF_12, C_2B_PROF_21, C_2B_PROF_22, C_2B_PROF_23
												, C_2B_PROF_32, C_2B_PROF_33, C_2B_PROF_3P, C_2C_O, C_2C_A, C_2C_B
												, C_2C_C, C_3A_PLEURAL_ABNORMAL, C_3B_SITE_INPRO_O, C_3B_SITE_INPRO_R
												, C_3B_SITE_INPRO_L, C_3B_SITE_FACE_O, C_3B_SITE_FACE_R, C_3B_SITE_FACE_L
												, C_3B_SITE_DIAPH_O, C_3B_SITE_DIAPH_R, C_3B_SITE_DIAPH_L, C_3B_SITE_OTHER_O
												, C_3B_SITE_OTHER_R, C_3B_SITE_OTHER_L, C_3B_CALC_INPRO_O, C_3B_CALC_INPRO_R
												, C_3B_CALC_INPRO_L, C_3B_CALC_FACE_O, C_3B_CALC_FACE_R, C_3B_CALC_FACE_L
												, C_3B_CALC_DIAPH_O, C_3B_CALC_DIAPH_R, C_3B_CALC_DIAPH_L, C_3B_CALC_OTHER_O
												, C_3B_CALC_OTHER_R, C_3B_CALC_OTHER_L, C_3B_EXT_R_O, C_3B_EXT_R_1, C_3B_EXT_R_2
												, C_3B_EXT_R_3, C_3B_EXT_L_O, C_3B_EXT_L_1, C_3B_EXT_L_2, C_3B_EXT_L_3
												, C_3B_WIDTH_R_O, C_3B_WIDTH_R_A, C_3B_WIDTH_R_B, C_3B_WIDTH_R_C, C_3B_WIDTH_L_O
												, C_3B_WIDTH_L_A, C_3B_WIDTH_L_B, C_3B_WIDTH_L_C, C_3C_R, C_3C_L, C_3C_NO
												, C_3D_SITE_INPRO_O, C_3D_SITE_INPRO_R, C_3D_SITE_INPRO_L, C_3D_SITE_FACE_O
												, C_3D_SITE_FACE_R, C_3D_SITE_FACE_L, C_3D_CALC_INPRO_O, C_3D_CALC_INPRO_R
												, C_3D_CALC_INPRO_L, C_3D_CALC_FACE_O, C_3D_CALC_FACE_R, C_3D_CALC_FACE_L
												, C_3D_EXT_R_O, C_3D_EXT_R_1, C_3D_EXT_R_2, C_3D_EXT_R_3, C_3D_EXT_L_O
												, C_3D_EXT_L_1, C_3D_EXT_L_2, C_3D_EXT_L_3, C_3D_WIDTH_R_O, C_3D_WIDTH_R_A
												, C_3D_WIDTH_R_B, C_3D_WIDTH_R_C, C_3D_WIDTH_L_O, C_3D_WIDTH_L_A, C_3D_WIDTH_L_B
												, C_3D_WIDTH_L_C, C_4A_OTHER_ABNORMS, C_4B_AA, C_4B_AT, C_4B_AX, C_4B_BU, C_4B_CA
												, C_4B_CG, C_4B_CN, C_4B_CO, C_4B_CP, C_4B_CV, C_4B_DI, C_4B_EF, C_4B_EM, C_4B_ES
												, C_4B_FR, C_4B_HI, C_4B_HO, C_4B_ID, C_4B_IH, C_4B_KL, C_4B_ME, C_4B_PA, C_4B_PB
												, C_4B_PI, C_4B_PX, C_4B_RA, C_4B_RP, C_4B_TB, C_4B_OD, M_4B_NOTE, C_4E_NOTIFY_PHYS
												, NOTIFIED_DATE, READER_EMPLOYEE_ID, READER_DATE
												--, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME
												, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, convert(varchar(max), REVIEW_NOTE)) 'CHKSUM'
										from ILOX where employee_ID = @SourceID
									except 
										Select -- EMPLOYEE_ID, 
												TEST_DATE, TEST_TIME
												-- , MOD_USR_NAME, MOD_DATE_TIME
												, BINARY_CHECKSUM(ESTAB_NUM, ESTAB_ID
												--, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID
												--, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID
												, PROVIDER_EMPLOYEE_ID, INSTRUMENT_ID, FILM_NEG_YES, FILM_NEG_NO_1, FILM_NEG_NO_2
												, READING_A, READING_B, READING_P, FILM_QUAL_1, FILM_QUAL_2, FILM_QUAL_3, FILM_QUAL_UR
												, FILM_QUAL_OVEREXP, FILM_QUAL_IMPROP_POS, FILM_QUAL_UNDINFLATE, FILM_QUAL_UNDEREXP
												, FILM_QUAL_PCONTRAST, FILM_QUAL_MOTTLE, FILM_QUAL_ARTIFACTS, FILM_QUAL_PPROCESS
												, FILM_QUAL_OTHER, C_2A_PARE_ABNORMAL
												, C_2B_PRI_P, C_2B_PRI_Q, C_2B_PRI_R, C_2B_PRI_S, C_2B_PRI_T, C_2B_PRI_U
												, C_2B_SEC_P, C_2B_SEC_Q, C_2B_SEC_R, C_2B_SEC_S, C_2B_SEC_T, C_2B_SEC_U
												, C_2B_ZONER_UP, C_2B_ZONER_MID, C_2B_ZONER_LO, C_2B_ZONEL_UP, C_2B_ZONEL_MID
												, C_2B_ZONEL_LO, C_2B_PROF_0N, C_2B_PROF_00, C_2B_PROF_01, C_2B_PROF_10
												, C_2B_PROF_11, C_2B_PROF_12, C_2B_PROF_21, C_2B_PROF_22, C_2B_PROF_23
												, C_2B_PROF_32, C_2B_PROF_33, C_2B_PROF_3P, C_2C_O, C_2C_A, C_2C_B
												, C_2C_C, C_3A_PLEURAL_ABNORMAL, C_3B_SITE_INPRO_O, C_3B_SITE_INPRO_R
												, C_3B_SITE_INPRO_L, C_3B_SITE_FACE_O, C_3B_SITE_FACE_R, C_3B_SITE_FACE_L
												, C_3B_SITE_DIAPH_O, C_3B_SITE_DIAPH_R, C_3B_SITE_DIAPH_L, C_3B_SITE_OTHER_O
												, C_3B_SITE_OTHER_R, C_3B_SITE_OTHER_L, C_3B_CALC_INPRO_O, C_3B_CALC_INPRO_R
												, C_3B_CALC_INPRO_L, C_3B_CALC_FACE_O, C_3B_CALC_FACE_R, C_3B_CALC_FACE_L
												, C_3B_CALC_DIAPH_O, C_3B_CALC_DIAPH_R, C_3B_CALC_DIAPH_L, C_3B_CALC_OTHER_O
												, C_3B_CALC_OTHER_R, C_3B_CALC_OTHER_L, C_3B_EXT_R_O, C_3B_EXT_R_1, C_3B_EXT_R_2
												, C_3B_EXT_R_3, C_3B_EXT_L_O, C_3B_EXT_L_1, C_3B_EXT_L_2, C_3B_EXT_L_3
												, C_3B_WIDTH_R_O, C_3B_WIDTH_R_A, C_3B_WIDTH_R_B, C_3B_WIDTH_R_C, C_3B_WIDTH_L_O
												, C_3B_WIDTH_L_A, C_3B_WIDTH_L_B, C_3B_WIDTH_L_C, C_3C_R, C_3C_L, C_3C_NO
												, C_3D_SITE_INPRO_O, C_3D_SITE_INPRO_R, C_3D_SITE_INPRO_L, C_3D_SITE_FACE_O
												, C_3D_SITE_FACE_R, C_3D_SITE_FACE_L, C_3D_CALC_INPRO_O, C_3D_CALC_INPRO_R
												, C_3D_CALC_INPRO_L, C_3D_CALC_FACE_O, C_3D_CALC_FACE_R, C_3D_CALC_FACE_L
												, C_3D_EXT_R_O, C_3D_EXT_R_1, C_3D_EXT_R_2, C_3D_EXT_R_3, C_3D_EXT_L_O
												, C_3D_EXT_L_1, C_3D_EXT_L_2, C_3D_EXT_L_3, C_3D_WIDTH_R_O, C_3D_WIDTH_R_A
												, C_3D_WIDTH_R_B, C_3D_WIDTH_R_C, C_3D_WIDTH_L_O, C_3D_WIDTH_L_A, C_3D_WIDTH_L_B
												, C_3D_WIDTH_L_C, C_4A_OTHER_ABNORMS, C_4B_AA, C_4B_AT, C_4B_AX, C_4B_BU, C_4B_CA
												, C_4B_CG, C_4B_CN, C_4B_CO, C_4B_CP, C_4B_CV, C_4B_DI, C_4B_EF, C_4B_EM, C_4B_ES
												, C_4B_FR, C_4B_HI, C_4B_HO, C_4B_ID, C_4B_IH, C_4B_KL, C_4B_ME, C_4B_PA, C_4B_PB
												, C_4B_PI, C_4B_PX, C_4B_RA, C_4B_RP, C_4B_TB, C_4B_OD, M_4B_NOTE, C_4E_NOTIFY_PHYS
												, NOTIFIED_DATE, READER_EMPLOYEE_ID, READER_DATE
												--, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME
												, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, convert(varchar(max), REVIEW_NOTE)) 'CHKSUM'
										from ILOX where employee_ID = @DestinID) T1
									UNION 
								Select 'ILOX'
										, case when exists (select 1 from ILOX Dest where Dest.EMPLOYEE_ID = @DestinID and 
												Dest.TEST_DATE + Dest.TEST_TIME = T2.TEST_DATE + T2.TEST_TIME) then 1 else 0 end 'DateTimeConflict'
										, 1 as 'DUPLICATE', @SourceID as 'EMPLOYEE_ID', TEST_DATE, TEST_TIME, '1' as Has_BATCHID
									from 
									(	Select -- EMPLOYEE_ID, 
												TEST_DATE, TEST_TIME
												-- , MOD_USR_NAME, MOD_DATE_TIME
												, BINARY_CHECKSUM(ESTAB_NUM, ESTAB_ID
												--, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID
												--, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID
												, PROVIDER_EMPLOYEE_ID, INSTRUMENT_ID, FILM_NEG_YES, FILM_NEG_NO_1, FILM_NEG_NO_2
												, READING_A, READING_B, READING_P, FILM_QUAL_1, FILM_QUAL_2, FILM_QUAL_3, FILM_QUAL_UR
												, FILM_QUAL_OVEREXP, FILM_QUAL_IMPROP_POS, FILM_QUAL_UNDINFLATE, FILM_QUAL_UNDEREXP
												, FILM_QUAL_PCONTRAST, FILM_QUAL_MOTTLE, FILM_QUAL_ARTIFACTS, FILM_QUAL_PPROCESS
												, FILM_QUAL_OTHER, C_2A_PARE_ABNORMAL
												, C_2B_PRI_P, C_2B_PRI_Q, C_2B_PRI_R, C_2B_PRI_S, C_2B_PRI_T, C_2B_PRI_U
												, C_2B_SEC_P, C_2B_SEC_Q, C_2B_SEC_R, C_2B_SEC_S, C_2B_SEC_T, C_2B_SEC_U
												, C_2B_ZONER_UP, C_2B_ZONER_MID, C_2B_ZONER_LO, C_2B_ZONEL_UP, C_2B_ZONEL_MID
												, C_2B_ZONEL_LO, C_2B_PROF_0N, C_2B_PROF_00, C_2B_PROF_01, C_2B_PROF_10
												, C_2B_PROF_11, C_2B_PROF_12, C_2B_PROF_21, C_2B_PROF_22, C_2B_PROF_23
												, C_2B_PROF_32, C_2B_PROF_33, C_2B_PROF_3P, C_2C_O, C_2C_A, C_2C_B
												, C_2C_C, C_3A_PLEURAL_ABNORMAL, C_3B_SITE_INPRO_O, C_3B_SITE_INPRO_R
												, C_3B_SITE_INPRO_L, C_3B_SITE_FACE_O, C_3B_SITE_FACE_R, C_3B_SITE_FACE_L
												, C_3B_SITE_DIAPH_O, C_3B_SITE_DIAPH_R, C_3B_SITE_DIAPH_L, C_3B_SITE_OTHER_O
												, C_3B_SITE_OTHER_R, C_3B_SITE_OTHER_L, C_3B_CALC_INPRO_O, C_3B_CALC_INPRO_R
												, C_3B_CALC_INPRO_L, C_3B_CALC_FACE_O, C_3B_CALC_FACE_R, C_3B_CALC_FACE_L
												, C_3B_CALC_DIAPH_O, C_3B_CALC_DIAPH_R, C_3B_CALC_DIAPH_L, C_3B_CALC_OTHER_O
												, C_3B_CALC_OTHER_R, C_3B_CALC_OTHER_L, C_3B_EXT_R_O, C_3B_EXT_R_1, C_3B_EXT_R_2
												, C_3B_EXT_R_3, C_3B_EXT_L_O, C_3B_EXT_L_1, C_3B_EXT_L_2, C_3B_EXT_L_3
												, C_3B_WIDTH_R_O, C_3B_WIDTH_R_A, C_3B_WIDTH_R_B, C_3B_WIDTH_R_C, C_3B_WIDTH_L_O
												, C_3B_WIDTH_L_A, C_3B_WIDTH_L_B, C_3B_WIDTH_L_C, C_3C_R, C_3C_L, C_3C_NO
												, C_3D_SITE_INPRO_O, C_3D_SITE_INPRO_R, C_3D_SITE_INPRO_L, C_3D_SITE_FACE_O
												, C_3D_SITE_FACE_R, C_3D_SITE_FACE_L, C_3D_CALC_INPRO_O, C_3D_CALC_INPRO_R
												, C_3D_CALC_INPRO_L, C_3D_CALC_FACE_O, C_3D_CALC_FACE_R, C_3D_CALC_FACE_L
												, C_3D_EXT_R_O, C_3D_EXT_R_1, C_3D_EXT_R_2, C_3D_EXT_R_3, C_3D_EXT_L_O
												, C_3D_EXT_L_1, C_3D_EXT_L_2, C_3D_EXT_L_3, C_3D_WIDTH_R_O, C_3D_WIDTH_R_A
												, C_3D_WIDTH_R_B, C_3D_WIDTH_R_C, C_3D_WIDTH_L_O, C_3D_WIDTH_L_A, C_3D_WIDTH_L_B
												, C_3D_WIDTH_L_C, C_4A_OTHER_ABNORMS, C_4B_AA, C_4B_AT, C_4B_AX, C_4B_BU, C_4B_CA
												, C_4B_CG, C_4B_CN, C_4B_CO, C_4B_CP, C_4B_CV, C_4B_DI, C_4B_EF, C_4B_EM, C_4B_ES
												, C_4B_FR, C_4B_HI, C_4B_HO, C_4B_ID, C_4B_IH, C_4B_KL, C_4B_ME, C_4B_PA, C_4B_PB
												, C_4B_PI, C_4B_PX, C_4B_RA, C_4B_RP, C_4B_TB, C_4B_OD, M_4B_NOTE, C_4E_NOTIFY_PHYS
												, NOTIFIED_DATE, READER_EMPLOYEE_ID, READER_DATE
												--, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME
												, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, convert(varchar(max), REVIEW_NOTE)) 'CHKSUM'
										from ILOX where employee_ID = @SourceID
									INTERSECT  
										Select -- EMPLOYEE_ID, 
												TEST_DATE, TEST_TIME
												-- , MOD_USR_NAME, MOD_DATE_TIME
												, BINARY_CHECKSUM(ESTAB_NUM, ESTAB_ID
												--, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID
												--, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID
												, PROVIDER_EMPLOYEE_ID, INSTRUMENT_ID, FILM_NEG_YES, FILM_NEG_NO_1, FILM_NEG_NO_2
												, READING_A, READING_B, READING_P, FILM_QUAL_1, FILM_QUAL_2, FILM_QUAL_3, FILM_QUAL_UR
												, FILM_QUAL_OVEREXP, FILM_QUAL_IMPROP_POS, FILM_QUAL_UNDINFLATE, FILM_QUAL_UNDEREXP
												, FILM_QUAL_PCONTRAST, FILM_QUAL_MOTTLE, FILM_QUAL_ARTIFACTS, FILM_QUAL_PPROCESS
												, FILM_QUAL_OTHER, C_2A_PARE_ABNORMAL
												, C_2B_PRI_P, C_2B_PRI_Q, C_2B_PRI_R, C_2B_PRI_S, C_2B_PRI_T, C_2B_PRI_U
												, C_2B_SEC_P, C_2B_SEC_Q, C_2B_SEC_R, C_2B_SEC_S, C_2B_SEC_T, C_2B_SEC_U
												, C_2B_ZONER_UP, C_2B_ZONER_MID, C_2B_ZONER_LO, C_2B_ZONEL_UP, C_2B_ZONEL_MID
												, C_2B_ZONEL_LO, C_2B_PROF_0N, C_2B_PROF_00, C_2B_PROF_01, C_2B_PROF_10
												, C_2B_PROF_11, C_2B_PROF_12, C_2B_PROF_21, C_2B_PROF_22, C_2B_PROF_23
												, C_2B_PROF_32, C_2B_PROF_33, C_2B_PROF_3P, C_2C_O, C_2C_A, C_2C_B
												, C_2C_C, C_3A_PLEURAL_ABNORMAL, C_3B_SITE_INPRO_O, C_3B_SITE_INPRO_R
												, C_3B_SITE_INPRO_L, C_3B_SITE_FACE_O, C_3B_SITE_FACE_R, C_3B_SITE_FACE_L
												, C_3B_SITE_DIAPH_O, C_3B_SITE_DIAPH_R, C_3B_SITE_DIAPH_L, C_3B_SITE_OTHER_O
												, C_3B_SITE_OTHER_R, C_3B_SITE_OTHER_L, C_3B_CALC_INPRO_O, C_3B_CALC_INPRO_R
												, C_3B_CALC_INPRO_L, C_3B_CALC_FACE_O, C_3B_CALC_FACE_R, C_3B_CALC_FACE_L
												, C_3B_CALC_DIAPH_O, C_3B_CALC_DIAPH_R, C_3B_CALC_DIAPH_L, C_3B_CALC_OTHER_O
												, C_3B_CALC_OTHER_R, C_3B_CALC_OTHER_L, C_3B_EXT_R_O, C_3B_EXT_R_1, C_3B_EXT_R_2
												, C_3B_EXT_R_3, C_3B_EXT_L_O, C_3B_EXT_L_1, C_3B_EXT_L_2, C_3B_EXT_L_3
												, C_3B_WIDTH_R_O, C_3B_WIDTH_R_A, C_3B_WIDTH_R_B, C_3B_WIDTH_R_C, C_3B_WIDTH_L_O
												, C_3B_WIDTH_L_A, C_3B_WIDTH_L_B, C_3B_WIDTH_L_C, C_3C_R, C_3C_L, C_3C_NO
												, C_3D_SITE_INPRO_O, C_3D_SITE_INPRO_R, C_3D_SITE_INPRO_L, C_3D_SITE_FACE_O
												, C_3D_SITE_FACE_R, C_3D_SITE_FACE_L, C_3D_CALC_INPRO_O, C_3D_CALC_INPRO_R
												, C_3D_CALC_INPRO_L, C_3D_CALC_FACE_O, C_3D_CALC_FACE_R, C_3D_CALC_FACE_L
												, C_3D_EXT_R_O, C_3D_EXT_R_1, C_3D_EXT_R_2, C_3D_EXT_R_3, C_3D_EXT_L_O
												, C_3D_EXT_L_1, C_3D_EXT_L_2, C_3D_EXT_L_3, C_3D_WIDTH_R_O, C_3D_WIDTH_R_A
												, C_3D_WIDTH_R_B, C_3D_WIDTH_R_C, C_3D_WIDTH_L_O, C_3D_WIDTH_L_A, C_3D_WIDTH_L_B
												, C_3D_WIDTH_L_C, C_4A_OTHER_ABNORMS, C_4B_AA, C_4B_AT, C_4B_AX, C_4B_BU, C_4B_CA
												, C_4B_CG, C_4B_CN, C_4B_CO, C_4B_CP, C_4B_CV, C_4B_DI, C_4B_EF, C_4B_EM, C_4B_ES
												, C_4B_FR, C_4B_HI, C_4B_HO, C_4B_ID, C_4B_IH, C_4B_KL, C_4B_ME, C_4B_PA, C_4B_PB
												, C_4B_PI, C_4B_PX, C_4B_RA, C_4B_RP, C_4B_TB, C_4B_OD, M_4B_NOTE, C_4E_NOTIFY_PHYS
												, NOTIFIED_DATE, READER_EMPLOYEE_ID, READER_DATE
												--, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME
												, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, convert(varchar(max), REVIEW_NOTE)) 'CHKSUM'
										from ILOX where employee_ID = @DestinID) T2 

			--select * from #TEST_ROWS

			declare TEST_Cursor cursor for select TEST_DATE, TEST_TIME
			 from #TEST_ROWS where duplicate = 1

			open TEST_Cursor

			fetch next from TEST_Cursor into @TEST_DATE, @TEST_TIME
			while @@Fetch_status = 0 
				begin 
								set @Duplicate = 1

			--  A     dbo.EXM_ResultAbnormalStatus		
						-- PRINT  'CHECK EXM_ResultAbnormalStatus'
							if @Duplicate = 1 and exists 
								(
		-- select distinct table_ref from kennedy.datapipe_prod.dbo.EXM_ResultAbnormalStatus order by table_ref
		-- select distinct table_ref from TRUMAN.datapipe_test.dbo.EXM_ResultAbnormalStatus order by table_ref
		-- select distinct table_ref from TRUMAN.datapipe_dev.dbo.EXM_ResultAbnormalStatus order by table_ref
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
							 select 1 --, source.*, destin.* 
								from EXM_ResultAbnormalStatus source
								left outer join EXM_ResultAbnormalStatus Destin on 
														source.test_date = destin.test_date
														and source.test_time = destin.test_time
														and source.Table_Ref = Destin.Table_Ref
														and source.Column_Ref = Destin.Column_Ref
														and source.Other_Key3 = Destin.Other_Key3
														and source.Other_Key4 = Destin.Other_Key4
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and source.Table_Ref = 'ILOX'
											and ((DESTIN.employee_id is null) or 
												( 
													BINARY_CHECKSUM(source.StatusDescription, source.created, source.created_by)
													<> BINARY_CHECKSUM(DESTIN.StatusDescription, DESTIN.created, DESTIN.created_by)
												 )))
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE and test_time = @Test_time 

								set @Duplicate = 0
							end



			--  E     dbo.EXM_OptionsXref	
			-- select distinct table_ref from dbo.EXM_OptionsXref order by table_ref
			--	BLOODRESULT CVISIT ECG SPIROMETRY URINERESULT VISION XRAY
						-- PRINT  'CHECK EXM_OptionsXref'
							if @Duplicate = 1 and exists 
								(
		-- select distinct table_ref from kennedy.datapipe_prod.dbo.EXM_OptionsXref order by table_ref
		-- select distinct table_ref from TRUMAN.datapipe_test.dbo.EXM_OptionsXref order by table_ref
		-- select distinct table_ref from TRUMAN.datapipe_dev.dbo.EXM_OptionsXref order by table_ref
		-- BLOODRESULT, CVISIT, ECG, HEARING, ILOX, RESPFIT, SPIROMETRY, URINERESULT, VISION, XRAY
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
							 select 1 --, source.*, destin.* 
								from EXM_OptionsXref source
								left outer join EXM_OptionsXref Destin on 
														source.test_date = destin.test_date
														and source.test_time = destin.test_time
														and source.Table_Ref = Destin.Table_Ref
														and source.OPTION_TYPE = Destin.OPTION_TYPE
														and source.OPTION_ID = Destin.OPTION_ID
														and coalesce(source.Other_Key2, '') = coalesce(Destin.Other_Key2, '')
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and source.Table_Ref = 'ILOX'
											and ((DESTIN.employee_id is null) or 
												(  
													BINARY_CHECKSUM(source.created, source.created_by, source.notes, 
													source.date_start, source.date_stop, source.owner) <> 
													BINARY_CHECKSUM(destin.created, destin.created_by, destin.notes, 
													destin.date_start, destin.date_stop, destin.owner)
												)) )
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE and test_time = @Test_time 

								set @Duplicate = 0
							end

			--   34   ILOXATTCH                           2071014459   ILOX            3  PERSONNEL / ILOX / ILOXATTCH                                 ILOXATTCH / ILOX / PERSONNEL                                
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
							 select 1 -- , source.*, destin.* 
								from ILOXATTCH source
								left outer join ILOXATTCH Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid
														and source.TEST_DATE = destin.TEST_DATE
														and source.TEST_TIME = destin.TEST_TIME
		--												and source.page_id =   destin.page_id
														and BINARY_CHECKSUM(source.FILE_SOURCE, source.DESCRIPTION)
														= BINARY_CHECKSUM(DESTIN.FILE_SOURCE, DESTIN.DESCRIPTION)
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) or 
												(
													BINARY_CHECKSUM(convert(varbinary(max), source.INTERNAL_ATTCH))
													<> BINARY_CHECKSUM(convert(varbinary(max), DESTIN.INTERNAL_ATTCH))
												)))
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE and test_time = @Test_time 

								set @Duplicate = 0
							end

			--   35   ILOXDIAGNOSIS                       2103014573   ILOX            3  PERSONNEL / ILOX / ILOXDIAGNOSIS                             ILOXDIAGNOSIS / ILOX / PERSONNEL                            
					-- PRINT  'CHECK ILOXDIAGNOSIS'
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								select 1 
								from ILOXDIAGNOSIS source
								left outer join ILOXDIAGNOSIS Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid												
														and source.TEST_DATE		= destin.TEST_DATE
														and source.TEST_TIME		= destin.TEST_TIME
														and source.DIAGNOSIS_ID			=   destin.DIAGNOSIS_ID
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) or 
												(
													BINARY_CHECKSUM(SOURCE.DIAG_COMMENT) <> BINARY_CHECKSUM(DESTIN.DIAG_COMMENT)
												)) )
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE  and test_time = @Test_time 

								set @Duplicate = 0
							end

			--   36   ILOXITEM                            2135014687   ILOX            3  PERSONNEL / ILOX / ILOXITEM                                  ILOXITEM / ILOX / PERSONNEL                                 
					-- PRINT  'CHECK ILOXITEM'
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								select 1 
								from ILOXITEM source
								left outer join ILOXITEM Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid												
														and source.TEST_DATE		= destin.TEST_DATE
														and source.TEST_TIME		= destin.TEST_TIME
														and source.ITEM_ID			=   destin.ITEM_ID
														and source.MASTER_FORM_ID	=   destin.MASTER_FORM_ID
														and source.USER_FORM_ID		=   destin.USER_FORM_ID	
														and source.EFFECTIVE_DATE	=   destin.EFFECTIVE_DATE
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) or 
												(
													BINARY_CHECKSUM(source.DATA_VALUE) <> BINARY_CHECKSUM(destin.DATA_VALUE)
												)))
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE  and test_time = @Test_time 

								set @Duplicate = 0
							end

			--   37   ILOXNOTE                            19531153     ILOX            3  PERSONNEL / ILOX / ILOXNOTE                                  ILOXNOTE / ILOX / PERSONNEL                                 
						-- PRINT  'CHECK ILOXNOTE'
							if @Duplicate = 1 and exists 
								(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								select 1 
								from ILOXNOTE source
								left outer join ILOXNOTE Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid
														and source.TEST_DATE = destin.TEST_DATE
														and source.TEST_TIME = destin.TEST_TIME
														and source.CREATE_DATE =   destin.CREATE_DATE
														and source.CREATE_TIME =   destin.CREATE_TIME
														and source.USR_NAME_ID =   destin.USR_NAME_ID
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) or 
												(
													BINARY_CHECKSUM(convert(varchar(max), source.NOTE), source.NOTE_TYPE)
													<> BINARY_CHECKSUM(convert(varchar(max), destin.NOTE), destin.NOTE_TYPE)
												)) )
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE  and test_time = @Test_time 

								set @Duplicate = 0
							end		

			--   38   ILOXWORKFLOW                        51531267     ILOX            3  PERSONNEL / ILOX / ILOXWORKFLOW   truncate table #TEST_ROWS 
						-- PRINT  'CHECK ILOXWORKFLOW'
							if @Duplicate = 1 and exists 
								(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
									select 1 --, *
									from ILOXWORKFLOW source
									left outer join ILOXWORKFLOW Destin on 
															source.employee_id = @SourceID
															and destin.employee_id = @destinid
															and source.TEST_DATE = destin.TEST_DATE
															and source.TEST_TIME = destin.TEST_TIME
															and source.WORKFLOW_ID =   destin.WORKFLOW_ID
															and source.MASTER_FORM_ID =   destin.MASTER_FORM_ID
															and source.ORDER_NUM =   destin.ORDER_NUM
										where	source.employee_id = @SourceID
												and coalesce(destin.employee_id, @destinid) = @destinid
												and source.test_date = @TEST_DATE 
												and source.TEST_TIME = @TEST_TIME
												and ((DESTIN.employee_id is null) or 
													(  
														BINARY_CHECKSUM(
														source.GROUP_ACTION, source.USR_NAME_ID, source.CURRENT_RECORD
														, convert(varchar(max), source.NOTE), source.GROUP_ID)
														<> BINARY_CHECKSUM(
														DESTIN.GROUP_ACTION, DESTIN.USR_NAME_ID, DESTIN.CURRENT_RECORD, 
														convert(varchar(max), DESTIN.NOTE), DESTIN.GROUP_ID)	
													)) )
								begin
									update #Test_Rows 
										set duplicate = 0 where test_date = @TEST_DATE  and test_time = @Test_time 

								set @Duplicate = 0
								end


		--  R     dbo.EXM_VendorTestRef
					-- PRINT  'CHECK EXM_VendorTestRef'
		--		select EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH
		--		from EXM_VendorTestRef WHERE employee_ID = @SourceID 
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
							 select 1  --, source.*, destin.* 
								from EXM_VendorTestRef source
									join dbo.EXMCDF_Record_Type RT on source.TestRecordType_ID = RT.ID
								left outer join EXM_VendorTestRef Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid
														and source.record_date = destin.record_date
														and source.record_time = destin.record_time
														and source.TestRecordType_ID =   destin.TestRecordType_ID
														and source.Vendor_ID =   destin.Vendor_ID
														and source.RefType_ID =   destin.RefType_ID
									where	RT.Name = 'ILOX'
											and source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.record_date = @TEST_DATE 
											and source.record_time = @TEST_TIME
											and (
													(DESTIN.employee_id is null) 
												or 
													(
														BINARY_CHECKSUM(source.REF_STR)
														<> BINARY_CHECKSUM(DESTIN.REF_STR)
													)
												)
							)
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE and test_time = @Test_time 

								set @Duplicate = 0
							end

					fetch next from TEST_Cursor into @TEST_DATE, @TEST_TIME

				end 								 

			close TEST_Cursor
			deallocate TEST_Cursor

			------------------------------------------------------------------------------------

		if @SuppressResultSets = 'NO'
			begin
				select * from #Test_ROWS
			end 

			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			while exists (select 1 from #TEST_ROWS  
--									join ILOX TEST on 
--											TEST.EMPLOYEE_ID = @DestinID
--											and TR.TEST_DATE = TEST.TEST_DATE 
--											and coalesce(tr.ALT_TEST_TIME, tr.TEST_TIME) = TEST.TEST_TIME
								where duplicate = 0 and datetimeconflict = 1
									and (#TEST_ROWS.TEST_DATE + coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME)
											in (select TR2.test_Date + coalesce(TR2.ALT_TEST_TIME, TR2.TEST_TIME) from #TEST_ROWS TR2
												where Insert_ID <> #TEST_ROWS.Insert_ID	)										or #TEST_ROWS.TEST_DATE + coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME)
											in (select test_Date + test_time from ILOX 
													where EMPLOYEE_ID = @DestinID)
										)
							)
			begin
				update #TEST_ROWS
					set ALT_TEST_TIME = dateadd(Minute, 1, coalesce(ALT_TEST_TIME, TEST_TIME))
					from #TEST_ROWS where duplicate = 0 and DateTimeConflict = 1 
--									and (#TEST_ROWS.TEST_DATE + coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME)
--											in (select TR2.test_Date + coalesce(TR2.ALT_TEST_TIME, TR2.TEST_TIME) from #TEST_ROWS TR2
--												where Insert_ID <> #TEST_ROWS.Insert_ID	)										or #TEST_ROWS.TEST_DATE + coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME)
--											in (select test_Date + test_time from ILOX 
--													where EMPLOYEE_ID = @DestinID)
--										)

--						and test_date + coalesce(ALT_TEST_TIME, TEST_TIME) in 
--							(select test_date + test_time from ILOX
--								where employee_id = @Destinid and test_Date = #TEST_ROWS.TEST_DATE)
			END -- while

		if @SuppressResultSets = 'NO'
			begin
				select * from #Test_ROWS
			end 

			-- LOG 
			insert into dbo.EXM_TABLE_MERGE_LOG (EMPLOYEE_MERGE_ID, MERGE_ID, TABLE_NAME, Is_Duplicate, DateTimeConflict, Test_Date, Original_Test_Time, Modified_Test_Time)
				select @EMPLOYEE_MERGE_ID, @MERGE_ID, TABLE_NAME, DUPLICATE, DateTimeConflict, TEST_DATE, TEST_TIME, ALT_TEST_TIME
				from #Test_ROWS

			--   96   ILOX                                1051202845   PERSONNEL       2  PERSONNEL / ILOX                                             ILOX / PERSONNEL                                            
			insert into  #MRG_ILOX (EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, ESTAB_NUM, ESTAB_ID, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, PROVIDER_EMPLOYEE_ID, INSTRUMENT_ID, FILM_NEG_YES, FILM_NEG_NO_1, FILM_NEG_NO_2, READING_A, READING_B, READING_P, FILM_QUAL_1, FILM_QUAL_2, FILM_QUAL_3, FILM_QUAL_UR, FILM_QUAL_OVEREXP, FILM_QUAL_IMPROP_POS, FILM_QUAL_UNDINFLATE, FILM_QUAL_UNDEREXP, FILM_QUAL_PCONTRAST, FILM_QUAL_MOTTLE, FILM_QUAL_ARTIFACTS, FILM_QUAL_PPROCESS, FILM_QUAL_OTHER, C_2A_PARE_ABNORMAL, C_2B_PRI_P, C_2B_PRI_Q, C_2B_PRI_R, C_2B_PRI_S, C_2B_PRI_T, C_2B_PRI_U, C_2B_SEC_P, C_2B_SEC_Q, C_2B_SEC_R, C_2B_SEC_S, C_2B_SEC_T, C_2B_SEC_U, C_2B_ZONER_UP, C_2B_ZONER_MID, C_2B_ZONER_LO, C_2B_ZONEL_UP, C_2B_ZONEL_MID, C_2B_ZONEL_LO, C_2B_PROF_0N, C_2B_PROF_00, C_2B_PROF_01, C_2B_PROF_10, C_2B_PROF_11, C_2B_PROF_12, C_2B_PROF_21, C_2B_PROF_22, C_2B_PROF_23, C_2B_PROF_32, C_2B_PROF_33, C_2B_PROF_3P, C_2C_O, C_2C_A, C_2C_B, C_2C_C, C_3A_PLEURAL_ABNORMAL, C_3B_SITE_INPRO_O, C_3B_SITE_INPRO_R, C_3B_SITE_INPRO_L, C_3B_SITE_FACE_O, C_3B_SITE_FACE_R, C_3B_SITE_FACE_L, C_3B_SITE_DIAPH_O, C_3B_SITE_DIAPH_R, C_3B_SITE_DIAPH_L, C_3B_SITE_OTHER_O, C_3B_SITE_OTHER_R, C_3B_SITE_OTHER_L, C_3B_CALC_INPRO_O, C_3B_CALC_INPRO_R, C_3B_CALC_INPRO_L, C_3B_CALC_FACE_O, C_3B_CALC_FACE_R, C_3B_CALC_FACE_L, C_3B_CALC_DIAPH_O, C_3B_CALC_DIAPH_R, C_3B_CALC_DIAPH_L, C_3B_CALC_OTHER_O, C_3B_CALC_OTHER_R, C_3B_CALC_OTHER_L, C_3B_EXT_R_O, C_3B_EXT_R_1, C_3B_EXT_R_2, C_3B_EXT_R_3, C_3B_EXT_L_O, C_3B_EXT_L_1, C_3B_EXT_L_2, C_3B_EXT_L_3, C_3B_WIDTH_R_O, C_3B_WIDTH_R_A, C_3B_WIDTH_R_B, C_3B_WIDTH_R_C, C_3B_WIDTH_L_O, C_3B_WIDTH_L_A, C_3B_WIDTH_L_B, C_3B_WIDTH_L_C, C_3C_R, C_3C_L, C_3C_NO, C_3D_SITE_INPRO_O, C_3D_SITE_INPRO_R, C_3D_SITE_INPRO_L, C_3D_SITE_FACE_O, C_3D_SITE_FACE_R, C_3D_SITE_FACE_L, C_3D_CALC_INPRO_O, C_3D_CALC_INPRO_R, C_3D_CALC_INPRO_L, C_3D_CALC_FACE_O, C_3D_CALC_FACE_R, C_3D_CALC_FACE_L, C_3D_EXT_R_O, C_3D_EXT_R_1, C_3D_EXT_R_2, C_3D_EXT_R_3, C_3D_EXT_L_O, C_3D_EXT_L_1, C_3D_EXT_L_2, C_3D_EXT_L_3, C_3D_WIDTH_R_O, C_3D_WIDTH_R_A, C_3D_WIDTH_R_B, C_3D_WIDTH_R_C, C_3D_WIDTH_L_O, C_3D_WIDTH_L_A, C_3D_WIDTH_L_B, C_3D_WIDTH_L_C, C_4A_OTHER_ABNORMS, C_4B_AA, C_4B_AT, C_4B_AX, C_4B_BU, C_4B_CA, C_4B_CG, C_4B_CN, C_4B_CO, C_4B_CP, C_4B_CV, C_4B_DI, C_4B_EF, C_4B_EM, C_4B_ES, C_4B_FR, C_4B_HI, C_4B_HO, C_4B_ID, C_4B_IH, C_4B_KL, C_4B_ME, C_4B_PA, C_4B_PB, C_4B_PI, C_4B_PX, C_4B_RA, C_4B_RP, C_4B_TB, C_4B_OD, M_4B_NOTE, C_4E_NOTIFY_PHYS, NOTIFIED_DATE, READER_EMPLOYEE_ID, READER_DATE, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			select @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE,  coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, MOD_USR_NAME, MOD_DATE_TIME, ESTAB_NUM, ESTAB_ID, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, PROVIDER_EMPLOYEE_ID, INSTRUMENT_ID, FILM_NEG_YES, FILM_NEG_NO_1, FILM_NEG_NO_2, READING_A, READING_B, READING_P, FILM_QUAL_1, FILM_QUAL_2, FILM_QUAL_3, FILM_QUAL_UR, FILM_QUAL_OVEREXP, FILM_QUAL_IMPROP_POS, FILM_QUAL_UNDINFLATE, FILM_QUAL_UNDEREXP, FILM_QUAL_PCONTRAST, FILM_QUAL_MOTTLE, FILM_QUAL_ARTIFACTS, FILM_QUAL_PPROCESS, FILM_QUAL_OTHER, C_2A_PARE_ABNORMAL, C_2B_PRI_P, C_2B_PRI_Q, C_2B_PRI_R, C_2B_PRI_S, C_2B_PRI_T, C_2B_PRI_U, C_2B_SEC_P, C_2B_SEC_Q, C_2B_SEC_R, C_2B_SEC_S, C_2B_SEC_T, C_2B_SEC_U, C_2B_ZONER_UP, C_2B_ZONER_MID, C_2B_ZONER_LO, C_2B_ZONEL_UP, C_2B_ZONEL_MID, C_2B_ZONEL_LO, C_2B_PROF_0N, C_2B_PROF_00, C_2B_PROF_01, C_2B_PROF_10, C_2B_PROF_11, C_2B_PROF_12, C_2B_PROF_21, C_2B_PROF_22, C_2B_PROF_23, C_2B_PROF_32, C_2B_PROF_33, C_2B_PROF_3P, C_2C_O, C_2C_A, C_2C_B, C_2C_C, C_3A_PLEURAL_ABNORMAL, C_3B_SITE_INPRO_O, C_3B_SITE_INPRO_R, C_3B_SITE_INPRO_L, C_3B_SITE_FACE_O, C_3B_SITE_FACE_R, C_3B_SITE_FACE_L, C_3B_SITE_DIAPH_O, C_3B_SITE_DIAPH_R, C_3B_SITE_DIAPH_L, C_3B_SITE_OTHER_O, C_3B_SITE_OTHER_R, C_3B_SITE_OTHER_L, C_3B_CALC_INPRO_O, C_3B_CALC_INPRO_R, C_3B_CALC_INPRO_L, C_3B_CALC_FACE_O, C_3B_CALC_FACE_R, C_3B_CALC_FACE_L, C_3B_CALC_DIAPH_O, C_3B_CALC_DIAPH_R, C_3B_CALC_DIAPH_L, C_3B_CALC_OTHER_O, C_3B_CALC_OTHER_R, C_3B_CALC_OTHER_L, C_3B_EXT_R_O, C_3B_EXT_R_1, C_3B_EXT_R_2, C_3B_EXT_R_3, C_3B_EXT_L_O, C_3B_EXT_L_1, C_3B_EXT_L_2, C_3B_EXT_L_3, C_3B_WIDTH_R_O, C_3B_WIDTH_R_A, C_3B_WIDTH_R_B, C_3B_WIDTH_R_C, C_3B_WIDTH_L_O, C_3B_WIDTH_L_A, C_3B_WIDTH_L_B, C_3B_WIDTH_L_C, C_3C_R, C_3C_L, C_3C_NO, C_3D_SITE_INPRO_O, C_3D_SITE_INPRO_R, C_3D_SITE_INPRO_L, C_3D_SITE_FACE_O, C_3D_SITE_FACE_R, C_3D_SITE_FACE_L, C_3D_CALC_INPRO_O, C_3D_CALC_INPRO_R, C_3D_CALC_INPRO_L, C_3D_CALC_FACE_O, C_3D_CALC_FACE_R, C_3D_CALC_FACE_L, C_3D_EXT_R_O, C_3D_EXT_R_1, C_3D_EXT_R_2, C_3D_EXT_R_3, C_3D_EXT_L_O, C_3D_EXT_L_1, C_3D_EXT_L_2, C_3D_EXT_L_3, C_3D_WIDTH_R_O, C_3D_WIDTH_R_A, C_3D_WIDTH_R_B, C_3D_WIDTH_R_C, C_3D_WIDTH_L_O, C_3D_WIDTH_L_A, C_3D_WIDTH_L_B, C_3D_WIDTH_L_C, C_4A_OTHER_ABNORMS, C_4B_AA, C_4B_AT, C_4B_AX, C_4B_BU, C_4B_CA, C_4B_CG, C_4B_CN, C_4B_CO, C_4B_CP, C_4B_CV, C_4B_DI, C_4B_EF, C_4B_EM, C_4B_ES, C_4B_FR, C_4B_HI, C_4B_HO, C_4B_ID, C_4B_IH, C_4B_KL, C_4B_ME, C_4B_PA, C_4B_PB, C_4B_PI, C_4B_PX, C_4B_RA, C_4B_RP, C_4B_TB, C_4B_OD, M_4B_NOTE, C_4E_NOTIFY_PHYS, NOTIFIED_DATE, READER_EMPLOYEE_ID, READER_DATE, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE
			from ILOX TEST
					join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
										and TEST.TEST_DATE = tr.test_date
										and TEST.TEST_TIME = tr.test_time
										and tr.duplicate = 0 	
			------------------------------------------------------------------------------------

			--   34   ILOXATTCH                           2071014459   ILOX            3  PERSONNEL / ILOX / ILOXATTCH                                 ILOXATTCH / ILOX / PERSONNEL                                
			INSERT INTO #MRG_ILOXATTCH (EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH
			from dbo.ILOXATTCH TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.TEST_DATE = tr.test_date
											and TEST.TEST_TIME = tr.test_time
											and tr.duplicate = 0 	

			--   35   ILOXDIAGNOSIS                       2103014573   ILOX            3  PERSONNEL / ILOX / ILOXDIAGNOSIS                             ILOXDIAGNOSIS / ILOX / PERSONNEL                            
			INSERT INTO #MRG_ILOXDIAGNOSIS (EMPLOYEE_ID, TEST_DATE, TEST_TIME, DIAGNOSIS_ID, MOD_USR_NAME, MOD_DATE_TIME, DIAG_COMMENT)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, DIAGNOSIS_ID, MOD_USR_NAME, MOD_DATE_TIME, DIAG_COMMENT
			from dbo.ILOXDIAGNOSIS TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.TEST_DATE = tr.test_date
											and TEST.TEST_TIME = tr.test_time
											and tr.duplicate = 0 	

			--   36   ILOXITEM                            2135014687   ILOX            3  PERSONNEL / ILOX / ILOXITEM                                  ILOXITEM / ILOX / PERSONNEL                                 
			INSERT INTO #MRG_ILOXITEM (EMPLOYEE_ID, TEST_DATE, TEST_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE
			from dbo.ILOXITEM TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.TEST_DATE = tr.test_date
											and TEST.TEST_TIME = tr.test_time
											and tr.duplicate = 0 	

			--   37   ILOXNOTE                            19531153     ILOX            3  PERSONNEL / ILOX / ILOXNOTE                                  ILOXNOTE / ILOX / PERSONNEL                                 
			INSERT INTO #MRG_ILOXNOTE (EMPLOYEE_ID, TEST_DATE, TEST_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE, NOTE_TYPE)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE, NOTE_TYPE
			from dbo.ILOXNOTE TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.TEST_DATE = tr.test_date
											and TEST.TEST_TIME = tr.test_time
											and tr.duplicate = 0 	

			--   38   ILOXWORKFLOW                        51531267     ILOX            3  PERSONNEL / ILOX / ILOXWORKFLOW   	
			INSERT INTO #MRG_ILOXWORKFLOW (EMPLOYEE_ID, TEST_DATE, TEST_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, NOTE, GROUP_ID)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, NOTE, GROUP_ID
			from dbo.ILOXWORKFLOW TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.TEST_DATE = tr.test_date
											and TEST.TEST_TIME = tr.test_time
											and tr.duplicate = 0 	

			--  A     dbo.EXM_ResultAbnormalStatus		3  PERSONNEL / BLOODSAMPLE / EXM_ResultAbnormalStatus                         EXM_ResultAbnormalStatus / BLOODSAMPLE / PERSONNEL                        
			INSERT INTO #MRG_EXM_ResultAbnormalStatus (Table_Ref, Employee_ID, Test_Date, Test_Time, Column_Ref, Other_Key3, Other_Key4, StatusDescription, created, created_by, MOD_DATE_TIME, MOD_USR_NAME)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT Table_Ref, @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, Column_Ref, Other_Key3, Other_Key4, StatusDescription, created, created_by, MOD_DATE_TIME, MOD_USR_NAME
			from dbo.EXM_ResultAbnormalStatus TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.test_date = tr.test_date
											and TEST.test_time = tr.test_time
											and tr.duplicate = 0 	
						where test.Table_REF = 'ILOX'

			--  E     dbo.EXM_OptionsXref	
			INSERT INTO #MRG_EXM_OptionsXref (EMPLOYEE_ID, TEST_DATE, TEST_TIME, option_type, option_id, table_ref, BATCH_ID, other_key2, created, created_by, MOD_DATE_TIME, MOD_USR_NAME, notes, date_start, date_stop, owner)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, option_type, option_id, table_ref, BATCH_ID, other_key2, created, created_by, MOD_DATE_TIME, MOD_USR_NAME, notes, date_start, date_stop, owner
			from dbo.EXM_OptionsXref TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.test_date = tr.test_date
											and TEST.test_time = tr.test_time
											and tr.duplicate = 0 	
						where	TEST.EMPLOYEE_ID = @SourceID
								and test.Table_REF = 'ILOX'                 

		--  R     dbo.EXM_VendorTestRef	
			INSERT INTO #MRG_EXM_VendorTestRef (TestRecordType_ID, EMPLOYEE_ID, RECORD_DATE, RECORD_TIME, Vendor_ID, RefType_ID, REF_STR, MOD_DATE_TIME, MOD_USR_NAME)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT  TestRecordType_ID, @DestinID as 'EMPLOYEE_ID', TEST.RECORD_DATE, TEST.RECORD_TIME, Vendor_ID, RefType_ID, REF_STR, MOD_DATE_TIME, MOD_USR_NAME
			from dbo.EXM_VendorTestRef TEST
						join dbo.EXMCDF_Record_Type RT on TEST.TestRecordType_ID = RT.ID
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.RECORD_DATE = tr.test_date
											and TEST.RECORD_TIME = tr.test_time
											and tr.duplicate = 0 	
					where RT.Name = 'ILOX'


			-- LOG 
			update dbo.EXM_TABLE_MERGE_LOG
				set Inserted = 1 
				where 
-- fixed 20121218 the error here would have caused other merge log records to be updated.  
				EMPLOYEE_MERGE_ID = @EMPLOYEE_MERGE_ID and	-- added 20121218 
				MERGE_ID = @MERGE_ID and					-- added 20121218
				TABLE_NAME = 'ILOX' and 
				IS_Duplicate = 0 and 
				Test_Date + coalesce(Modified_Test_Time, Original_Test_Time) in 
				(select Test_Date + test_time from #MRG_ILOX where employee_id = @DestinID)

		print '  End ILOX: ' + convert(varchar(24), getdate(), 121)

		---------------------------------------------------------------------------------------------------
		------------------------------ IMMUNIZATION -------------------------------------------------------
		---------------------------------------------------------------------------------------------------

		-- NOT USED AT THIS TIME... 
		--   97   IMMUNIZATION                        99531438     PERSONNEL       2  PERSONNEL / IMMUNIZATION                                     IMMUNIZATION / PERSONNEL                                    
		--   39   IMUNATTCH                           126623494    IMMUNIZATION    3  PERSONNEL / IMMUNIZATION / IMUNATTCH                         IMUNATTCH / IMMUNIZATION / PERSONNEL                        
		--   40   IMUNITEM                            158623608    IMMUNIZATION    3  PERSONNEL / IMMUNIZATION / IMUNITEM                          IMUNITEM / IMMUNIZATION / PERSONNEL                         
		--   41   IMUNNOTE                            190623722    IMMUNIZATION    3  PERSONNEL / IMMUNIZATION / IMUNNOTE                          IMUNNOTE / IMMUNIZATION / PERSONNEL                         
		--   42   IMUNWORKFLOW                        222623836    IMMUNIZATION    3  PERSONNEL / IMMUNIZATION / IMUNWORKFLOW                      IMUNWORKFLOW / IMMUNIZATION / PERSONNEL                     

		---------------------------------------------------------------------------------------------------
		------------------------------ NOISEEXP -----------------------------------------------------------
		---------------------------------------------------------------------------------------------------

		-- NOT USED AT THIS TIME... 
		--   101  NOISEEXP                            483532806    PERSONNEL       2  PERSONNEL / NOISEEXP                                         NOISEEXP / PERSONNEL                                        
		--   43   NOIXATTCH                           1031674723   NOISEEXP        3  PERSONNEL / NOISEEXP / NOIXATTCH                             NOIXATTCH / NOISEEXP / PERSONNEL                            
		--   44   NOIXITEM                            1063674837   NOISEEXP        3  PERSONNEL / NOISEEXP / NOIXITEM                              NOIXITEM / NOISEEXP / PERSONNEL                             
		--   45   NOIXNOTE                            1095674951   NOISEEXP        3  PERSONNEL / NOISEEXP / NOIXNOTE                              NOIXNOTE / NOISEEXP / PERSONNEL                             
		--   46   NOIXWORKFLOW                        1127675065   NOISEEXP        3  PERSONNEL / NOISEEXP / NOIXWORKFLOW                          NOIXWORKFLOW / NOISEEXP / PERSONNEL                         

		---------------------------------------------------------------------------------------------------
		------------------------------ PPEUSE -------------------------------------------------------------
		---------------------------------------------------------------------------------------------------

		-- NOT USED AT THIS TIME... 
		--   113  PPEUSE                              1779537423   PERSONNEL       2  PERSONNEL / PPEUSE                                           PPEUSE / PERSONNEL                                          
		--   47   PPEUSEATTACH                        612197231    PPEUSE          3  PERSONNEL / PPEUSE / PPEUSEATTACH                            PPEUSEATTACH / PPEUSE / PERSONNEL                           
		--   48   PPEUSEISSUED                        644197345    PPEUSE          3  PERSONNEL / PPEUSE / PPEUSEISSUED                            PPEUSEISSUED / PPEUSE / PERSONNEL                           
		--   49   PPEUSEITEM                          676197459    PPEUSE          3  PERSONNEL / PPEUSE / PPEUSEITEM                              PPEUSEITEM / PPEUSE / PERSONNEL                             
		--   50   PPEUSENOTE                          708197573    PPEUSE          3  PERSONNEL / PPEUSE / PPEUSENOTE                              PPEUSENOTE / PPEUSE / PERSONNEL                             
		--   51   PPEUSEWORKFLOW                      740197687    PPEUSE          3  PERSONNEL / PPEUSE / PPEUSEWORKFLOW                          PPEUSEWORKFLOW / PPEUSE / PERSONNEL                         

		---------------------------------------------------------------------------------------------------
		------------------------------ QUESTIONNAIRE ------------------------------------------------------
		---------------------------------------------------------------------------------------------------
		print '  Begin QUESTIONNAIRE: ' + convert(varchar(24), getdate(), 121)


		--   114  QUESTIONNAIRE                       1843537651   PERSONNEL       2  PERSONNEL / QUESTIONNAIRE                                    QUESTIONNAIRE / PERSONNEL                                   
			truncate table #TEST_ROWS 
				
				
							INSERT #TEST_ROWS(TABLE_NAME, DateTimeConflict, DUPLICATE,EMPLOYEE_ID, TEST_DATE, TEST_TIME, Has_BATCHID) 
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								Select 'QUESTIONNAIRE'
										, case when exists (select 1 from QUESTIONNAIRE Dest where Dest.EMPLOYEE_ID = @DestinID and 
												Dest.APPLY_DATE + Dest.APPLY_TIME = T1.TEST_DATE + T1.TEST_TIME) then 1 else 0 end 'DateTimeConflict'
										, 0 as 'DUPLICATE', @SourceID as 'EMPLOYEE_ID', TEST_DATE, TEST_TIME, '1' as Has_BATCHID
									from 
									(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
										Select  APPLY_DATE 'TEST_DATE', APPLY_TIME 'TEST_TIME'
												--, EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME
												, BINARY_CHECKSUM(QUESTIONNAIRE_ID, ESTAB_NUM, ESTAB_ID, INCIDENT_ID
												--, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID
												--, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID
												, PROCTOR_ID, NOTE, VERSION_DATE
												--, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME
												, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, convert(varchar(max), REVIEW_NOTE)) 'CHKSUM'
										from QUESTIONNAIRE where employee_ID = @SourceID
									except 
										Select  APPLY_DATE 'TEST_DATE', APPLY_TIME 'TEST_TIME'
												--, EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME
												, BINARY_CHECKSUM(QUESTIONNAIRE_ID, ESTAB_NUM, ESTAB_ID, INCIDENT_ID
												--, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID
												--, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID
												, PROCTOR_ID, NOTE, VERSION_DATE
												--, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME
												, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, convert(varchar(max), REVIEW_NOTE)) 'CHKSUM'
										from QUESTIONNAIRE where employee_ID = @DestinID) T1
									UNION 
								Select 'QUESTIONNAIRE'
										, case when exists (select 1 from QUESTIONNAIRE Dest where Dest.EMPLOYEE_ID = @DestinID and 
												Dest.APPLY_DATE + Dest.APPLY_TIME = T2.TEST_DATE + T2.TEST_TIME) then 1 else 0 end 'DateTimeConflict'
										, 1 as 'DUPLICATE', @SourceID as 'EMPLOYEE_ID', TEST_DATE, TEST_TIME, '1' as Has_BATCHID
									from 
									(	Select  APPLY_DATE 'TEST_DATE', APPLY_TIME 'TEST_TIME'
												--, EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME
												, BINARY_CHECKSUM(QUESTIONNAIRE_ID, ESTAB_NUM, ESTAB_ID, INCIDENT_ID
												--, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID
												--, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID
												, PROCTOR_ID, NOTE, VERSION_DATE
												--, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME
												, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, convert(varchar(max), REVIEW_NOTE)) 'CHKSUM'
										from QUESTIONNAIRE where employee_ID = @SourceID
									INTERSECT  
										Select  APPLY_DATE 'TEST_DATE', APPLY_TIME 'TEST_TIME'
												--, EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME
												, BINARY_CHECKSUM(QUESTIONNAIRE_ID, ESTAB_NUM, ESTAB_ID, INCIDENT_ID
												--, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID
												--, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID
												, PROCTOR_ID, NOTE, VERSION_DATE
												--, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME
												, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, convert(varchar(max), REVIEW_NOTE)) 'CHKSUM'
										from QUESTIONNAIRE where employee_ID = @DestinID) T2 

			--select * from #TEST_ROWS

			declare TEST_Cursor cursor for select TEST_DATE, TEST_TIME
			 from #TEST_ROWS where duplicate = 1

			open TEST_Cursor

			fetch next from TEST_Cursor into @TEST_DATE, @TEST_TIME
			while @@Fetch_status = 0 
				begin 
								set @Duplicate = 1

		--   52   QUESASK                             806345987    QUESTIONNAIRE   3  PERSONNEL / QUESTIONNAIRE / QUESASK                          QUESASK / QUESTIONNAIRE / PERSONNEL                         
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
							 select 1 -- , source.*, destin.* 
								from QUESASK source
								left outer join QUESASK Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid
														and source.APPLY_DATE = destin.APPLY_DATE
														and source.APPLY_TIME = destin.APPLY_TIME
														and source.QUESTIONNAIRE_ID =   destin.QUESTIONNAIRE_ID
														and source.ORDER_L1 =   destin.ORDER_L1
														and source.ORDER_L2 =   destin.ORDER_L2
														and source.ORDER_L3 =   destin.ORDER_L3
														and source.ORDER_L4 =   destin.ORDER_L4
														and source.ORDER_L5 =   destin.ORDER_L5
														and source.ORDER_L6 =   destin.ORDER_L6
														and source.QUESTION_ID =   destin.QUESTION_ID
									where	source.employee_id = @SourceID 
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.APPLY_DATE = @TEST_DATE 
											and source.APPLY_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) or 
												(
													BINARY_CHECKSUM(SOURCE.ANSWER) <> BINARY_CHECKSUM(DESTIN.ANSWER)
												)))
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE and test_time = @Test_time 

								set @Duplicate = 0
							end


		--   53   QUESATTCH                           1044198770   QUESTIONNAIRE   3  PERSONNEL / QUESTIONNAIRE / QUESATTCH                        QUESATTCH / QUESTIONNAIRE / PERSONNEL                       
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
							 select 1 -- , source.*, destin.* 
								from QUESATTCH source
								left outer join QUESATTCH Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid
														and source.APPLY_DATE = destin.APPLY_DATE
														and source.APPLY_TIME = destin.APPLY_TIME
														and source.QUESTIONNAIRE_ID =   destin.QUESTIONNAIRE_ID
		--												and source.page_id =   destin.page_id
														and BINARY_CHECKSUM(source.FILE_SOURCE, source.DESCRIPTION)
														= BINARY_CHECKSUM(DESTIN.FILE_SOURCE, DESTIN.DESCRIPTION)
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.APPLY_DATE = @TEST_DATE 
											and source.APPLY_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) or 
												(
													BINARY_CHECKSUM(convert(varbinary(max), source.INTERNAL_ATTCH))
													<> BINARY_CHECKSUM(convert(varbinary(max), DESTIN.INTERNAL_ATTCH))
												)))
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE and test_time = @Test_time 

								set @Duplicate = 0
							end

		--   54   QUESITEM                            1076198884   QUESTIONNAIRE   3  PERSONNEL / QUESTIONNAIRE / QUESITEM                         QUESITEM / QUESTIONNAIRE / PERSONNEL                        
					-- PRINT  'CHECK QUESITEM'
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								select 1 
								from QUESITEM source
								left outer join QUESITEM Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid												
														and source.APPLY_DATE = destin.APPLY_DATE
														and source.APPLY_TIME = destin.APPLY_TIME
														and source.QUESTIONNAIRE_ID =   destin.QUESTIONNAIRE_ID
														and source.ITEM_ID			=   destin.ITEM_ID
														and source.MASTER_FORM_ID	=   destin.MASTER_FORM_ID
														and source.USER_FORM_ID		=   destin.USER_FORM_ID	
														and source.EFFECTIVE_DATE	=   destin.EFFECTIVE_DATE
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.APPLY_DATE = @TEST_DATE 
											and source.APPLY_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) or 
												(
													BINARY_CHECKSUM(source.DATA_VALUE) <> BINARY_CHECKSUM(destin.DATA_VALUE)
												)))
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE  and test_time = @Test_time 

								set @Duplicate = 0
							end


		--  R     dbo.EXM_VendorTestRef
					-- PRINT  'CHECK EXM_VendorTestRef'
		--		select EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH
		--		from EXM_VendorTestRef WHERE employee_ID = @SourceID 
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
							 select 1  --, source.*, destin.* 
								from EXM_VendorTestRef source
									join dbo.EXMCDF_Record_Type RT on source.TestRecordType_ID = RT.ID
								left outer join EXM_VendorTestRef Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid
														and source.record_date = destin.record_date
														and source.record_time = destin.record_time
														and source.TestRecordType_ID =   destin.TestRecordType_ID
														and source.Vendor_ID =   destin.Vendor_ID
														and source.RefType_ID =   destin.RefType_ID
									where	RT.Name = 'QUESTIONNAIRE'
											and source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.record_date = @TEST_DATE 
											and source.record_time = @TEST_TIME
											and (
													(DESTIN.employee_id is null) 
												or 
													(
														BINARY_CHECKSUM(source.REF_STR)
														<> BINARY_CHECKSUM(DESTIN.REF_STR)
													)
												)
							)
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE and test_time = @Test_time 

								set @Duplicate = 0
							end


					fetch next from TEST_Cursor into @TEST_DATE, @TEST_TIME

				end 								 

			close TEST_Cursor
			deallocate TEST_Cursor

			------------------------------------------------------------------------------------

		if @SuppressResultSets = 'NO'
			begin
				select * from #Test_ROWS
			end 

			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			while exists (select 1 from #TEST_ROWS  
--									join QUESTIONNAIRE TEST on 
--											TEST.EMPLOYEE_ID = @DestinID
--											and TR.TEST_DATE = TEST.APPLY_DATE 
--											and coalesce(tr.ALT_TEST_TIME, tr.TEST_TIME) = TEST.APPLY_TIME
								where duplicate = 0 and datetimeconflict = 1
									and (#TEST_ROWS.TEST_DATE + coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME)
											in (select TR2.test_Date + coalesce(TR2.ALT_TEST_TIME, TR2.TEST_TIME) from #TEST_ROWS TR2
												where Insert_ID <> #TEST_ROWS.Insert_ID	)										or #TEST_ROWS.TEST_DATE + coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME)
											in (select APPLY_DATE + APPLY_TIME from QUESTIONNAIRE 
													where EMPLOYEE_ID = @DestinID)
										)
							)
			begin
				update #TEST_ROWS
					set ALT_TEST_TIME = dateadd(Minute, 1, coalesce(ALT_TEST_TIME, TEST_TIME))
					from #TEST_ROWS where duplicate = 0 and DateTimeConflict = 1 
--									and (#TEST_ROWS.TEST_DATE + coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME)
--											in (select TR2.test_Date + coalesce(TR2.ALT_TEST_TIME, TR2.TEST_TIME) from #TEST_ROWS TR2
--												where Insert_ID <> #TEST_ROWS.Insert_ID	)										or #TEST_ROWS.TEST_DATE + coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME)
--											in (select APPLY_DATE + APPLY_TIME from QUESTIONNAIRE 
--													where EMPLOYEE_ID = @DestinID)
--										)

--						and test_date + coalesce(ALT_TEST_TIME, TEST_TIME) in 
--							(select APPLY_date + APPLY_time from QUESTIONNAIRE
--								where employee_id = @Destinid and APPLY_Date = #TEST_ROWS.TEST_DATE)
			END -- while

		if @SuppressResultSets = 'NO'
			begin
				select * from #Test_ROWS
			end 

			-- LOG 
			insert into dbo.EXM_TABLE_MERGE_LOG (EMPLOYEE_MERGE_ID, MERGE_ID, TABLE_NAME, Is_Duplicate, DateTimeConflict, Test_Date, Original_Test_Time, Modified_Test_Time)
				select @EMPLOYEE_MERGE_ID, @MERGE_ID, TABLE_NAME, DUPLICATE, DateTimeConflict, TEST_DATE, TEST_TIME, ALT_TEST_TIME
				from #Test_ROWS

		--   114  QUESTIONNAIRE                       1843537651   PERSONNEL       2  PERSONNEL / QUESTIONNAIRE                                    QUESTIONNAIRE / PERSONNEL                                   
			insert into  #MRG_QUESTIONNAIRE (EMPLOYEE_ID, APPLY_DATE, APPLY_TIME, QUESTIONNAIRE_ID, MOD_USR_NAME, MOD_DATE_TIME, ESTAB_NUM, ESTAB_ID, INCIDENT_ID, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, PROCTOR_ID, NOTE, VERSION_DATE, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			select @DestinID as 'EMPLOYEE_ID', TEST.APPLY_DATE,  coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'APPLY_DATE'
				, QUESTIONNAIRE_ID, MOD_USR_NAME, MOD_DATE_TIME, ESTAB_NUM, ESTAB_ID, INCIDENT_ID, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, PROCTOR_ID, NOTE, VERSION_DATE, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE
			from QUESTIONNAIRE TEST
					join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
										and TEST.APPLY_DATE = tr.test_date
										and TEST.APPLY_TIME = tr.test_time
										and tr.duplicate = 0 	
			------------------------------------------------------------------------------------

			

		--   52   QUESASK                             806345987    QUESTIONNAIRE   3  PERSONNEL / QUESTIONNAIRE / QUESASK                          QUESASK / QUESTIONNAIRE / PERSONNEL                         
			INSERT INTO #MRG_QUESASK (EMPLOYEE_ID, APPLY_DATE, APPLY_TIME, QUESTIONNAIRE_ID, ORDER_L1, ORDER_L2, ORDER_L3, ORDER_L4, ORDER_L5, ORDER_L6, MOD_USR_NAME, MOD_DATE_TIME, QUESTION_ID, ANSWER)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.APPLY_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, QUESTIONNAIRE_ID, ORDER_L1, ORDER_L2, ORDER_L3, ORDER_L4, ORDER_L5, ORDER_L6, MOD_USR_NAME, MOD_DATE_TIME, QUESTION_ID, ANSWER
			from dbo.QUESASK TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.APPLY_DATE = tr.test_date
											and TEST.APPLY_TIME = tr.test_time
											and tr.duplicate = 0 	

		--   53   QUESATTCH                           1044198770   QUESTIONNAIRE   3  PERSONNEL / QUESTIONNAIRE / QUESATTCH                        QUESATTCH / QUESTIONNAIRE / PERSONNEL                       
			INSERT INTO #MRG_QUESATTCH (EMPLOYEE_ID, APPLY_DATE, APPLY_TIME, QUESTIONNAIRE_ID, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.APPLY_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
				, QUESTIONNAIRE_ID, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH
			from dbo.QUESATTCH TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.APPLY_DATE = tr.test_date
											and TEST.APPLY_TIME = tr.test_time
											and tr.duplicate = 0 	

		--   54   QUESITEM                            1076198884   QUESTIONNAIRE   3  PERSONNEL / QUESTIONNAIRE / QUESITEM                         QUESITEM / QUESTIONNAIRE / PERSONNEL                        
			INSERT INTO #MRG_QUESITEM (EMPLOYEE_ID, APPLY_DATE, APPLY_TIME, QUESTIONNAIRE_ID, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.APPLY_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, QUESTIONNAIRE_ID, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE
			from dbo.QUESITEM TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.APPLY_DATE = tr.test_date
											and TEST.APPLY_TIME = tr.test_time
											and tr.duplicate = 0 	


		--  R     dbo.EXM_VendorTestRef	
			INSERT INTO #MRG_EXM_VendorTestRef (TestRecordType_ID, EMPLOYEE_ID, RECORD_DATE, RECORD_TIME, Vendor_ID, RefType_ID, REF_STR, MOD_DATE_TIME, MOD_USR_NAME)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT  TestRecordType_ID, @DestinID as 'EMPLOYEE_ID', TEST.RECORD_DATE, TEST.RECORD_TIME, Vendor_ID, RefType_ID, REF_STR, MOD_DATE_TIME, MOD_USR_NAME
			from dbo.EXM_VendorTestRef TEST
						join dbo.EXMCDF_Record_Type RT on TEST.TestRecordType_ID = RT.ID
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.RECORD_DATE = tr.test_date
											and TEST.RECORD_TIME = tr.test_time
											and tr.duplicate = 0 	
					where RT.Name = 'QUESTIONNAIRE'

			-- LOG 
			update dbo.EXM_TABLE_MERGE_LOG
				set Inserted = 1 
				where 
-- fixed 20121218 the error here would have caused other merge log records to be updated.  
				EMPLOYEE_MERGE_ID = @EMPLOYEE_MERGE_ID and	-- added 20121218 
				MERGE_ID = @MERGE_ID and					-- added 20121218
				TABLE_NAME = 'QUESTIONNAIRE' and
				IS_Duplicate = 0 and 
				Test_Date + coalesce(Modified_Test_Time, Original_Test_Time) in 
				(select APPLY_Date + APPLY_time from #MRG_QUESTIONNAIRE where employee_id = @DestinID)

		print '  End QUESTIONNAIRE: ' + convert(varchar(24), getdate(), 121)

		---------------------------------------------------------------------------------------------------
		------------------------------ RESPFIT ------------------------------------------------------------
		---------------------------------------------------------------------------------------------------
		print '  Begin RESPFIT: ' + convert(varchar(24), getdate(), 121)

		--   115  RESPFIT                             96055428     PERSONNEL       2  PERSONNEL / RESPFIT                                          RESPFIT / PERSONNEL                                         
			truncate table #TEST_ROWS 
				
				
							INSERT #TEST_ROWS(TABLE_NAME, DateTimeConflict, DUPLICATE,EMPLOYEE_ID, TEST_DATE, TEST_TIME, Has_BATCHID) 
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								Select 'RESPFIT'
										, case when exists (select 1 from RESPFIT Dest where Dest.EMPLOYEE_ID = @DestinID and 
												Dest.START_DATE + Dest.START_TIME = T1.TEST_DATE + T1.TEST_TIME) then 1 else 0 end 'DateTimeConflict'
										, 0 as 'DUPLICATE', @SourceID as 'EMPLOYEE_ID', TEST_DATE, TEST_TIME, '1' as Has_BATCHID
									from 
									(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
										Select  --EMPLOYEE_ID, 
												START_DATE as 'TEST_DATE', START_TIME as 'TEST_TIME'
												--, MOD_USR_NAME, MOD_DATE_TIME
												--, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID
												--, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID
												, BINARY_CHECKSUM(INSTRUMENT_ID, PROVIDER_EMPLOYEE_ID, PPE_ID, FACE_COVERAGE, CHECK_POSITIVE, TEST_TYPE, MASK_SIZE
												, CHECK_NEGATIVE, CARD_ISSUE_DATE, MED_EXAM_DATE, GLASSES_WORN, OVERALL_EVALUATION, SIZE_CHECK
												, QNFT_NORM_BREATHING1, QLFT_NORM_BREATHING1, QNFT_DEEP_BREATHING, QLFT_DEEP_BREATHING
												, QNFT_TURN_HEAD, QLFT_TURN_HEAD, QNFT_NOD_HEAD, QLFT_NOD_HEAD, QNFT_READING, QLFT_READING
												, QNFT_GRIMACE, QNFT_BENDING, QLFT_BENDING, QNFT_NORM_BREATHING2, QLFT_NORM_BREATHING2
												, QNFT_OVERALL, QLFT_OVERALL, convert(varchar(max), TEST_NOTE)
												--, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME
												, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, convert(varchar(max), REVIEW_NOTE) ) 'CHKSUM'
										from RESPFIT where employee_ID = @SourceID
									except 
										Select  --EMPLOYEE_ID, 
												START_DATE as 'TEST_DATE', START_TIME as 'TEST_TIME'
												--, MOD_USR_NAME, MOD_DATE_TIME
												--, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID
												--, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID
												, BINARY_CHECKSUM(INSTRUMENT_ID, PROVIDER_EMPLOYEE_ID, PPE_ID, FACE_COVERAGE, CHECK_POSITIVE, TEST_TYPE, MASK_SIZE
												, CHECK_NEGATIVE, CARD_ISSUE_DATE, MED_EXAM_DATE, GLASSES_WORN, OVERALL_EVALUATION, SIZE_CHECK
												, QNFT_NORM_BREATHING1, QLFT_NORM_BREATHING1, QNFT_DEEP_BREATHING, QLFT_DEEP_BREATHING
												, QNFT_TURN_HEAD, QLFT_TURN_HEAD, QNFT_NOD_HEAD, QLFT_NOD_HEAD, QNFT_READING, QLFT_READING
												, QNFT_GRIMACE, QNFT_BENDING, QLFT_BENDING, QNFT_NORM_BREATHING2, QLFT_NORM_BREATHING2
												, QNFT_OVERALL, QLFT_OVERALL, convert(varchar(max), TEST_NOTE)
												--, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME
												, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, convert(varchar(max), REVIEW_NOTE) ) 'CHKSUM'
										from RESPFIT where employee_ID = @DestinID) T1
									UNION 
								Select 'RESPFIT'
										, case when exists (select 1 from RESPFIT Dest where Dest.EMPLOYEE_ID = @DestinID and 
												Dest.START_DATE + Dest.START_TIME = T2.TEST_DATE + T2.TEST_TIME) then 1 else 0 end 'DateTimeConflict'
										, 1 as 'DUPLICATE', @SourceID as 'EMPLOYEE_ID', TEST_DATE, TEST_TIME, '1' as Has_BATCHID
									from 
									(	Select  --EMPLOYEE_ID, 
												START_DATE as 'TEST_DATE', START_TIME as 'TEST_TIME'
												--, MOD_USR_NAME, MOD_DATE_TIME
												--, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID
												--, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID
												, BINARY_CHECKSUM(INSTRUMENT_ID, PROVIDER_EMPLOYEE_ID, PPE_ID, FACE_COVERAGE, CHECK_POSITIVE, TEST_TYPE, MASK_SIZE
												, CHECK_NEGATIVE, CARD_ISSUE_DATE, MED_EXAM_DATE, GLASSES_WORN, OVERALL_EVALUATION, SIZE_CHECK
												, QNFT_NORM_BREATHING1, QLFT_NORM_BREATHING1, QNFT_DEEP_BREATHING, QLFT_DEEP_BREATHING
												, QNFT_TURN_HEAD, QLFT_TURN_HEAD, QNFT_NOD_HEAD, QLFT_NOD_HEAD, QNFT_READING, QLFT_READING
												, QNFT_GRIMACE, QNFT_BENDING, QLFT_BENDING, QNFT_NORM_BREATHING2, QLFT_NORM_BREATHING2
												, QNFT_OVERALL, QLFT_OVERALL, convert(varchar(max), TEST_NOTE)
												--, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME
												, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, convert(varchar(max), REVIEW_NOTE) ) 'CHKSUM'
										from RESPFIT where employee_ID = @SourceID
									INTERSECT  
										Select  --EMPLOYEE_ID, 
												START_DATE as 'TEST_DATE', START_TIME as 'TEST_TIME'
												--, MOD_USR_NAME, MOD_DATE_TIME
												--, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID
												--, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID
												, BINARY_CHECKSUM(INSTRUMENT_ID, PROVIDER_EMPLOYEE_ID, PPE_ID, FACE_COVERAGE, CHECK_POSITIVE, TEST_TYPE, MASK_SIZE
												, CHECK_NEGATIVE, CARD_ISSUE_DATE, MED_EXAM_DATE, GLASSES_WORN, OVERALL_EVALUATION, SIZE_CHECK
												, QNFT_NORM_BREATHING1, QLFT_NORM_BREATHING1, QNFT_DEEP_BREATHING, QLFT_DEEP_BREATHING
												, QNFT_TURN_HEAD, QLFT_TURN_HEAD, QNFT_NOD_HEAD, QLFT_NOD_HEAD, QNFT_READING, QLFT_READING
												, QNFT_GRIMACE, QNFT_BENDING, QLFT_BENDING, QNFT_NORM_BREATHING2, QLFT_NORM_BREATHING2
												, QNFT_OVERALL, QLFT_OVERALL, convert(varchar(max), TEST_NOTE)
												--, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME
												, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, convert(varchar(max), REVIEW_NOTE) ) 'CHKSUM'
										from RESPFIT where employee_ID = @DestinID) T2 

			--select * from #TEST_ROWS

			declare TEST_Cursor cursor for select TEST_DATE, TEST_TIME
			 from #TEST_ROWS where duplicate = 1

			open TEST_Cursor

			fetch next from TEST_Cursor into @TEST_DATE, @TEST_TIME
			while @@Fetch_status = 0 
				begin 
								set @Duplicate = 1



		--   55   RESPFITATTCH                        2116202589   RESPFIT         3  PERSONNEL / RESPFIT / RESPFITATTCH                           RESPFITATTCH / RESPFIT / PERSONNEL                          
					-- PRINT  'CHECK RESPFITATTCH'
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
							 select 1 -- , source.*, destin.* 
								from RESPFITATTCH source
								left outer join RESPFITATTCH Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid
														and source.START_DATE = destin.START_DATE
														and source.START_TIME = destin.START_TIME
		--												and source.page_id =   destin.page_id
														and BINARY_CHECKSUM(source.FILE_SOURCE, source.DESCRIPTION)
														= BINARY_CHECKSUM(DESTIN.FILE_SOURCE, DESTIN.DESCRIPTION)
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.START_date = @TEST_DATE 
											and source.START_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) or 
												(
													BINARY_CHECKSUM(convert(varbinary(max), source.INTERNAL_ATTCH))
													<> BINARY_CHECKSUM(convert(varbinary(max), DESTIN.INTERNAL_ATTCH))
												)))
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE and test_time = @Test_time 

								set @Duplicate = 0
							end

		--   56   RESPFITITEM                         719055       RESPFIT         3  PERSONNEL / RESPFIT / RESPFITITEM                            RESPFITITEM / RESPFIT / PERSONNEL                           
					-- PRINT  'CHECK RESPFITITEM'
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								select 1 
								from RESPFITITEM source
								left outer join RESPFITITEM Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid												
														and source.START_DATE		= destin.START_DATE
														and source.START_TIME		= destin.START_TIME
														and source.ITEM_ID			=   destin.ITEM_ID
														and source.MASTER_FORM_ID	=   destin.MASTER_FORM_ID
														and source.USER_FORM_ID		=   destin.USER_FORM_ID	
														and source.EFFECTIVE_DATE	=   destin.EFFECTIVE_DATE
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.START_DATE = @TEST_DATE 
											and source.START_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) or 
												(
													BINARY_CHECKSUM(source.DATA_VALUE) <> BINARY_CHECKSUM(destin.DATA_VALUE)
												)))
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE  and test_time = @Test_time 

								set @Duplicate = 0
							end


		--   57   RESPFITNOTE                         32719169     RESPFIT         3  PERSONNEL / RESPFIT / RESPFITNOTE                            RESPFITNOTE / RESPFIT / PERSONNEL                           
						-- PRINT  'CHECK RESPFITNOTE'
							if @Duplicate = 1 and exists 
								(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								select 1 
								from RESPFITNOTE source
								left outer join RESPFITNOTE Destin on 
														source.employee_id     =   @SourceID
														and destin.employee_id =   @destinid
														and source.START_DATE  =   destin.START_DATE
														and source.START_TIME  =   destin.START_TIME
														and source.CREATE_DATE =   destin.CREATE_DATE
														and source.CREATE_TIME =   destin.CREATE_TIME
														and source.USR_NAME_ID =   destin.USR_NAME_ID
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.START_DATE = @TEST_DATE 
											and source.START_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) or 
												(
													BINARY_CHECKSUM(convert(varchar(max), source.NOTE), source.NOTE_TYPE)
													<> BINARY_CHECKSUM(convert(varchar(max), destin.NOTE), destin.NOTE_TYPE)
												)) )
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE  and test_time = @Test_time 

								set @Duplicate = 0
							end		

		--   58   RESPFITWORKFLOW                     64719283     RESPFIT         3  PERSONNEL / RESPFIT / RESPFITWORKFLOW                        RESPFITWORKFLOW / RESPFIT / PERSONNEL                       
						-- PRINT  'CHECK RESPFITWORKFLOW'
							if @Duplicate = 1 and exists 
								(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
									select 1 --, *
									from RESPFITWORKFLOW source
									left outer join RESPFITWORKFLOW Destin on 
															source.employee_id = @SourceID
															and destin.employee_id = @destinid
															and source.START_DATE  =   destin.START_DATE
															and source.START_TIME  =   destin.START_TIME
															and source.WORKFLOW_ID =   destin.WORKFLOW_ID
															and source.MASTER_FORM_ID =   destin.MASTER_FORM_ID
															and source.ORDER_NUM =   destin.ORDER_NUM
										where	source.employee_id = @SourceID
												and coalesce(destin.employee_id, @destinid) = @destinid
												and source.START_DATE = @TEST_DATE 
												and source.START_TIME = @TEST_TIME
												and ((DESTIN.employee_id is null) or 
													(  
														BINARY_CHECKSUM(
														source.GROUP_ACTION, source.USR_NAME_ID, source.CURRENT_RECORD
														, convert(varchar(max), source.NOTE), source.GROUP_ID)
														<> BINARY_CHECKSUM(
														DESTIN.GROUP_ACTION, DESTIN.USR_NAME_ID, DESTIN.CURRENT_RECORD, 
														convert(varchar(max), DESTIN.NOTE), DESTIN.GROUP_ID)	
													)) )
								begin
									update #Test_Rows 
										set duplicate = 0 where test_date = @TEST_DATE  and test_time = @Test_time 

								set @Duplicate = 0
								end


		--  R     dbo.EXM_VendorTestRef
					-- PRINT  'CHECK EXM_VendorTestRef'
		--		select EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH
		--		from EXM_VendorTestRef WHERE employee_ID = @SourceID 
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
							 select 1  --, source.*, destin.* 
								from EXM_VendorTestRef source
									join dbo.EXMCDF_Record_Type RT on source.TestRecordType_ID = RT.ID
								left outer join EXM_VendorTestRef Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid
														and source.record_date = destin.record_date
														and source.record_time = destin.record_time
														and source.TestRecordType_ID =   destin.TestRecordType_ID
														and source.Vendor_ID =   destin.Vendor_ID
														and source.RefType_ID =   destin.RefType_ID
									where	RT.Name = 'RESPFIT'
											and source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.record_date = @TEST_DATE 
											and source.record_time = @TEST_TIME
											and (
													(DESTIN.employee_id is null) 
												or 
													(
														BINARY_CHECKSUM(source.REF_STR)
														<> BINARY_CHECKSUM(DESTIN.REF_STR)
													)
												)
							)
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE and test_time = @Test_time 

								set @Duplicate = 0
							end

					fetch next from TEST_Cursor into @TEST_DATE, @TEST_TIME

				end 								 

			close TEST_Cursor
			deallocate TEST_Cursor

			------------------------------------------------------------------------------------

		if @SuppressResultSets = 'NO'
			begin
				select * from #Test_ROWS
			end 

			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			while exists (select 1 from #TEST_ROWS  
--									join RESPFIT TEST on 
--											TEST.EMPLOYEE_ID = @DestinID
--											and TR.TEST_DATE = TEST.START_DATE 
--											and coalesce(tr.ALT_TEST_TIME, tr.TEST_TIME) = TEST.START_TIME
								where duplicate = 0 and datetimeconflict = 1
									and (#TEST_ROWS.TEST_DATE + coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME)
											in (select TR2.test_Date + coalesce(TR2.ALT_TEST_TIME, TR2.TEST_TIME) from #TEST_ROWS TR2
												where Insert_ID <> #TEST_ROWS.Insert_ID	)										or #TEST_ROWS.TEST_DATE + coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME)
											in (select START_DATE + START_TIME from RESPFIT 
													where EMPLOYEE_ID = @DestinID)
										)
						)
			begin
				update #TEST_ROWS
					set ALT_TEST_TIME = dateadd(Minute, 1, coalesce(ALT_TEST_TIME, TEST_TIME))
					from #TEST_ROWS where duplicate = 0 and DateTimeConflict = 1 
--									and (#TEST_ROWS.TEST_DATE + coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME)
--											in (select TR2.test_Date + coalesce(TR2.ALT_TEST_TIME, TR2.TEST_TIME) from #TEST_ROWS TR2
--												where Insert_ID <> #TEST_ROWS.Insert_ID	)										or #TEST_ROWS.TEST_DATE + coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME)
--											in (select START_DATE + START_TIME from RESPFIT 
--													where EMPLOYEE_ID = @DestinID)
--										)

--						and test_date + coalesce(ALT_TEST_TIME, TEST_TIME) in 
--							(select START_date + START_time from RESPFIT
--								where employee_id = @Destinid and START_Date = #TEST_ROWS.TEST_DATE)
			END -- while

		if @SuppressResultSets = 'NO'
			begin
				select * from #Test_ROWS
			end 

			-- LOG 
			insert into dbo.EXM_TABLE_MERGE_LOG (EMPLOYEE_MERGE_ID, MERGE_ID, TABLE_NAME, Is_Duplicate, DateTimeConflict, Test_Date, Original_Test_Time, Modified_Test_Time)
				select @EMPLOYEE_MERGE_ID, @MERGE_ID, TABLE_NAME, DUPLICATE, DateTimeConflict, TEST_DATE, TEST_TIME, ALT_TEST_TIME
				from #Test_ROWS

		--   115  RESPFIT                             96055428     PERSONNEL       2  PERSONNEL / RESPFIT                                          RESPFIT / PERSONNEL                                         
			insert into  #MRG_RESPFIT (EMPLOYEE_ID, START_DATE, START_TIME, MOD_USR_NAME, MOD_DATE_TIME, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, INSTRUMENT_ID, PROVIDER_EMPLOYEE_ID, PPE_ID, FACE_COVERAGE, CHECK_POSITIVE, TEST_TYPE, MASK_SIZE, CHECK_NEGATIVE, CARD_ISSUE_DATE, MED_EXAM_DATE, GLASSES_WORN, OVERALL_EVALUATION, SIZE_CHECK, QNFT_NORM_BREATHING1, QLFT_NORM_BREATHING1, QNFT_DEEP_BREATHING, QLFT_DEEP_BREATHING, QNFT_TURN_HEAD, QLFT_TURN_HEAD, QNFT_NOD_HEAD, QLFT_NOD_HEAD, QNFT_READING, QLFT_READING, QNFT_GRIMACE, QNFT_BENDING, QLFT_BENDING, QNFT_NORM_BREATHING2, QLFT_NORM_BREATHING2, QNFT_OVERALL, QLFT_OVERALL, TEST_NOTE, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			select @DestinID as 'EMPLOYEE_ID', TEST.START_DATE,  coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, MOD_USR_NAME, MOD_DATE_TIME, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, INSTRUMENT_ID, PROVIDER_EMPLOYEE_ID, PPE_ID, FACE_COVERAGE, CHECK_POSITIVE, TEST_TYPE, MASK_SIZE, CHECK_NEGATIVE, CARD_ISSUE_DATE, MED_EXAM_DATE, GLASSES_WORN, OVERALL_EVALUATION, SIZE_CHECK, QNFT_NORM_BREATHING1, QLFT_NORM_BREATHING1, QNFT_DEEP_BREATHING, QLFT_DEEP_BREATHING, QNFT_TURN_HEAD, QLFT_TURN_HEAD, QNFT_NOD_HEAD, QLFT_NOD_HEAD, QNFT_READING, QLFT_READING, QNFT_GRIMACE, QNFT_BENDING, QLFT_BENDING, QNFT_NORM_BREATHING2, QLFT_NORM_BREATHING2, QNFT_OVERALL, QLFT_OVERALL, TEST_NOTE, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE
			from RESPFIT TEST
					join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
										and TEST.START_DATE = tr.test_date
										and TEST.START_TIME = tr.test_time
										and tr.duplicate = 0 	
			------------------------------------------------------------------------------------


		--   55   RESPFITATTCH                        2116202589   RESPFIT         3  PERSONNEL / RESPFIT / RESPFITATTCH                           RESPFITATTCH / RESPFIT / PERSONNEL                          
			INSERT INTO #MRG_RESPFITATTCH (EMPLOYEE_ID, START_DATE, START_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.START_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH
			from dbo.RESPFITATTCH TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.START_DATE = tr.test_date
											and TEST.START_TIME = tr.test_time
											and tr.duplicate = 0 	

		--   56   RESPFITITEM                         719055       RESPFIT         3  PERSONNEL / RESPFIT / RESPFITITEM                            RESPFITITEM / RESPFIT / PERSONNEL                           
			INSERT INTO #MRG_RESPFITITEM (EMPLOYEE_ID, START_DATE, START_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.START_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE
			from dbo.RESPFITITEM TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.START_DATE = tr.test_date
											and TEST.START_TIME = tr.test_time
											and tr.duplicate = 0 	

		--   57   RESPFITNOTE                         32719169     RESPFIT         3  PERSONNEL / RESPFIT / RESPFITNOTE                            RESPFITNOTE / RESPFIT / PERSONNEL                           
			INSERT INTO #MRG_RESPFITNOTE (EMPLOYEE_ID, START_DATE, START_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE, NOTE_TYPE)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.START_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE, NOTE_TYPE
			from dbo.RESPFITNOTE TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.START_DATE = tr.test_date
											and TEST.START_TIME = tr.test_time
											and tr.duplicate = 0 	

		--   58   RESPFITWORKFLOW                     64719283     RESPFIT         3  PERSONNEL / RESPFIT / RESPFITWORKFLOW                        RESPFITWORKFLOW / RESPFIT / PERSONNEL                       
			INSERT INTO #MRG_RESPFITWORKFLOW (EMPLOYEE_ID, START_DATE, START_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, NOTE, GROUP_ID)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.START_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, NOTE, GROUP_ID
			from dbo.RESPFITWORKFLOW TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.START_DATE = tr.test_date
											and TEST.START_TIME = tr.test_time
											and tr.duplicate = 0 	

		--  R     dbo.EXM_VendorTestRef	
			INSERT INTO #MRG_EXM_VendorTestRef (TestRecordType_ID, EMPLOYEE_ID, RECORD_DATE, RECORD_TIME, Vendor_ID, RefType_ID, REF_STR, MOD_DATE_TIME, MOD_USR_NAME)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT  TestRecordType_ID, @DestinID as 'EMPLOYEE_ID', TEST.RECORD_DATE, TEST.RECORD_TIME, Vendor_ID, RefType_ID, REF_STR, MOD_DATE_TIME, MOD_USR_NAME
			from dbo.EXM_VendorTestRef TEST
						join dbo.EXMCDF_Record_Type RT on TEST.TestRecordType_ID = RT.ID
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.RECORD_DATE = tr.test_date
											and TEST.RECORD_TIME = tr.test_time
											and tr.duplicate = 0 	
					where RT.Name = 'RESPFIT'

			-- LOG 
			update dbo.EXM_TABLE_MERGE_LOG
				set Inserted = 1 
				where 
-- fixed 20121218 the error here would have caused other merge log records to be updated.  
				EMPLOYEE_MERGE_ID = @EMPLOYEE_MERGE_ID and	-- added 20121218 
				MERGE_ID = @MERGE_ID and					-- added 20121218
				TABLE_NAME = 'RESPFIT' and 
				IS_Duplicate = 0 and 
				Test_Date + coalesce(Modified_Test_Time, Original_Test_Time) in 
				(select START_Date + START_time from #MRG_RESPFIT where employee_id = @DestinID)

		print '  End RESPFIT: ' + convert(varchar(24), getdate(), 121)

		---------------------------------------------------------------------------------------------------
		------------------------------ SPIROMETRY ---------------------------------------------------------
		---------------------------------------------------------------------------------------------------
		print '  Begin SPIROMETRY: ' + convert(varchar(24), getdate(), 121)

		--   116  SPIROMETRY                          2001494259   PERSONNEL       2  PERSONNEL / SPIROMETRY                                       SPIROMETRY / PERSONNEL                                      
			truncate table #TEST_ROWS 
				
				
							INSERT #TEST_ROWS(TABLE_NAME, DateTimeConflict, DUPLICATE,EMPLOYEE_ID, TEST_DATE, TEST_TIME, Has_BATCHID) 
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								Select 'SPIROMETRY'
										, case when exists (select 1 from SPIROMETRY Dest where Dest.EMPLOYEE_ID = @DestinID and 
												Dest.TEST_DATE + Dest.TEST_TIME = T1.TEST_DATE + T1.TEST_TIME) then 1 else 0 end 'DateTimeConflict'
										, 0 as 'DUPLICATE', @SourceID as 'EMPLOYEE_ID', TEST_DATE, TEST_TIME, '1' as Has_BATCHID
									from 
									(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
										Select  -- EMPLOYEE_ID, 
												TEST_DATE, TEST_TIME
												--, MOD_USR_NAME, MOD_DATE_TIME
												, BINARY_CHECKSUM(WEIGHT, WEIGHT_UNIT_ID, SMOKER, HEIGHT, HEIGHT_UNIT_ID, PREDICT_METHOD
												--, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID
												--, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID
												, PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, INSTRUMENT_ID, CLINIC_ID
												, PHYSICIAN_EMPLOYEE_ID, REVIEWED_DATE, convert(varchar(max), NOTE)
												--, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME
												, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, convert(varchar(max), REVIEW_NOTE), N0 ) 'CHKSUM'
										from SPIROMETRY where employee_ID = @SourceID
									except 
										Select  -- EMPLOYEE_ID, 
												TEST_DATE, TEST_TIME
												--, MOD_USR_NAME, MOD_DATE_TIME
												, BINARY_CHECKSUM(WEIGHT, WEIGHT_UNIT_ID, SMOKER, HEIGHT, HEIGHT_UNIT_ID, PREDICT_METHOD
												--, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID
												--, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID
												, PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, INSTRUMENT_ID, CLINIC_ID
												, PHYSICIAN_EMPLOYEE_ID, REVIEWED_DATE, convert(varchar(max), NOTE)
												--, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME
												, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, convert(varchar(max), REVIEW_NOTE), N0 ) 'CHKSUM'
										from SPIROMETRY where employee_ID = @DestinID) T1
									UNION 
								Select 'SPIROMETRY'
										, case when exists (select 1 from SPIROMETRY Dest where Dest.EMPLOYEE_ID = @DestinID and 
												Dest.TEST_DATE + Dest.TEST_TIME = T2.TEST_DATE + T2.TEST_TIME) then 1 else 0 end 'DateTimeConflict'
										, 1 as 'DUPLICATE', @SourceID as 'EMPLOYEE_ID', TEST_DATE, TEST_TIME, '1' as Has_BATCHID
									from 
									(	Select  -- EMPLOYEE_ID, 
												TEST_DATE, TEST_TIME
												--, MOD_USR_NAME, MOD_DATE_TIME
												, BINARY_CHECKSUM(WEIGHT, WEIGHT_UNIT_ID, SMOKER, HEIGHT, HEIGHT_UNIT_ID, PREDICT_METHOD
												--, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID
												--, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID
												, PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, INSTRUMENT_ID, CLINIC_ID
												, PHYSICIAN_EMPLOYEE_ID, REVIEWED_DATE, convert(varchar(max), NOTE)
												--, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME
												, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, convert(varchar(max), REVIEW_NOTE), N0 ) 'CHKSUM'
										from SPIROMETRY where employee_ID = @SourceID
									INTERSECT  
										Select  -- EMPLOYEE_ID, 
												TEST_DATE, TEST_TIME
												--, MOD_USR_NAME, MOD_DATE_TIME
												, BINARY_CHECKSUM(WEIGHT, WEIGHT_UNIT_ID, SMOKER, HEIGHT, HEIGHT_UNIT_ID, PREDICT_METHOD
												--, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID
												--, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID
												, PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, INSTRUMENT_ID, CLINIC_ID
												, PHYSICIAN_EMPLOYEE_ID, REVIEWED_DATE, convert(varchar(max), NOTE)
												--, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME
												, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, convert(varchar(max), REVIEW_NOTE), N0 ) 'CHKSUM'
										from SPIROMETRY where employee_ID = @DestinID) T2 

			--select * from #TEST_ROWS

			declare TEST_Cursor cursor for select TEST_DATE, TEST_TIME
			 from #TEST_ROWS where duplicate = 1

			open TEST_Cursor

			fetch next from TEST_Cursor into @TEST_DATE, @TEST_TIME
			while @@Fetch_status = 0 
				begin 
								set @Duplicate = 1

			--  A     dbo.EXM_ResultAbnormalStatus		
						-- PRINT  'CHECK EXM_ResultAbnormalStatus'
							if @Duplicate = 1 and exists 
								(
		-- select distinct table_ref from kennedy.datapipe_prod.dbo.EXM_ResultAbnormalStatus order by table_ref
		-- select distinct table_ref from TRUMAN.datapipe_test.dbo.EXM_ResultAbnormalStatus order by table_ref
		-- select distinct table_ref from TRUMAN.datapipe_dev.dbo.EXM_ResultAbnormalStatus order by table_ref
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
							 select 1 --, source.*, destin.* 
								from EXM_ResultAbnormalStatus source
								left outer join EXM_ResultAbnormalStatus Destin on 
														source.test_date = destin.test_date
														and source.test_time = destin.test_time
														and source.Table_Ref = Destin.Table_Ref
														and source.Column_Ref = Destin.Column_Ref
														and source.Other_Key3 = Destin.Other_Key3
														and source.Other_Key4 = Destin.Other_Key4
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and source.Table_Ref = 'SPIROMETRY'
											and ((DESTIN.employee_id is null) or 
												( 
													BINARY_CHECKSUM(source.StatusDescription, source.created, source.created_by)
													<> BINARY_CHECKSUM(DESTIN.StatusDescription, DESTIN.created, DESTIN.created_by)
												 )))
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE and test_time = @Test_time 

								set @Duplicate = 0
							end



			--  E     dbo.EXM_OptionsXref	
			-- select distinct table_ref from dbo.EXM_OptionsXref order by table_ref
			--	BLOODRESULT CVISIT ECG SPIROMETRY URINERESULT VISION XRAY
						-- PRINT  'CHECK EXM_OptionsXref'
							if @Duplicate = 1 and exists 
								(
		-- select distinct table_ref from kennedy.datapipe_prod.dbo.EXM_OptionsXref order by table_ref
		-- select distinct table_ref from TRUMAN.datapipe_test.dbo.EXM_OptionsXref order by table_ref
		-- select distinct table_ref from TRUMAN.datapipe_dev.dbo.EXM_OptionsXref order by table_ref
		-- BLOODRESULT, CVISIT, ECG, HEARING, ILOX, RESPFIT, SPIROMETRY, URINERESULT, VISION, XRAY
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
							 select 1 --, source.*, destin.* 
								from EXM_OptionsXref source
								left outer join EXM_OptionsXref Destin on 
														source.test_date = destin.test_date
														and source.test_time = destin.test_time
														and source.Table_Ref = Destin.Table_Ref
														and source.OPTION_TYPE = Destin.OPTION_TYPE
														and source.OPTION_ID = Destin.OPTION_ID
														and coalesce(source.Other_Key2, '') = coalesce(Destin.Other_Key2, '')
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and source.Table_Ref = 'SPIROMETRY'
											and ((DESTIN.employee_id is null) or 
												(  
													BINARY_CHECKSUM(source.created, source.created_by, source.notes, 
													source.date_start, source.date_stop, source.owner) <> 
													BINARY_CHECKSUM(destin.created, destin.created_by, destin.notes, 
													destin.date_start, destin.date_stop, destin.owner)
												)) )
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE and test_time = @Test_time 

								set @Duplicate = 0
							end



		--   59   SPIROATTCH                          1104722988   SPIROMETRY      3  PERSONNEL / SPIROMETRY / SPIROATTCH                          SPIROATTCH / SPIROMETRY / PERSONNEL                         
					-- PRINT  'CHECK SPIROATTCH'
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
							 select 1 -- , source.*, destin.* 
								from SPIROATTCH source
								left outer join SPIROATTCH Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid
														and source.TEST_DATE = destin.TEST_DATE
														and source.TEST_TIME = destin.TEST_TIME
		--												and source.page_id =   destin.page_id
														and BINARY_CHECKSUM(source.FILE_SOURCE, source.DESCRIPTION)
														= BINARY_CHECKSUM(DESTIN.FILE_SOURCE, DESTIN.DESCRIPTION)
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) or 
												(
													BINARY_CHECKSUM(convert(varbinary(max), source.INTERNAL_ATTCH))
													<> BINARY_CHECKSUM(convert(varbinary(max), DESTIN.INTERNAL_ATTCH))
												)))
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE and test_time = @Test_time 

								set @Duplicate = 0
							end

		--   60   SPIRODIAGNOSIS                      1136723102   SPIROMETRY      3  PERSONNEL / SPIROMETRY / SPIRODIAGNOSIS                      SPIRODIAGNOSIS / SPIROMETRY / PERSONNEL                     
					-- PRINT  'CHECK SPIRODIAGNOSIS'
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								select 1 
								from SPIRODIAGNOSIS source
								left outer join SPIRODIAGNOSIS Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid												
														and source.TEST_DATE		= destin.TEST_DATE
														and source.TEST_TIME		= destin.TEST_TIME
														and source.DIAGNOSIS_ID			=   destin.DIAGNOSIS_ID
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) 
												) )
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE  and test_time = @Test_time 

								set @Duplicate = 0
							end

		--   61   SPIROEFFORT                         1969494145   SPIROMETRY      3  PERSONNEL / SPIROMETRY / SPIROEFFORT                         SPIROEFFORT / SPIROMETRY / PERSONNEL                        
					-- PRINT  'CHECK SPIROEFFORT'
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								select 1 
								from SPIROEFFORT source
								left outer join SPIROEFFORT Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid												
														and source.TEST_DATE		= destin.TEST_DATE
														and source.TEST_TIME		= destin.TEST_TIME
														and source.EFFORT_NUM		= destin.EFFORT_NUM
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) or 
												(
													BINARY_CHECKSUM(source.EFFORT_NOTE, source.FVC, source.FEF_75_85
													, source.FEV_P5, source.FEF_25, source.FIF_25
													, source.FEV_1, source.FEF_50, source.FIF_50
													, source.FEV_2, source.FEF_75, source.FIF_75
													, source.FEV_3, source.FET, source.FIVC, source.MMEF
													, source.MVV, source.PIFR, source.MVR, source.PEFR
													, source.MVT, source.FEF_25_75, source.FIF_25_75, source.SVC) 
													<> 
													BINARY_CHECKSUM(destin.EFFORT_NOTE, DESTIN.FVC, DESTIN.FEF_75_85
													, DESTIN.FEV_P5, DESTIN.FEF_25, DESTIN.FIF_25
													, DESTIN.FEV_1, DESTIN.FEF_50, DESTIN.FIF_50
													, DESTIN.FEV_2, DESTIN.FEF_75, DESTIN.FIF_75
													, DESTIN.FEV_3, DESTIN.FET, DESTIN.FIVC, DESTIN.MMEF
													, DESTIN.MVV, DESTIN.PIFR, DESTIN.MVR, DESTIN.PEFR
													, DESTIN.MVT, DESTIN.FEF_25_75, DESTIN.FIF_25_75, DESTIN.SVC)
												)))
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE  and test_time = @Test_time 

								set @Duplicate = 0
							end

		--   62   SPIROITEM                           1168723216   SPIROMETRY      3  PERSONNEL / SPIROMETRY / SPIROITEM                           SPIROITEM / SPIROMETRY / PERSONNEL                          
					-- PRINT  'CHECK SPIROITEM'
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								select 1 
								from SPIROITEM source
								left outer join SPIROITEM Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid												
														and source.TEST_DATE		= destin.TEST_DATE
														and source.TEST_TIME		= destin.TEST_TIME
														and source.ITEM_ID			=   destin.ITEM_ID
														and source.MASTER_FORM_ID	=   destin.MASTER_FORM_ID
														and source.USER_FORM_ID		=   destin.USER_FORM_ID	
														and source.EFFECTIVE_DATE	=   destin.EFFECTIVE_DATE
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) or 
												(
													BINARY_CHECKSUM(source.DATA_VALUE) <> BINARY_CHECKSUM(destin.DATA_VALUE)
												)))
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE  and test_time = @Test_time 

								set @Duplicate = 0
							end


		--   63   SPIRONOTE                           1568724641   SPIROMETRY      3  PERSONNEL / SPIROMETRY / SPIRONOTE                           SPIRONOTE / SPIROMETRY / PERSONNEL                          
						-- PRINT  'CHECK SPIRONOTE'
							if @Duplicate = 1 and exists 
								(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								select 1 
								from SPIRONOTE source
								left outer join SPIRONOTE Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid
														and source.TEST_DATE = destin.TEST_DATE
														and source.TEST_TIME = destin.TEST_TIME
														and source.CREATE_DATE =   destin.CREATE_DATE
														and source.CREATE_TIME =   destin.CREATE_TIME
														and source.USR_NAME_ID =   destin.USR_NAME_ID
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) or 
												(
													BINARY_CHECKSUM(convert(varchar(max), source.NOTE), source.NOTE_TYPE)
													<> BINARY_CHECKSUM(convert(varchar(max), destin.NOTE), destin.NOTE_TYPE)
												)) )
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE  and test_time = @Test_time 

								set @Duplicate = 0
							end		

		--   64   SPIROWORKFLOW                       1600724755   SPIROMETRY      3  PERSONNEL / SPIROMETRY / SPIROWORKFLOW                       SPIROWORKFLOW / SPIROMETRY / PERSONNEL                      
						-- PRINT  'CHECK SPIROWORKFLOW'
							if @Duplicate = 1 and exists 
								(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
									select 1 --, *
									from SPIROWORKFLOW source
									left outer join SPIROWORKFLOW Destin on 
															source.employee_id = @SourceID
															and destin.employee_id = @destinid
															and source.TEST_DATE = destin.TEST_DATE
															and source.TEST_TIME = destin.TEST_TIME
															and source.WORKFLOW_ID =   destin.WORKFLOW_ID
															and source.MASTER_FORM_ID =   destin.MASTER_FORM_ID
															and source.ORDER_NUM =   destin.ORDER_NUM
										where	source.employee_id = @SourceID
												and coalesce(destin.employee_id, @destinid) = @destinid
												and source.test_date = @TEST_DATE 
												and source.TEST_TIME = @TEST_TIME
												and ((DESTIN.employee_id is null) or 
													(  
														BINARY_CHECKSUM(
														source.GROUP_ACTION, source.USR_NAME_ID, source.CURRENT_RECORD
														, convert(varchar(max), source.NOTE), source.GROUP_ID)
														<> BINARY_CHECKSUM(
														DESTIN.GROUP_ACTION, DESTIN.USR_NAME_ID, DESTIN.CURRENT_RECORD, 
														convert(varchar(max), DESTIN.NOTE), DESTIN.GROUP_ID)	
													)) )
								begin
									update #Test_Rows 
										set duplicate = 0 where test_date = @TEST_DATE  and test_time = @Test_time 

								set @Duplicate = 0
								end


		--  R     dbo.EXM_VendorTestRef
					-- PRINT  'CHECK EXM_VendorTestRef'
		--		select EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH
		--		from EXM_VendorTestRef WHERE employee_ID = @SourceID 
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
							 select 1  --, source.*, destin.* 
								from EXM_VendorTestRef source
									join dbo.EXMCDF_Record_Type RT on source.TestRecordType_ID = RT.ID
								left outer join EXM_VendorTestRef Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid
														and source.record_date = destin.record_date
														and source.record_time = destin.record_time
														and source.TestRecordType_ID =   destin.TestRecordType_ID
														and source.Vendor_ID =   destin.Vendor_ID
														and source.RefType_ID =   destin.RefType_ID
									where	RT.Name = 'SPIROMETRY'
											and source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.record_date = @TEST_DATE 
											and source.record_time = @TEST_TIME
											and (
													(DESTIN.employee_id is null) 
												or 
													(
														BINARY_CHECKSUM(source.REF_STR)
														<> BINARY_CHECKSUM(DESTIN.REF_STR)
													)
												)
							)
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE and test_time = @Test_time 

								set @Duplicate = 0
							end

					fetch next from TEST_Cursor into @TEST_DATE, @TEST_TIME

				end 								 

			close TEST_Cursor
			deallocate TEST_Cursor

			------------------------------------------------------------------------------------

		if @SuppressResultSets = 'NO'
			begin
				select * from #Test_ROWS
			end 

			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			while exists (select 1 from #TEST_ROWS  
--									join SPIROMETRY TEST on 
--											TEST.EMPLOYEE_ID = @DestinID
--											and TR.TEST_DATE = TEST.TEST_DATE 
--											and coalesce(tr.ALT_TEST_TIME, tr.TEST_TIME) = TEST.TEST_TIME
								where duplicate = 0 and datetimeconflict = 1
									and (#TEST_ROWS.TEST_DATE + coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME)
											in (select TR2.test_Date + coalesce(TR2.ALT_TEST_TIME, TR2.TEST_TIME) from #TEST_ROWS TR2
												where Insert_ID <> #TEST_ROWS.Insert_ID	)										or #TEST_ROWS.TEST_DATE + coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME)
											in (select test_Date + test_time from SPIROMETRY 
													where EMPLOYEE_ID = @DestinID)
										)
)
			begin
				update #TEST_ROWS
					set ALT_TEST_TIME = dateadd(Minute, 1, coalesce(ALT_TEST_TIME, TEST_TIME))
					from #TEST_ROWS where duplicate = 0 and DateTimeConflict = 1 
--									and (#TEST_ROWS.TEST_DATE + coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME)
--											in (select TR2.test_Date + coalesce(TR2.ALT_TEST_TIME, TR2.TEST_TIME) from #TEST_ROWS TR2
--												where Insert_ID <> #TEST_ROWS.Insert_ID	)										or #TEST_ROWS.TEST_DATE + coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME)
--											in (select test_Date + test_time from SPIROMETRY 
--													where EMPLOYEE_ID = @DestinID)
--										)

--						and test_date + coalesce(ALT_TEST_TIME, TEST_TIME) in 
--							(select test_date + test_time from SPIROMETRY
--								where employee_id = @Destinid and test_Date = #TEST_ROWS.TEST_DATE)
			END -- while

		if @SuppressResultSets = 'NO'
			begin
				select * from #Test_ROWS
			end 

			-- LOG 
			insert into dbo.EXM_TABLE_MERGE_LOG (EMPLOYEE_MERGE_ID, MERGE_ID, TABLE_NAME, Is_Duplicate, DateTimeConflict, Test_Date, Original_Test_Time, Modified_Test_Time)
				select @EMPLOYEE_MERGE_ID, @MERGE_ID, TABLE_NAME, DUPLICATE, DateTimeConflict, TEST_DATE, TEST_TIME, ALT_TEST_TIME
				from #Test_ROWS

		--   116  SPIROMETRY                          2001494259   PERSONNEL       2  PERSONNEL / SPIROMETRY                                       SPIROMETRY / PERSONNEL                                      

			insert into  #MRG_SPIROMETRY (EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, WEIGHT, WEIGHT_UNIT_ID, SMOKER, HEIGHT, HEIGHT_UNIT_ID, PREDICT_METHOD, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, INSTRUMENT_ID, CLINIC_ID, PHYSICIAN_EMPLOYEE_ID, REVIEWED_DATE, NOTE, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE, N0)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			select @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE,  coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, MOD_USR_NAME, MOD_DATE_TIME, WEIGHT, WEIGHT_UNIT_ID, SMOKER, HEIGHT, HEIGHT_UNIT_ID, PREDICT_METHOD, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, INSTRUMENT_ID, CLINIC_ID, PHYSICIAN_EMPLOYEE_ID, REVIEWED_DATE, NOTE, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE, N0
			from SPIROMETRY TEST
					join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
										and TEST.TEST_DATE = tr.test_date
										and TEST.TEST_TIME = tr.test_time
										and tr.duplicate = 0 	
			------------------------------------------------------------------------------------

		--   59   SPIROATTCH                          1104722988   SPIROMETRY      3  PERSONNEL / SPIROMETRY / SPIROATTCH                          SPIROATTCH / SPIROMETRY / PERSONNEL                         
			INSERT INTO #MRG_SPIROATTCH (EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH
			from dbo.SPIROATTCH TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.TEST_DATE = tr.test_date
											and TEST.TEST_TIME = tr.test_time
											and tr.duplicate = 0 	

		--   60   SPIRODIAGNOSIS                      1136723102   SPIROMETRY      3  PERSONNEL / SPIROMETRY / SPIRODIAGNOSIS                      SPIRODIAGNOSIS / SPIROMETRY / PERSONNEL                     
			INSERT INTO #MRG_SPIRODIAGNOSIS (EMPLOYEE_ID, TEST_DATE, TEST_TIME, DIAGNOSIS_ID, MOD_USR_NAME, MOD_DATE_TIME)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, DIAGNOSIS_ID, MOD_USR_NAME, MOD_DATE_TIME
			from dbo.SPIRODIAGNOSIS TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.TEST_DATE = tr.test_date
											and TEST.TEST_TIME = tr.test_time
											and tr.duplicate = 0 	

		--   61   SPIROEFFORT                         1969494145   SPIROMETRY      3  PERSONNEL / SPIROMETRY / SPIROEFFORT                         SPIROEFFORT / SPIROMETRY / PERSONNEL                        
			INSERT INTO #MRG_SPIROEFFORT (EMPLOYEE_ID, TEST_DATE, TEST_TIME, EFFORT_NUM, MOD_USR_NAME, MOD_DATE_TIME, EFFORT_NOTE, FVC, FEF_75_85, FEV_P5, FEF_25, FIF_25, FEV_1, FEF_50, FIF_50, FEV_2, FEF_75, FIF_75, FEV_3, FET, FIVC, MMEF, MVV, PIFR, MVR, PEFR, MVT, FEF_25_75, FIF_25_75, SVC)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, EFFORT_NUM, MOD_USR_NAME, MOD_DATE_TIME, EFFORT_NOTE, FVC, FEF_75_85, FEV_P5, FEF_25, FIF_25, FEV_1, FEF_50, FIF_50, FEV_2, FEF_75, FIF_75, FEV_3, FET, FIVC, MMEF, MVV, PIFR, MVR, PEFR, MVT, FEF_25_75, FIF_25_75, SVC
			from dbo.SPIROEFFORT TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.TEST_DATE = tr.test_date
											and TEST.TEST_TIME = tr.test_time
											and tr.duplicate = 0 	

		--   62   SPIROITEM                           1168723216   SPIROMETRY      3  PERSONNEL / SPIROMETRY / SPIROITEM                           SPIROITEM / SPIROMETRY / PERSONNEL                          
			INSERT INTO #MRG_SPIROITEM (EMPLOYEE_ID, TEST_DATE, TEST_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE
			from dbo.SPIROITEM TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.TEST_DATE = tr.test_date
											and TEST.TEST_TIME = tr.test_time
											and tr.duplicate = 0 	

		--   63   SPIRONOTE                           1568724641   SPIROMETRY      3  PERSONNEL / SPIROMETRY / SPIRONOTE                           SPIRONOTE / SPIROMETRY / PERSONNEL                          
			INSERT INTO #MRG_SPIRONOTE (EMPLOYEE_ID, TEST_DATE, TEST_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE, NOTE_TYPE)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE, NOTE_TYPE
			from dbo.SPIRONOTE TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.TEST_DATE = tr.test_date
											and TEST.TEST_TIME = tr.test_time
											and tr.duplicate = 0 	

		--   64   SPIROWORKFLOW                       1600724755   SPIROMETRY      3  PERSONNEL / SPIROMETRY / SPIROWORKFLOW                       SPIROWORKFLOW / SPIROMETRY / PERSONNEL                      
			INSERT INTO #MRG_SPIROWORKFLOW (EMPLOYEE_ID, TEST_DATE, TEST_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, NOTE, GROUP_ID)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, NOTE, GROUP_ID
			from dbo.SPIROWORKFLOW TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.TEST_DATE = tr.test_date
											and TEST.TEST_TIME = tr.test_time
											and tr.duplicate = 0 	

			--  A     dbo.EXM_ResultAbnormalStatus		3  PERSONNEL / BLOODSAMPLE / EXM_ResultAbnormalStatus                         EXM_ResultAbnormalStatus / BLOODSAMPLE / PERSONNEL                        
			INSERT INTO #MRG_EXM_ResultAbnormalStatus (Table_Ref, Employee_ID, Test_Date, Test_Time, Column_Ref, Other_Key3, Other_Key4, StatusDescription, created, created_by, MOD_DATE_TIME, MOD_USR_NAME)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT Table_Ref, @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, Column_Ref, Other_Key3, Other_Key4, StatusDescription, created, created_by, MOD_DATE_TIME, MOD_USR_NAME
			from dbo.EXM_ResultAbnormalStatus TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.test_date = tr.test_date
											and TEST.test_time = tr.test_time
											and tr.duplicate = 0 	
						where test.Table_REF = 'SPIROMETRY'

			--  E     dbo.EXM_OptionsXref	
			INSERT INTO #MRG_EXM_OptionsXref (EMPLOYEE_ID, TEST_DATE, TEST_TIME, option_type, option_id, table_ref, BATCH_ID, other_key2, created, created_by, MOD_DATE_TIME, MOD_USR_NAME, notes, date_start, date_stop, owner)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, option_type, option_id, table_ref, BATCH_ID, other_key2, created, created_by, MOD_DATE_TIME, MOD_USR_NAME, notes, date_start, date_stop, owner
			from dbo.EXM_OptionsXref TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.test_date = tr.test_date
											and TEST.test_time = tr.test_time
											and tr.duplicate = 0 	
						where	TEST.EMPLOYEE_ID = @SourceID
								and test.Table_REF = 'SPIROMETRY'                 

		--  R     dbo.EXM_VendorTestRef	
			INSERT INTO #MRG_EXM_VendorTestRef (TestRecordType_ID, EMPLOYEE_ID, RECORD_DATE, RECORD_TIME, Vendor_ID, RefType_ID, REF_STR, MOD_DATE_TIME, MOD_USR_NAME)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT  TestRecordType_ID, @DestinID as 'EMPLOYEE_ID', TEST.RECORD_DATE, TEST.RECORD_TIME, Vendor_ID, RefType_ID, REF_STR, MOD_DATE_TIME, MOD_USR_NAME
			from dbo.EXM_VendorTestRef TEST
						join dbo.EXMCDF_Record_Type RT on TEST.TestRecordType_ID = RT.ID
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.RECORD_DATE = tr.test_date
											and TEST.RECORD_TIME = tr.test_time
											and tr.duplicate = 0 	
					where RT.Name = 'SPIROMETRY'
	
			-- LOG 
			update dbo.EXM_TABLE_MERGE_LOG
				set Inserted = 1 
				where 
-- fixed 20121218 the error here would have caused other merge log records to be updated.  
				EMPLOYEE_MERGE_ID = @EMPLOYEE_MERGE_ID and	-- added 20121218 
				MERGE_ID = @MERGE_ID and					-- added 20121218
				TABLE_NAME = 'SPIROMETRY' and 
				IS_Duplicate = 0 and 
				Test_Date + coalesce(Modified_Test_Time, Original_Test_Time) in 
				(select Test_Date + test_time from #MRG_SPIROMETRY where employee_id = @DestinID)

		print '  End SPIROMETRY: ' + convert(varchar(24), getdate(), 121)

		---------------------------------------------------------------------------------------------------
		------------------------------ SPUTUMSAMPLE -------------------------------------------------------
		---------------------------------------------------------------------------------------------------
--			truncate table #TEST_ROWS 

		--   117  SPUTUMSAMPLE                        1232059475   PERSONNEL       2  PERSONNEL / SPUTUMSAMPLE                                     SPUTUMSAMPLE / PERSONNEL                                    
		--   65   SPUTUMATTCH                         1136059133   SPUTUMSAMPLE    3  PERSONNEL / SPUTUMSAMPLE / SPUTUMATTCH                       SPUTUMATTCH / SPUTUMSAMPLE / PERSONNEL                      
		--   66   SPUTUMITEM                          1168059247   SPUTUMSAMPLE    3  PERSONNEL / SPUTUMSAMPLE / SPUTUMITEM                        SPUTUMITEM / SPUTUMSAMPLE / PERSONNEL                       
		--   67   SPUTUMNOTE                          1200059361   SPUTUMSAMPLE    3  PERSONNEL / SPUTUMSAMPLE / SPUTUMNOTE                        SPUTUMNOTE / SPUTUMSAMPLE / PERSONNEL                       
		--   68   SPUTUMWORKFLOW                      1632060900   SPUTUMSAMPLE    3  PERSONNEL / SPUTUMSAMPLE / SPUTUMWORKFLOW                    SPUTUMWORKFLOW / SPUTUMSAMPLE / PERSONNEL                   

		---------------------------------------------------------------------------------------------------
		------------------------------ URINESAMPLE --------------------------------------------------------
		---------------------------------------------------------------------------------------------------
		print '  Begin URINESAMPLE: ' + convert(varchar(24), getdate(), 121)

		--   118  URINESAMPLE                         1680061071   PERSONNEL       2  PERSONNEL / URINESAMPLE                                      URINESAMPLE / PERSONNEL                                     
			truncate table #TEST_ROWS 
				
				
							INSERT #TEST_ROWS(TABLE_NAME, DateTimeConflict, DUPLICATE,EMPLOYEE_ID, TEST_DATE, TEST_TIME, Has_BATCHID) 
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								Select 'URINESAMPLE'
										, case when exists (select 1 from URINESAMPLE Dest where Dest.EMPLOYEE_ID = @DestinID and 
												Dest.TEST_DATE + Dest.TEST_TIME = T1.TEST_DATE + T1.TEST_TIME) then 1 else 0 end 'DateTimeConflict'
										, 0 as 'DUPLICATE', @SourceID as 'EMPLOYEE_ID', TEST_DATE, TEST_TIME, '1' as Has_BATCHID
									from 
									(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
										Select  --EMPLOYEE_ID, 
												TEST_DATE, TEST_TIME
												--, MOD_USR_NAME, MOD_DATE_TIME
												, BINARY_CHECKSUM(PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE
												, INSTRUMENT_ID, LAB_ID, ESTAB_NUM, ESTAB_ID
												--, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID
												--, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID
												--, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME
												, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, convert(varchar(max), REVIEW_NOTE)) 'CHKSUM'
										from URINESAMPLE where employee_ID = @SourceID
									except 
										Select  --EMPLOYEE_ID, 
												TEST_DATE, TEST_TIME
												--, MOD_USR_NAME, MOD_DATE_TIME
												, BINARY_CHECKSUM(PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE
												, INSTRUMENT_ID, LAB_ID, ESTAB_NUM, ESTAB_ID
												--, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID
												--, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID
												--, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME
												, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, convert(varchar(max), REVIEW_NOTE)) 'CHKSUM'
										from URINESAMPLE where employee_ID = @DestinID) T1
									UNION 
								Select 'URINESAMPLE'
										, case when exists (select 1 from URINESAMPLE Dest where Dest.EMPLOYEE_ID = @DestinID and 
												Dest.TEST_DATE + Dest.TEST_TIME = T2.TEST_DATE + T2.TEST_TIME) then 1 else 0 end 'DateTimeConflict'
										, 1 as 'DUPLICATE', @SourceID as 'EMPLOYEE_ID', TEST_DATE, TEST_TIME, '1' as Has_BATCHID
									from 
									(	Select  --EMPLOYEE_ID, 
												TEST_DATE, TEST_TIME
												--, MOD_USR_NAME, MOD_DATE_TIME
												, BINARY_CHECKSUM(PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE
												, INSTRUMENT_ID, LAB_ID, ESTAB_NUM, ESTAB_ID
												--, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID
												--, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID
												--, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME
												, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, convert(varchar(max), REVIEW_NOTE)) 'CHKSUM'
										from URINESAMPLE where employee_ID = @SourceID
									INTERSECT  
										Select  --EMPLOYEE_ID, 
												TEST_DATE, TEST_TIME
												--, MOD_USR_NAME, MOD_DATE_TIME
												, BINARY_CHECKSUM(PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE
												, INSTRUMENT_ID, LAB_ID, ESTAB_NUM, ESTAB_ID
												--, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID
												--, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID
												--, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME
												, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, convert(varchar(max), REVIEW_NOTE)) 'CHKSUM'
										from URINESAMPLE where employee_ID = @DestinID) T2 

			--select * from #TEST_ROWS

			declare TEST_Cursor cursor for select TEST_DATE, TEST_TIME
			 from #TEST_ROWS where duplicate = 1

			open TEST_Cursor

			fetch next from TEST_Cursor into @TEST_DATE, @TEST_TIME
			while @@Fetch_status = 0 
				begin 
								set @Duplicate = 1

			--  A     dbo.EXM_ResultAbnormalStatus		
						-- PRINT  'CHECK EXM_ResultAbnormalStatus'
							if @Duplicate = 1 and exists 
								(
		-- select distinct table_ref from kennedy.datapipe_prod.dbo.EXM_ResultAbnormalStatus order by table_ref
		-- select distinct table_ref from TRUMAN.datapipe_test.dbo.EXM_ResultAbnormalStatus order by table_ref
		-- select distinct table_ref from TRUMAN.datapipe_dev.dbo.EXM_ResultAbnormalStatus order by table_ref
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
							 select 1 --, source.*, destin.* 
								from EXM_ResultAbnormalStatus source
								left outer join EXM_ResultAbnormalStatus Destin on 
														source.test_date = destin.test_date
														and source.test_time = destin.test_time
														and source.Table_Ref = Destin.Table_Ref
														and source.Column_Ref = Destin.Column_Ref
														and source.Other_Key3 = Destin.Other_Key3
														and source.Other_Key4 = Destin.Other_Key4
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and source.Table_Ref = 'URINERESULT'
											and ((DESTIN.employee_id is null) or 
												( 
													BINARY_CHECKSUM(source.StatusDescription, source.created, source.created_by)
													<> BINARY_CHECKSUM(DESTIN.StatusDescription, DESTIN.created, DESTIN.created_by)
												 )))
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE and test_time = @Test_time 

								set @Duplicate = 0
							end



			--  E     dbo.EXM_OptionsXref	
			-- select distinct table_ref from dbo.EXM_OptionsXref order by table_ref
			--	BLOODRESULT CVISIT ECG SPIROMETRY URINERESULT VISION XRAY
						-- PRINT  'CHECK EXM_OptionsXref'
							if @Duplicate = 1 and exists 
								(
		-- select distinct table_ref from kennedy.datapipe_prod.dbo.EXM_OptionsXref order by table_ref
		-- select distinct table_ref from TRUMAN.datapipe_test.dbo.EXM_OptionsXref order by table_ref
		-- select distinct table_ref from TRUMAN.datapipe_dev.dbo.EXM_OptionsXref order by table_ref
		-- BLOODRESULT, CVISIT, ECG, HEARING, ILOX, RESPFIT, SPIROMETRY, URINERESULT, VISION, XRAY
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
							 select 1 --, source.*, destin.* 
								from EXM_OptionsXref source
								left outer join EXM_OptionsXref Destin on 
														source.test_date = destin.test_date
														and source.test_time = destin.test_time
														and source.Table_Ref = Destin.Table_Ref
														and source.OPTION_TYPE = Destin.OPTION_TYPE
														and source.OPTION_ID = Destin.OPTION_ID
														and coalesce(source.Other_Key2, '') = coalesce(Destin.Other_Key2, '')
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and source.Table_Ref = 'URINERESULT'
											and ((DESTIN.employee_id is null) or 
												(  
													BINARY_CHECKSUM(source.created, source.created_by, source.notes, 
													source.date_start, source.date_stop, source.owner) <> 
													BINARY_CHECKSUM(destin.created, destin.created_by, destin.notes, 
													destin.date_start, destin.date_stop, destin.owner)
												)) )
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE and test_time = @Test_time 

								set @Duplicate = 0
							end

		--   69   URINEATTCH                          2112726579   URINESAMPLE     3  PERSONNEL / URINESAMPLE / URINEATTCH                         URINEATTCH / URINESAMPLE / PERSONNEL                        
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
							 select 1 -- , source.*, destin.* 
								from URINEATTCH source
								left outer join URINEATTCH Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid
														and source.TEST_DATE = destin.TEST_DATE
														and source.TEST_TIME = destin.TEST_TIME
		--												and source.page_id =   destin.page_id
														and BINARY_CHECKSUM(source.FILE_SOURCE, source.DESCRIPTION)
														= BINARY_CHECKSUM(DESTIN.FILE_SOURCE, DESTIN.DESCRIPTION)
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) or 
												(
													BINARY_CHECKSUM(convert(varbinary(max), source.INTERNAL_ATTCH))
													<> BINARY_CHECKSUM(convert(varbinary(max), DESTIN.INTERNAL_ATTCH))
												)))
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE and test_time = @Test_time 

								set @Duplicate = 0
							end

		--   70   URINEITEM                           2144726693   URINESAMPLE     3  PERSONNEL / URINESAMPLE / URINEITEM                          URINEITEM / URINESAMPLE / PERSONNEL                         
					-- PRINT  'CHECK URINEITEM'
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								select 1 
								from URINEITEM source
								left outer join URINEITEM Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid												
														and source.TEST_DATE		= destin.TEST_DATE
														and source.TEST_TIME		= destin.TEST_TIME
														and source.ITEM_ID			=   destin.ITEM_ID
														and source.MASTER_FORM_ID	=   destin.MASTER_FORM_ID
														and source.USER_FORM_ID		=   destin.USER_FORM_ID	
														and source.EFFECTIVE_DATE	=   destin.EFFECTIVE_DATE
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) or 
												(
													BINARY_CHECKSUM(source.DATA_VALUE) <> BINARY_CHECKSUM(destin.DATA_VALUE)
												)))
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE  and test_time = @Test_time 

								set @Duplicate = 0
							end

		--   71   URINENOTE                           61243273     URINESAMPLE     3  PERSONNEL / URINESAMPLE / URINENOTE                          URINENOTE / URINESAMPLE / PERSONNEL                         
						-- PRINT  'CHECK URINENOTE'
							if @Duplicate = 1 and exists 
								(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								select 1 
								from URINENOTE source
								left outer join URINENOTE Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid
														and source.TEST_DATE = destin.TEST_DATE
														and source.TEST_TIME = destin.TEST_TIME
														and source.CREATE_DATE =   destin.CREATE_DATE
														and source.CREATE_TIME =   destin.CREATE_TIME
														and source.USR_NAME_ID =   destin.USR_NAME_ID
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) or 
												(
													BINARY_CHECKSUM(convert(varchar(max), source.NOTE), source.NOTE_TYPE)
													<> BINARY_CHECKSUM(convert(varchar(max), destin.NOTE), destin.NOTE_TYPE)
												)) )
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE  and test_time = @Test_time 

								set @Duplicate = 0
							end		

		--   72   URINERESULT                         157243615    URINESAMPLE     3  PERSONNEL / URINESAMPLE / URINERESULT                        URINERESULT / URINESAMPLE / PERSONNEL                       
						-- PRINT  'CHECK URINERESULT'
							if @Duplicate = 1 and exists 
								(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
									select 1 --, *
									from URINERESULT source
									left outer join URINERESULT Destin on 
															source.employee_id = @SourceID
															and destin.employee_id = @destinid
															and source.TEST_DATE = destin.TEST_DATE
															and source.TEST_TIME = destin.TEST_TIME
															and source.TEST_ID =   destin.TEST_ID
										where	source.employee_id = @SourceID
												and coalesce(destin.employee_id, @destinid) = @destinid
												and source.test_date = @TEST_DATE 
												and source.TEST_TIME = @TEST_TIME
												and ((DESTIN.employee_id is null) or 
													(  
														BINARY_CHECKSUM(
														source.TEST_RESULT, 
														convert(varchar(max), source.NOTE))
														<> BINARY_CHECKSUM(
														DESTIN.TEST_RESULT, 
														convert(varchar(max), DESTIN.NOTE))	
													)) )
								begin
									update #Test_Rows 
										set duplicate = 0 where test_date = @TEST_DATE  and test_time = @Test_time 

								set @Duplicate = 0
								end



		--   73   URINEWORKFLOW                       605245211    URINESAMPLE     3  PERSONNEL / URINESAMPLE / URINEWORKFLOW  	truncate table #TEST_ROWS 
						-- PRINT  'CHECK URINEWORKFLOW'
							if @Duplicate = 1 and exists 
								(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
									select 1 --, *
									from URINEWORKFLOW source
									left outer join URINEWORKFLOW Destin on 
															source.employee_id = @SourceID
															and destin.employee_id = @destinid
															and source.TEST_DATE = destin.TEST_DATE
															and source.TEST_TIME = destin.TEST_TIME
															and source.WORKFLOW_ID =   destin.WORKFLOW_ID
															and source.MASTER_FORM_ID =   destin.MASTER_FORM_ID
															and source.ORDER_NUM =   destin.ORDER_NUM
										where	source.employee_id = @SourceID
												and coalesce(destin.employee_id, @destinid) = @destinid
												and source.test_date = @TEST_DATE 
												and source.TEST_TIME = @TEST_TIME
												and ((DESTIN.employee_id is null) or 
													(  
														BINARY_CHECKSUM(
														source.GROUP_ACTION, source.USR_NAME_ID, source.CURRENT_RECORD
														, convert(varchar(max), source.NOTE), source.GROUP_ID)
														<> BINARY_CHECKSUM(
														DESTIN.GROUP_ACTION, DESTIN.USR_NAME_ID, DESTIN.CURRENT_RECORD, 
														convert(varchar(max), DESTIN.NOTE), DESTIN.GROUP_ID)	
													)) )
								begin
									update #Test_Rows 
										set duplicate = 0 where test_date = @TEST_DATE  and test_time = @Test_time 

								set @Duplicate = 0
								end

		--  R     dbo.EXM_VendorTestRef
					-- PRINT  'CHECK EXM_VendorTestRef'
		--		select EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH
		--		from EXM_VendorTestRef WHERE employee_ID = @SourceID 
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
							 select 1  --, source.*, destin.* 
								from EXM_VendorTestRef source
									join dbo.EXMCDF_Record_Type RT on source.TestRecordType_ID = RT.ID
								left outer join EXM_VendorTestRef Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid
														and source.record_date = destin.record_date
														and source.record_time = destin.record_time
														and source.TestRecordType_ID =   destin.TestRecordType_ID
														and source.Vendor_ID =   destin.Vendor_ID
														and source.RefType_ID =   destin.RefType_ID
									where	RT.Name = 'URINESAMPLE'
											and source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.record_date = @TEST_DATE 
											and source.record_time = @TEST_TIME
											and (
													(DESTIN.employee_id is null) 
												or 
													(
														BINARY_CHECKSUM(source.REF_STR)
														<> BINARY_CHECKSUM(DESTIN.REF_STR)
													)
												)
							)
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE and test_time = @Test_time 

								set @Duplicate = 0
							end

					fetch next from TEST_Cursor into @TEST_DATE, @TEST_TIME

				end 								 

			close TEST_Cursor
			deallocate TEST_Cursor

			------------------------------------------------------------------------------------

		if @SuppressResultSets = 'NO'
			begin
				select * from #Test_ROWS
			end 

			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			while exists (select 1 from #TEST_ROWS 
--									join URINESAMPLE TEST on 
--											TEST.EMPLOYEE_ID = @DestinID
--											and TR.TEST_DATE = TEST.TEST_DATE 
--											and coalesce(tr.ALT_TEST_TIME, tr.TEST_TIME) = TEST.TEST_TIME
								where duplicate = 0 and datetimeconflict = 1
									and (#TEST_ROWS.TEST_DATE + coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME)
											in (select TR2.test_Date + coalesce(TR2.ALT_TEST_TIME, TR2.TEST_TIME) 
												from #TEST_ROWS TR2
												where Insert_ID <> #TEST_ROWS.Insert_ID	)										
													or #TEST_ROWS.TEST_DATE + coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME)
																			in (select test_Date + test_time from URINESAMPLE 
																					where EMPLOYEE_ID = @DestinID)
										)
)
			begin
				update #TEST_ROWS
					set ALT_TEST_TIME = dateadd(Minute, 1, coalesce(ALT_TEST_TIME, TEST_TIME))
					from #TEST_ROWS where duplicate = 0 and DateTimeConflict = 1 
--									and (#TEST_ROWS.TEST_DATE + coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME)
--											in (select TR2.test_Date + coalesce(TR2.ALT_TEST_TIME, TR2.TEST_TIME) from #TEST_ROWS TR2
--												where Insert_ID <> #TEST_ROWS.Insert_ID	)										or #TEST_ROWS.TEST_DATE + coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME)
--											in (select test_Date + test_time from URINESAMPLE 
--													where EMPLOYEE_ID = @DestinID)
--										)

--						and test_date + coalesce(ALT_TEST_TIME, TEST_TIME) in 
--							(select test_date + test_time from URINESAMPLE
--								where employee_id = @Destinid and test_Date = #TEST_ROWS.TEST_DATE)
			END -- while

		if @SuppressResultSets = 'NO'
			begin
				select * from #Test_ROWS
			end 

			-- LOG 
			insert into dbo.EXM_TABLE_MERGE_LOG (EMPLOYEE_MERGE_ID, MERGE_ID, TABLE_NAME, Is_Duplicate, DateTimeConflict, Test_Date, Original_Test_Time, Modified_Test_Time)
				select @EMPLOYEE_MERGE_ID, @MERGE_ID, TABLE_NAME, DUPLICATE, DateTimeConflict, TEST_DATE, TEST_TIME, ALT_TEST_TIME
				from #Test_ROWS


		--   118  URINESAMPLE                         1680061071   PERSONNEL       2  PERSONNEL / URINESAMPLE                                      URINESAMPLE / PERSONNEL                                     




			insert into  #MRG_URINESAMPLE (EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, INSTRUMENT_ID, LAB_ID, ESTAB_NUM, ESTAB_ID, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			select @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE,  coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, MOD_USR_NAME, MOD_DATE_TIME, PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, INSTRUMENT_ID, LAB_ID, ESTAB_NUM, ESTAB_ID, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE
			from URINESAMPLE TEST
					join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
										and TEST.TEST_DATE = tr.test_date
										and TEST.TEST_TIME = tr.test_time
										and tr.duplicate = 0 	
			------------------------------------------------------------------------------------

		--   69   URINEATTCH                          2112726579   URINESAMPLE     3  PERSONNEL / URINESAMPLE / URINEATTCH                         URINEATTCH / URINESAMPLE / PERSONNEL                        
			INSERT INTO #MRG_URINEATTCH (EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH
			from dbo.URINEATTCH TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.TEST_DATE = tr.test_date
											and TEST.TEST_TIME = tr.test_time
											and tr.duplicate = 0 	

		--   70   URINEITEM                           2144726693   URINESAMPLE     3  PERSONNEL / URINESAMPLE / URINEITEM                          URINEITEM / URINESAMPLE / PERSONNEL                         
			INSERT INTO #MRG_URINEITEM (EMPLOYEE_ID, TEST_DATE, TEST_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE
			from dbo.URINEITEM TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.TEST_DATE = tr.test_date
											and TEST.TEST_TIME = tr.test_time
											and tr.duplicate = 0 	

		--   71   URINENOTE                           61243273     URINESAMPLE     3  PERSONNEL / URINESAMPLE / URINENOTE                          URINENOTE / URINESAMPLE / PERSONNEL                         
			INSERT INTO #MRG_URINENOTE (EMPLOYEE_ID, TEST_DATE, TEST_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE, NOTE_TYPE)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE, NOTE_TYPE
			from dbo.URINENOTE TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.TEST_DATE = tr.test_date
											and TEST.TEST_TIME = tr.test_time
											and tr.duplicate = 0 	

		--   72   URINERESULT                         157243615    URINESAMPLE     3  PERSONNEL / URINESAMPLE / URINERESULT                        URINERESULT / URINESAMPLE / PERSONNEL                       
			INSERT INTO #MRG_URINERESULT (EMPLOYEE_ID, TEST_DATE, TEST_TIME, TEST_ID, MOD_USR_NAME, MOD_DATE_TIME, TEST_RESULT, NOTE)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, TEST_ID, MOD_USR_NAME, MOD_DATE_TIME, TEST_RESULT, NOTE
			from dbo.URINERESULT TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.TEST_DATE = tr.test_date
											and TEST.TEST_TIME = tr.test_time
											and tr.duplicate = 0 	

		--   73   URINEWORKFLOW                       605245211    URINESAMPLE     3  PERSONNEL / URINESAMPLE / URINEWORKFLOW  
			INSERT INTO #MRG_URINEWORKFLOW (EMPLOYEE_ID, TEST_DATE, TEST_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, NOTE, GROUP_ID)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, NOTE, GROUP_ID
			from dbo.URINEWORKFLOW TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.TEST_DATE = tr.test_date
											and TEST.TEST_TIME = tr.test_time
											and tr.duplicate = 0 	

			--  A     dbo.EXM_ResultAbnormalStatus		3  PERSONNEL / BLOODSAMPLE / EXM_ResultAbnormalStatus                         EXM_ResultAbnormalStatus / BLOODSAMPLE / PERSONNEL                        
			INSERT INTO #MRG_EXM_ResultAbnormalStatus (Table_Ref, Employee_ID, Test_Date, Test_Time, Column_Ref, Other_Key3, Other_Key4, StatusDescription, created, created_by, MOD_DATE_TIME, MOD_USR_NAME)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT Table_Ref, @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, Column_Ref, Other_Key3, Other_Key4, StatusDescription, created, created_by, MOD_DATE_TIME, MOD_USR_NAME
			from dbo.EXM_ResultAbnormalStatus TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.test_date = tr.test_date
											and TEST.test_time = tr.test_time
											and tr.duplicate = 0 	
						where test.Table_REF = 'URINERESULT'

			--  E     dbo.EXM_OptionsXref	
			INSERT INTO #MRG_EXM_OptionsXref (EMPLOYEE_ID, TEST_DATE, TEST_TIME, option_type, option_id, table_ref, BATCH_ID, other_key2, created, created_by, MOD_DATE_TIME, MOD_USR_NAME, notes, date_start, date_stop, owner)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, option_type, option_id, table_ref, BATCH_ID, other_key2, created, created_by, MOD_DATE_TIME, MOD_USR_NAME, notes, date_start, date_stop, owner
			from dbo.EXM_OptionsXref TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.test_date = tr.test_date
											and TEST.test_time = tr.test_time
											and tr.duplicate = 0 	
						where	TEST.EMPLOYEE_ID = @SourceID
								and test.Table_REF = 'URINERESULT'                 

		--  R     dbo.EXM_VendorTestRef	
			INSERT INTO #MRG_EXM_VendorTestRef (TestRecordType_ID, EMPLOYEE_ID, RECORD_DATE, RECORD_TIME, Vendor_ID, RefType_ID, REF_STR, MOD_DATE_TIME, MOD_USR_NAME)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT  TestRecordType_ID, @DestinID as 'EMPLOYEE_ID', TEST.RECORD_DATE, TEST.RECORD_TIME, Vendor_ID, RefType_ID, REF_STR, MOD_DATE_TIME, MOD_USR_NAME
			from dbo.EXM_VendorTestRef TEST
						join dbo.EXMCDF_Record_Type RT on TEST.TestRecordType_ID = RT.ID
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.RECORD_DATE = tr.test_date
											and TEST.RECORD_TIME = tr.test_time
											and tr.duplicate = 0 	
					where RT.Name = 'URINESAMPLE'

			-- LOG 
			update dbo.EXM_TABLE_MERGE_LOG
				set Inserted = 1 
				where 
-- fixed 20121218 the error here would have caused other merge log records to be updated.  
				EMPLOYEE_MERGE_ID = @EMPLOYEE_MERGE_ID and	-- added 20121218 
				MERGE_ID = @MERGE_ID and					-- added 20121218
				TABLE_NAME = 'URINESAMPLE' and 
				IS_Duplicate = 0 and 
				Test_Date + coalesce(Modified_Test_Time, Original_Test_Time) in 
				(select Test_Date + test_time from #MRG_URINESAMPLE where employee_id = @DestinID)


		print '  End URINESAMPLE: ' + convert(varchar(24), getdate(), 121)
		---------------------------------------------------------------------------------------------------
		------------------------------ VISION -------------------------------------------------------------
		---------------------------------------------------------------------------------------------------
		print '  Begin VISION: ' + convert(varchar(24), getdate(), 121)

		--   119  VISION                              2112062610   PERSONNEL       2  PERSONNEL / VISION                                           VISION / PERSONNEL                                          
			truncate table #TEST_ROWS 
				
				
							INSERT #TEST_ROWS(TABLE_NAME, DateTimeConflict, DUPLICATE,EMPLOYEE_ID, TEST_DATE, TEST_TIME, Has_BATCHID) 
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								Select 'VISION'
										, case when exists (select 1 from VISION Dest where Dest.EMPLOYEE_ID = @DestinID and 
												Dest.TEST_DATE + Dest.TEST_TIME = T1.TEST_DATE + T1.TEST_TIME) then 1 else 0 end 'DateTimeConflict'
										, 0 as 'DUPLICATE', @SourceID as 'EMPLOYEE_ID', TEST_DATE, TEST_TIME, '1' as Has_BATCHID
									from 
									(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
										Select  --EMPLOYEE_ID, 
												TEST_DATE, TEST_TIME
												--, MOD_USR_NAME, MOD_DATE_TIME
												--, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID
												--, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID
												, BINARY_CHECKSUM(PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, INSTRUMENT_ID, CLINIC_ID
												, VISION_STANDARD_ID, REFERRAL, RX_CHANGE, ILLUMINATION, FAR_TEST_LENSES, FAR_BINOCULAR_PASS
												, COLOR_NUMBER_CORRECT, COLOR_NUMBER_POSSIBLE, FAR_LEFT_ACUITY, FAR_BOTH_ACUITY, FAR_RIGHT_ACUITY
												, TISC_YELLOW, TISC_GREEN, DEPTH_PERCEPTION, STEREO_FLY, TISC_RED, TISC_BLUE, COLOR_PASS
												, FAR_VERTICAL_PHORIA, FAR_LATERAL_PHORIA, INTERMEDIATE_TEST_LENSES, INTERMEDIATE_DISTANCE
												, INTERMEDIATE_DISTANCE_UNIT_ID, INTERMEDIATE_LEFT_ACUITY, INTERMEDIATE_BOTH_ACUITY
												, INTERMEDIATE_RIGHT_ACUITY, JAEGER_UNIT_ID, NEAR_TEST_LENSES, NEAR_BINOCULAR_PASS
												, NEAR_LEFT_ACUITY, NEAR_BOTH_ACUITY, NEAR_RIGHT_ACUITY, JAEGER_LEFT_UNCOR, JAEGER_RIGHT_UNCOR
												, JAEGER_LEFT_CORR, JAEGER_RIGHT_CORR, NEAR_VERTICAL_PHORIA, NEAR_LATERAL_PHORIA, TONOMETRY_LEFT
												, TONOMETRY_RIGHT, RIGHT_HVF_85, RIGHT_HVF_70, RIGHT_HVF_55, RIGHT_HVF_45, LEFT_HVF_85
												, LEFT_HVF_70, LEFT_HVF_55, LEFT_HVF_45
												--, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME
												, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, convert(varchar(max), REVIEW_NOTE)) 'CHKSUM'
										from VISION where employee_ID = @SourceID
									except 
										Select  --EMPLOYEE_ID, 
												TEST_DATE, TEST_TIME
												--, MOD_USR_NAME, MOD_DATE_TIME
												--, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID
												--, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID
												, BINARY_CHECKSUM(PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, INSTRUMENT_ID, CLINIC_ID
												, VISION_STANDARD_ID, REFERRAL, RX_CHANGE, ILLUMINATION, FAR_TEST_LENSES, FAR_BINOCULAR_PASS
												, COLOR_NUMBER_CORRECT, COLOR_NUMBER_POSSIBLE, FAR_LEFT_ACUITY, FAR_BOTH_ACUITY, FAR_RIGHT_ACUITY
												, TISC_YELLOW, TISC_GREEN, DEPTH_PERCEPTION, STEREO_FLY, TISC_RED, TISC_BLUE, COLOR_PASS
												, FAR_VERTICAL_PHORIA, FAR_LATERAL_PHORIA, INTERMEDIATE_TEST_LENSES, INTERMEDIATE_DISTANCE
												, INTERMEDIATE_DISTANCE_UNIT_ID, INTERMEDIATE_LEFT_ACUITY, INTERMEDIATE_BOTH_ACUITY
												, INTERMEDIATE_RIGHT_ACUITY, JAEGER_UNIT_ID, NEAR_TEST_LENSES, NEAR_BINOCULAR_PASS
												, NEAR_LEFT_ACUITY, NEAR_BOTH_ACUITY, NEAR_RIGHT_ACUITY, JAEGER_LEFT_UNCOR, JAEGER_RIGHT_UNCOR
												, JAEGER_LEFT_CORR, JAEGER_RIGHT_CORR, NEAR_VERTICAL_PHORIA, NEAR_LATERAL_PHORIA, TONOMETRY_LEFT
												, TONOMETRY_RIGHT, RIGHT_HVF_85, RIGHT_HVF_70, RIGHT_HVF_55, RIGHT_HVF_45, LEFT_HVF_85
												, LEFT_HVF_70, LEFT_HVF_55, LEFT_HVF_45
												--, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME
												, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, convert(varchar(max), REVIEW_NOTE)) 'CHKSUM'
										from VISION where employee_ID = @DestinID) T1
									UNION 
								Select 'VISION'
										, case when exists (select 1 from VISION Dest where Dest.EMPLOYEE_ID = @DestinID and 
												Dest.TEST_DATE + Dest.TEST_TIME = T2.TEST_DATE + T2.TEST_TIME) then 1 else 0 end 'DateTimeConflict'
										, 1 as 'DUPLICATE', @SourceID as 'EMPLOYEE_ID', TEST_DATE, TEST_TIME, '1' as Has_BATCHID
									from 
									(	Select  --EMPLOYEE_ID, 
												TEST_DATE, TEST_TIME
												--, MOD_USR_NAME, MOD_DATE_TIME
												--, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID
												--, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID
												, BINARY_CHECKSUM(PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, INSTRUMENT_ID, CLINIC_ID
												, VISION_STANDARD_ID, REFERRAL, RX_CHANGE, ILLUMINATION, FAR_TEST_LENSES, FAR_BINOCULAR_PASS
												, COLOR_NUMBER_CORRECT, COLOR_NUMBER_POSSIBLE, FAR_LEFT_ACUITY, FAR_BOTH_ACUITY, FAR_RIGHT_ACUITY
												, TISC_YELLOW, TISC_GREEN, DEPTH_PERCEPTION, STEREO_FLY, TISC_RED, TISC_BLUE, COLOR_PASS
												, FAR_VERTICAL_PHORIA, FAR_LATERAL_PHORIA, INTERMEDIATE_TEST_LENSES, INTERMEDIATE_DISTANCE
												, INTERMEDIATE_DISTANCE_UNIT_ID, INTERMEDIATE_LEFT_ACUITY, INTERMEDIATE_BOTH_ACUITY
												, INTERMEDIATE_RIGHT_ACUITY, JAEGER_UNIT_ID, NEAR_TEST_LENSES, NEAR_BINOCULAR_PASS
												, NEAR_LEFT_ACUITY, NEAR_BOTH_ACUITY, NEAR_RIGHT_ACUITY, JAEGER_LEFT_UNCOR, JAEGER_RIGHT_UNCOR
												, JAEGER_LEFT_CORR, JAEGER_RIGHT_CORR, NEAR_VERTICAL_PHORIA, NEAR_LATERAL_PHORIA, TONOMETRY_LEFT
												, TONOMETRY_RIGHT, RIGHT_HVF_85, RIGHT_HVF_70, RIGHT_HVF_55, RIGHT_HVF_45, LEFT_HVF_85
												, LEFT_HVF_70, LEFT_HVF_55, LEFT_HVF_45
												--, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME
												, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, convert(varchar(max), REVIEW_NOTE)) 'CHKSUM'
										from VISION where employee_ID = @SourceID
									INTERSECT  
										Select  --EMPLOYEE_ID, 
												TEST_DATE, TEST_TIME
												--, MOD_USR_NAME, MOD_DATE_TIME
												--, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID
												--, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID
												, BINARY_CHECKSUM(PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, INSTRUMENT_ID, CLINIC_ID
												, VISION_STANDARD_ID, REFERRAL, RX_CHANGE, ILLUMINATION, FAR_TEST_LENSES, FAR_BINOCULAR_PASS
												, COLOR_NUMBER_CORRECT, COLOR_NUMBER_POSSIBLE, FAR_LEFT_ACUITY, FAR_BOTH_ACUITY, FAR_RIGHT_ACUITY
												, TISC_YELLOW, TISC_GREEN, DEPTH_PERCEPTION, STEREO_FLY, TISC_RED, TISC_BLUE, COLOR_PASS
												, FAR_VERTICAL_PHORIA, FAR_LATERAL_PHORIA, INTERMEDIATE_TEST_LENSES, INTERMEDIATE_DISTANCE
												, INTERMEDIATE_DISTANCE_UNIT_ID, INTERMEDIATE_LEFT_ACUITY, INTERMEDIATE_BOTH_ACUITY
												, INTERMEDIATE_RIGHT_ACUITY, JAEGER_UNIT_ID, NEAR_TEST_LENSES, NEAR_BINOCULAR_PASS
												, NEAR_LEFT_ACUITY, NEAR_BOTH_ACUITY, NEAR_RIGHT_ACUITY, JAEGER_LEFT_UNCOR, JAEGER_RIGHT_UNCOR
												, JAEGER_LEFT_CORR, JAEGER_RIGHT_CORR, NEAR_VERTICAL_PHORIA, NEAR_LATERAL_PHORIA, TONOMETRY_LEFT
												, TONOMETRY_RIGHT, RIGHT_HVF_85, RIGHT_HVF_70, RIGHT_HVF_55, RIGHT_HVF_45, LEFT_HVF_85
												, LEFT_HVF_70, LEFT_HVF_55, LEFT_HVF_45
												--, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME
												, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, convert(varchar(max), REVIEW_NOTE)) 'CHKSUM'
										from VISION where employee_ID = @DestinID) T2 

			--select * from #TEST_ROWS

			declare TEST_Cursor cursor for select TEST_DATE, TEST_TIME
			 from #TEST_ROWS where duplicate = 1

			open TEST_Cursor

			fetch next from TEST_Cursor into @TEST_DATE, @TEST_TIME
			while @@Fetch_status = 0 
				begin 
								set @Duplicate = 1

			--  A     dbo.EXM_ResultAbnormalStatus		
						-- PRINT  'CHECK EXM_ResultAbnormalStatus'
							if @Duplicate = 1 and exists 
								(
		-- select distinct table_ref from kennedy.datapipe_prod.dbo.EXM_ResultAbnormalStatus order by table_ref
		-- select distinct table_ref from TRUMAN.datapipe_test.dbo.EXM_ResultAbnormalStatus order by table_ref
		-- select distinct table_ref from TRUMAN.datapipe_dev.dbo.EXM_ResultAbnormalStatus order by table_ref
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
							 select 1 --, source.*, destin.* 
								from EXM_ResultAbnormalStatus source
								left outer join EXM_ResultAbnormalStatus Destin on 
														source.test_date = destin.test_date
														and source.test_time = destin.test_time
														and source.Table_Ref = Destin.Table_Ref
														and source.Column_Ref = Destin.Column_Ref
														and source.Other_Key3 = Destin.Other_Key3
														and source.Other_Key4 = Destin.Other_Key4
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and source.Table_Ref = 'VISION'
											and ((DESTIN.employee_id is null) or 
												( 
													BINARY_CHECKSUM(source.StatusDescription, source.created, source.created_by)
													<> BINARY_CHECKSUM(DESTIN.StatusDescription, DESTIN.created, DESTIN.created_by)
												 )))
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE and test_time = @Test_time 

								set @Duplicate = 0
							end



			--  E     dbo.EXM_OptionsXref	
			-- select distinct table_ref from dbo.EXM_OptionsXref order by table_ref
			--	BLOODRESULT CVISIT ECG SPIROMETRY URINERESULT VISION XRAY
						-- PRINT  'CHECK EXM_OptionsXref'
							if @Duplicate = 1 and exists 
								(
		-- select distinct table_ref from kennedy.datapipe_prod.dbo.EXM_OptionsXref order by table_ref
		-- select distinct table_ref from TRUMAN.datapipe_test.dbo.EXM_OptionsXref order by table_ref
		-- select distinct table_ref from TRUMAN.datapipe_dev.dbo.EXM_OptionsXref order by table_ref
		-- BLOODRESULT, CVISIT, ECG, HEARING, ILOX, RESPFIT, SPIROMETRY, URINERESULT, VISION, XRAY
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
							 select 1 --, source.*, destin.* 
								from EXM_OptionsXref source
								left outer join EXM_OptionsXref Destin on 
														source.test_date = destin.test_date
														and source.test_time = destin.test_time
														and source.Table_Ref = Destin.Table_Ref
														and source.OPTION_TYPE = Destin.OPTION_TYPE
														and source.OPTION_ID = Destin.OPTION_ID
														and coalesce(source.Other_Key2, '') = coalesce(Destin.Other_Key2, '')
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and source.Table_Ref = 'VISION'
											and ((DESTIN.employee_id is null) or 
												(  
													BINARY_CHECKSUM(source.created, source.created_by, source.notes, 
													source.date_start, source.date_stop, source.owner) <> 
													BINARY_CHECKSUM(destin.created, destin.created_by, destin.notes, 
													destin.date_start, destin.date_stop, destin.owner)
												)) )
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE and test_time = @Test_time 

								set @Duplicate = 0
							end




		--   25   EXM_Vision                          2144778748   VISION          3  PERSONNEL / VISION / EXM_Vision                              EXM_Vision / VISION / PERSONNEL                             
			
							if @Duplicate = 1 and exists 
								(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								 select 1  --, source.*, destin.* 
									from EXM_Vision source
									left outer join EXM_Vision Destin on 
															source.employee_id = @SourceID
															and destin.employee_id = @destinid
															and source.TEST_DATE = destin.TEST_DATE
															and source.TEST_TIME = destin.TEST_TIME
										where	source.employee_id = @SourceID
												and coalesce(destin.employee_id, @destinid) = @destinid
												and source.test_date = @TEST_DATE 
												and source.TEST_TIME = @TEST_TIME
												and ((DESTIN.employee_id is null) or 
													(  
														BINARY_CHECKSUM(source.Near_Acuity_Abnormal_Count
														, source.Far_Acuity_Abnormal_Count
														, source.Phoria_Abnormal_Count
														, source.Peripheral_Abnormal_Count)
														<>
														BINARY_CHECKSUM(DESTIN.Near_Acuity_Abnormal_Count
														, DESTIN.Far_Acuity_Abnormal_Count
														, DESTIN.Phoria_Abnormal_Count
														, DESTIN.Peripheral_Abnormal_Count)
													)))
								begin
									update #Test_Rows 
										set duplicate = 0 where test_date = @TEST_DATE and test_time = @Test_time 

								set @Duplicate = 0
								end

				-- 25a   EXM_VisionOther
							IF @Duplicate = 1 AND EXISTS
								(
									SELECT 1
									FROM dbo.EXM_VisionOther Source
										LEFT OUTER JOIN dbo.EXM_VisionOther Destin ON  Destin.EMPLOYEE_ID = @destinid
																					AND Destin.TEST_DATE = Source.TEST_DATE
																					AND Destin.TEST_TIME = Source.TEST_TIME
																					AND Source.EMPLOYEE_ID = @SourceID
									WHERE Source.employee_id = @SourceID
										AND COALESCE(Destin.employee_id, @destinid) = @destinid
										AND Source.TEST_DATE = @TEST_DATE 
										AND Source.TEST_TIME = @TEST_TIME
										AND (DESTIN.EMPLOYEE_ID IS NULL 
											OR (BINARY_CHECKSUM(Source.TestEye
																, Source.VisionOtherTestRef_ID
																, Source.Result
																, Source.TestData)
												<>
												BINARY_CHECKSUM(Destin.TestEye
																, Destin.VisionOtherTestRef_ID
																, Destin.Result
																, Destin.TestData)
											)))

								BEGIN
									UPDATE #Test_Rows 
									SET duplicate = 0 
									WHERE TEST_DATE = @TEST_DATE 
										and TEST_TIME = @TEST_TIME 
								
									SET @Duplicate = 0
								END

		--   74   VISNATTCH                           1917249885   VISION          3  PERSONNEL / VISION / VISNATTCH                               VISNATTCH / VISION / PERSONNEL                              
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
							 select 1 -- , source.*, destin.* 
								from VISNATTCH source
								left outer join VISNATTCH Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid
														and source.TEST_DATE = destin.TEST_DATE
														and source.TEST_TIME = destin.TEST_TIME
		--												and source.page_id =   destin.page_id
														and BINARY_CHECKSUM(source.FILE_SOURCE, source.DESCRIPTION)
														= BINARY_CHECKSUM(DESTIN.FILE_SOURCE, DESTIN.DESCRIPTION)
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) or 
												(
													BINARY_CHECKSUM(convert(varbinary(max), source.INTERNAL_ATTCH))
													<> BINARY_CHECKSUM(convert(varbinary(max), DESTIN.INTERNAL_ATTCH))
												)))
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE and test_time = @Test_time 

								set @Duplicate = 0
							end

		--   75   VISNDIAGNOSIS                       668581470    VISION          3  PERSONNEL / VISION / VISNDIAGNOSIS                           VISNDIAGNOSIS / VISION / PERSONNEL                          
					-- PRINT  'CHECK VISNDIAGNOSIS'
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								select 1 
								from VISNDIAGNOSIS source
								left outer join VISNDIAGNOSIS Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid												
														and source.TEST_DATE		= destin.TEST_DATE
														and source.TEST_TIME		= destin.TEST_TIME
														and source.DIAGNOSIS_ID			=   destin.DIAGNOSIS_ID
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) 
												) )
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE  and test_time = @Test_time 

								set @Duplicate = 0
							end

		--   76   VISNITEM                            1949249999   VISION          3  PERSONNEL / VISION / VISNITEM                                VISNITEM / VISION / PERSONNEL                               
					-- PRINT  'CHECK VISNITEM'
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								select 1 
								from VISNITEM source
								left outer join VISNITEM Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid												
														and source.TEST_DATE		= destin.TEST_DATE
														and source.TEST_TIME		= destin.TEST_TIME
														and source.ITEM_ID			=   destin.ITEM_ID
														and source.MASTER_FORM_ID	=   destin.MASTER_FORM_ID
														and source.USER_FORM_ID		=   destin.USER_FORM_ID	
														and source.EFFECTIVE_DATE	=   destin.EFFECTIVE_DATE
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) or 
												(
													BINARY_CHECKSUM(source.DATA_VALUE) <> BINARY_CHECKSUM(destin.DATA_VALUE)
												)))
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE  and test_time = @Test_time 

								set @Duplicate = 0
							end


		--   77   VISNNOTE                            1981250113   VISION          3  PERSONNEL / VISION / VISNNOTE                                VISNNOTE / VISION / PERSONNEL                               
						-- PRINT  'CHECK VISNNOTE'
							if @Duplicate = 1 and exists 
								(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								select 1 
								from VISNNOTE source
								left outer join VISNNOTE Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid
														and source.TEST_DATE = destin.TEST_DATE
														and source.TEST_TIME = destin.TEST_TIME
														and source.CREATE_DATE =   destin.CREATE_DATE
														and source.CREATE_TIME =   destin.CREATE_TIME
														and source.USR_NAME_ID =   destin.USR_NAME_ID
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) or 
												(
													BINARY_CHECKSUM(convert(varchar(max), source.NOTE), source.NOTE_TYPE)
													<> BINARY_CHECKSUM(convert(varchar(max), destin.NOTE), destin.NOTE_TYPE)
												)) )
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE  and test_time = @Test_time 

								set @Duplicate = 0
							end		

		--   78   VISNWORKFLOW                        2013250227   VISION          3  PERSONNEL / VISION / VISNWORKFLOW                            VISNWORKFLOW / VISION / PERSONNEL                           
						-- PRINT  'CHECK VISNWORKFLOW'
							if @Duplicate = 1 and exists 
								(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
									select 1 --, *
									from VISNWORKFLOW source
									left outer join VISNWORKFLOW Destin on 
															source.employee_id = @SourceID
															and destin.employee_id = @destinid
															and source.TEST_DATE = destin.TEST_DATE
															and source.TEST_TIME = destin.TEST_TIME
															and source.WORKFLOW_ID =   destin.WORKFLOW_ID
															and source.MASTER_FORM_ID =   destin.MASTER_FORM_ID
															and source.ORDER_NUM =   destin.ORDER_NUM
										where	source.employee_id = @SourceID
												and coalesce(destin.employee_id, @destinid) = @destinid
												and source.test_date = @TEST_DATE 
												and source.TEST_TIME = @TEST_TIME
												and ((DESTIN.employee_id is null) or 
													(  
														BINARY_CHECKSUM(
														source.GROUP_ACTION, source.USR_NAME_ID, source.CURRENT_RECORD
														, convert(varchar(max), source.NOTE), source.GROUP_ID)
														<> BINARY_CHECKSUM(
														DESTIN.GROUP_ACTION, DESTIN.USR_NAME_ID, DESTIN.CURRENT_RECORD, 
														convert(varchar(max), DESTIN.NOTE), DESTIN.GROUP_ID)	
													)) )
								begin
									update #Test_Rows 
										set duplicate = 0 where test_date = @TEST_DATE  and test_time = @Test_time 

								set @Duplicate = 0
								end

		--  R     dbo.EXM_VendorTestRef
					-- PRINT  'CHECK EXM_VendorTestRef'
		--		select EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH
		--		from EXM_VendorTestRef WHERE employee_ID = @SourceID 
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
							 select 1  --, source.*, destin.* 
								from EXM_VendorTestRef source
									join dbo.EXMCDF_Record_Type RT on source.TestRecordType_ID = RT.ID
								left outer join EXM_VendorTestRef Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid
														and source.record_date = destin.record_date
														and source.record_time = destin.record_time
														and source.TestRecordType_ID =   destin.TestRecordType_ID
														and source.Vendor_ID =   destin.Vendor_ID
														and source.RefType_ID =   destin.RefType_ID
									where	RT.Name = 'VISION'
											and source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.record_date = @TEST_DATE 
											and source.record_time = @TEST_TIME
											and (
													(DESTIN.employee_id is null) 
												or 
													(
														BINARY_CHECKSUM(source.REF_STR)
														<> BINARY_CHECKSUM(DESTIN.REF_STR)
													)
												)
							)
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE and test_time = @Test_time 

								set @Duplicate = 0
							end

					fetch next from TEST_Cursor into @TEST_DATE, @TEST_TIME

				end 								 

			close TEST_Cursor
			deallocate TEST_Cursor

			------------------------------------------------------------------------------------

		if @SuppressResultSets = 'NO'
			begin
				select * from #Test_ROWS
			end 

			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			while exists (select 1 from #TEST_ROWS  
--									join VISION TEST on 
--											TEST.EMPLOYEE_ID = @DestinID
--											and TR.TEST_DATE = TEST.TEST_DATE 
--											and coalesce(tr.ALT_TEST_TIME, tr.TEST_TIME) = TEST.TEST_TIME
								where duplicate = 0 and datetimeconflict = 1
									and (#TEST_ROWS.TEST_DATE + coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME)
											in (select TR2.test_Date + coalesce(TR2.ALT_TEST_TIME, TR2.TEST_TIME) from #TEST_ROWS TR2
												where Insert_ID <> #TEST_ROWS.Insert_ID	)										or #TEST_ROWS.TEST_DATE + coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME)
											in (select test_Date + test_time from VISION 
													where EMPLOYEE_ID = @DestinID)
										)
							)
			begin
				update #TEST_ROWS
					set ALT_TEST_TIME = dateadd(Minute, 1, coalesce(ALT_TEST_TIME, TEST_TIME))
					from #TEST_ROWS where duplicate = 0 and DateTimeConflict = 1 
--									and (#TEST_ROWS.TEST_DATE + coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME)
--											in (select TR2.test_Date + coalesce(TR2.ALT_TEST_TIME, TR2.TEST_TIME) from #TEST_ROWS TR2
--												where Insert_ID <> #TEST_ROWS.Insert_ID	)										or #TEST_ROWS.TEST_DATE + coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME)
--											in (select test_Date + test_time from VISION 
--													where EMPLOYEE_ID = @DestinID)
--										)

--						and test_date + coalesce(ALT_TEST_TIME, TEST_TIME) in 
--							(select test_date + test_time from VISION
--								where employee_id = @Destinid and test_Date = #TEST_ROWS.TEST_DATE)
			END -- while

		if @SuppressResultSets = 'NO'
			begin
				select * from #Test_ROWS
			end 

			-- LOG 
			insert into dbo.EXM_TABLE_MERGE_LOG (EMPLOYEE_MERGE_ID, MERGE_ID, TABLE_NAME, Is_Duplicate, DateTimeConflict, Test_Date, Original_Test_Time, Modified_Test_Time)
				select @EMPLOYEE_MERGE_ID, @MERGE_ID, TABLE_NAME, DUPLICATE, DateTimeConflict, TEST_DATE, TEST_TIME, ALT_TEST_TIME
				from #Test_ROWS

		--   119  VISION                              2112062610   PERSONNEL       2  PERSONNEL / VISION                                           VISION / PERSONNEL                                          


			insert into  #MRG_VISION (EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, INSTRUMENT_ID, CLINIC_ID, VISION_STANDARD_ID, REFERRAL, RX_CHANGE, ILLUMINATION, FAR_TEST_LENSES, FAR_BINOCULAR_PASS, COLOR_NUMBER_CORRECT, COLOR_NUMBER_POSSIBLE, FAR_LEFT_ACUITY, FAR_BOTH_ACUITY, FAR_RIGHT_ACUITY, TISC_YELLOW, TISC_GREEN, DEPTH_PERCEPTION, STEREO_FLY, TISC_RED, TISC_BLUE, COLOR_PASS, FAR_VERTICAL_PHORIA, FAR_LATERAL_PHORIA, INTERMEDIATE_TEST_LENSES, INTERMEDIATE_DISTANCE, INTERMEDIATE_DISTANCE_UNIT_ID, INTERMEDIATE_LEFT_ACUITY, INTERMEDIATE_BOTH_ACUITY, INTERMEDIATE_RIGHT_ACUITY, JAEGER_UNIT_ID, NEAR_TEST_LENSES, NEAR_BINOCULAR_PASS, NEAR_LEFT_ACUITY, NEAR_BOTH_ACUITY, NEAR_RIGHT_ACUITY, JAEGER_LEFT_UNCOR, JAEGER_RIGHT_UNCOR, JAEGER_LEFT_CORR, JAEGER_RIGHT_CORR, NEAR_VERTICAL_PHORIA, NEAR_LATERAL_PHORIA, TONOMETRY_LEFT, TONOMETRY_RIGHT, RIGHT_HVF_85, RIGHT_HVF_70, RIGHT_HVF_55, RIGHT_HVF_45, LEFT_HVF_85, LEFT_HVF_70, LEFT_HVF_55, LEFT_HVF_45, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			select @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE,  coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, MOD_USR_NAME, MOD_DATE_TIME, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, INSTRUMENT_ID, CLINIC_ID, VISION_STANDARD_ID, REFERRAL, RX_CHANGE, ILLUMINATION, FAR_TEST_LENSES, FAR_BINOCULAR_PASS, COLOR_NUMBER_CORRECT, COLOR_NUMBER_POSSIBLE, FAR_LEFT_ACUITY, FAR_BOTH_ACUITY, FAR_RIGHT_ACUITY, TISC_YELLOW, TISC_GREEN, DEPTH_PERCEPTION, STEREO_FLY, TISC_RED, TISC_BLUE, COLOR_PASS, FAR_VERTICAL_PHORIA, FAR_LATERAL_PHORIA, INTERMEDIATE_TEST_LENSES, INTERMEDIATE_DISTANCE, INTERMEDIATE_DISTANCE_UNIT_ID, INTERMEDIATE_LEFT_ACUITY, INTERMEDIATE_BOTH_ACUITY, INTERMEDIATE_RIGHT_ACUITY, JAEGER_UNIT_ID, NEAR_TEST_LENSES, NEAR_BINOCULAR_PASS, NEAR_LEFT_ACUITY, NEAR_BOTH_ACUITY, NEAR_RIGHT_ACUITY, JAEGER_LEFT_UNCOR, JAEGER_RIGHT_UNCOR, JAEGER_LEFT_CORR, JAEGER_RIGHT_CORR, NEAR_VERTICAL_PHORIA, NEAR_LATERAL_PHORIA, TONOMETRY_LEFT, TONOMETRY_RIGHT, RIGHT_HVF_85, RIGHT_HVF_70, RIGHT_HVF_55, RIGHT_HVF_45, LEFT_HVF_85, LEFT_HVF_70, LEFT_HVF_55, LEFT_HVF_45, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE
			from VISION TEST
					join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
										and TEST.TEST_DATE = tr.test_date
										and TEST.TEST_TIME = tr.test_time
										and tr.duplicate = 0 	
			------------------------------------------------------------------------------------

		--   25   EXM_Vision                          2144778748   VISION          3  PERSONNEL / VISION / EXM_Vision                              EXM_Vision / VISION / PERSONNEL                             
			INSERT INTO #MRG_EXM_Vision (EMPLOYEE_ID, TEST_DATE, TEST_TIME, BATCH_ID, MOD_USR_NAME, MOD_DATE_TIME, Near_Acuity_Abnormal_Count, Far_Acuity_Abnormal_Count, Phoria_Abnormal_Count, Peripheral_Abnormal_Count)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, BATCH_ID, MOD_USR_NAME, MOD_DATE_TIME, Near_Acuity_Abnormal_Count, Far_Acuity_Abnormal_Count, Phoria_Abnormal_Count, Peripheral_Abnormal_Count
			from dbo.EXM_Vision TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.TEST_DATE = tr.test_date
											and TEST.TEST_TIME = tr.test_time
											and tr.duplicate = 0 	

		--   25a   EXM_VisionOther                          2144778748   VISION          3  PERSONNEL / VISION / EXM_Vision                              EXM_Vision / VISION / PERSONNEL                             
			INSERT INTO #MRG_EXM_VisionOther (EMPLOYEE_ID, TEST_DATE, TEST_TIME, BATCH_ID, MOD_USR_NAME, MOD_DATE_TIME, CREATED_BY, CREATED_DATE_TIME, TestEye, VisionOtherTestRef_ID, Result, TestData)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT	@DestinID AS 'EMPLOYEE_ID', TEST.TEST_DATE, COALESCE(TR.ALT_TEST_TIME, TR.TEST_TIME) AS 'TEST_TIME'
					, BATCH_ID, MOD_USR_NAME, MOD_DATE_TIME, CREATED_BY, CREATED_DATE_TIME, TestEye, VisionOtherTestRef_ID, Result, TestData
			FROM dbo.EXM_VisionOther TEST
				join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
									and TEST.TEST_DATE = TR.TEST_DATE
									and TEST.TEST_TIME = TR.TEST_TIME
									and TR.duplicate = 0 	

		--   74   VISNATTCH                           1917249885   VISION          3  PERSONNEL / VISION / VISNATTCH                               VISNATTCH / VISION / PERSONNEL                              
			INSERT INTO #MRG_VISNATTCH (EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH
			from dbo.VISNATTCH TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.TEST_DATE = tr.test_date
											and TEST.TEST_TIME = tr.test_time
											and tr.duplicate = 0 	

		--   75   VISNDIAGNOSIS                       668581470    VISION          3  PERSONNEL / VISION / VISNDIAGNOSIS                           VISNDIAGNOSIS / VISION / PERSONNEL                          
			INSERT INTO #MRG_VISNDIAGNOSIS (EMPLOYEE_ID, TEST_DATE, TEST_TIME, DIAGNOSIS_ID, MOD_USR_NAME, MOD_DATE_TIME)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, DIAGNOSIS_ID, MOD_USR_NAME, MOD_DATE_TIME
			from dbo.VISNDIAGNOSIS TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.TEST_DATE = tr.test_date
											and TEST.TEST_TIME = tr.test_time
											and tr.duplicate = 0 	

		--   76   VISNITEM                            1949249999   VISION          3  PERSONNEL / VISION / VISNITEM                                VISNITEM / VISION / PERSONNEL                               
			INSERT INTO #MRG_VISNITEM (EMPLOYEE_ID, TEST_DATE, TEST_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE
			from dbo.VISNITEM TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.TEST_DATE = tr.test_date
											and TEST.TEST_TIME = tr.test_time
											and tr.duplicate = 0 	

		--   77   VISNNOTE                            1981250113   VISION          3  PERSONNEL / VISION / VISNNOTE                                VISNNOTE / VISION / PERSONNEL                               
			INSERT INTO #MRG_VISNNOTE (EMPLOYEE_ID, TEST_DATE, TEST_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE, NOTE_TYPE)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE, NOTE_TYPE
			from dbo.VISNNOTE TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.TEST_DATE = tr.test_date
											and TEST.TEST_TIME = tr.test_time
											and tr.duplicate = 0 	

		--   78   VISNWORKFLOW                        2013250227   VISION          3  PERSONNEL / VISION / VISNWORKFLOW                            VISNWORKFLOW / VISION / PERSONNEL                           
			INSERT INTO #MRG_VISNWORKFLOW (EMPLOYEE_ID, TEST_DATE, TEST_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, NOTE, GROUP_ID)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, NOTE, GROUP_ID
			from dbo.VISNWORKFLOW TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.TEST_DATE = tr.test_date
											and TEST.TEST_TIME = tr.test_time
											and tr.duplicate = 0 	

			--  A     dbo.EXM_ResultAbnormalStatus		3  PERSONNEL / BLOODSAMPLE / EXM_ResultAbnormalStatus                         EXM_ResultAbnormalStatus / BLOODSAMPLE / PERSONNEL                        
			INSERT INTO #MRG_EXM_ResultAbnormalStatus (Table_Ref, Employee_ID, Test_Date, Test_Time, Column_Ref, Other_Key3, Other_Key4, StatusDescription, created, created_by, MOD_DATE_TIME, MOD_USR_NAME)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT Table_Ref, @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, Column_Ref, Other_Key3, Other_Key4, StatusDescription, created, created_by, MOD_DATE_TIME, MOD_USR_NAME
			from dbo.EXM_ResultAbnormalStatus TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.test_date = tr.test_date
											and TEST.test_time = tr.test_time
											and tr.duplicate = 0 	
						where test.Table_REF = 'VISION'

			--  E     dbo.EXM_OptionsXref	
			INSERT INTO #MRG_EXM_OptionsXref (EMPLOYEE_ID, TEST_DATE, TEST_TIME, option_type, option_id, table_ref, BATCH_ID, other_key2, created, created_by, MOD_DATE_TIME, MOD_USR_NAME, notes, date_start, date_stop, owner)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, option_type, option_id, table_ref, BATCH_ID, other_key2, created, created_by, MOD_DATE_TIME, MOD_USR_NAME, notes, date_start, date_stop, owner
			from dbo.EXM_OptionsXref TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.test_date = tr.test_date
											and TEST.test_time = tr.test_time
											and tr.duplicate = 0 	
						where	TEST.EMPLOYEE_ID = @SourceID
								and test.Table_REF = 'VISION'                 

		--  R     dbo.EXM_VendorTestRef	
			INSERT INTO #MRG_EXM_VendorTestRef (TestRecordType_ID, EMPLOYEE_ID, RECORD_DATE, RECORD_TIME, Vendor_ID, RefType_ID, REF_STR, MOD_DATE_TIME, MOD_USR_NAME)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT  TestRecordType_ID, @DestinID as 'EMPLOYEE_ID', TEST.RECORD_DATE, TEST.RECORD_TIME, Vendor_ID, RefType_ID, REF_STR, MOD_DATE_TIME, MOD_USR_NAME
			from dbo.EXM_VendorTestRef TEST
						join dbo.EXMCDF_Record_Type RT on TEST.TestRecordType_ID = RT.ID
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.RECORD_DATE = tr.test_date
											and TEST.RECORD_TIME = tr.test_time
											and tr.duplicate = 0 	
					where RT.Name = 'VISION'

			-- LOG 
			update dbo.EXM_TABLE_MERGE_LOG
				set Inserted = 1 
				where 
-- fixed 20121218 the error here would have caused other merge log records to be updated.  
				EMPLOYEE_MERGE_ID = @EMPLOYEE_MERGE_ID and	-- added 20121218 
				MERGE_ID = @MERGE_ID and					-- added 20121218
				TABLE_NAME = 'VISION' and 
				IS_Duplicate = 0 and 
				Test_Date + coalesce(Modified_Test_Time, Original_Test_Time) in 
				(select Test_Date + test_time from #MRG_VISION where employee_id = @DestinID)

		print '  End VISION: ' + convert(varchar(24), getdate(), 121)

		---------------------------------------------------------------------------------------------------
		------------------------------ XRAY ---------------------------------------------------------------
		---------------------------------------------------------------------------------------------------
		print '  Begin XRAY: ' + convert(varchar(24), getdate(), 121)

		--   120  XRAY                                700581584    PERSONNEL       2  PERSONNEL / XRAY                                             XRAY / PERSONNEL                                            
			truncate table #TEST_ROWS 
				
				
							INSERT #TEST_ROWS(TABLE_NAME, DateTimeConflict, DUPLICATE,EMPLOYEE_ID, TEST_DATE, TEST_TIME, Has_BATCHID) 
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								Select 'XRAY'
										, case when exists (select 1 from XRAY Dest where Dest.EMPLOYEE_ID = @DestinID and 
												Dest.TEST_DATE + Dest.TEST_TIME = T1.TEST_DATE + T1.TEST_TIME) then 1 else 0 end 'DateTimeConflict'
										, 0 as 'DUPLICATE', @SourceID as 'EMPLOYEE_ID', TEST_DATE, TEST_TIME, '1' as Has_BATCHID
									from 
									(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
										Select  --EMPLOYEE_ID, 
												TEST_DATE, TEST_TIME
												--, MOD_USR_NAME, MOD_DATE_TIME
												, BINARY_CHECKSUM(PURPOSE, INSTRUMENT_ID, CLINIC_ID, FOLLOWUP_DUE_DATE, TECHNICIAN_EMPLOYEE_ID
												, FOLLOWUP_DONE_DATE, RADIOLOGIST_EMPLOYEE_ID, RADIOLOGIST_BREADER
												, convert(varchar(max), EVALUATION)
												--, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID
												--, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID
												--, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME
												, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, convert(varchar(max), REVIEW_NOTE)) 'CHKSUM'
										from XRAY where employee_ID = @SourceID
									except 
										Select  --EMPLOYEE_ID, 
												TEST_DATE, TEST_TIME
												--, MOD_USR_NAME, MOD_DATE_TIME
												, BINARY_CHECKSUM(PURPOSE, INSTRUMENT_ID, CLINIC_ID, FOLLOWUP_DUE_DATE, TECHNICIAN_EMPLOYEE_ID
												, FOLLOWUP_DONE_DATE, RADIOLOGIST_EMPLOYEE_ID, RADIOLOGIST_BREADER
												, convert(varchar(max), EVALUATION)
												--, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID
												--, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID
												--, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME
												, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, convert(varchar(max), REVIEW_NOTE)) 'CHKSUM'
										from XRAY where employee_ID = @DestinID) T1
									UNION 
								Select 'XRAY'
										, case when exists (select 1 from XRAY Dest where Dest.EMPLOYEE_ID = @DestinID and 
												Dest.TEST_DATE + Dest.TEST_TIME = T2.TEST_DATE + T2.TEST_TIME) then 1 else 0 end 'DateTimeConflict'
										, 1 as 'DUPLICATE', @SourceID as 'EMPLOYEE_ID', TEST_DATE, TEST_TIME, '1' as Has_BATCHID
									from 
									(	Select  --EMPLOYEE_ID, 
												TEST_DATE, TEST_TIME
												--, MOD_USR_NAME, MOD_DATE_TIME
												, BINARY_CHECKSUM(PURPOSE, INSTRUMENT_ID, CLINIC_ID, FOLLOWUP_DUE_DATE, TECHNICIAN_EMPLOYEE_ID
												, FOLLOWUP_DONE_DATE, RADIOLOGIST_EMPLOYEE_ID, RADIOLOGIST_BREADER
												, convert(varchar(max), EVALUATION)
												--, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID
												--, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID
												--, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME
												, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, convert(varchar(max), REVIEW_NOTE)) 'CHKSUM'
										from XRAY where employee_ID = @SourceID
									INTERSECT  
										Select  --EMPLOYEE_ID, 
												TEST_DATE, TEST_TIME
												--, MOD_USR_NAME, MOD_DATE_TIME
												, BINARY_CHECKSUM(PURPOSE, INSTRUMENT_ID, CLINIC_ID, FOLLOWUP_DUE_DATE, TECHNICIAN_EMPLOYEE_ID
												, FOLLOWUP_DONE_DATE, RADIOLOGIST_EMPLOYEE_ID, RADIOLOGIST_BREADER
												, convert(varchar(max), EVALUATION)
												--, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID
												--, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID
												--, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME
												, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, convert(varchar(max), REVIEW_NOTE)) 'CHKSUM'
										from XRAY where employee_ID = @DestinID) T2 

			--select * from #TEST_ROWS

			declare TEST_Cursor cursor for select TEST_DATE, TEST_TIME
			 from #TEST_ROWS where duplicate = 1

			open TEST_Cursor

			fetch next from TEST_Cursor into @TEST_DATE, @TEST_TIME
			while @@Fetch_status = 0 
				begin 
								set @Duplicate = 1

			--  A     dbo.EXM_ResultAbnormalStatus		
						-- PRINT  'CHECK EXM_ResultAbnormalStatus'
							if @Duplicate = 1 and exists 
								(
		-- select distinct table_ref from kennedy.datapipe_prod.dbo.EXM_ResultAbnormalStatus order by table_ref
		-- select distinct table_ref from TRUMAN.datapipe_test.dbo.EXM_ResultAbnormalStatus order by table_ref
		-- select distinct table_ref from TRUMAN.datapipe_dev.dbo.EXM_ResultAbnormalStatus order by table_ref
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
							 select 1 --, source.*, destin.* 
								from EXM_ResultAbnormalStatus source
								left outer join EXM_ResultAbnormalStatus Destin on 
														source.test_date = destin.test_date
														and source.test_time = destin.test_time
														and source.Table_Ref = Destin.Table_Ref
														and source.Column_Ref = Destin.Column_Ref
														and source.Other_Key3 = Destin.Other_Key3
														and source.Other_Key4 = Destin.Other_Key4
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and source.Table_Ref = 'XRAY'
											and ((DESTIN.employee_id is null) or 
												( 
													BINARY_CHECKSUM(source.StatusDescription, source.created, source.created_by)
													<> BINARY_CHECKSUM(DESTIN.StatusDescription, DESTIN.created, DESTIN.created_by)
												 )))
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE and test_time = @Test_time 

								set @Duplicate = 0
							end



			--  E     dbo.EXM_OptionsXref	
			-- select distinct table_ref from dbo.EXM_OptionsXref order by table_ref
			--	BLOODRESULT CVISIT ECG SPIROMETRY URINERESULT VISION XRAY
						-- PRINT  'CHECK EXM_OptionsXref'
							if @Duplicate = 1 and exists 
								(
		-- select distinct table_ref from kennedy.datapipe_prod.dbo.EXM_OptionsXref order by table_ref
		-- select distinct table_ref from TRUMAN.datapipe_test.dbo.EXM_OptionsXref order by table_ref
		-- select distinct table_ref from TRUMAN.datapipe_dev.dbo.EXM_OptionsXref order by table_ref
		-- BLOODRESULT, CVISIT, ECG, HEARING, ILOX, RESPFIT, SPIROMETRY, URINERESULT, VISION, XRAY
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
							 select 1 --, source.*, destin.* 
								from EXM_OptionsXref source
								left outer join EXM_OptionsXref Destin on 
														source.test_date = destin.test_date
														and source.test_time = destin.test_time
														and source.Table_Ref = Destin.Table_Ref
														and source.OPTION_TYPE = Destin.OPTION_TYPE
														and source.OPTION_ID = Destin.OPTION_ID
														and coalesce(source.Other_Key2, '') = coalesce(Destin.Other_Key2, '')
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and source.Table_Ref = 'XRAY'
											and ((DESTIN.employee_id is null) or 
												(  
													BINARY_CHECKSUM(source.created, source.created_by, source.notes, 
													source.date_start, source.date_stop, source.owner) <> 
													BINARY_CHECKSUM(destin.created, destin.created_by, destin.notes, 
													destin.date_start, destin.date_stop, destin.owner)
												)) )
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE and test_time = @Test_time 

								set @Duplicate = 0
							end



		--   79   XRAYATTCH                           553769030    XRAY            3  PERSONNEL / XRAY / XRAYATTCH                                 XRAYATTCH / XRAY / PERSONNEL                                
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
							 select 1 -- , source.*, destin.* 
								from XRAYATTCH source
								left outer join XRAYATTCH Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid
														and source.TEST_DATE = destin.TEST_DATE
														and source.TEST_TIME = destin.TEST_TIME
		--												and source.page_id =   destin.page_id
														and BINARY_CHECKSUM(source.FILE_SOURCE, source.DESCRIPTION)
														= BINARY_CHECKSUM(DESTIN.FILE_SOURCE, DESTIN.DESCRIPTION)
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) or 
												(
													BINARY_CHECKSUM(convert(varbinary(max), source.INTERNAL_ATTCH))
													<> BINARY_CHECKSUM(convert(varbinary(max), DESTIN.INTERNAL_ATTCH))
												)))
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE and test_time = @Test_time 

								set @Duplicate = 0
							end

		--   80   XRAYBODYPART                        585769144    XRAY            3  PERSONNEL / XRAY / XRAYBODYPART                              XRAYBODYPART / XRAY / PERSONNEL                             
					-- PRINT  'CHECK XRAYBODYPART'
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								select 1 
								from XRAYBODYPART source
								left outer join XRAYBODYPART Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid												
														and source.TEST_DATE		= destin.TEST_DATE
														and source.TEST_TIME		= destin.TEST_TIME
														and source.BODY_PART_ID		= destin.BODY_PART_ID
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null)  
												) )
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE  and test_time = @Test_time 

								set @Duplicate = 0
							end

		--   81   XRAYDIAGNOSIS                       617769258    XRAY            3  PERSONNEL / XRAY / XRAYDIAGNOSIS                             XRAYDIAGNOSIS / XRAY / PERSONNEL                            
					-- PRINT  'CHECK XRAYDIAGNOSIS'
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								select 1 
								from XRAYDIAGNOSIS source
								left outer join XRAYDIAGNOSIS Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid												
														and source.TEST_DATE		= destin.TEST_DATE
														and source.TEST_TIME		= destin.TEST_TIME
														and source.DIAGNOSIS_ID			=   destin.DIAGNOSIS_ID
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) 
												) )
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE  and test_time = @Test_time 

								set @Duplicate = 0
							end

		--   82   XRAYITEM                            649769372    XRAY            3  PERSONNEL / XRAY / XRAYITEM                                  XRAYITEM / XRAY / PERSONNEL                                 
					-- PRINT  'CHECK XRAYITEM'
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								select 1 
								from XRAYITEM source
								left outer join XRAYITEM Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid												
														and source.TEST_DATE		= destin.TEST_DATE
														and source.TEST_TIME		= destin.TEST_TIME
														and source.ITEM_ID			=   destin.ITEM_ID
														and source.MASTER_FORM_ID	=   destin.MASTER_FORM_ID
														and source.USER_FORM_ID		=   destin.USER_FORM_ID	
														and source.EFFECTIVE_DATE	=   destin.EFFECTIVE_DATE
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) or 
												(
													BINARY_CHECKSUM(source.DATA_VALUE) <> BINARY_CHECKSUM(destin.DATA_VALUE)
												)))
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE  and test_time = @Test_time 

								set @Duplicate = 0
							end


		--   83   XRAYNOTE                            681769486    XRAY            3  PERSONNEL / XRAY / XRAYNOTE                                  XRAYNOTE / XRAY / PERSONNEL                                 
						-- PRINT  'CHECK XRAYNOTE'
							if @Duplicate = 1 and exists 
								(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								select 1 
								from XRAYNOTE source
								left outer join XRAYNOTE Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid
														and source.TEST_DATE = destin.TEST_DATE
														and source.TEST_TIME = destin.TEST_TIME
														and source.CREATE_DATE =   destin.CREATE_DATE
														and source.CREATE_TIME =   destin.CREATE_TIME
														and source.USR_NAME_ID =   destin.USR_NAME_ID
									where	source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.test_date = @TEST_DATE 
											and source.TEST_TIME = @TEST_TIME
											and ((DESTIN.employee_id is null) or 
												(
													BINARY_CHECKSUM(convert(varchar(max), source.NOTE), source.NOTE_TYPE)
													<> BINARY_CHECKSUM(convert(varchar(max), destin.NOTE), destin.NOTE_TYPE)
												)) )
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE  and test_time = @Test_time 

								set @Duplicate = 0
							end		

		--   84   XRAYWORKFLOW                        713769600    XRAY            3  PERSONNEL / XRAY / XRAYWORKFLOW 	truncate table #TEST_ROWS 
						-- PRINT  'CHECK XRAYWORKFLOW'
							if @Duplicate = 1 and exists 
								(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
									select 1 --, *
									from XRAYWORKFLOW source
									left outer join XRAYWORKFLOW Destin on 
															source.employee_id = @SourceID
															and destin.employee_id = @destinid
															and source.TEST_DATE = destin.TEST_DATE
															and source.TEST_TIME = destin.TEST_TIME
															and source.WORKFLOW_ID =   destin.WORKFLOW_ID
															and source.MASTER_FORM_ID =   destin.MASTER_FORM_ID
															and source.ORDER_NUM =   destin.ORDER_NUM
										where	source.employee_id = @SourceID
												and coalesce(destin.employee_id, @destinid) = @destinid
												and source.test_date = @TEST_DATE 
												and source.TEST_TIME = @TEST_TIME
												and ((DESTIN.employee_id is null) or 
													(  
														BINARY_CHECKSUM(
														source.GROUP_ACTION, source.USR_NAME_ID, source.CURRENT_RECORD
														, convert(varchar(max), source.NOTE), source.GROUP_ID)
														<> BINARY_CHECKSUM(
														DESTIN.GROUP_ACTION, DESTIN.USR_NAME_ID, DESTIN.CURRENT_RECORD, 
														convert(varchar(max), DESTIN.NOTE), DESTIN.GROUP_ID)	
													)) )
								begin
									update #Test_Rows 
										set duplicate = 0 where test_date = @TEST_DATE  and test_time = @Test_time 

								set @Duplicate = 0
								end

		--  R     dbo.EXM_VendorTestRef
					-- PRINT  'CHECK EXM_VendorTestRef'
		--		select EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH
		--		from EXM_VendorTestRef WHERE employee_ID = @SourceID 
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
							 select 1  --, source.*, destin.* 
								from EXM_VendorTestRef source
									join dbo.EXMCDF_Record_Type RT on source.TestRecordType_ID = RT.ID
								left outer join EXM_VendorTestRef Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid
														and source.record_date = destin.record_date
														and source.record_time = destin.record_time
														and source.TestRecordType_ID =   destin.TestRecordType_ID
														and source.Vendor_ID =   destin.Vendor_ID
														and source.RefType_ID =   destin.RefType_ID
									where	RT.Name = 'XRAY'
											and source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.record_date = @TEST_DATE 
											and source.record_time = @TEST_TIME
											and (
													(DESTIN.employee_id is null) 
												or 
													(
														BINARY_CHECKSUM(source.REF_STR)
														<> BINARY_CHECKSUM(DESTIN.REF_STR)
													)
												)
							)
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE and test_time = @Test_time 

								set @Duplicate = 0
							end

					fetch next from TEST_Cursor into @TEST_DATE, @TEST_TIME

				end 								 

			close TEST_Cursor
			deallocate TEST_Cursor

			------------------------------------------------------------------------------------

		if @SuppressResultSets = 'NO'
			begin
				select * from #Test_ROWS
			end 

			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			while exists (select 1 from #TEST_ROWS  
--									join XRAY TEST on 
--											TEST.EMPLOYEE_ID = @DestinID
--											and TR.TEST_DATE = TEST.TEST_DATE 
--											and coalesce(tr.ALT_TEST_TIME, tr.TEST_TIME) = TEST.TEST_TIME
								where duplicate = 0 and datetimeconflict = 1
									and (#TEST_ROWS.TEST_DATE + coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME)
											in (select TR2.test_Date + coalesce(TR2.ALT_TEST_TIME, TR2.TEST_TIME) from #TEST_ROWS TR2
												where Insert_ID <> #TEST_ROWS.Insert_ID	)										
										or #TEST_ROWS.TEST_DATE + coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME)
											in (select test_Date + test_time from XRAY 
													where EMPLOYEE_ID = @DestinID)
										)
)
			begin
				update #TEST_ROWS
					set ALT_TEST_TIME = dateadd(Minute, 1, coalesce(ALT_TEST_TIME, TEST_TIME))
					from #TEST_ROWS where duplicate = 0 and DateTimeConflict = 1 
--									and (#TEST_ROWS.TEST_DATE + coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME)
--											in (select TR2.test_Date + coalesce(TR2.ALT_TEST_TIME, TR2.TEST_TIME) from #TEST_ROWS TR2
--												where Insert_ID <> #TEST_ROWS.Insert_ID	)										or #TEST_ROWS.TEST_DATE + coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME)
--											in (select test_Date + test_time from XRAY 
--													where EMPLOYEE_ID = @DestinID)
--										)

--						and test_date + coalesce(ALT_TEST_TIME, TEST_TIME) in 
--							(select test_date + test_time from XRAY
--								where employee_id = @Destinid and test_Date = #TEST_ROWS.TEST_DATE)
			END -- while

		if @SuppressResultSets = 'NO'
			begin
				select * from #Test_ROWS
			end 

			-- LOG 
			insert into dbo.EXM_TABLE_MERGE_LOG (EMPLOYEE_MERGE_ID, MERGE_ID, TABLE_NAME, Is_Duplicate, DateTimeConflict, Test_Date, Original_Test_Time, Modified_Test_Time)
				select @EMPLOYEE_MERGE_ID, @MERGE_ID, TABLE_NAME, DUPLICATE, DateTimeConflict, TEST_DATE, TEST_TIME, ALT_TEST_TIME
				from #Test_ROWS

		--   120  XRAY                                700581584    PERSONNEL       2  PERSONNEL / XRAY                                             XRAY / PERSONNEL                                            

			insert into  #MRG_XRAY (EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, PURPOSE, INSTRUMENT_ID, CLINIC_ID, FOLLOWUP_DUE_DATE, TECHNICIAN_EMPLOYEE_ID, FOLLOWUP_DONE_DATE, RADIOLOGIST_EMPLOYEE_ID, RADIOLOGIST_BREADER, EVALUATION, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			select @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE,  coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, MOD_USR_NAME, MOD_DATE_TIME, PURPOSE, INSTRUMENT_ID, CLINIC_ID, FOLLOWUP_DUE_DATE, TECHNICIAN_EMPLOYEE_ID, FOLLOWUP_DONE_DATE, RADIOLOGIST_EMPLOYEE_ID, RADIOLOGIST_BREADER, EVALUATION, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE
			from XRAY TEST
					join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
										and TEST.TEST_DATE = tr.test_date
										and TEST.TEST_TIME = tr.test_time
										and tr.duplicate = 0 	

			------------------------------------------------------------------------------------


		--   79   XRAYATTCH                           553769030    XRAY            3  PERSONNEL / XRAY / XRAYATTCH                                 XRAYATTCH / XRAY / PERSONNEL                                
			INSERT INTO #MRG_XRAYATTCH (EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH
			from dbo.XRAYATTCH TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.TEST_DATE = tr.test_date
											and TEST.TEST_TIME = tr.test_time
											and tr.duplicate = 0 	

		--   80   XRAYBODYPART                        585769144    XRAY            3  PERSONNEL / XRAY / XRAYBODYPART                              XRAYBODYPART / XRAY / PERSONNEL                             
			INSERT INTO #MRG_XRAYBODYPART (EMPLOYEE_ID, TEST_DATE, TEST_TIME, BODY_PART_ID, MOD_USR_NAME, MOD_DATE_TIME)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, BODY_PART_ID, MOD_USR_NAME, MOD_DATE_TIME
			from dbo.XRAYBODYPART TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.TEST_DATE = tr.test_date
											and TEST.TEST_TIME = tr.test_time
											and tr.duplicate = 0 	

		--   81   XRAYDIAGNOSIS                       617769258    XRAY            3  PERSONNEL / XRAY / XRAYDIAGNOSIS                             XRAYDIAGNOSIS / XRAY / PERSONNEL                            
			INSERT INTO #MRG_XRAYDIAGNOSIS (EMPLOYEE_ID, TEST_DATE, TEST_TIME, DIAGNOSIS_ID, MOD_USR_NAME, MOD_DATE_TIME)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, DIAGNOSIS_ID, MOD_USR_NAME, MOD_DATE_TIME
			from dbo.XRAYDIAGNOSIS TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.TEST_DATE = tr.test_date
											and TEST.TEST_TIME = tr.test_time
											and tr.duplicate = 0 	

		--   82   XRAYITEM                            649769372    XRAY            3  PERSONNEL / XRAY / XRAYITEM                                  XRAYITEM / XRAY / PERSONNEL                                 
			INSERT INTO #MRG_XRAYITEM (EMPLOYEE_ID, TEST_DATE, TEST_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE
			from dbo.XRAYITEM TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.TEST_DATE = tr.test_date
											and TEST.TEST_TIME = tr.test_time
											and tr.duplicate = 0 	

		--   83   XRAYNOTE                            681769486    XRAY            3  PERSONNEL / XRAY / XRAYNOTE                                  XRAYNOTE / XRAY / PERSONNEL                                 
			INSERT INTO #MRG_XRAYNOTE (EMPLOYEE_ID, TEST_DATE, TEST_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE, NOTE_TYPE)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE, NOTE_TYPE
			from dbo.XRAYNOTE TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.TEST_DATE = tr.test_date
											and TEST.TEST_TIME = tr.test_time
											and tr.duplicate = 0 	

		--   84   XRAYWORKFLOW                        713769600    XRAY            3  PERSONNEL / XRAY / XRAYWORKFLOW 
			INSERT INTO #MRG_XRAYWORKFLOW (EMPLOYEE_ID, TEST_DATE, TEST_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, NOTE, GROUP_ID)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, NOTE, GROUP_ID
			from dbo.XRAYWORKFLOW TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.TEST_DATE = tr.test_date
											and TEST.TEST_TIME = tr.test_time
											and tr.duplicate = 0 	

			--  A     dbo.EXM_ResultAbnormalStatus		3  PERSONNEL / BLOODSAMPLE / EXM_ResultAbnormalStatus                         EXM_ResultAbnormalStatus / BLOODSAMPLE / PERSONNEL                        
			INSERT INTO #MRG_EXM_ResultAbnormalStatus (Table_Ref, Employee_ID, Test_Date, Test_Time, Column_Ref, Other_Key3, Other_Key4, StatusDescription, created, created_by, MOD_DATE_TIME, MOD_USR_NAME)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT Table_Ref, @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, Column_Ref, Other_Key3, Other_Key4, StatusDescription, created, created_by, MOD_DATE_TIME, MOD_USR_NAME
			from dbo.EXM_ResultAbnormalStatus TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.test_date = tr.test_date
											and TEST.test_time = tr.test_time
											and tr.duplicate = 0 	
						where test.Table_REF = 'XRAY'

			--  E     dbo.EXM_OptionsXref	
			INSERT INTO #MRG_EXM_OptionsXref (EMPLOYEE_ID, TEST_DATE, TEST_TIME, option_type, option_id, table_ref, BATCH_ID, other_key2, created, created_by, MOD_DATE_TIME, MOD_USR_NAME, notes, date_start, date_stop, owner)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, option_type, option_id, table_ref, BATCH_ID, other_key2, created, created_by, MOD_DATE_TIME, MOD_USR_NAME, notes, date_start, date_stop, owner
			from dbo.EXM_OptionsXref TEST
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.test_date = tr.test_date
											and TEST.test_time = tr.test_time
											and tr.duplicate = 0 	
						where	TEST.EMPLOYEE_ID = @SourceID
								and test.Table_REF = 'XRAY'                 

		--  R     dbo.EXM_VendorTestRef	
			INSERT INTO #MRG_EXM_VendorTestRef (TestRecordType_ID, EMPLOYEE_ID, RECORD_DATE, RECORD_TIME, Vendor_ID, RefType_ID, REF_STR, MOD_DATE_TIME, MOD_USR_NAME)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT  TestRecordType_ID, @DestinID as 'EMPLOYEE_ID', TEST.RECORD_DATE, TEST.RECORD_TIME, Vendor_ID, RefType_ID, REF_STR, MOD_DATE_TIME, MOD_USR_NAME
			from dbo.EXM_VendorTestRef TEST
						join dbo.EXMCDF_Record_Type RT on TEST.TestRecordType_ID = RT.ID
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.RECORD_DATE = tr.test_date
											and TEST.RECORD_TIME = tr.test_time
											and tr.duplicate = 0 	
					where RT.Name = 'XRAY'

			-- LOG 
			update dbo.EXM_TABLE_MERGE_LOG
				set Inserted = 1 
				where 
-- fixed 20121218 the error here would have caused other merge log records to be updated.  
				EMPLOYEE_MERGE_ID = @EMPLOYEE_MERGE_ID and	-- added 20121218 
				MERGE_ID = @MERGE_ID and					-- added 20121218
				TABLE_NAME = 'XRAY' and 
				IS_Duplicate = 0 and 
				Test_Date + coalesce(Modified_Test_Time, Original_Test_Time) in 
				(select Test_Date + test_time from #MRG_XRAY where employee_id = @DestinID)

		print '  End XRAY: ' + convert(varchar(24), getdate(), 121)

		---------------------------------------------------------------------------------------------------
		------------------------------ EXM_Clearance ------------------------------------------------------
		---------------------------------------------------------------------------------------------------
		print '  Begin EXM_Clearance: ' + convert(varchar(24), getdate(), 121)

		--   89   EXM_Clearance                       1153491238   PERSONNEL       2  PERSONNEL / EXM_Clearance                                    EXM_Clearance / PERSONNEL                                   
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
			truncate table #TEST_ROWS 
				
				
							INSERT #TEST_ROWS(TABLE_NAME, DateTimeConflict, DUPLICATE,EMPLOYEE_ID, TEST_DATE, TEST_TIME, Has_BATCHID) 
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								Select 'EXM_Clearance'
										, case when exists (select 1 from EXM_Clearance Dest where Dest.EMPLOYEE_ID = @DestinID and 
												Dest.TEST_DATE + Dest.TEST_TIME = T1.TEST_DATE + T1.TEST_TIME) then 1 else 0 end 'DateTimeConflict'
										, 0 as 'DUPLICATE', @SourceID as 'EMPLOYEE_ID', TEST_DATE, TEST_TIME, '1' as Has_BATCHID
									from 
									(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
										Select  --Employee_ID, 
												Test_Date, Test_Time
												, BINARY_CHECKSUM(Review_Category_ID
												--, Mod_Usr_Name, Mod_Date_Time
												--, Org0_Num, Org0_ID, Org1_Num, Org1_ID, Org2_Num, Org2_ID, Org3_Num, Org3_ID, Org4_Num, Org4_ID
												--, Org5_Num, Org5_ID, Org6_Num, Org6_ID, Org7_Num, Org7_ID, Org8_Num, Org8_ID, Org9_Num, Org9_ID
												--, Batch_ID
												, Protocol_ID, Target_Minimum_Level_ID, Level_ID, Review_Responsibility
												, Status, Regulatory_Agency_ID, Date_Initialized, Date_Completed
												, Issue_Display_Format, Expired, Ignore_As_Effective_Clearance
												, Requested_HCP_Contact_Call, Export_Flag, Export_Date
												, Questionnaire_ID, Office_Use_Comments, [Questionnaire_Date_Time], [Client_Oriented_Comments]) 'CHKSUM'
										from EXM_Clearance where employee_ID = @SourceID
									except 
										Select  --Employee_ID, 
												Test_Date, Test_Time
												, BINARY_CHECKSUM(Review_Category_ID
												--, Mod_Usr_Name, Mod_Date_Time
												--, Org0_Num, Org0_ID, Org1_Num, Org1_ID, Org2_Num, Org2_ID, Org3_Num, Org3_ID, Org4_Num, Org4_ID
												--, Org5_Num, Org5_ID, Org6_Num, Org6_ID, Org7_Num, Org7_ID, Org8_Num, Org8_ID, Org9_Num, Org9_ID
												--, Batch_ID
												, Protocol_ID, Target_Minimum_Level_ID, Level_ID, Review_Responsibility
												, Status, Regulatory_Agency_ID, Date_Initialized, Date_Completed
												, Issue_Display_Format, Expired, Ignore_As_Effective_Clearance
												, Requested_HCP_Contact_Call, Export_Flag, Export_Date
												, Questionnaire_ID, Office_Use_Comments, [Questionnaire_Date_Time], [Client_Oriented_Comments]) 'CHKSUM'
										from EXM_Clearance where employee_ID = @DestinID) T1
									UNION 
								Select 'EXM_Clearance'
										, case when exists (select 1 from EXM_Clearance Dest where Dest.EMPLOYEE_ID = @DestinID and 
												Dest.TEST_DATE + Dest.TEST_TIME = T2.TEST_DATE + T2.TEST_TIME) then 1 else 0 end 'DateTimeConflict'
										, 1 as 'DUPLICATE', @SourceID as 'EMPLOYEE_ID', TEST_DATE, TEST_TIME, '1' as Has_BATCHID
									from 
									(	Select  --Employee_ID, 
												Test_Date, Test_Time
												, BINARY_CHECKSUM(Review_Category_ID
												--, Mod_Usr_Name, Mod_Date_Time
												--, Org0_Num, Org0_ID, Org1_Num, Org1_ID, Org2_Num, Org2_ID, Org3_Num, Org3_ID, Org4_Num, Org4_ID
												--, Org5_Num, Org5_ID, Org6_Num, Org6_ID, Org7_Num, Org7_ID, Org8_Num, Org8_ID, Org9_Num, Org9_ID
												--, Batch_ID
												, Protocol_ID, Target_Minimum_Level_ID, Level_ID, Review_Responsibility
												, Status, Regulatory_Agency_ID, Date_Initialized, Date_Completed
												, Issue_Display_Format, Expired, Ignore_As_Effective_Clearance
												, Requested_HCP_Contact_Call, Export_Flag, Export_Date
												, Questionnaire_ID, Office_Use_Comments, [Questionnaire_Date_Time], [Client_Oriented_Comments]) 'CHKSUM'
										from EXM_Clearance where employee_ID = @SourceID
									INTERSECT  
										Select  --Employee_ID, 
												Test_Date, Test_Time
												, BINARY_CHECKSUM(Review_Category_ID
												--, Mod_Usr_Name, Mod_Date_Time
												--, Org0_Num, Org0_ID, Org1_Num, Org1_ID, Org2_Num, Org2_ID, Org3_Num, Org3_ID, Org4_Num, Org4_ID
												--, Org5_Num, Org5_ID, Org6_Num, Org6_ID, Org7_Num, Org7_ID, Org8_Num, Org8_ID, Org9_Num, Org9_ID
												--, Batch_ID
												, Protocol_ID, Target_Minimum_Level_ID, Level_ID, Review_Responsibility
												, Status, Regulatory_Agency_ID, Date_Initialized, Date_Completed
												, Issue_Display_Format, Expired, Ignore_As_Effective_Clearance
												, Requested_HCP_Contact_Call, Export_Flag, Export_Date
												, Questionnaire_ID, Office_Use_Comments, [Questionnaire_Date_Time], [Client_Oriented_Comments]) 'CHKSUM'
										from EXM_Clearance where employee_ID = @DestinID) T2 

			--select * from #TEST_ROWS

		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'

			declare TEST_Cursor cursor for select TEST_DATE, TEST_TIME
			 from #TEST_ROWS where duplicate = 1

			open TEST_Cursor

			fetch next from TEST_Cursor into @TEST_DATE, @TEST_TIME
			while @@Fetch_status = 0 
				begin 
								set @Duplicate = 1


			----------------------------------------------------
			-- RI EXM_MEDICALREVIEWISSUES
							if @Duplicate = 1 and exists 
								(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								 select 1 -- , source.*, destin.* 
									from EXM_MEDICALREVIEWISSUES source
										join EXM_CLEARANCE SourceClear on 
															source.employee_id = SourceClear.employee_id
															and source.TEST_DATE = SourceClear.TEST_DATE
															and source.TEST_TIME = SourceClear.TEST_TIME
															and source.review_category_id = SourceClear.review_category_id
									left outer join EXM_MEDICALREVIEWISSUES Destin 
										join EXM_CLEARANCE DestinClear on 
															Destin.employee_id = DestinClear.employee_id
															and Destin.TEST_DATE = DestinClear.TEST_DATE
															and Destin.TEST_TIME = DestinClear.TEST_TIME
															and Destin.review_category_id = DestinClear.review_category_id
											on 
															source.employee_id = @SourceID
															and destin.employee_id = @destinid
															and source.TEST_DATE = destin.TEST_DATE
															and source.TEST_TIME = destin.TEST_TIME
															and source.TYPE_ID = destin.TYPE_ID
															and source.LEVEL_ID = destin.LEVEL_ID
											
										where	source.employee_id = @SourceID
												and coalesce(destin.employee_id, @destinid) = @destinid
												and source.test_date = @TEST_DATE 
												and source.TEST_TIME = @TEST_TIME
												and ((DESTIN.employee_id is null) or 
													(  
														BINARY_CHECKSUM(source.Clearance_Issue_Result_Name, source.Clearance_Issue_Result, 
														source.Clearance_Print_Flag, source.Clearance_Print_Flag, source.Clearance_Effective_Level_Flag, 
														source.Hearing_Ears_Affected, source.Date_Created, source.Name_Creator, source.Clearance_Rule_Type)
														<> BINARY_CHECKSUM(destin.Clearance_Issue_Result_Name, destin.Clearance_Issue_Result, 
														destin.Clearance_Print_Flag, destin.Clearance_Print_Flag, destin.Clearance_Effective_Level_Flag, 
														destin.Hearing_Ears_Affected, destin.Date_Created, destin.Name_Creator, destin.Clearance_Rule_Type)
													)))
								begin
									update #Test_Rows 
										set duplicate = 0 where test_date = @TEST_DATE and test_time = @Test_time 

								set @Duplicate = 0
								end
			
			
			
			-- RF EXM_MEDICALREVIEWFINDINGS
							if @Duplicate = 1 and exists 
								(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
								 select 1 --, source.*, destin.* 
									from EXM_MEDICALREVIEWFINDINGS source
										join EXM_CLEARANCE SourceClear on 
															source.employee_id = SourceClear.employee_id
															and source.TEST_DATE = SourceClear.TEST_DATE
															and source.TEST_TIME = SourceClear.TEST_TIME
															and source.review_category_id = SourceClear.review_category_id
									left outer join EXM_MEDICALREVIEWFINDINGS Destin 
										join EXM_CLEARANCE DestinClear on 
															Destin.employee_id = DestinClear.employee_id
															and Destin.TEST_DATE = DestinClear.TEST_DATE
															and Destin.TEST_TIME = DestinClear.TEST_TIME
															and Destin.review_category_id = DestinClear.review_category_id
												on 
															source.employee_id = @SourceID
															and destin.employee_id = @destinid
															and source.TEST_DATE = destin.TEST_DATE
															and source.TEST_TIME = destin.TEST_TIME
															and source.Review_Category_ID = destin.Review_Category_ID
															and source.Review_Issue_ID = destin.Review_Issue_ID
										where	source.employee_id = @SourceID
												and coalesce(destin.employee_id, @destinid) = @destinid
												and source.test_date = @TEST_DATE 
												and source.TEST_TIME = @TEST_TIME
												and ((DESTIN.employee_id is null) or 
													(  
														BINARY_CHECKSUM(SOURCE.Reviewer_Name, SOURCE.Review_Date, SOURCE.Reviewer_Role, SOURCE.Review_Action
														, SOURCE.Review_Status, SOURCE.ReviewComments, SOURCE.Clearance_Effective_Level_Flag
														, SOURCE.Clearance_Not_Reached, SOURCE.Date_Created, SOURCE.Name_Creator)
														<> BINARY_CHECKSUM(DESTIN.Reviewer_Name, DESTIN.Review_Date, DESTIN.Reviewer_Role, DESTIN.Review_Action
														, DESTIN.Review_Status, DESTIN.ReviewComments, DESTIN.Clearance_Effective_Level_Flag
														, DESTIN.Clearance_Not_Reached, DESTIN.Date_Created, DESTIN.Name_Creator)
													)))
								begin
									update #Test_Rows 
										set duplicate = 0 where test_date = @TEST_DATE and test_time = @Test_time 

								set @Duplicate = 0
								end



		--  R     dbo.EXM_VendorTestRef
					-- PRINT  'CHECK EXM_VendorTestRef'
		--		select EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH
		--		from EXM_VendorTestRef WHERE employee_ID = @SourceID 
						if @Duplicate = 1 and exists 
							(
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302';declare @Test_date datetime, @test_Time datetime; set @test_date = '2002-04-11 00:00:00.000';set @test_time = '1900-01-01 00:00:00.000'
							 select 1  --, source.*, destin.* 
								from EXM_VendorTestRef source
									join dbo.EXMCDF_Record_Type RT on source.TestRecordType_ID = RT.ID
								left outer join EXM_VendorTestRef Destin on 
														source.employee_id = @SourceID
														and destin.employee_id = @destinid
														and source.record_date = destin.record_date
														and source.record_time = destin.record_time
														and source.TestRecordType_ID =   destin.TestRecordType_ID
														and source.Vendor_ID =   destin.Vendor_ID
														and source.RefType_ID =   destin.RefType_ID
									where	RT.Name = 'EXM_Clearance'
											and source.employee_id = @SourceID
											and coalesce(destin.employee_id, @destinid) = @destinid
											and source.record_date = @TEST_DATE 
											and source.record_time = @TEST_TIME
											and (
													(DESTIN.employee_id is null) 
												or 
													(
														BINARY_CHECKSUM(source.REF_STR)
														<> BINARY_CHECKSUM(DESTIN.REF_STR)
													)
												)
							)
							begin
								update #Test_Rows 
									set duplicate = 0 where test_date = @TEST_DATE and test_time = @Test_time 

								set @Duplicate = 0
							end

			----------------------------------------------------

					fetch next from TEST_Cursor into @TEST_DATE, @TEST_TIME

				end 								 

			close TEST_Cursor
			deallocate TEST_Cursor

			------------------------------------------------------------------------------------

		if @SuppressResultSets = 'NO'
			begin
				select * from #Test_ROWS
			end 

			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			while exists (select 1 from #TEST_ROWS  
--									join EXM_Clearance TEST on 
--											TEST.EMPLOYEE_ID = @DestinID
--											and TR.TEST_DATE = TEST.TEST_DATE 
--											and coalesce(tr.ALT_TEST_TIME, tr.TEST_TIME) = TEST.TEST_TIME
								where duplicate = 0 and datetimeconflict = 1
									and (#TEST_ROWS.TEST_DATE + coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME)
											in (select TR2.test_Date + coalesce(TR2.ALT_TEST_TIME, TR2.TEST_TIME) from #TEST_ROWS TR2
												where Insert_ID <> #TEST_ROWS.Insert_ID	)										or #TEST_ROWS.TEST_DATE + coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME)
											in (select test_Date + test_time from EXM_Clearance 
													where EMPLOYEE_ID = @DestinID)
										)
							)
			begin
				update #TEST_ROWS
					set ALT_TEST_TIME = dateadd(Minute, 1, coalesce(ALT_TEST_TIME, TEST_TIME))
					from #TEST_ROWS where duplicate = 0 and DateTimeConflict = 1 
--									and (#TEST_ROWS.TEST_DATE + coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME)
--											in (select TR2.test_Date + coalesce(TR2.ALT_TEST_TIME, TR2.TEST_TIME) from #TEST_ROWS TR2
--												where Insert_ID <> #TEST_ROWS.Insert_ID	)										or #TEST_ROWS.TEST_DATE + coalesce(#TEST_ROWS.ALT_TEST_TIME, #TEST_ROWS.TEST_TIME)
--											in (select test_Date + test_time from EXM_Clearance 
--													where EMPLOYEE_ID = @DestinID)
--										)

--						and test_date + coalesce(ALT_TEST_TIME, TEST_TIME) in 
--							(select test_date + test_time from EXM_Clearance
--								where employee_id = @Destinid and test_Date = #TEST_ROWS.TEST_DATE)
			END -- while

		if @SuppressResultSets = 'NO'
			begin
				select * from #Test_ROWS
			end 

			-- LOG 
			insert into dbo.EXM_TABLE_MERGE_LOG (EMPLOYEE_MERGE_ID, MERGE_ID, TABLE_NAME, Is_Duplicate, DateTimeConflict, Test_Date, Original_Test_Time, Modified_Test_Time)
				select @EMPLOYEE_MERGE_ID, @MERGE_ID, TABLE_NAME, DUPLICATE, DateTimeConflict, TEST_DATE, TEST_TIME, ALT_TEST_TIME
				from #Test_ROWS

		--   89   EXM_Clearance                       1153491238   PERSONNEL       2  PERSONNEL / EXM_Clearance                                    EXM_Clearance / PERSONNEL                                   
			insert into  EXM_Clearance (Employee_ID, Test_Date, Test_Time, Review_Category_ID, Mod_Usr_Name, Mod_Date_Time, Org0_Num, Org0_ID, Org1_Num, Org1_ID, Org2_Num, Org2_ID, Org3_Num, Org3_ID, Org4_Num, Org4_ID, Org5_Num, Org5_ID, Org6_Num, Org6_ID, Org7_Num, Org7_ID, Org8_Num, Org8_ID, Org9_Num, Org9_ID, Batch_ID, Protocol_ID, Target_Minimum_Level_ID, Level_ID, Review_Responsibility, Status, Regulatory_Agency_ID, Date_Initialized, Date_Completed, Issue_Display_Format, Expired, Ignore_As_Effective_Clearance, Requested_HCP_Contact_Call, Export_Flag, Export_Date, Questionnaire_ID, Office_Use_Comments)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			select @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE,  coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
			, TEST.Review_Category_ID, TEST.Mod_Usr_Name, TEST.Mod_Date_Time, TEST.Org0_Num, TEST.Org0_ID, TEST.Org1_Num, TEST.Org1_ID, TEST.Org2_Num, TEST.Org2_ID, TEST.Org3_Num, TEST.Org3_ID, TEST.Org4_Num, TEST.Org4_ID, TEST.Org5_Num, TEST.Org5_ID, TEST.Org6_Num, TEST.Org6_ID, TEST.Org7_Num, TEST.Org7_ID, TEST.Org8_Num, TEST.Org8_ID, TEST.Org9_Num, TEST.Org9_ID, TEST.Batch_ID, TEST.Protocol_ID, TEST.Target_Minimum_Level_ID, TEST.Level_ID, TEST.Review_Responsibility, TEST.Status, TEST.Regulatory_Agency_ID, TEST.Date_Initialized, TEST.Date_Completed, TEST.Issue_Display_Format, TEST.Expired, TEST.Ignore_As_Effective_Clearance, TEST.Requested_HCP_Contact_Call, TEST.Export_Flag, TEST.Export_Date, TEST.Questionnaire_ID, TEST.Office_Use_Comments
			from EXM_Clearance TEST
				join EXM_CLEARANCE SourceClear on 
									TEST.employee_id = SourceClear.employee_id
									and TEST.TEST_DATE = SourceClear.TEST_DATE
									and TEST.TEST_TIME = SourceClear.TEST_TIME
									and TEST.review_category_id = SourceClear.review_category_id
					join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
										and TEST.TEST_DATE = tr.test_date
										and TEST.TEST_TIME = tr.test_time
										and tr.duplicate = 0 	
						order by 2,3,4
			--------------------------------------------------
				-- RI  EXM_MEDICALREVIEWISSUES
				INSERT INTO #MRG_EXM_MEDICALREVIEWISSUES (Employee_ID, Test_Date, Test_Time, Review_Category_ID, Type_ID, Level_ID, Clearance_Issue_Result_Name, Clearance_Issue_Result, Clearance_Print_Flag, Clearance_Effective_Level_Flag, Hearing_Ears_Affected, Date_Created, Name_Creator, Clearance_Rule_Type)
				-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
				SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
				, TEST.Review_Category_ID, TEST.Type_ID, TEST.Level_ID, TEST.Clearance_Issue_Result_Name, TEST.Clearance_Issue_Result, TEST.Clearance_Print_Flag, TEST.Clearance_Effective_Level_Flag, TEST.Hearing_Ears_Affected, TEST.Date_Created, TEST.Name_Creator, TEST.Clearance_Rule_Type
				from dbo.EXM_MEDICALREVIEWISSUES TEST
				join EXM_CLEARANCE SourceClear on 
									TEST.employee_id = SourceClear.employee_id
									and TEST.TEST_DATE = SourceClear.TEST_DATE
									and TEST.TEST_TIME = SourceClear.TEST_TIME
									and TEST.review_category_id = SourceClear.review_category_id
							join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
												and TEST.test_date = tr.test_date
												and TEST.test_time = tr.test_time
												and tr.duplicate = 0 	
							where	TEST.EMPLOYEE_ID = @SourceID

			
				-- RF  EXM_MEDICALREVIEWFINDINGS
				INSERT INTO #MRG_EXM_MEDICALREVIEWFINDINGS (Employee_ID, Test_Date, Test_Time, Review_Category_ID, Review_Issue_ID, Reviewer_Name, Review_Date, Reviewer_Role, Review_Action, Review_Status, ReviewComments, Clearance_Effective_Level_Flag, Clearance_Not_Reached, Date_Created, Name_Creator)
				-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
				SELECT @DestinID as 'EMPLOYEE_ID', TEST.TEST_DATE, coalesce(TR.ALT_TEST_TIME, TR.TEST_TIME) as 'TEST_TIME'
				, TEST.Review_Category_ID, TEST.Review_Issue_ID, TEST.Reviewer_Name, TEST.Review_Date, TEST.Reviewer_Role, TEST.Review_Action, TEST.Review_Status, TEST.ReviewComments, TEST.Clearance_Effective_Level_Flag, TEST.Clearance_Not_Reached, TEST.Date_Created, TEST.Name_Creator
				from dbo.EXM_MEDICALREVIEWFINDINGS TEST
				join EXM_CLEARANCE SourceClear on 
									TEST.employee_id = SourceClear.employee_id
									and TEST.TEST_DATE = SourceClear.TEST_DATE
									and TEST.TEST_TIME = SourceClear.TEST_TIME
									and TEST.review_category_id = SourceClear.review_category_id
							join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
												and TEST.test_date = tr.test_date
												and TEST.test_time = tr.test_time
												and tr.duplicate = 0 	
							where	TEST.EMPLOYEE_ID = @SourceID

		--  R     dbo.EXM_VendorTestRef	
			INSERT INTO #MRG_EXM_VendorTestRef (TestRecordType_ID, EMPLOYEE_ID, RECORD_DATE, RECORD_TIME, Vendor_ID, RefType_ID, REF_STR, MOD_DATE_TIME, MOD_USR_NAME)
			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
			SELECT  TestRecordType_ID, @DestinID as 'EMPLOYEE_ID', TEST.RECORD_DATE, TEST.RECORD_TIME, Vendor_ID, RefType_ID, REF_STR, MOD_DATE_TIME, MOD_USR_NAME
			from dbo.EXM_VendorTestRef TEST
						join dbo.EXMCDF_Record_Type RT on TEST.TestRecordType_ID = RT.ID
						join #TEST_ROWS TR on TEST.EMPLOYEE_ID = @SourceID
											and TEST.RECORD_DATE = tr.test_date
											and TEST.RECORD_TIME = tr.test_time
											and tr.duplicate = 0 	
					where RT.Name = 'EXM_Clearance'

			-- LOG 
			update dbo.EXM_TABLE_MERGE_LOG
				set Inserted = 1 
				where 
-- fixed 20121218 the error here would have caused other merge log records to be updated.  
				EMPLOYEE_MERGE_ID = @EMPLOYEE_MERGE_ID and	-- added 20121218 
				MERGE_ID = @MERGE_ID and					-- added 20121218
				TABLE_NAME = 'EXM_Clearance' and 
				IS_Duplicate = 0 and 
				Test_Date + coalesce(Modified_Test_Time, Original_Test_Time) in 
				(select Test_Date + test_time from #MRG_EXM_Clearance where employee_id = @DestinID)

		print '  End EXM_Clearance: ' + convert(varchar(24), getdate(), 121)

		---------------------------------------------------------------------------------------------------
		------------------------------ EXMPGM_Pers_PersonnelGroup -----------------------------------------
		---------------------------------------------------------------------------------------------------
		TRUNCATE TABLE #EXMPGM_ROWS 
				
			INSERT #EXMPGM_ROWS(TABLE_NAME, DateTimeConflict, DUPLICATE, EMPLOYEE_ID, START_DATE, END_DATE) 
				SELECT	'EXMPGM_Pers_PersonnelGroup'
						, CASE WHEN EXISTS (SELECT 1 
											FROM dbo.EXMPGM_Pers_PersonnelGroup Dest 
											WHERE Dest.EMPLOYEE_ID = @DestinID 
												AND Dest.Start_Date = T1.START_DATE
												AND Dest.End_Date = T1.END_DATE) THEN 1 ELSE 0 END 'DateTimeConflict'
						, 0				AS 'DUPLICATE'
						, @SourceID		AS 'EMPLOYEE_ID'
						, T1.START_DATE
						, T1.END_DATE
					FROM 
					(
						SELECT	Start_Date AS START_DATE
								, End_Date AS END_DATE
								, BINARY_CHECKSUM(EMPLOYEE_ID, GROUP_ID, Date_Created, Created_By, Deleted, Deleted_Date, MOD_USR_NAME, MOD_DATE_TIME) 'CHKSUM'
						FROM dbo.EXMPGM_Pers_PersonnelGroup 
						WHERE EMPLOYEE_ID = @SourceID
					
						EXCEPT

						SELECT  Start_Date AS START_DATE
								, End_Date AS END_DATE
								, BINARY_CHECKSUM(EMPLOYEE_ID, GROUP_ID, Date_Created, Created_By, Deleted, Deleted_Date, MOD_USR_NAME, MOD_DATE_TIME) 'CHKSUM'
						FROM dbo.EXMPGM_Pers_PersonnelGroup 
						WHERE EMPLOYEE_ID = @DestinID
					) T1

				UNION 
				SELECT 'EXMPGM_Pers_PersonnelGroup'
						, CASE WHEN EXISTS (SELECT 1 
											FROM dbo.EXMPGM_Pers_PersonnelGroup Dest 
											WHERE Dest.EMPLOYEE_ID = @DestinID 
												AND Dest.Start_Date = T2.START_DATE
												AND Dest.End_Date = T2.END_DATE) THEN 1 ELSE 0 END 'DateTimeConflict'
						, 1 AS 'DUPLICATE'
						, @SourceID AS 'EMPLOYEE_ID'
						, T2.START_DATE
						, T2.END_DATE
					FROM 
					(
						SELECT  Start_Date AS START_DATE
								, End_Date AS END_DATE
								, BINARY_CHECKSUM(EMPLOYEE_ID, GROUP_ID, Date_Created, Created_By, Deleted, Deleted_Date, MOD_USR_NAME, MOD_DATE_TIME) 'CHKSUM'
						FROM dbo.EXMPGM_Pers_PersonnelGroup 
						WHERE EMPLOYEE_ID = @SourceID
							
						INTERSECT  
					
						SELECT  Start_Date AS START_DATE
								, End_Date AS END_DATE
								, BINARY_CHECKSUM(EMPLOYEE_ID, GROUP_ID, Date_Created, Created_By, Deleted, Deleted_Date, MOD_USR_NAME, MOD_DATE_TIME) 'CHKSUM'
						FROM dbo.EXMPGM_Pers_PersonnelGroup 
						WHERE EMPLOYEE_ID = @DestinID
					) T2

		--SELECT * FROM #TEST_ROWS

		DECLARE TEST_CURSOR CURSOR FOR	SELECT START_DATE, END_DATE
										FROM #EXMPGM_ROWS 
										WHERE DUPLICATE = 1
		OPEN TEST_CURSOR

		FETCH NEXT FROM TEST_CURSOR INTO @START_DATE, @END_DATE
		WHILE @@FETCH_status = 0 
			BEGIN 
				SET @Duplicate = 1 
					IF @Duplicate = 1 AND EXISTS 
						(
							SELECT 1
							FROM dbo.EXMPGM_Exam_Cycle Source
								LEFT OUTER JOIN dbo.EXMPGM_Exam_Cycle Destin ON Source.Group_ID = Destin.Group_ID
							WHERE Source.EMPLOYEE_ID = @SourceID
								AND COALESCE(Destin.EMPLOYEE_ID, @Destinid) = @Destinid
								AND Source.Start_Date = @START_DATE 
								AND Source.End_Date = @END_DATE 
								AND (Destin.employee_id IS NULL
									OR (BINARY_CHECKSUM(Source.Definition_Type, Source.Org2_ID, Source.Org9_ID, Source.Group_ID, Source.TEST_ID, Source.Years, Source.Months,Source.Days
														, Source.DefaultScheduleWindowDays, Source.Date_Created, Source.Created_By, Source.Deleted, Source.Deleted_Date, Source. MOD_USR_NAME, Source.MOD_DATE_TIME)
										<> BINARY_CHECKSUM(Destin.Definition_Type, Destin.Org2_ID, Destin.Org9_ID, Destin.Group_ID, Destin.TEST_ID, Destin.Years, Destin.Months,Destin.Days
															, Destin.DefaultScheduleWindowDays, Destin.Date_Created, Destin.Created_By, Destin.Deleted, Destin.Deleted_Date, Destin. MOD_USR_NAME, Destin.MOD_DATE_TIME)))
						)
							BEGIN
								UPDATE #EXMPGM_ROWS 
								SET DUPLICATE = 0 
								WHERE START_DATE = @START_DATE
									AND END_DATE = @END_DATE

								SET @Duplicate = 0
							END

					IF @Duplicate = 1 AND EXISTS 
						(
							SELECT 1
							FROM dbo.EXMPGM_Required_Exam Source
								LEFT OUTER JOIN dbo.EXMPGM_Required_Exam Destin ON Source.Group_ID = Destin.Group_ID
							WHERE Source.EMPLOYEE_ID = @SourceID
								AND COALESCE(Destin.EMPLOYEE_ID, @Destinid) = @Destinid
								AND Source.Start_Date = @TEST_DATE 
								AND Source.End_Date = @END_DATE 
								AND (Destin.EMPLOYEE_ID IS NULL
									OR (BINARY_CHECKSUM(Source.Definition_Type, Source.org2_id, Source.org9_id, Source.GROUP_ID, Source.Requirement_Type, Source.Requirement_ID
														, Source.Exclusive, Source.Date_Created, Source.Created_By, Source.Deleted, Source.Deleted_Date, Source.MOD_USR_NAME, Source.MOD_DATE_TIME)
										<> BINARY_CHECKSUM(Destin.Definition_Type, Destin.org2_id, Destin.org9_id, Destin.GROUP_ID, Destin.Requirement_Type, Destin.Requirement_ID
															, Destin.Exclusive, Destin.Date_Created, Destin.Created_By, Destin.Deleted, Destin.Deleted_Date, Destin.MOD_USR_NAME, Destin.MOD_DATE_TIME)))
						)
							BEGIN
								UPDATE #EXMPGM_ROWS 
								SET DUPLICATE = 0 
								WHERE START_DATE = @START_DATE
									AND END_DATE = @END_DATE

								SET @Duplicate = 0
							END

				FETCH NEXT FROM TEST_CURSOR INTO @START_DATE, @END_DATE
			END 								 

		CLOSE TEST_CURSOR
		DEALLOCATE TEST_CURSOR

		IF @SuppressResultSets = 'NO'
			BEGIN
				SELECT * FROM #EXMPGM_ROWS
			END 
			WHILE EXISTS (
				SELECT 1 
				FROM #EXMPGM_ROWS T
				WHERE DUPLICATE = 0 
					AND DateTimeConflict = 1
					AND (COALESCE(T.ALT_START_DATE, T.START_DATE) IN (SELECT COALESCE(TR2.ALT_START_DATE, TR2.START_DATE) FROM #EXMPGM_ROWS TR2 WHERE INSERT_ID <> T.INSERT_ID)
						OR COALESCE(T.ALT_START_DATE, T.START_DATE) IN (SELECT START_DATE FROM dbo.EXMPGM_Pers_PersonnelGroup WHERE EMPLOYEE_ID = @DestinID))
						
						)
				BEGIN
					UPDATE T
					SET ALT_START_DATE = DATEADD(MINUTE, 1, CONVERT(DATETIME, CONVERT(VARCHAR(16), COALESCE(ALT_START_DATE, START_DATE), 100)))
					FROM #EXMPGM_ROWS T
					WHERE DUPLICATE = 0 
						AND DateTimeConflict = 1 

				END -- while

		IF @SuppressResultSets = 'NO'
			BEGIN
				SELECT * FROM #EXMPGM_ROWS
			END 

			INSERT INTO dbo.EXM_TABLE_MERGE_LOG (EMPLOYEE_MERGE_ID, MERGE_ID, TABLE_NAME, IS_Duplicate, DateTimeConflict, Test_Date, Original_Test_Time, Modified_Test_Time)
				SELECT @EMPLOYEE_MERGE_ID, @MERGE_ID, TABLE_NAME, DUPLICATE, DateTimeConflict, START_DATE, END_DATE, ALT_START_DATE
				FROM #EXMPGM_ROWS

			INSERT INTO  #MRG_EXMPGM_Pers_PersonnelGroup 
						(EMPLOYEE_ID, GROUP_ID, Start_Date, End_Date, Date_Created, Created_By, Deleted, Deleted_Date, MOD_USR_NAME, MOD_DATE_TIME)
				SELECT	@DestinID AS 'EMPLOYEE_ID', TEST.GROUP_ID, TEST.Start_Date, TEST.End_Date, TEST.Date_Created, TEST.Created_By, TEST.Deleted, TEST.Deleted_Date, TEST.MOD_USR_NAME, TEST.MOD_DATE_TIME
				FROM dbo.EXMPGM_Pers_PersonnelGroup TEST
					JOIN #EXMPGM_ROWS TR ON TEST.EMPLOYEE_ID = @SourceID
										AND TEST.Start_Date = TR.START_DATE
										AND TEST.End_Date = TR.END_DATE
										AND TR.DUPLICATE = 0 
										
			INSERT INTO  #MRG_EXMPGM_Exam_Cycle
						(Definition_Type, Org2_ID, Org9_ID, Group_ID, EMPLOYEE_ID, TEST_ID, Years, Months, Days, DefaultScheduleWindowDays, Start_Date, End_Date, Date_Created, Created_By, Deleted, Deleted_Date, MOD_USR_NAME, MOD_DATE_TIME)
				SELECT	TEST.Definition_Type, TEST.Org2_ID, TEST.Org9_ID, TEST.GROUP_ID,@DestinID AS 'EMPLOYEE_ID', TEST.TEST_ID
						, TEST.Years, TEST.Months, TEST.Days, TEST.DefaultScheduleWindowDays, TEST.Start_Date, TEST.End_Date, TEST.Date_Created, TEST.Created_By, TEST.Deleted, TEST.Deleted_Date, TEST.MOD_USR_NAME, TEST.MOD_DATE_TIME
				FROM dbo.EXMPGM_Exam_Cycle TEST
					JOIN #EXMPGM_ROWS TR ON TEST.EMPLOYEE_ID = @SourceID
										AND TEST.Start_Date = TR.START_DATE
										AND TEST.End_Date = TR.END_DATE
										AND TR.DUPLICATE = 0 

			INSERT INTO  #MRG_EXMPGM_Required_Exam
						(Definition_Type, org2_id, org9_id, GROUP_ID, EMPLOYEE_ID, Requirement_Type, Requirement_ID, Exclusive, Start_Date, End_Date, Date_Created, Created_By, Deleted, Deleted_Date, MOD_USR_NAME, MOD_DATE_TIME)
				SELECT	TEST.Definition_Type, TEST.org2_id, TEST.org9_id, TEST.GROUP_ID, @DestinID AS 'EMPLOYEE_ID'
						, TEST.Requirement_Type, TEST.Requirement_ID, TEST.Exclusive, TEST.Start_Date, TEST.End_Date, TEST.Date_Created, TEST.Created_By, TEST.Deleted, TEST.Deleted_Date,TEST. MOD_USR_NAME, TEST.MOD_DATE_TIME
				FROM dbo.EXMPGM_Required_Exam TEST
					JOIN #EXMPGM_ROWS TR ON TEST.EMPLOYEE_ID = @SourceID
										AND TEST.Start_Date = TR.START_DATE
										AND TEST.End_Date = TR.END_DATE
										AND TR.DUPLICATE = 0 

			UPDATE dbo.EXM_TABLE_MERGE_LOG
				SET Inserted = 1 
				WHERE EMPLOYEE_MERGE_ID = @EMPLOYEE_MERGE_ID 
					AND	MERGE_ID = @MERGE_ID 
					AND	TABLE_NAME = 'EXMPGM_Pers_PersonnelGroup'
					AND IS_Duplicate = 0 
					AND Test_Date IN (	SELECT Start_Date
										FROM #MRG_EXMPGM_Pers_PersonnelGroup 
										WHERE employee_id = @DestinID
									)

		print '  END EXMPGM: ' + CONVERT(VARCHAR(24), GETDATE(), 121)

		---------------------------------------------------------------------------------------------------
		------------------------------ DIRECT TO PERSONNEL ------------------------------------------------
		---------------------------------------------------------------------------------------------------

		-- EMPTY / NOT USED AT THIS TIME:
		----------------------------------------------
		--   98   INJURYILLNESS                       1815729571   PERSONNEL       2  PERSONNEL / INJURYILLNESS                                    INJURYILLNESS / PERSONNEL                                   
		--   99   INSTRACTIVITY                       1550628567   PERSONNEL       2  PERSONNEL / INSTRACTIVITY                                    INSTRACTIVITY / PERSONNEL                                   
		--   100  INSTRCOGPERSON                      1630628852   PERSONNEL       2  PERSONNEL / INSTRCOGPERSON                                   INSTRCOGPERSON / PERSONNEL                                  
		--   121  EXM_ProductionStatus                1715589250   NULL            1  EXM_ProductionStatus                                         EXM_ProductionStatus                                        

		-- HANDLED PREVIOUSLY:
		----------------------------------------------
		--   90   EXM_MedicalReviewFindings           1521492549   PERSONNEL       2  PERSONNEL / EXM_MedicalReviewFindings                        EXM_MedicalReviewFindings / PERSONNEL                       
		--   91   EXM_MedicalReviewIssues             1359395962   PERSONNEL       2  PERSONNEL / EXM_MedicalReviewIssues                          EXM_MedicalReviewIssues / PERSONNEL                         
		--   92   EXM_OptionsXref                     429296639    PERSONNEL       2  PERSONNEL / EXM_OptionsXref                                  EXM_OptionsXref / PERSONNEL                                 
		--   93   EXM_ResultAbnormalStatus            1697493176   PERSONNEL       2  PERSONNEL / EXM_ResultAbnormalStatus                         EXM_ResultAbnormalStatus / PERSONNEL                        


		-- Do Nothing -- Let source records delete:
		----------------------------------------------

		--   123  EXM_RuleLogTemplateTable            2128778691   NULL            1  EXM_RuleLogTemplateTable                                     EXM_RuleLogTemplateTable                                    
		--      EXM_RuleLogTemplateTable will be dropped

		--   103  ORGCONTACT                          1175675236   PERSONNEL       2  PERSONNEL / ORGCONTACT                                       ORGCONTACT / PERSONNEL                                      
		--   104  ORGINFOCOGPERSON                    1351675863   PERSONNEL       2  PERSONNEL / ORGINFOCOGPERSON                                 ORGINFOCOGPERSON / PERSONNEL                                

		--   110  PERSSALARY                          2135678656   PERSONNEL       2  PERSONNEL / PERSSALARY                                       PERSSALARY / PERSONNEL                                      
		--   111  PERSSKILL                           20195122     PERSONNEL       2  PERSONNEL / PERSSKILL                                        PERSSKILL / PERSONNEL                                       

		-- MERGE
		----------------------------------------------


		--   107  PERSJOB                             1655676946   PERSONNEL       2  PERSONNEL / PERSJOB                                          PERSJOB / PERSONNEL                                         

		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
		print '  Begin PERSJOB: ' + convert(varchar(24), getdate(), 121)

				INSERT INTO #MRG_PERSJOB (EMPLOYEE_ID, JOB_ID, VALID_START_DATE, FROM_DATE, MOD_USR_NAME, MOD_DATE_TIME, TO_DATE, PCNT)
				-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
				SELECT @DestinID as 'EMPLOYEE_ID' 
					, source.JOB_ID, source.VALID_START_DATE, source.FROM_DATE, source.MOD_USR_NAME, source.MOD_DATE_TIME, source.TO_DATE, source.PCNT
				from PERSJOB source
				left outer join PERSJOB Destin on 
										source.employee_id			= @SourceID
										and destin.employee_id		= @destinid												
										and source.FROM_DATE		=   destin.FROM_DATE
					where	source.employee_id = @SourceID
							and coalesce(destin.employee_id, @destinid) = @destinid
							and DESTIN.employee_id is null 

		--   109  PERSPOSITION                        2103678542   PERSONNEL       2  PERSONNEL / PERSPOSITION                                     PERSPOSITION / PERSONNEL                                    
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
		print '  Begin PERSPOSITION: ' + convert(varchar(24), getdate(), 121)

				INSERT INTO #MRG_PERSPOSITION (EMPLOYEE_ID, POSITION_ID, VALID_START_DATE, FROM_DATE, MOD_USR_NAME, MOD_DATE_TIME, TO_DATE, PCNT)
				-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
				SELECT @DestinID as 'EMPLOYEE_ID' 
						, source.POSITION_ID, source.VALID_START_DATE, source.FROM_DATE, source.MOD_USR_NAME, source.MOD_DATE_TIME, source.TO_DATE, source.PCNT
				from PERSPOSITION source
				left outer join PERSPOSITION Destin on 
										source.employee_id			= @SourceID
										and destin.employee_id		= @destinid												
										and source.FROM_DATE		=   destin.FROM_DATE
					where	source.employee_id = @SourceID
							and coalesce(destin.employee_id, @destinid) = @destinid
							and DESTIN.employee_id is null 

		--   112  PERSTASK                            68195293     PERSONNEL       2  PERSONNEL / PERSTASK                                         PERSTASK / PERSONNEL                                        

		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
		print '  Begin PERSTASK: ' + convert(varchar(24), getdate(), 121)

				INSERT INTO #MRG_PERSTASK (EMPLOYEE_ID, TASK_ID, VALID_START_DATE, FROM_DATE, MOD_USR_NAME, MOD_DATE_TIME, TO_DATE, PCNT)
				-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
				SELECT @DestinID as 'EMPLOYEE_ID' 
						, source.TASK_ID, source.VALID_START_DATE, source.FROM_DATE, source.MOD_USR_NAME, source.MOD_DATE_TIME, source.TO_DATE, source.PCNT
				from PERSTASK source
				left outer join PERSTASK Destin on 
										source.employee_id			= @SourceID
										and destin.employee_id		= @destinid												
										and source.FROM_DATE		=   destin.FROM_DATE
					where	source.employee_id = @SourceID
							and coalesce(destin.employee_id, @destinid) = @destinid
							and DESTIN.employee_id is null 

		---------------------------------------------------------------------------------------------------------
		--   xxx	ExmSchd_PersonnelRequiredExams
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1867631'; DECLARE	@DestinID varchar(25);	set @DestinID = '1912854'
				--select * from dbo.ExmSchd_PersonnelRequiredExams where employee_id = @SourceID or employee_id = @DestinID

-- REMOVED FROM MERGE (UP no longer requires scheduling output) 20121218 GDG
--				insert into dbo.ExmSchd_PersonnelRequiredExams (EMPLOYEE_ID, EXAMTYPE)
--				-- DECLARE	@SourceID varchar(25);	set @SourceID = '1867631'; DECLARE	@DestinID varchar(25);	set @DestinID = '1912854'
--					select @DestinID, examtype from dbo.ExmSchd_PersonnelRequiredExams
--						where employee_id = @SourceID and ExamType not in 
--							(
--							-- DECLARE	@SourceID varchar(25);	set @SourceID = '1867631'; DECLARE	@DestinID varchar(25);	set @DestinID = '1912854'
--							select examtype from dbo.ExmSchd_PersonnelRequiredExams where employee_id = @DestinID
--							)
--
--		--   xxx	ExmSchd_Personnel
--		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1867631'; DECLARE	@DestinID varchar(25);	set @DestinID = '1912854'
--
--				--select * from dbo.ExmSchd_Personnel where employee_id = @SourceID or employee_id = @DestinID
--
--				insert into dbo.ExmSchd_Personnel (Employee_id, Workorder_No, ScheduledDate, ExamType, Status, CreateDate, CreatedBy, ModifiedDate, ModifiedBy)
--				-- DECLARE	@SourceID varchar(25);	set @SourceID = '1867631'; DECLARE	@DestinID varchar(25);	set @DestinID = '1912854'
--					select @DestinID, Workorder_No, ScheduledDate, ExamType, Status, CreateDate, CreatedBy, ModifiedDate, ModifiedBy 
--						from dbo.ExmSchd_Personnel
--						where employee_id = @SourceID and ExamType not in 
--							(
--							-- DECLARE	@SourceID varchar(25);	set @SourceID = '1867631'; DECLARE	@DestinID varchar(25);	set @DestinID = '1912854'
--							select examtype from dbo.ExmSchd_Personnel where employee_id = @DestinID
--							)
		---------------------------------------------------------------------------------------------------------


		-- COPY NON-DUPLICATED RECORDS
		----------------------------------------------
		--   105  PERSATTCH                           1591676718   PERSONNEL       2  PERSONNEL / PERSATTCH                                        PERSATTCH / PERSONNEL                                       
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
		print '  Begin PERSATTCH: ' + convert(varchar(24), getdate(), 121)
			
				INSERT INTO #MRG_PERSATTCH (EMPLOYEE_ID, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH)
				-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
				SELECT @DestinID as 'EMPLOYEE_ID' 
				, source.PAGE_ID, source.MOD_USR_NAME, source.MOD_DATE_TIME, source.FILE_SOURCE, source.DESCRIPTION, source.INTERNAL_ATTCH
				from PERSATTCH source
				left outer join PERSATTCH Destin on 
										source.employee_id = @SourceID
										and destin.employee_id = @destinid
		--												and source.page_id =   destin.page_id
										and BINARY_CHECKSUM(source.FILE_SOURCE, source.DESCRIPTION)
										= BINARY_CHECKSUM(DESTIN.FILE_SOURCE, DESTIN.DESCRIPTION)
					where	source.employee_id = @SourceID
							and coalesce(destin.employee_id, @destinid) = @destinid
							and ((DESTIN.employee_id is null) or 
								(
									BINARY_CHECKSUM(convert(varbinary(max), source.INTERNAL_ATTCH))
									<> BINARY_CHECKSUM(convert(varbinary(max), DESTIN.INTERNAL_ATTCH))
								))

		--   106  PERSITEM                            1623676832   PERSONNEL       2  PERSONNEL / PERSITEM                                         PERSITEM / PERSONNEL                                        
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
		print '  Begin PERSITEM: ' + convert(varchar(24), getdate(), 121)

				INSERT INTO #MRG_PERSITEM (EMPLOYEE_ID, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE)
				-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
				SELECT @DestinID as 'EMPLOYEE_ID' 
				, source.ITEM_ID, source.MASTER_FORM_ID, source.USER_FORM_ID, source.EFFECTIVE_DATE, source.MOD_USR_NAME, source.MOD_DATE_TIME, source.DATA_VALUE
				from PERSITEM source
				left outer join PERSITEM Destin on 
										source.employee_id = @SourceID
										and destin.employee_id = @destinid												
										and source.ITEM_ID			=   destin.ITEM_ID
										and source.MASTER_FORM_ID	=   destin.MASTER_FORM_ID
										and source.USER_FORM_ID		=   destin.USER_FORM_ID	
										and source.EFFECTIVE_DATE	=   destin.EFFECTIVE_DATE
					where	source.employee_id = @SourceID
							and coalesce(destin.employee_id, @destinid) = @destinid
							and ((DESTIN.employee_id is null) or 
								(
									BINARY_CHECKSUM(source.DATA_VALUE) <> BINARY_CHECKSUM(destin.DATA_VALUE)
								))

		--   108  PERSNOTE                            1687677060   PERSONNEL       2  PERSONNEL / PERSNOTE                                         PERSNOTE / PERSONNEL                                        
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
		print '  Begin PERSNOTE: ' + convert(varchar(24), getdate(), 121)
			
				INSERT INTO #MRG_PERSNOTE (EMPLOYEE_ID, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE, NOTE_TYPE)
				-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
				SELECT @DestinID as 'EMPLOYEE_ID' 
				, source.CREATE_DATE, source.CREATE_TIME, source.USR_NAME_ID, source.MOD_USR_NAME, source.MOD_DATE_TIME, source.NOTE, source.NOTE_TYPE
				from PERSNOTE source
				left outer join PERSNOTE Destin on 
										source.employee_id = @SourceID
										and destin.employee_id = @destinid
										and source.CREATE_DATE =   destin.CREATE_DATE
										and source.CREATE_TIME =   destin.CREATE_TIME
										and source.USR_NAME_ID =   destin.USR_NAME_ID
					where	source.employee_id = @SourceID
							and coalesce(destin.employee_id, @destinid) = @destinid
							and ((DESTIN.employee_id is null) or 
								(
									BINARY_CHECKSUM(convert(varchar(max), source.NOTE), source.NOTE_TYPE)
									<> BINARY_CHECKSUM(convert(varchar(max), destin.NOTE), destin.NOTE_TYPE)
								)) 
		if @SuppressResultSets = 'NO'
			begin
				select 'Done'
			end 

	--------------------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------------------
	BEGIN TRANSACTION
	--------------------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------------------

		if @SuppressResultSets = 'NO'
			begin
				select 'BEGIN TRANSACTION'
			end 
		-- UPDATE EMPLOYEE IDs:
		----------------------------------------------
		--   94   GENINC                              603201249    PERSONNEL       2  PERSONNEL / GENINC                                           GENINC / PERSONNEL                                          
		--           APPROVE_MGR_EMPLOYEE_ID, APPROVE_SUPER_EMPLOYEE_ID, INVESTIGATE_EMPLOYEE_ID

		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
		print '  Begin GENINC: ' + convert(varchar(24), getdate(), 121)
		update GENINC set APPROVE_MGR_EMPLOYEE_ID = @DestinID where APPROVE_MGR_EMPLOYEE_ID = @SourceID
		update GENINC set APPROVE_SUPER_EMPLOYEE_ID = @DestinID where APPROVE_SUPER_EMPLOYEE_ID = @SourceID
		update GENINC set INVESTIGATE_EMPLOYEE_ID = @DestinID where INVESTIGATE_EMPLOYEE_ID = @SourceID


		--   102  NOISEMEAS                           899534288    PERSONNEL       2  PERSONNEL / NOISEMEAS                                        NOISEMEAS / PERSONNEL                                       
		--			SAMPLE_BY_EMPLOYEE_ID
-- select * from NOISEMEAS
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
		print '  Begin NOISEMEAS: ' + convert(varchar(24), getdate(), 121)
		update NOISEMEAS set SAMPLE_BY_EMPLOYEE_ID = @DestinID 
								, MOD_USR_NAME = right(system_user, 20), MOD_DATE_TIME = getdate()
				where SAMPLE_BY_EMPLOYEE_ID = @SourceID

		--   122  EXM_QCRulesLastRun                  1239063550   NULL            1  EXM_QCRulesLastRun                                           EXM_QCRulesLastRun                                          
--		print '  Begin EXM_QCRulesLastRun: ' + convert(varchar(24), getdate(), 121)
--		update EXM_QCRulesLastRun 
--			set EMPLOYEE_ID = @DestinID 
--			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'; 		select * from EXM_QCRulesLastRun
--			where EMPLOYEE_ID = @SourceID

		---------------------------------------------------------------------------------------------------
		------------------------------ PERSONNEL ----------------------------------------------------------
		---------------------------------------------------------------------------------------------------
		-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'
		print '  Begin PERSONNEL: ' + convert(varchar(24), getdate(), 121)

		if @SuppressResultSets = 'NO'
			begin
				select 'PERSONNEL'
			end 

		--   124  PERSONNEL                           1395536055   NULL            1  PERSONNEL                                                    PERSONNEL                                                   
			UPDATE PERSONNEL
			set
			Mod_Usr_Name = right(system_user, 20),
			Mod_Date_Time = getdate(),
			SECOND_ID				= COALESCE(NULLIF(ltrim(Personnel.SECOND_ID), '') 			, SOURCE.SECOND_ID ),
			LAST_NAME				= COALESCE(NULLIF(ltrim(Personnel.LAST_NAME), '') 			, SOURCE.LAST_NAME ),
			FIRST_NAME				= COALESCE(NULLIF(ltrim(Personnel.FIRST_NAME), '') 			, SOURCE.FIRST_NAME ),
			MIDDLE_NAME				= COALESCE(NULLIF(ltrim(Personnel.MIDDLE_NAME), '') 		, SOURCE.MIDDLE_NAME ),
			FORMER_NAME				= COALESCE(NULLIF(ltrim(Personnel.FORMER_NAME), '') 			 , SOURCE.FORMER_NAME			 ),
			NICKNAME				= COALESCE(NULLIF(ltrim(Personnel.NICKNAME), '') 			 , SOURCE.NICKNAME			 ),
			WORK_ADDRESS			= COALESCE(NULLIF(ltrim(Personnel.WORK_ADDRESS), '') 		 , SOURCE.WORK_ADDRESS		 ),
			WORK_PHONE				= COALESCE(NULLIF(ltrim(Personnel.WORK_PHONE), '') 			 , SOURCE.WORK_PHONE			 ),
			WORK_FAX				= COALESCE(NULLIF(ltrim(Personnel.WORK_FAX), '') 			 , SOURCE.WORK_FAX			 ),
			WORK_MOBILE				= COALESCE(NULLIF(ltrim(Personnel.WORK_MOBILE), '') 			 , SOURCE.WORK_MOBILE			 ),
			WORK_PAGER				= COALESCE(NULLIF(ltrim(Personnel.WORK_PAGER), '') 			 , SOURCE.WORK_PAGER			 ),
			WORK_EMAIL				= COALESCE(NULLIF(ltrim(Personnel.WORK_EMAIL), '') 			 , SOURCE.WORK_EMAIL			 ),
			SUPERVISOR_ID			= COALESCE(NULLIF(ltrim(Personnel.SUPERVISOR_ID), '') 		 , SOURCE.SUPERVISOR_ID		 ),
			ESTAB_NUM				= COALESCE(NULLIF(ltrim(Personnel.ESTAB_NUM), '') 			 , SOURCE.ESTAB_NUM			 ),
			ESTAB_ID				= COALESCE(NULLIF(ltrim(Personnel.ESTAB_ID), '') 			 , SOURCE.ESTAB_ID			 ),
			EMPLOYMENT_STATUS		= COALESCE(NULLIF(ltrim(Personnel.EMPLOYMENT_STATUS), '') 	 , SOURCE.EMPLOYMENT_STATUS	 ),
			SENIORITY_DATE			= COALESCE(Personnel.SENIORITY_DATE			, SOURCE.SENIORITY_DATE		 ),
			GRADE					= COALESCE(NULLIF(ltrim(Personnel.GRADE), '') 				 , SOURCE.GRADE				 ),
			TITLE					= COALESCE(NULLIF(ltrim(Personnel.TITLE), '') 				 , SOURCE.TITLE				 ),
			WORK_FREQUENCY			= COALESCE(NULLIF(ltrim(Personnel.WORK_FREQUENCY), '') 		 , SOURCE.WORK_FREQUENCY		 ),
			FIRST_START_DATE		= COALESCE(Personnel.FIRST_START_DATE		, SOURCE.FIRST_START_DATE	 ),
			CURRENT_START_DATE		= COALESCE(Personnel.CURRENT_START_DATE		, SOURCE.CURRENT_START_DATE	 ),
			LAST_WORKED_DATE		= COALESCE(Personnel.LAST_WORKED_DATE		, SOURCE.LAST_WORKED_DATE	 ),
			CONTRACTOR_ID			= COALESCE(NULLIF(ltrim(Personnel.CONTRACTOR_ID), '') 		 , SOURCE.CONTRACTOR_ID		 ),
			EMPLOYEE_TYPE			= COALESCE(NULLIF(ltrim(Personnel.EMPLOYEE_TYPE), '') 		 , SOURCE.EMPLOYEE_TYPE		 ),
			PAY_BASIS				= COALESCE(NULLIF(ltrim(Personnel.PAY_BASIS), '') 			 , SOURCE.PAY_BASIS			 ),
			SHIFT_ESTAB_NUM			= COALESCE(NULLIF(ltrim(Personnel.SHIFT_ESTAB_NUM), '') 		 , SOURCE.SHIFT_ESTAB_NUM		 ),
			SHIFT_ESTAB_ID			= COALESCE(NULLIF(ltrim(Personnel.SHIFT_ESTAB_ID), '') 		 , SOURCE.SHIFT_ESTAB_ID		 ),
			SHIFT_ID				= COALESCE(NULLIF(ltrim(Personnel.SHIFT_ID), '') 			 , SOURCE.SHIFT_ID			 ),
			GENDER					= COALESCE(NULLIF(ltrim(Personnel.GENDER), '') 				 , SOURCE.GENDER				 ),
			MARITAL_STATUS			= COALESCE(NULLIF(ltrim(Personnel.MARITAL_STATUS), '') 		 , SOURCE.MARITAL_STATUS		 ),
			RACE					= COALESCE(NULLIF(ltrim(Personnel.RACE), '') 				 , SOURCE.RACE				 ),
			HOME_ADDRESS			= COALESCE(NULLIF(ltrim(Personnel.HOME_ADDRESS), '') 		 , SOURCE.HOME_ADDRESS		 ),
			HOME_CITY				= COALESCE(NULLIF(ltrim(Personnel.HOME_CITY), '') 			 , SOURCE.HOME_CITY			 ),
			HOME_COUNTY_PARISH		= COALESCE(NULLIF(ltrim(Personnel.HOME_COUNTY_PARISH), '') 	 , SOURCE.HOME_COUNTY_PARISH	 ),
			HOME_STATE_PROV			= COALESCE(NULLIF(ltrim(Personnel.HOME_STATE_PROV), '') 		 , SOURCE.HOME_STATE_PROV		 ),
			HOME_ZIP_PC				= COALESCE(NULLIF(ltrim(Personnel.HOME_ZIP_PC), '') 			 , SOURCE.HOME_ZIP_PC			 ),
			HOME_COUNTRY			= COALESCE(NULLIF(ltrim(Personnel.HOME_COUNTRY), '') 		 , SOURCE.HOME_COUNTRY		 ),
			CITIZENSHIP				= COALESCE(NULLIF(ltrim(Personnel.CITIZENSHIP), '') 			 , SOURCE.CITIZENSHIP			 ),
			BIRTH_DATE				= COALESCE(Personnel.BIRTH_DATE				, SOURCE.BIRTH_DATE			 ),
			SOCIAL_ID				= COALESCE(NULLIF(ltrim(Personnel.SOCIAL_ID), '') 			 , SOURCE.SOCIAL_ID			 ),
			DEPENDENTS_NUMBER		= COALESCE(NULLIF(ltrim(Personnel.DEPENDENTS_NUMBER), '') 	 , SOURCE.DEPENDENTS_NUMBER	 ),
			EMERGENCY_CONTACT		= COALESCE(NULLIF(ltrim(convert(varchar(max),Personnel.EMERGENCY_CONTACT)), '') 	 , SOURCE.EMERGENCY_CONTACT	 ),
			HOME_PHONE				= COALESCE(NULLIF(ltrim(Personnel.HOME_PHONE), '') 			 , SOURCE.HOME_PHONE			 ),
			HOME_MOBILE				= COALESCE(NULLIF(ltrim(Personnel.HOME_MOBILE), '') 			 , SOURCE.HOME_MOBILE			 ),
			HOME_EMAIL				= COALESCE(NULLIF(ltrim(Personnel.HOME_EMAIL), '') 			 , SOURCE.HOME_EMAIL			 ),
			PERSONAL_NOTES			= COALESCE(NULLIF(ltrim(convert(varchar(max),Personnel.PERSONAL_NOTES)), '') 			 , SOURCE.PERSONAL_NOTES		 ),
			ORG0_ID					= COALESCE(Personnel.ORG0_ID				, SOURCE.ORG0_ID				 ),
			ORG1_ID					= COALESCE(Personnel.ORG1_ID				, SOURCE.ORG1_ID				 ),
			ORG2_ID					= COALESCE(Personnel.ORG2_ID				, SOURCE.ORG2_ID				 ),
			ORG3_ID					= COALESCE(Personnel.ORG3_ID				, SOURCE.ORG3_ID				 ),
			ORG4_ID					= COALESCE(Personnel.ORG4_ID				, SOURCE.ORG4_ID				 ),
			ORG5_ID					= COALESCE(Personnel.ORG5_ID				, SOURCE.ORG5_ID				 ),
			ORG6_ID					= COALESCE(Personnel.ORG6_ID				, SOURCE.ORG6_ID				 ),
			ORG7_ID					= COALESCE(Personnel.ORG7_ID				, SOURCE.ORG7_ID				 ),
			ORG8_ID					= COALESCE(Personnel.ORG8_ID				, SOURCE.ORG8_ID				 ),
			ORG9_ID					= COALESCE(Personnel.ORG9_ID				, SOURCE.ORG9_ID				 ),
			ORG_DATE				= COALESCE(Personnel.ORG_DATE, SOURCE.ORG_DATE			 )

			-- DECLARE	@SourceID varchar(25);	set @SourceID = '1927305'; DECLARE	@DestinID varchar(25);	set @DestinID = '1927302'; SELECT *
			-- SELECT *
			from Personnel 
			join PERSONNEL as SOURCE on source.employee_id = @SourceID
										and Personnel.employee_id = @destinid


			---------------------------------------------------------------------------------------------------------------------
			-- INSERT MERGED TEST RECORDS

			INSERT INTO BLOODSAMPLE		SELECT * FROM #MRG_BLOODSAMPLE
			INSERT INTO BLOODATTCH		SELECT * FROM #MRG_BLOODATTCH
			INSERT INTO BLOODITEM		SELECT * FROM #MRG_BLOODITEM
			INSERT INTO BLOODNOTE		SELECT * FROM #MRG_BLOODNOTE
			INSERT INTO BLOODRESULT		SELECT * FROM #MRG_BLOODRESULT
			INSERT INTO BLOODWORKFLOW	SELECT * FROM #MRG_BLOODWORKFLOW

			INSERT INTO CVISIT			SELECT * FROM #MRG_CVISIT
			INSERT INTO CVISATTCH		SELECT * FROM #MRG_CVISATTCH
			INSERT INTO CVISDIAGNOSIS	SELECT * FROM #MRG_CVISDIAGNOSIS
			INSERT INTO CVISITEM		SELECT * FROM #MRG_CVISITEM
			INSERT INTO CVISNOTE		SELECT * FROM #MRG_CVISNOTE
			INSERT INTO CVISSERVICE		SELECT * FROM #MRG_CVISSERVICE
			INSERT INTO CVISVITAL		SELECT * FROM #MRG_CVISVITAL
			INSERT INTO CVISWORKFLOW	SELECT * FROM #MRG_CVISWORKFLOW
			INSERT INTO EXM_CVisit		SELECT * FROM #MRG_EXM_CVisit

			INSERT INTO CVISMEDPROB		SELECT * FROM #MRG_CVISMEDPROB
			INSERT INTO CVMPROBATTCH	SELECT * FROM #MRG_CVMPROBATTCH
			INSERT INTO CVMPROBITEM		SELECT * FROM #MRG_CVMPROBITEM
			INSERT INTO CVMPROBNOTE		SELECT * FROM #MRG_CVMPROBNOTE
			INSERT INTO CVMPROBWORKFLOW SELECT * FROM #MRG_CVMPROBWORKFLOW

			INSERT INTO ECG				SELECT * FROM #MRG_ECG
			INSERT INTO ECGATTCH		SELECT * FROM #MRG_ECGATTCH
			INSERT INTO ECGITEM			SELECT * FROM #MRG_ECGITEM
			INSERT INTO ECGNOTE			SELECT * FROM #MRG_ECGNOTE
			INSERT INTO ECGVITALS		SELECT * FROM #MRG_ECGVITALS
			INSERT INTO ECGWORKFLOW		SELECT * FROM #MRG_ECGWORKFLOW

			INSERT INTO HEARING			SELECT * FROM #MRG_HEARING
			INSERT INTO EXM_Hearing		SELECT * FROM #MRG_EXM_Hearing
			INSERT INTO HEARATTCH		SELECT * FROM #MRG_HEARATTCH
			INSERT INTO HEARDIAGNOSIS	SELECT * FROM #MRG_HEARDIAGNOSIS
			INSERT INTO HEARITEM		SELECT * FROM #MRG_HEARITEM
			INSERT INTO HEARJOB			SELECT * FROM #MRG_HEARJOB
			INSERT INTO HEARNOTE		SELECT * FROM #MRG_HEARNOTE
			INSERT INTO HEARPOSITION	SELECT * FROM #MRG_HEARPOSITION
			INSERT INTO HEARTASK		SELECT * FROM #MRG_HEARTASK
			INSERT INTO HEARWORKFLOW	SELECT * FROM #MRG_HEARWORKFLOW

			INSERT INTO ILOX			SELECT * FROM #MRG_ILOX
			INSERT INTO ILOXATTCH		SELECT * FROM #MRG_ILOXATTCH
			INSERT INTO ILOXDIAGNOSIS	SELECT * FROM #MRG_ILOXDIAGNOSIS
			INSERT INTO ILOXITEM		SELECT * FROM #MRG_ILOXITEM
			INSERT INTO ILOXNOTE		SELECT * FROM #MRG_ILOXNOTE
			INSERT INTO ILOXWORKFLOW	SELECT * FROM #MRG_ILOXWORKFLOW

			INSERT INTO QUESTIONNAIRE	SELECT * FROM #MRG_QUESTIONNAIRE
			INSERT INTO QUESASK			SELECT * FROM #MRG_QUESASK
			INSERT INTO QUESATTCH		SELECT * FROM #MRG_QUESATTCH
			INSERT INTO QUESITEM		SELECT * FROM #MRG_QUESITEM

			INSERT INTO RESPFIT			SELECT * FROM #MRG_RESPFIT
			INSERT INTO RESPFITATTCH	SELECT * FROM #MRG_RESPFITATTCH
			INSERT INTO RESPFITITEM		SELECT * FROM #MRG_RESPFITITEM
			INSERT INTO RESPFITNOTE		SELECT * FROM #MRG_RESPFITNOTE
			INSERT INTO RESPFITWORKFLOW SELECT * FROM #MRG_RESPFITWORKFLOW

			INSERT INTO SPIROMETRY		SELECT * FROM #MRG_SPIROMETRY
			INSERT INTO SPIROATTCH		SELECT * FROM #MRG_SPIROATTCH
			INSERT INTO SPIRODIAGNOSIS	SELECT * FROM #MRG_SPIRODIAGNOSIS
			INSERT INTO SPIROEFFORT		SELECT * FROM #MRG_SPIROEFFORT
			INSERT INTO SPIROITEM		SELECT * FROM #MRG_SPIROITEM
			INSERT INTO SPIRONOTE		SELECT * FROM #MRG_SPIRONOTE
			INSERT INTO SPIROWORKFLOW	SELECT * FROM #MRG_SPIROWORKFLOW

			INSERT INTO URINESAMPLE		SELECT * FROM #MRG_URINESAMPLE
			INSERT INTO URINEATTCH		SELECT * FROM #MRG_URINEATTCH
			INSERT INTO URINEITEM		SELECT * FROM #MRG_URINEITEM
			INSERT INTO URINENOTE		SELECT * FROM #MRG_URINENOTE
			INSERT INTO URINERESULT		SELECT * FROM #MRG_URINERESULT
			INSERT INTO URINEWORKFLOW	SELECT * FROM #MRG_URINEWORKFLOW

			INSERT INTO VISION			SELECT * FROM #MRG_VISION
			INSERT INTO EXM_Vision		SELECT * FROM #MRG_EXM_Vision

			INSERT INTO EXM_VisionOther 
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, BATCH_ID, MOD_USR_NAME, MOD_DATE_TIME, CREATED_BY, CREATED_DATE_TIME, TestEye, VisionOtherTestRef_ID, Result, TestData)
				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, BATCH_ID, MOD_USR_NAME, MOD_DATE_TIME, CREATED_BY, CREATED_DATE_TIME, TestEye, VisionOtherTestRef_ID, Result, TestData
				FROM #MRG_EXM_VisionOther

			INSERT INTO VISNATTCH		SELECT * FROM #MRG_VISNATTCH
			INSERT INTO VISNDIAGNOSIS	SELECT * FROM #MRG_VISNDIAGNOSIS
			INSERT INTO VISNITEM		SELECT * FROM #MRG_VISNITEM
			INSERT INTO VISNNOTE		SELECT * FROM #MRG_VISNNOTE
			INSERT INTO VISNWORKFLOW	SELECT * FROM #MRG_VISNWORKFLOW

			INSERT INTO XRAY			SELECT * FROM #MRG_XRAY
			INSERT INTO XRAYATTCH		SELECT * FROM #MRG_XRAYATTCH
			INSERT INTO XRAYBODYPART	SELECT * FROM #MRG_XRAYBODYPART
			INSERT INTO XRAYDIAGNOSIS	SELECT * FROM #MRG_XRAYDIAGNOSIS
			INSERT INTO XRAYITEM		SELECT * FROM #MRG_XRAYITEM
			INSERT INTO XRAYNOTE		SELECT * FROM #MRG_XRAYNOTE
			INSERT INTO XRAYWORKFLOW	SELECT * FROM #MRG_XRAYWORKFLOW

			INSERT INTO EXM_Clearance	SELECT * FROM #MRG_EXM_Clearance

			INSERT INTO PERSJOB			SELECT * FROM #MRG_PERSJOB
			INSERT INTO PERSPOSITION	SELECT * FROM #MRG_PERSPOSITION
			INSERT INTO PERSTASK		SELECT * FROM #MRG_PERSTASK

			-- new EXMPGM tables
			INSERT INTO dbo.EXMPGM_Pers_PersonnelGroup	
						(EMPLOYEE_ID, GROUP_ID, Start_Date, End_Date, Date_Created, Created_By, Deleted, Deleted_Date, MOD_USR_NAME, MOD_DATE_TIME)
				SELECT	EMPLOYEE_ID, GROUP_ID, Start_Date, End_Date, Date_Created, Created_By, Deleted, Deleted_Date, MOD_USR_NAME, MOD_DATE_TIME
				FROM #MRG_EXMPGM_Pers_PersonnelGroup

			INSERT INTO dbo.EXMPGM_Exam_Cycle
						(Definition_Type, Org2_ID, Org9_ID, Group_ID, EMPLOYEE_ID, TEST_ID, Years, Months, Days, DefaultScheduleWindowDays, Start_Date, End_Date, Date_Created, Created_By, Deleted, Deleted_Date, MOD_USR_NAME, MOD_DATE_TIME)
				SELECT	Definition_Type, Org2_ID, Org9_ID, Group_ID, EMPLOYEE_ID, TEST_ID, Years, Months, Days, DefaultScheduleWindowDays, Start_Date, End_Date, Date_Created, Created_By, Deleted, Deleted_Date, MOD_USR_NAME, MOD_DATE_TIME
				FROM #MRG_EXMPGM_Exam_Cycle

			INSERT INTO dbo.EXMPGM_Required_Exam
						(Definition_Type, org2_id, org9_id, GROUP_ID, EMPLOYEE_ID, Requirement_Type, Requirement_ID, Exclusive, Start_Date, End_Date, Date_Created, Created_By, Deleted, Deleted_Date, MOD_USR_NAME, MOD_DATE_TIME)
				SELECT	Definition_Type, org2_id, org9_id, GROUP_ID, EMPLOYEE_ID, Requirement_Type, Requirement_ID, Exclusive, Start_Date, End_Date, Date_Created, Created_By, Deleted, Deleted_Date, MOD_USR_NAME, MOD_DATE_TIME
				FROM #MRG_EXMPGM_Required_Exam

			-- UPDATE TO_DATEs
				UPDATE PERSJOB 
				SET to_date = DATEADD(minute, -1, nxt.FROM_date)
					, MOD_USR_NAME = right(system_user, 20)
					, MOD_DATE_TIME = GETDATE()
				FROM PERSJOB 
					JOIN PERSJOB nxt ON nxt.employee_id = PERSJOB.employee_id 
									and nxt.FROM_date = (	SELECT min(j2.FROM_date) 
															FROM PERSJOB j2 
															WHERE j2.employee_id = @DESTINID 
																AND j2.FROM_date > PERSJOB.FROM_date
														)
				WHERE persjob.employee_id = @DESTINID

				UPDATE PERSPOSITION 
				SET to_date = DATEADD(minute, -1, nxt.FROM_date)
					, MOD_USR_NAME = right(system_user, 20)
					, MOD_DATE_TIME = GETDATE()
				FROM PERSPOSITION 
					JOIN PERSPOSITION nxt on nxt.employee_id = PERSPOSITION.employee_id 
										and nxt.FROM_date = (	SELECT min(j2.FROM_date) 
																FROM PERSPOSITION j2 
																WHERE j2.employee_id = @DESTINID 
																	AND j2.FROM_date > PERSPOSITION.FROM_date
															)
					WHERE PERSPOSITION.employee_id = @DESTINID

				UPDATE PERSTASK 
				SET to_date = DATEADD(minute, -1, nxt.FROM_date)
					, MOD_USR_NAME = right(system_user, 20)
					, MOD_DATE_TIME = GETDATE()
				FROM PERSTASK 
					JOIN PERSTASK nxt on nxt.employee_id = PERSTASK.employee_id 
									and nxt.FROM_date = (	SELECT min(j2.FROM_date) 
															FROM PERSTASK j2 
															WHERE j2.employee_id = @DESTINID 
																AND j2.FROM_date > PERSTASK.FROM_date
														)
					WHERE PERSTASK.employee_id = @DESTINID
			-- ----------------------------------------------------------------

			INSERT INTO PERSATTCH SELECT * FROM #MRG_PERSATTCH
			INSERT INTO PERSITEM SELECT * FROM #MRG_PERSITEM
			INSERT INTO PERSNOTE SELECT * FROM #MRG_PERSNOTE

			---------------------------------------------------------------------------------------------------------------------

			UPDATE dbo.EXM_FDI_Xray_WorksheetParticipant 
			SET EmployeeID = @destinid
			WHERE EmployeeID = @SourceID
			
			UPDATE dbo.EXM_FDI_Xray_Image 
			SET EmployeeId = @destinid
			WHERE EmployeeID = @SourceID

			---------------------------------------------------------------------------------------------------------------------
			INSERT INTO EXM_ResultAbnormalStatus (Table_Ref, Employee_ID, Test_Date, Test_Time, Column_Ref, Other_Key3, Other_Key4, StatusDescription, created, created_by, MOD_DATE_TIME, MOD_USR_NAME)
				SELECT	Table_Ref, Employee_ID, Test_Date, Test_Time, Column_Ref, Other_Key3, Other_Key4, StatusDescription, created, created_by, MOD_DATE_TIME, MOD_USR_NAME
				FROM #MRG_EXM_ResultAbnormalStatus

			INSERT INTO EXM_OptionsXref (option_type, option_id, table_ref, EMPLOYEE_ID, TEST_DATE, TEST_TIME, BATCH_ID, other_key2, created, created_by, MOD_DATE_TIME, MOD_USR_NAME, notes, date_start, date_stop, owner)
				SELECT option_type, option_id, table_ref, EMPLOYEE_ID, TEST_DATE, TEST_TIME, BATCH_ID, other_key2, created, created_by, MOD_DATE_TIME, MOD_USR_NAME, notes, date_start, date_stop, owner
				FROM #MRG_EXM_OptionsXref

			INSERT INTO EXM_VendorTestRef (TestRecordType_ID, EMPLOYEE_ID, RECORD_DATE, RECORD_TIME, Vendor_ID, RefType_ID, REF_STR, MOD_DATE_TIME, MOD_USR_NAME)
				SELECT TestRecordType_ID, EMPLOYEE_ID, RECORD_DATE, RECORD_TIME, Vendor_ID, RefType_ID, REF_STR, MOD_DATE_TIME, MOD_USR_NAME 
				FROM #MRG_EXM_VendorTestRef

			INSERT INTO EXM_MEDICALREVIEWISSUES (Employee_ID, Test_Date, Test_Time, Review_Category_ID, Type_ID, Level_ID, Clearance_Issue_Result_Name, Clearance_Issue_Result, Clearance_Print_Flag, Clearance_Effective_Level_Flag, Hearing_Ears_Affected, Date_Created, Name_Creator, Clearance_Rule_Type)
				SELECT  Employee_ID, Test_Date, Test_Time, Review_Category_ID, Type_ID, Level_ID, Clearance_Issue_Result_Name, Clearance_Issue_Result, Clearance_Print_Flag, Clearance_Effective_Level_Flag, Hearing_Ears_Affected, Date_Created, Name_Creator, Clearance_Rule_Type
					FROM #MRG_EXM_MEDICALREVIEWISSUES

--**	-- The following 2 UPDATEs are to complete the update of the Hearing Medical Review Issues with the new Issue Key that resulted FROM the re-INSERT
		UPDATE #REVIEW_ISSUE_KEYS SET NEW_ISSUE_ID = MRI.ISSUE_ID
			FROM #REVIEW_ISSUE_KEYS RIK
					INNER JOIN dbo.EXM_MEDICALREVIEWISSUES MRI ON RIK.EMPLOYEE_ID			= MRI.EMPLOYEE_ID 
																AND RIK.TEST_DATE			= MRI.TEST_DATE 
																AND RIK.TEST_TIME			= MRI.TEST_TIME 
																AND RIK.REVIEW_CATEGORY_ID	= MRI.REVIEW_CATEGORY_ID
																AND RIK.TYPE_ID				= MRI.TYPE_ID

			INSERT INTO EXM_MEDICALREVIEWFINDINGS (Employee_ID, Test_Date, Test_Time, Review_Category_ID, Review_Issue_ID, Reviewer_Name, Review_Date, Reviewer_Role, Review_Action, Review_Status, ReviewComments, Clearance_Effective_Level_Flag, Clearance_Not_Reached, Date_Created, Name_Creator)
				SELECT @DESTINID as 'Employee_ID', MRF.Test_Date, MRF.Test_Time, MRF.Review_Category_ID, RIK.NEW_Issue_ID, MRF.Reviewer_Name, MRF.Review_Date, MRF.Reviewer_Role, MRF.Review_Action, MRF.Review_Status, MRF.ReviewComments, MRF.Clearance_Effective_Level_Flag, MRF.Clearance_Not_Reached, MRF.Date_Created, MRF.Name_Creator
				FROM #MRG_EXM_MEDICALREVIEWFINDINGS MRF
					LEFT OUTER JOIN #REVIEW_ISSUE_KEYS RIK ON RIK.OLD_ISSUE_ID = MRF.Review_Issue_ID


			--if exists 
			--	(select 1
			--		from onclear_prod.dbo.qorderparticipants	qop
			--		join onclear_prod.dbo.participantques		PQ on qop.ParticipantID = PQ.ParticipantID 
			--								and qop.QOrderID = PQ.QOrderID 
			--								and coalesce(qop.IsNewEmployee, 0) = 0 
			--	where status in ('Submitted','New')
			--	and coalesce(qop.IsNewEmployee, 0) = 0 
			--	and qop.ParticipantID = @SourceID)

			--if exists 
			--(select 1
			--from onclear_prod.dbo.QOrderParticipants qp 
			--join onclear_prod.dbo.ParticipantQues pq on qp.QOrderID = pq.QOrderID and qp.ParticipantID = pq.ParticipantID 
			--where 
			--coalesce(IsNewEmployee, 0 ) = 0 
			--and pq.Status in ('NEW', 'SUBMITTED') 
			--and qp.ParticipantID = @SourceID 
			--)

				begin
					print 'Update OnClear...'

					declare @OCResultSet table (errorcode int, message varchar(1000))
					insert into @OCResultSet 
					exec ONCLEAR_PROD.dbo.up_EXM_Update_PID_Merge  @sourceID, @DestinID
					
					if (select sum(errorcode) from @OCResultSet) <> 0 
						BEGIN
							PRINT 'There has been an error updating the OnClear Records.'
							set @ErrorCode = @ErrorCode + 64
						END
				END 

			---------------------------------------------------------------------------------------------------------------------


		declare @DeleteREASON varchar(500); set @DeleteREASON = 'Merged into: ' + @DestinID

		-- NEXT: Copy to DELETED and DELETE
		DECLARE @DeletedRC int
		EXECUTE @DeletedRC = [dbo].[up_EXM_EmployeeDelete] @SourceID, @EMPLOYEE_MERGE_ID, @DeleteREASON

		if @DeletedRC is null or @DeletedRC <> 0 
			BEGIN
				Print 'There has been an error deleting the employee data. This transaction has been rolled back'
				set @ErrorCode = @ErrorCode + 128
				if @@trancount > 0 
					rollback
				return 	@ErrorCode	
			END 

		update EXM_MERGE_LOG set is_complete = 1 where MERGE_ID = @MERGE_ID

		commit


--	end try
--begin catch
--	While @@Trancount > 0 
--		begin
--			rollback
--		end
--
--	print 'An unexpected error has occured. This transaction has been rolled back'
--	return 1024
--
--end catch
--

end 
-- RUN BUSINESS RULES for destination employee record


GO


