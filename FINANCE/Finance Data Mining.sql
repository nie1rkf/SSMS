/****** Script for SelectTopNRows command from SSMS  ******/
IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	XID					VARCHAR(25)
	, EID				VARCHAR(25)
	, LAST_NAME			VARCHAR(30)
	, FIRST_NAME		VARCHAR(30)
	, MIDDLE_NAME		VARCHAR(30)
	, BIRTH_DATE		DATETIME
	, ORG2_ID			VARCHAR(255)
	, ORG2_NAME			VARCHAR(255)
	, ORG9_ID			VARCHAR(255)
	, ORG9_NAME			VARCHAR(255)
	, HOME_ADDRESS		VARCHAR(255)
	, HOME_CITY			VARCHAR(255)
	, HOME_STATE_PROV	VARCHAR(255)
	, HOME_ZIP_PC		VARCHAR(255)
	, HOME_COUNTRY		VARCHAR(255)
)
IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_FINAL'))
DROP TABLE #TBL_FINAL;

CREATE TABLE #TBL_FINAL
(
	XID					VARCHAR(25)
	, EID				VARCHAR(25)
	, LAST_NAME			VARCHAR(30)
	, FIRST_NAME		VARCHAR(30)
	, BIRTH_DATE		DATETIME
	, ORG2_ID			VARCHAR(255)
	, ORG2_NAME			VARCHAR(255)
	, ORG9_ID			VARCHAR(255)
	, ORG9_NAME			VARCHAR(255)
	, HOME_ADDRESS		VARCHAR(255)
	, HOME_CITY			VARCHAR(255)
	, HOME_STATE_PROV	VARCHAR(255)
	, HOME_ZIP_PC		VARCHAR(255)
	, HOME_COUNTRY		VARCHAR(255)
)

--ALTER TABLE dbo.zzz_FRAIN_Finance
--ALTER COLUMN [Customer Name] VARCHAR(255)

INSERT INTO #TBL_TEMP
	--SELECT F.[Last Name]
	--      , F.[First Name or Initial]
	--      , F.[Middle Name or Initial]
	--      , F.[Date of Birth]
	SELECT	
			 P.EMPLOYEE_ID AS XID
			, P.SECOND_ID AS EID
			, P.LAST_NAME
			, P.FIRST_NAME
			, P.MIDDLE_NAME
			, P.BIRTH_DATE
			, P.ORG2_ID
			, O2.ORG_NAME AS ORG2_NAME
			, COALESCE(P.ORG9_ID, 'No Facility') AS ORG9_ID
			, COALESCE(O9.ORG_NAME, 'No Facility') AS ORG9_NAME
			, COALESCE(P.HOME_ADDRESS, '')	AS HOME_ADDRESS
			, COALESCE(P.HOME_CITY, '')		AS HOME_CITY
			, COALESCE(P.HOME_STATE_PROV, '')	AS HOME_STATE_PROV
			, COALESCE(P.HOME_ZIP_PC, '')		AS HOME_ZIP_PC
			, COALESCE(P.HOME_COUNTRY, '')	AS HOME_COUNTRY
			--, F1.*
	FROM dbo.zzz_FRAIN_Finance F
		INNER JOIN dbo.PERSONNEL P 
				INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = P.ORG2_ID
				LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = P.ORG9_ID
			ON P.LAST_NAME = F.[Last Name]
				AND P.FIRST_NAME = F.[First Name or Initial]
				AND REPLACE(P.MIDDLE_NAME, '.', '') = REPLACE(F.[Middle Name or Initial], '.', '')
				AND P.BIRTH_DATE = F.[Date of Birth]
		LEFT OUTER JOIN dbo.zzz_FRAIN_Finance_FINAL F1 ON F1.LAST_NAME = F.[Last Name]
													AND F1.FIRST_NAME = F.[First Name or Initial]
													AND F1.MIDDLE_NAME = F.[Middle Name or Initial]
													 AND F1.BIRTH_DATE = F.[Date of Birth]
	WHERE F.CHECKED = 0
		AND F1.XID IS NULL
--ORDER BY F.[Last Name], F.[First Name or Initial]

