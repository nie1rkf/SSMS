
use datapipe_prod
go 


SELECT * FROM dbo.EXM_FDI_CVisit  WHERE ImportStatus = 'delete'
SELECT * FROM dbo.EXM_FDI_Spiro  WHERE ImportStatus = 'delete'
SELECT * FROM dbo.EXM_FDI_VisionTitmus WHERE ImportStatus = 'delete'
SELECT * FROM dbo.EXM_FDI_VisionKeystone WHERE ImportStatus = 'delete'
SELECT * FROM dbo.EXM_FDI_Farnsworth WHERE ImportStatus = 'delete'
SELECT * FROM dbo.EXM_FDI_Qualfit WHERE ImportStatus = 'delete'
SELECT * FROM dbo.EXM_FDI_QCS_Inbound WHERE ImportStatus = 'delete'




/*
------------------------------------

	SELECT fi.tech, mci.* FROM dbo.vw_EXM_FDI_MobileCaptureImports mci
	JOIN dbo.EXM_FDI_Import fi on fi.importid = mci.importid 
	WHERE 
	convert(date, mci.OriginalImportDate) >= '20160222'
	--convert(date, mci.OriginalImportDate) >= convert(date, dateadd(day, -2 , getdate()))
	and mci.org2_id <> '100001'
	--and mci.spiro > 0 
	order by mci.OriginalImportDate desc 

-- Exceptions 
	SELECT fi.tech, fi.filepath, substring(fi.exception , 1, 250) excep , mci.* FROM dbo.vw_EXM_FDI_MobileCaptureImports mci
	JOIN dbo.EXM_FDI_Import fi on fi.importid = mci.importid 
	WHERE 
	--convert(date, mci.OriginalImportDate) >= '20160222'
	--convert(date, mci.OriginalImportDate) >= convert(date, dateadd(day, -2 , getdate()))
	--and 
	mci.org2_id <> '100001'
	--and mci.spiro > 0 
	and (fi.exception is not null or fi.importstatus not in ('PROCESSED'))
	order by mci.OriginalImportDate desc 

\\zebi\applications\Field_Data_Transfer\Scrub\MobileCapture\unit30_LaptopML0675_WO359478_P13_D0513.zip
SELECT * FROM dbo.EXM_FDI_Import WHERE filepath like '%359478%' order by OriginalImportDate desc 



	SELECT fi.tech, mci.* FROM dbo.vw_EXM_FDI_MobileCaptureImports mci
	JOIN dbo.EXM_FDI_Import fi on fi.importid = mci.importid 
	WHERE 
	convert(date, mci.OriginalImportDate) >= '20160222'
	--convert(date, mci.OriginalImportDate) >= convert(date, dateadd(day, -2 , getdate()))
	and mci.org2_id = '100001'
	and tech not in ('','','','','','','','','','','','Andrew Mariani','Madeline','Big Drew','Nancy Magee','Skylyr Slavens','van')
	--and mci.spiro > 0 
	order by mci.OriginalImportDate desc 

	SELECT fp.*, fi.tech, mci.* FROM dbo.vw_EXM_FDI_MobileCaptureImports mci
	JOIN dbo.EXM_FDI_Import fi on fi.importid = mci.importid 
	JOIN dbo.EXM_fdi_personnel fp on fp.importid = fi.importid 
	WHERE 
	convert(date, mci.OriginalImportDate) >= '20160222'
	--convert(date, mci.OriginalImportDate) >= convert(date, dateadd(day, -2 , getdate()))
	and mci.org2_id <> '100001'
	and tech not in ('','','','','','','','','','','','Andrew Mariani','Madeline','Big Drew','Nancy Magee','Skylyr Slavens','van')
	--and mci.spiro > 0 
	order by mci.OriginalImportDate desc 
			

	SELECT * FROM dbo.vw_EXM_FDI_MobileCaptureImports 
	WHERE 
	convert(date, OriginalImportDate) >= '20160222'
	--convert(date, OriginalImportDate) >= convert(date, dateadd(day, -2 , getdate()))
	--and org2_id = '111225'
	order by OriginalImportDate desc 



	SELECT fi.* , docs.doc_count
	FROM dbo.EXM_FDI_Import  fi 
	left outer JOIN (SELECT importID, count(*) as DOC_Count FROM dbo.EXM_FDI_DOCUMENT group by importid) docs on docs.importid = fi.importid 
	WHERE 
	convert(date, fi.OriginalImportDate) >= '20160222'
	--convert(date, fi.OriginalImportDate) >= convert(date, dateadd(day, -4 , getdate()))
	and fi.org2_id = '111225'
	--and fi.importtype in ('mobilecapture' ,'Sprintware')
	--and fi.importtype in ('mobilecapture')
	and fi.importtype in ('Sprintware')
	and workorder = '365961' 
	--and workorder <> '365961' 
	--and testingdevice in ('ML0259','ML0672', 'BHANNDESKTOP')
	order by fi.OriginalImportDate desc 
------------------------------------
*/






