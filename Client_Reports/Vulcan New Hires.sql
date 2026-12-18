--select *
--from dbo.BATCH
--where Company_No = '112936'
--	and year(Date_Created) = 2022
--	and Source_Type in ('CLIENT')
--	and WO_No = '619279'

--SELECT B.WO_No, *-- COUNT(DISTINCT H.EMPLOYEE_ID ) AS CT
--FROM dbo.HEARING H
--	INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
--						and year(Date_Created) = 2022
--						and Source_Type in ('CLIENT')
--	INNER JOIN dbo.EXM_EMPLOYEE_FEED_112936 T 
--		INNER JOIN
--			(
--				SELECT	EMPLOYEE_ID
--						, MIN(ID) AS MIN_ID
--				FROM dbo.EXM_EMPLOYEE_FEED_112936
--				GROUP BY EMPLOYEE_ID
--			) M ON M.EMPLOYEE_ID = T.EMPLOYEE_ID
--				--AND M.MIN_ID = T.ID
--		ON T.EMPLOYEE_ID = H.EMPLOYEE_ID
--		--AND YEAR(T.ProcessedDate) = 2022
--WHERE B.WO_No = '605397'
----GROUP BY B.WO_No

--SELECT M.*, T.*
--FROM dbo.EXM_EMPLOYEE_FEED_112936 T
--	INNER JOIN
--		(
--			SELECT	EMPLOYEE_ID
--					, MIN(ID) AS MIN_ID
--			FROM dbo.EXM_EMPLOYEE_FEED_112936
--			GROUP BY EMPLOYEE_ID
--		) M ON M.EMPLOYEE_ID = T.EMPLOYEE_ID
--			AND M.MIN_ID = T.ID
--WHERE YEAR(T.ProcessedDate) = 2022


--SELECT B.WO_No
--		, COUNT(*) CT
--SELECT *
--FROM dbo.EXM_EMPLOYEE_FEED_112936 T
--		INNER JOIN
--			(
--				SELECT	EMPLOYEE_ID
--						, MIN(ID) AS MIN_ID
--				FROM dbo.EXM_EMPLOYEE_FEED_112936
--				GROUP BY EMPLOYEE_ID
--			) M ON M.EMPLOYEE_ID = T.EMPLOYEE_ID
--				AND M.MIN_ID = T.ID
--	INNER JOIN dbo.ILOX X 
--			INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
--	--						and year(B.Date_Created) = 2022
--							--and B.Source_Type in ('CLIENT')
--		ON X.EMPLOYEE_ID = T.EMPLOYEE_ID
----WHERE YEAR(T.ProcessedDate) = 2022
----	AND ProcessedStatus & 64 = 64
--	--AND X.EMPLOYEE_ID IS NOT NULL
--	WHERE B.WO_No = '605537'
--GROUP BY B.WO_No

--SELECT *
--FROM dbo.ILOX X
--	INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
--WHERE B.WO_No = '605537'

--SELECT *
--FROM dbo.EXM_EMPLOYEE_FEED_112936 T
--WHERE EMPLOYEE_ID = '19460570'


			SELECT T1.WO_No, COUNT(DISTINCT T1.EMPLOYEE_ID) CT
			FROM
			(
				SELECT	X.EMPLOYEE_ID, B.WO_No
				FROM dbo.BLOODSAMPLE X 
					INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
				where B.Company_No = '112936'
					and year(B.Date_Created) = 2021
					and B.Source_Type in ('CLIENT')

				UNION
				SELECT	X.EMPLOYEE_ID, B.WO_No
				FROM dbo.EXM_Clearance X 
					INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
				where B.Company_No = '112936'
					and year(B.Date_Created) = 2021
					and B.Source_Type in ('CLIENT')

				UNION
				SELECT	X.EMPLOYEE_ID, B.WO_No
				FROM dbo.CVISIT X 
					INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
				where B.Company_No = '112936'
					and year(B.Date_Created) = 2021
					and B.Source_Type in ('CLIENT')

				UNION
				SELECT	X.EMPLOYEE_ID, B.WO_No
				FROM dbo.ECG X 
					INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
				where B.Company_No = '112936'
					and year(B.Date_Created) = 2021
					and B.Source_Type in ('CLIENT')

				UNION
				SELECT	X.EMPLOYEE_ID, B.WO_No
				FROM dbo.HEARING X 
					INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
				where B.Company_No = '112936'
					and year(B.Date_Created) = 2021
					and B.Source_Type in ('CLIENT')

				UNION
				SELECT	X.EMPLOYEE_ID, B.WO_No
				FROM dbo.ILOX X 
					INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
				where B.Company_No = '112936'
					and year(B.Date_Created) = 2021
					and B.Source_Type in ('CLIENT')

				UNION
				SELECT	X.EMPLOYEE_ID, B.WO_No
				FROM dbo.QUESTIONNAIRE X 
					INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
				where B.Company_No = '112936'
					and year(B.Date_Created) = 2021
					and B.Source_Type in ('CLIENT')

				UNION
				SELECT	X.EMPLOYEE_ID, B.WO_No
				FROM dbo.RESPFIT X 
					INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
				where B.Company_No = '112936'
					and year(B.Date_Created) = 2021
					and B.Source_Type in ('CLIENT')

				UNION
				SELECT	X.EMPLOYEE_ID, B.WO_No
				FROM dbo.SPIROMETRY X 
					INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
				where B.Company_No = '112936'
					and year(B.Date_Created) = 2021
					and B.Source_Type in ('CLIENT')

				UNION
				SELECT	X.EMPLOYEE_ID, B.WO_No
				FROM dbo.URINESAMPLE X 
					INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
				where B.Company_No = '112936'
					and year(B.Date_Created) = 2021
					and B.Source_Type in ('CLIENT')

				UNION
				SELECT	X.EMPLOYEE_ID, B.WO_No
				FROM dbo.VISION X 
					INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
				where B.Company_No = '112936'
					and year(B.Date_Created) = 2021
					and B.Source_Type in ('CLIENT')

				UNION
				SELECT	X.EMPLOYEE_ID, B.WO_No
				FROM dbo.XRAY X 
					INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
				where B.Company_No = '112936'
					and year(B.Date_Created) = 2021
					and B.Source_Type in ('CLIENT')
			) T1 
				LEFT OUTER JOIN dbo.EXM_EMPLOYEE_FEED_112936 T
					INNER JOIN
						(
							SELECT	EMPLOYEE_ID
									, MIN(ID) AS MIN_ID
							FROM dbo.EXM_EMPLOYEE_FEED_112936
							GROUP BY EMPLOYEE_ID
						) M ON M.EMPLOYEE_ID = T.EMPLOYEE_ID
							AND M.MIN_ID = T.ID
				ON T.EMPLOYEE_ID = T1.EMPLOYEE_ID
		WHERE (YEAR(T.ProcessedDate) = 2021 OR T.EMPLOYEE_ID IS NULL)
		GROUP BY T1.WO_No