--INSERT INTO dbo.zzz_FRAIN_Finance_FINAL ([XID], [EID], [LAST_NAME], [FIRST_NAME], [MIDDLE_NAME], [BIRTH_DATE], [Comp No], [Company Name], [Customer No], [Customer Name], [HOME_ADDRESS], [HOME_CITY], [HOME_STATE_PROV], [HOME_ZIP_PC], [HOME_COUNTRY])
	SELECT	T.XID					
			, T.EID				
			, T.LAST_NAME			
			, T.FIRST_NAME
			, T.MIDDLE_NAME
			, T.BIRTH_DATE		
			, T.ORG2_ID			
			, T.ORG2_NAME			
			, T.ORG9_ID			
			, T.ORG9_NAME			
			, T.HOME_ADDRESS		
			, T.HOME_CITY			
			, T.HOME_STATE_PROV	
			, T.HOME_ZIP_PC		
			, T.HOME_COUNTRY		
	FROM #TBL_TEMP T
		INNER JOIN
			(
				SELECT LAST_NAME, FIRST_NAME,  COUNT(*) ct
				FROM #TBL_TEMP
				GROUP BY LAST_NAME, FIRST_NAME
				HAVING COUNT(*) = 1
			) T1 ON T1.LAST_NAME = T.LAST_NAME
				AND T1.FIRST_NAME = T.FIRST_NAME
				--AND T1.MIDDLE_NAME = T.MIDDLE_NAME


SELECT	T.ORG2_ID			
		, T.ORG2_NAME
		, COUNT(*) CT
	FROM #TBL_TEMP T
GROUP BY T.ORG2_ID
		, T.ORG2_NAME
ORDER BY COUNT(*) DESC

/*
INSERT INTO dbo.zzz_FRAIN_Finance_FINAL ([XID], [EID], [LAST_NAME], [FIRST_NAME], [MIDDLE_NAME], [BIRTH_DATE], [Comp No], [Company Name], [Customer No], [Customer Name], [HOME_ADDRESS], [HOME_CITY], [HOME_STATE_PROV], [HOME_ZIP_PC], [HOME_COUNTRY])
SELECT	T.XID					
		, T.EID				
		, T.LAST_NAME			
		, T.FIRST_NAME
		, T.MIDDLE_NAME
		, T.BIRTH_DATE		
		, T.ORG2_ID			
		, T.ORG2_NAME			
		, T.ORG9_ID			
		, T.ORG9_NAME			
		, T.HOME_ADDRESS		
		, T.HOME_CITY			
		, T.HOME_STATE_PROV	
		, T.HOME_ZIP_PC		
		, T.HOME_COUNTRY		
FROM #TBL_TEMP T
ORDER BY T.LAST_NAME, T.FIRST_NAME, T.XID
-- 2507
-- 2190

UPDATE F
SET F.CHECKED = 1
--SELECT *
FROM zzz_FRAIN_Finance F
	INNER JOIN 
		(
			SELECT	DISTINCT LAST_NAME, FIRST_NAME, MIDDLE_NAME, BIRTH_DATE
			FROM #TBL_TEMP 
		) T ON T.LAST_NAME	= F.[Last Name]
			AND T.FIRST_NAME	= F.[First Name or Initial]
			AND T.MIDDLE_NAME = F.[Middle Name or Initial]
			--AND T.BIRTH_DATE	= F.[Date of Birth]

*/

--UPDATE F
--SET F.CHECKED = 1
----SELECT *
--FROM zzz_FRAIN_Finance F
--	INNER JOIN
--		(
--			SELECT LAST_NAME, FIRST_NAME, MIDDLE_NAME
--			FROM #TBL_TEMP
--			GROUP BY LAST_NAME, FIRST_NAME, MIDDLE_NAME
--			HAVING COUNT(*) = 1
--		) T1 ON T1.LAST_NAME = F.[Last Name]
--			AND T1.FIRST_NAME = F.[First Name or Initial]
--			AND REPLACE(T1.MIDDLE_NAME, '.', '') = REPLACE(F.[Middle Name or Initial], '.', '')


select distinct  f.*

--f.XID, count(*) ct 
from dbo.zzz_FRAIN_Finance  a
	inner join dbo.zzz_FRAIN_Finance_FINAL f on f.LAST_NAME = a.[Last Name]
											and f.FIRST_NAME = a.[First Name or Initial]
											and f.BIRTH_DATE = a.[Date of Birth]
where CHECKED = 1
order by f.LAST_NAME, f.FIRST_NAME

select * 
from dbo.PERSONNEL
where EMPLOYEE_ID in (
 '14898689'
, '14959014'
, '16550574')