--DECLARE @Importid uniqueidentifier; SET @Importid = ''  
--DECLARE @Importid uniqueidentifier; SET @Importid = ''  
--DECLARE @Importid uniqueidentifier; SET @Importid = ''  
--DECLARE @Importid uniqueidentifier; SET @Importid = ''  
--DECLARE @Importid uniqueidentifier; SET @Importid = ''  
--DECLARE @Importid uniqueidentifier; SET @Importid = ''  
--DECLARE @Importid uniqueidentifier; SET @Importid = ''  
--DECLARE @Importid uniqueidentifier; SET @Importid = ''  
--DECLARE @Importid uniqueidentifier; SET @Importid = ''  
--DECLARE @Importid uniqueidentifier; SET @Importid = ''  
--DECLARE @Importid uniqueidentifier; SET @Importid = ''  
--DECLARE @Importid uniqueidentifier; SET @Importid = '2AED1CAC-E930-4D23-A8B7-2A3B0D5C7FAE'  
--DECLARE @Importid uniqueidentifier; SET @Importid = ''  
--DECLARE @Importid uniqueidentifier; SET @Importid = ''  
--DECLARE @Importid uniqueidentifier; SET @Importid = 'BEF720BE-C13A-420A-AD28-9DB0F32588AF'  
--DECLARE @Importid uniqueidentifier; SET @Importid = '3E7E0A21-0AFA-4700-A2B4-DDD81D6D166A'  
--DECLARE @Importid uniqueidentifier; SET @Importid = 'D4D8A972-67CD-4D9E-BD3D-12B243429560'
--DECLARE @Importid uniqueidentifier; SET @Importid = '3DA12DC2-00C9-406D-AF50-8CCEDB1607DD'
--DECLARE @Importid uniqueidentifier; SET @Importid = 'F052A706-8870-4388-B727-42F0788735F0'


--DECLARE @Importid uniqueidentifier; SET @Importid = 'B3ED6DA3-7069-43C4-83B5-4F5D56601B92' -- NO PPE_IDs  2016-07-20 11:24:49.593  44	Thomas Smith	2016-07-20 00:00:00.000	ML0646  1.1.0-20160310a	     1.1.0
--DECLARE @Importid uniqueidentifier; SET @Importid = '8876FAF7-161C-4C31-A793-1B7245C78AD9' -- NO PPE_IDs  2016-07-20 04:45:06.690  38	Luis Castro	    2016-07-18 00:00:00.000	ML0411  1.2.1                1.1.0
--DECLARE @Importid uniqueidentifier; SET @Importid = '0a75c471-2f27-4fba-bccd-e584c6b2039e' -- NO PPE_IDs  2016-07-19 16:42:17.143  44	Thomas Smith	2016-07-19 00:00:00.000	ML0646  1.2.1	             1.1.0
DECLARE @Importid uniqueidentifier; SET @Importid = 'AA24DBEB-2474-403A-B82F-3EF5318F8F86' -- NO PPE_IDs  2016-07-19 16:42:17.143  44	Thomas Smith	2016-07-19 00:00:00.000	ML0646  1.2.1	             1.1.0

SELECT	'FDI_Import' AS TableName
		, FI.ImportId
		, FI.ImportStatus
		, FI.Exception
		, FI.Filepath
		, FI.OriginalImportDate
		, FI.LastImportDate
		, FI.OriginalStarted
		, FI.OriginalCompleted
		, FI.Started
		, FI.Completed
		, FI.WorkOrder
		, FI.BatchId
		, FI.Org2_ID
		, O2.ORG_NAME AS ORG2_NAME
		, FI.Org9_ID
		, O9.ORG_NAME AS ORG9_NAME
		, FI.Unit
		, FI.Tech
		, FI.TestingDate
		, FI.TestingDevice
		, FI.ParticipantCount
