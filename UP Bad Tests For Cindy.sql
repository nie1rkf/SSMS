
SELECT	Tester_Name
		, COALESCE([Good], 0)				AS [Good]
		, COALESCE([Incomplete Test], 0)	AS [Incomplete Test]
		, COALESCE([Inconsistent Test], 0)	AS [Inconsistent Test]
		, COALESCE([Switched Ears], 0)		AS [Switched Ears]
FROM
(
select Tester_Name
		, COALESCE(Review_Message, 'Good') AS Review_Message
		, count(Employee_ID) as EMP_CT
from
(
	select h.T1 as Tester_Name, mrt.Review_Type_Name AS Review_Message, h.Employee_ID
	from dbo.HEARING h
		left outer join dbo.EXM_MedicalReviewIssues mri 
		--INNER JOIN dbo.EXM_MedicalReviewFindings MF ON MF.REVIEW_ISSUE_ID = MRi.ISSUE_ID
				INNER JOIN dbo.EXM_MedicalReviewIssueTypes MRT ON MRT.Review_Type_Id = mri.Type_ID
			on mri.Employee_ID = h.EMPLOYEE_ID
				and mri.Test_Date = h.TEST_DATE
				and mri.Test_Time = h.TEST_TIME
				and mri.Type_ID in (7, 15, 16)											
	WHERE H.TEST_DATE BETWEEN '1/1/2019' AND '3/31/2019'
		and h.ORG2_ID = '100500'
) x
GROUP BY Tester_Name
		, Review_Message
) T
PIVOT
(
	SUM(EMP_CT) FOR Review_Message IN ([Good], [Incomplete Test], [Inconsistent Test], [Switched Ears]) 
) P
--WHERE [Incomplete Test] + [Inconsistent Test] + [Switched Ears] > 0
order by Tester_Name

