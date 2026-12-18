select *
from dbo.hearing h
	inner join dbo.exm_hearing eh on eh.EMPLOYEE_ID = h.EMPLOYEE_ID
							and eh.TEST_DATE = h.TEST_DATE
							and eh.TEST_TIME = h.TEST_TIME
							and eh.Left_pr  <> 0
							and eh.Right_PR <> 0
	inner join dbo.EXMCDF_Control c on c.Client_Org2 = h.ORG2_ID
								and c.ID = 29
where year(h.test_date) = 2018
	and h.Employee_ID = '16080222'
	and h.Test_Date = '2018-04-27 00:00:00.000'

select *
from dbo.EXM_MedicalReviewIssues
where Employee_ID = '16080222'
	and Test_Date = '2018-04-27 00:00:00.000'

select *
from dbo.EXM_MedicalReviewFindings
where Employee_ID = '16080222'
	and Test_Date = '2018-04-27 00:00:00.000'


update dbo.EXM_MedicalReviewFindings
set Review_Date = '2018-05-21 13:20:03.000'
where Employee_ID = '16080222'
	and Test_Date = '2018-04-27 00:00:00.000'

insert into dbo.EXM_MedicalReviewIssues ([Employee_ID], [Test_Date], [Test_Time], [Review_Category_ID], [Type_ID], [Level_ID], [Clearance_Issue_Result_Name], [Clearance_Issue_Result], [Clearance_Print_Flag], [Clearance_Effective_Level_Flag], [Hearing_Ears_Affected], [Date_Created], [Name_Creator], [Clearance_Rule_Type])
select [Employee_ID], [Test_Date], [Test_Time], [Review_Category_ID], 42, [Level_ID], [Clearance_Issue_Result_Name], [Clearance_Issue_Result], [Clearance_Print_Flag], [Clearance_Effective_Level_Flag], [Hearing_Ears_Affected], [Date_Created], [Name_Creator], [Clearance_Rule_Type]
from dbo.EXM_MedicalReviewIssues
where Employee_ID = '16080222'
	and Test_Date = '2018-04-27 00:00:00.000'

insert into dbo.EXM_MedicalReviewFindings ([Employee_ID], [Test_Date], [Test_Time], [Review_Category_ID], [Review_Issue_ID], [Reviewer_Name], [Review_Date], [Reviewer_Role], [Review_Action], [Review_Status], [ReviewComments], [Clearance_Effective_Level_Flag], [Clearance_Not_Reached], [Date_Created], [Name_Creator])
select [Employee_ID], [Test_Date], [Test_Time], [Review_Category_ID], 39782327, [Reviewer_Name], [Review_Date], [Reviewer_Role], [Review_Action], [Review_Status], [ReviewComments], [Clearance_Effective_Level_Flag], [Clearance_Not_Reached], [Date_Created], [Name_Creator]
from dbo.EXM_MedicalReviewFindings
where Employee_ID = '16080222'
	and Test_Date = '2018-04-27 00:00:00.000'

delete from  dbo.EXM_MedicalReviewIssues where Issue_ID in (39782327, 39782328)
delete from  dbo.EXM_MedicalReviewFindings where Finding_ID in (22896129, 22896130)

select *
from dbo.EXMCDF_Start
where Employee_ID = '16080222'
	and Record_Date = '2018-04-27 00:00:00.000'


update dbo.EXMCDF_Start
set Log_DateTime = '2021-04-29 09:52:28.953'
where Employee_ID = '16080222'
	and Record_Date = '2018-04-27 00:00:00.000'