FROM dbo.EXM_FDI_Import FI
	INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = FI.Org2_ID
	LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = FI.Org9_ID
WHERE ImportId = @Importid

SELECT	'FDI_Personnel' AS TableName
		, COUNT(Employee_ID) AS CT
		, SUM(CASE WHEN ImportStatus = 'Created'	THEN 1 ELSE 0 END) AS Created
		, SUM(CASE WHEN ImportStatus = 'Found'		THEN 1 ELSE 0 END) AS Found
		, SUM(CASE WHEN ImportStatus = 'Processed'	THEN 1 ELSE 0 END) AS Processed
		, SUM(CASE WHEN ImportStatus = 'Verified'	THEN 1 ELSE 0 END) AS Verified
		, SUM(CASE WHEN ImportStatus = 'Duplicate'	THEN 1 ELSE 0 END) AS Duplicate
		, SUM(CASE WHEN ImportStatus = 'Exception'	THEN 1 ELSE 0 END) AS Exception
FROM dbo.EXM_FDI_Personnel
WHERE ImportId = @Importid

SELECT 'dbo.EXM_FDI_CVisit' AS TableName, FT.IMPORTSTATUS, FT.EXCEPTION, FP.xid, * FROM dbo.EXM_FDI_CVisit			FT LEFT OUTER JOIN dbo.EXM_FDI_PERSONNEL FP on FT.IMPORTID = FP.IMPORTID and FT.EMPLOYEE_ID = FP.EMPLOYEE_ID WHERE FT.ImportId = @Importid

--select	ImportId
--		, COUNT(distinct ImportStatus) as ct
--from dbo.EXM_FDI_Personnel
--group by ImportId
--having COUNT(distinct ImportStatus) > 1
--order by COUNT(distinct ImportStatus) desc
--where ImportId = '0A75C471-2F27-4FBA-BCCD-E584C6B2039E'

SELECT 
case when CV.EMPLOYEE_ID is not null then 'Y' 
	when fp.xid in (
						SELECT Source_EMPLOYEE_ID FROM dbo.EXM_EMPLOYEE_MERGE_LOG eml
						JOIN dbo.EXM_MERGE_LOG ml on eml.MERGE_ID = ml.MERGE_ID
						WHERE ml.IS_COMPLETE = 1
					)
		then 'Merged'
else '' end as 'Loaded'
, ft.* 
, p.RACE 'P_RACE', fp.Last_Name, fp.First_Name
, fp.Employee_ID
, fp.Second_ID, fp.XID 'FP_XID'
--, ft.PDFPath, fi.Filepath
--into #TMP_B7D
--into #TMP_BB0
FROM dbo.EXM_FDI_CVisit 				FT 
JOIN dbo.EXM_FDI_PERSONNEL FP on FT.IMPORTID = FP.IMPORTID and FT.EMPLOYEE_ID = FP.EMPLOYEE_ID 
JOIN dbo.EXM_FDI_Import fi on ft.ImportId = fi.ImportId
left outer JOIN personnel p on p.EMPLOYEE_ID = fp.xid 
left outer JOIN CVISIT CV on CV.EMPLOYEE_ID = p.EMPLOYEE_ID
								and CV.VISIT_DATE  = ft.TestDate
								and CV.VISIT_TIME  = coalesce(ft.altTestTime, ft.TestTime)

WHERE FT.ImportId = @Importid
and coalesce(ft.Exception, '') <> 'CALIBRATION'
order by ft.ImportStatus, ft.Exception, ft.tech
--fp.last_name, fp.first_name, fp.xid, 



SELECT 'dbo.EXM_FDI_CVisVital' 			;SELECT FT.IMPORTSTATUS, FT.EXCEPTION, FP.xid, * FROM dbo.EXM_FDI_CVisVital 		FT LEFT OUTER JOIN dbo.EXM_FDI_PERSONNEL FP on FT.IMPORTID = FP.IMPORTID and FT.EMPLOYEE_ID = FP.EMPLOYEE_ID WHERE FT.ImportId = @Importid



