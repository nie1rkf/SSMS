DECLARE @TBL_TEMP TABLE
(
	DEPARTMENT_ID		INT
	, DEPARTMENT_NAME	NVARCHAR(255)
	, EmailTo			VARCHAR(128)
)

INSERT INTO @TBL_TEMP(DEPARTMENT_ID, DEPARTMENT_NAME, EmailTo)
	VALUES	(13,'Administrative', 'Michelle.Wendel@examinetics.com')
			, (2,'Audiology', 'Cindy.Bloyer@examinetics.com')
			, (3,'DCP', 'Chad.Palmer@examinetics.com')
			, (12,'Executive', 'Michelle.Wendel@examinetics.com')
			, (10,'Field', 'Tim.Sterrett@examinetics.com')
			, (10,'Field', 'Merle.Gardner@examinetics.com')
			, (5,'Financial', 'Melinda.Tiffany@examinetics.com')
			, (15,'Fleet Care', 'Jerry.Jonas@examinetics.com')
			, (4,'HR', 'Susie.Hanna@examinetics.com')
			, (8,'IT', 'Gary.Penegar@examinetics.com')
			, (7,'Marketing', 'Teresa.Youngs@examinetics.com')
			, (9,'Medical Review', 'Deatra.Martin@examinetics.com')
			, (1,'Operations', 'Tim.Sterrett@examinetics.com')
			, (6,'Sales', 'Mike.Sterrett@examinetics.com')

SELECT	T.DEPARTMENT_ID		
		, T.DEPARTMENT_NAME	
		, T.EmailTo			
FROM @TBL_TEMP T
	INNER JOIN
		(
			SELECT 	DISTINCT DEPARTMENT_ID
			FROM
			(
				SELECT 	D.DEPARTMENT_ID
						, P1.PROBLEM_TYPE_ID AS P1
						, JT.STATUS_TYPE_ID
						, JT.DELETED
				FROM dbo.JOB_TICKET JT
					INNER JOIN dbo.CLIENT C ON C.CLIENT_ID = JT.CLIENT_ID
					INNER JOIN dbo.DEPARTMENT D ON D.DEPARTMENT_ID = C.DEPARTMENT_ID
					INNER JOIN dbo.STATUS_TYPE S ON S.STATUS_TYPE_ID = JT.STATUS_TYPE_ID
					INNER JOIN dbo.PROBLEM_TYPE P3 ON P3.PROBLEM_TYPE_ID = JT.PROBLEM_TYPE_ID
					INNER JOIN dbo.PROBLEM_TYPE P2 ON P2.PROBLEM_TYPE_ID = P3.PARENT_ID
					INNER JOIN dbo.PROBLEM_TYPE P1 ON P1.PROBLEM_TYPE_ID = P2.PARENT_ID
												AND P1.PARENT_ID IS NULL
												AND P1.GROUP_ID IS NOT NULL

				--  Insert where there are 2 levels of Problem Types
				UNION ALL
				SELECT 	D.DEPARTMENT_ID
						, P1.PROBLEM_TYPE_ID AS P1
						, JT.STATUS_TYPE_ID
						, JT.DELETED
				FROM dbo.JOB_TICKET JT
					INNER JOIN dbo.CLIENT C ON C.CLIENT_ID = JT.CLIENT_ID
					INNER JOIN dbo.DEPARTMENT D ON D.DEPARTMENT_ID = C.DEPARTMENT_ID
					INNER JOIN dbo.STATUS_TYPE S ON S.STATUS_TYPE_ID = JT.STATUS_TYPE_ID
					INNER JOIN dbo.PROBLEM_TYPE P3 ON P3.PROBLEM_TYPE_ID = JT.PROBLEM_TYPE_ID
					INNER JOIN dbo.PROBLEM_TYPE P1 ON P1.PROBLEM_TYPE_ID = P3.PARENT_ID
												AND P1.PARENT_ID IS NULL
												AND P1.GROUP_ID IS NOT NULL

				--  Insert where there is 1 level of Problem Types
				UNION ALL
				SELECT 	D.DEPARTMENT_ID
						, P1.PROBLEM_TYPE_ID AS P1
						, JT.STATUS_TYPE_ID
						, JT.DELETED
				FROM dbo.JOB_TICKET JT
					INNER JOIN dbo.CLIENT C ON C.CLIENT_ID = JT.CLIENT_ID
					INNER JOIN dbo.DEPARTMENT D ON D.DEPARTMENT_ID = C.DEPARTMENT_ID
					INNER JOIN dbo.STATUS_TYPE S ON S.STATUS_TYPE_ID = JT.STATUS_TYPE_ID
					INNER JOIN dbo.PROBLEM_TYPE P1 ON P1.PROBLEM_TYPE_ID = JT.PROBLEM_TYPE_ID
												AND P1.PARENT_ID IS NULL
												AND P1.GROUP_ID IS NOT NULL
			) X
			WHERE STATUS_TYPE_ID IN (1, 2, 6) -- 1=Open, 2=Pending, 6=Stalled
				-- AND P1 IN (2, 22)	-- 2-Help Desk Corp, 22=Help Desk Field
				AND DELETED = 0
		) A ON A.DEPARTMENT_ID = T.DEPARTMENT_ID
ORDER BY T.DEPARTMENT_NAME
