SELECT	WO_No
		, BATCH_ID
		, Company_No
		, Source_Type
		, Source_Detail
		, Start
		, Stop
		, Date_Created
		, Date_Received_DCP
		, MMP_Total_Participants
		, Blood_Sample_Tests_Expected
		, Blood_Sample_Tests_Imported
		, Urine_Sample_Tests_Expected
		, Urine_Sample_Tests_Imported
FROM dbo.BATCH
WHERE Source_Type = 'LAB'
	AND Date_Received_DCP IS NULL
	AND YEAR(Date_Created) >= 2020


SELECT *
FROM dbo.URINESAMPLE
WHERE BATCH_ID = '4705521'


UPDATE B
SET B.MMP_Total_Participants = X.CT
FROM dbo.BATCH B
	INNER JOIN
	(
SELECT BATCH_ID, COUNT(*) CT
FROM dbo.BLOODSAMPLE
WHERE BATCH_ID IN (
SELECT BATCH_ID
FROM dbo.BATCH
WHERE Source_Type = 'LAB'
	--AND Date_Received_DCP IS NULL
	AND MMP_Total_Participants IS NULL
	AND YEAR(Date_Created) = 2020
	AND Blood_Sample_Tests_Expected > 0)
GROUP BY BATCH_ID) X ON X.BATCH_ID = B.BATCH_ID

SELECT *
FROM dbo.EXMFLW_Entities
WHERE Batch_ID IN (
SELECT BATCH_ID
FROM dbo.BATCH
WHERE Source_Type = 'LAB'
	AND Date_Received_DCP IS NULL
	AND YEAR(Date_Created) = 2020
	AND Blood_Sample_Tests_Expected > 0
	AND Blood_Sample_Date_QC_Completed IS NULL)
AND Table_Ref = 'BLOODSAMPLE'
--AND ID IN (822263, )
and CurrentBaseStateID = 33