SELECT 'dbo.EXM_FDI_Spiro'				;SELECT FT.IMPORTSTATUS, FT.EXCEPTION, FP.xid, * FROM dbo.EXM_FDI_Spiro				FT LEFT OUTER JOIN dbo.EXM_FDI_PERSONNEL FP on FT.IMPORTID = FP.IMPORTID and FT.EMPLOYEE_ID = FP.EMPLOYEE_ID WHERE FT.ImportId = @Importid

--Personnel.EMPLOYEE_ID >> OUT to Internal ID  >>   Back into XID

SELECT 
case when spi.EMPLOYEE_ID is not null then 'Y' 
	when fp.xid in (
						SELECT Source_EMPLOYEE_ID FROM dbo.EXM_EMPLOYEE_MERGE_LOG eml
						JOIN dbo.EXM_MERGE_LOG ml on eml.MERGE_ID = ml.MERGE_ID
						WHERE ml.IS_COMPLETE = 1
					)
		then 'Merged'
else '' end as 'Loaded'
, FT.IMPORTSTATUS, FT.EXCEPTION, FP.xid, ft.TestDate, ft.TestTime
, ft.Age, fp.Birth_Date 'FP_BIRTH_DATE', p.BIRTH_DATE 'P_BIRTH_DATE'
, datepart(year, (ft.TestDate+ft.TestTime ) - fp.Birth_Date ) - 1900  AgeCalc
, (datepart(year, (ft.TestDate+ft.TestTime ) - fp.Birth_Date ) - 1900 ) - ft.Age as AgeVariation
, ft.Sex, fp.Gender, ft.Race, p.RACE 'P_RACE', fp.Last_Name, fp.First_Name
, fp.Employee_ID
, fp.Second_ID, fp.XID 'FP_XID'
--, ft.PDFPath, fi.Filepath
--into #TMP_B7D
--into #TMP_BB0
FROM dbo.EXM_FDI_Spiro				FT 
JOIN dbo.EXM_FDI_PERSONNEL FP on FT.IMPORTID = FP.IMPORTID and FT.EMPLOYEE_ID = FP.EMPLOYEE_ID 
JOIN dbo.EXM_FDI_Import fi on ft.ImportId = fi.ImportId
left outer JOIN personnel p on p.EMPLOYEE_ID = fp.xid 
left outer JOIN SPIROMETRY spi on spi.EMPLOYEE_ID = p.EMPLOYEE_ID
								and spi.TEST_DATE = ft.TestDate
								and spi.TEST_TIME = ft.TestTime

WHERE FT.ImportId = @Importid
and coalesce(ft.Exception, '') <> 'CALIBRATION'
order by ft.ImportStatus, ft.Exception, ft.tech
--fp.last_name, fp.first_name, fp.xid, 


--SELECT ft.importstatus, ft.exception, count(*) 
--FROM dbo.EXM_FDI_Spiro				FT 
--JOIN dbo.EXM_FDI_PERSONNEL FP on FT.IMPORTID = FP.IMPORTID and FT.EMPLOYEE_ID = FP.EMPLOYEE_ID 
--WHERE FT.ImportId = @Importid
--and coalesce(ft.Exception, '') <> 'CALIBRATION'
--group by ft.importstatus, ft.exception

--Importid = 'FF2BDD39-0ED4-4796-A7BE-33E71998B8E9'
--\\zebi\applications\Field_Data_Transfer\Working\mobilecapture\unit-30\380228\20160328\379051-dbo.EXM_Mobile_Capture_032816_1016zip\dbo.EXM_Mobile_Capture_032816_1016.zip
 


SELECT 'dbo.EXM_FDI_Spiro_Effort'		;SELECT FT.IMPORTSTATUS, FT.EXCEPTION,		   * FROM dbo.EXM_FDI_Spiro_Effort		FT																							  WHERE FT.ImportId = @Importid order by ft.Spirometry_ID, Effort_Rank_ID 
SELECT 'dbo.EXM_FDI_VisionTitmus' 		;SELECT FT.IMPORTSTATUS, FT.EXCEPTION, FP.xid, * FROM dbo.EXM_FDI_VisionTitmus 		FT JOIN dbo.EXM_FDI_PERSONNEL FP on FT.IMPORTID = FP.IMPORTID and FT.EMPLOYEE_ID = FP.EMPLOYEE_ID WHERE FT.ImportId = @Importid
SELECT 'dbo.EXM_FDI_VisionKeystone'		;SELECT FT.IMPORTSTATUS, FT.EXCEPTION, FP.xid, * FROM dbo.EXM_FDI_VisionKeystone	FT JOIN dbo.EXM_FDI_PERSONNEL FP on FT.IMPORTID = FP.IMPORTID and FT.EMPLOYEE_ID = FP.EMPLOYEE_ID WHERE FT.ImportId = @Importid
SELECT 'dbo.EXM_FDI_Certification'		;SELECT FT.IMPORTSTATUS, FT.EXCEPTION, FP.xid, * FROM dbo.EXM_FDI_Certification		FT JOIN dbo.EXM_FDI_PERSONNEL FP on FT.IMPORTID = FP.IMPORTID and FT.EMPLOYEE_ID = FP.EMPLOYEE_ID WHERE FT.ImportId = @Importid
SELECT 'dbo.EXM_FDI_Farnsworth' 		;SELECT FT.IMPORTSTATUS, FT.EXCEPTION, FP.xid, * FROM dbo.EXM_FDI_Farnsworth 		FT JOIN dbo.EXM_FDI_PERSONNEL FP on FT.IMPORTID = FP.IMPORTID and FT.EMPLOYEE_ID = FP.EMPLOYEE_ID WHERE FT.ImportId = @Importid
SELECT 'dbo.EXM_FDI_Hearing'	 		;SELECT FT.IMPORTSTATUS, FT.EXCEPTION, FP.xid, * FROM dbo.EXM_FDI_Hearing	 		FT JOIN dbo.EXM_FDI_PERSONNEL FP on FT.IMPORTID = FP.IMPORTID and FT.EMPLOYEE_ID = FP.EMPLOYEE_ID WHERE FT.ImportId = @Importid
SELECT 'dbo.EXM_FDI_Document'			;SELECT FT.IMPORTSTATUS, FT.EXCEPTION, FP.xid, * FROM dbo.EXM_FDI_Document			FT JOIN dbo.EXM_FDI_PERSONNEL FP on FT.IMPORTID = FP.IMPORTID and FT.EMPLOYEE_ID = FP.EMPLOYEE_ID WHERE FT.ImportId = @Importid
SELECT 'dbo.EXM_FDI_QCS_Inbound' 		;SELECT FT.IMPORTSTATUS, FT.EXCEPTION, FP.xid, eo.description , * FROM dbo.EXM_FDI_QCS_Inbound 		FT JOIN dbo.EXM_FDI_PERSONNEL FP on FT.IMPORTID = FP.IMPORTID and FT.EMPLOYEE_ID = FP.EMPLOYEE_ID  JOIN dbo.EXM_Options eo on eo.option_type = ft.OptionType and eo.option_id = ft.OptionId WHERE FT.ImportId = @Importid
SELECT 'dbo.EXM_FDI_Qualfit' 			;SELECT FT.IMPORTSTATUS, FT.EXCEPTION, FP.xid, * FROM dbo.EXM_FDI_Qualfit 			FT JOIN dbo.EXM_FDI_PERSONNEL FP on FT.IMPORTID = FP.IMPORTID and FT.EMPLOYEE_ID = FP.EMPLOYEE_ID WHERE FT.ImportId = @Importid
--SELECT 'dbo.EXM_FDI_RESPFIT' 			;SELECT FT.IMPORTSTATUS, FT.EXCEPTION, FP.xid, * FROM dbo.EXM_FDI_RespFit  			FT JOIN dbo.EXM_FDI_PERSONNEL FP on FT.IMPORTID = FP.IMPORTID and FT.EMPLOYEE_ID = FP.EMPLOYEE_ID WHERE FT.ImportId = @Importid
;




SELECT t.ImportId
, t.OriginalImportDate
, t.Org2_ID
, t.CompanyName
, (SELECT distinct org2_id as "data()" FROM dbo.EXM_FDI_Personnel fpi WHERE fpi.ImportId = t.ImportId for xml path('') ) Porgs
, t.Tech, t.TestingDate, t.Unit
, t.cnt 'Total'
, v.cnt	'Verified'
, ((v.cnt*1.00)/ t.cnt) * 100 pct_V
, f.cnt	'Found'
, c.cnt	'Created'
, convert(varchar(10), c.cnt) + '/' + convert(varchar(10), t.cnt) 
, ((c.cnt*1.00)/ t.cnt) * 100 pct_C
, (((c.cnt*1.00)/ t.cnt) ) * t.cnt wt

, p.cnt	'Processed'
, n.cnt	'Null'
, o.cnt 'Other'
--SELECT * 
--SELECT distinct tech, companyname, '(' + t.Org2_ID + ')' Org2_ID, testingdate , OriginalImportDate
--, convert(varchar(10), c.cnt) + '/' + convert(varchar(10), t.cnt) 
--, ((c.cnt*1.00)/ t.cnt) * 100 pct_C
FROM 
(
	SELECT fp.importid, fi.Org2_ID, co.org_name as CompanyName, fi.OriginalImportDate, fi.Tech, fi.TestingDate, fi.Unit, count(*) 'cnt' 
	FROM dbo.EXM_FDI_Personnel fp 
	JOIN dbo.EXM_FDI_Import fi on fp.ImportId = fi.ImportId
	JOIN dbo.EXM_orginfo co on co.org_id = fi.org2_id 
	WHERE fi.ImportType = 'mobilecapture' 
	and fi.org2_id <> '100001'
	and fi.OriginalImportDate >= '20160101'
	group by fp.importid, fi.Org2_ID, co.ORG_NAME, fi.OriginalImportDate, fi.Tech, fi.TestingDate, fi.Unit 
) T
left outer JOIN 
(
	SELECT fp.importid, count(*) 'cnt' FROM dbo.EXM_FDI_Personnel fp 
	JOIN dbo.EXM_FDI_Import fi on fp.ImportId = fi.ImportId
	WHERE fi.ImportType = 'mobilecapture' and fp.ImportStatus = 'verified' 
	group by fp.importid 
) V on v.ImportId = T.ImportId
left outer JOIN 
(
	SELECT fp.importid, count(*) 'cnt' FROM dbo.EXM_FDI_Personnel fp 
	JOIN dbo.EXM_FDI_Import fi on fp.ImportId = fi.ImportId
	WHERE fi.ImportType = 'mobilecapture' and fp.ImportStatus = 'created' 
	group by fp.importid 
) C on C.ImportId = T.ImportId
left outer JOIN 
(
	SELECT fp.importid, count(*) 'cnt' FROM dbo.EXM_FDI_Personnel fp 
	JOIN dbo.EXM_FDI_Import fi on fp.ImportId = fi.ImportId
	WHERE fi.ImportType = 'mobilecapture' and fp.ImportStatus = 'FOUND' 
	group by fp.importid 
) F on F.ImportId = T.ImportId
left outer JOIN 
(
	SELECT fp.importid, count(*) 'cnt' FROM dbo.EXM_FDI_Personnel fp 
	JOIN dbo.EXM_FDI_Import fi on fp.ImportId = fi.ImportId
	WHERE fi.ImportType = 'mobilecapture' and fp.ImportStatus = 'processed' 
	group by fp.importid 
) P on P.ImportId = T.ImportId
left outer JOIN 
(
	SELECT fp.importid, count(*) 'cnt' FROM dbo.EXM_FDI_Personnel fp 
	JOIN dbo.EXM_FDI_Import fi on fp.ImportId = fi.ImportId
	WHERE fi.ImportType = 'mobilecapture' and fp.ImportStatus is null  
	group by fp.importid 
) N on N.ImportId = T.ImportId
left outer JOIN 
(
	SELECT fp.importid, count(*) 'cnt' FROM dbo.EXM_FDI_Personnel fp 
	JOIN dbo.EXM_FDI_Import fi on fp.ImportId = fi.ImportId
	WHERE fi.ImportType = 'mobilecapture' and fp.ImportStatus not in ('verified','FOUND','created','processed','')  
	group by fp.importid 
) O on O.ImportId = T.ImportId
WHERE ((c.cnt*1.00)/ t.cnt) * 100 = 100
-- or ((c.cnt*1.00)/ t.cnt) * t.cnt > 5

order by t.OriginalImportDate desc 









