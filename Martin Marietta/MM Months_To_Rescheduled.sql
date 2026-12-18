		SELECT	BU_No
				, Facility_No
				, Facility_name
				, REGULATORY_AGENCY
				, EMPLOYEE_CT
				, Prev_WO_No
				, Prev_Service_Date
				, Next_WO_No
				, Next_Service_Date
				, WOH_A.Months_To_Rescheduled





		FROM
		(	
			SELECT	T.ClientCode	AS BU_No
					, T.ORG9_ID		AS Facility_No
					, T.ORG9_NAME	AS Facility_name
					, O.REGULATORY_AGENCY
					, COUNT(*) AS EMPLOYEE_CT
			FROM dbo.EXM_EMPLOYEE_FEED_100813 T
				INNER JOIN dbo.EXM_ORGINFO O ON O.ORG_ID = T.ORG9_ID
			WHERE LOG_ID = (SELECT MAX(ID) FROM dbo.EXM_EMPLOYEE_FEED_LOG_100813)
			GROUP BY T.ClientCode
					, T.ORG9_ID
					, T.ORG9_NAME
					, O.REGULATORY_AGENCY
		) F
			LEFT OUTER JOIN
				(
					SELECT	WOC_Customer_No
							, Prev_WO_No
							, Prev_Service_Date
							, Months_To_Rescheduled
					FROM
					(
						SELECT	WOC.[Customer No_]		AS WOC_Customer_No
								, A.No_					AS Prev_WO_No
								, S.Service_Date		AS Prev_Service_Date
								, A.[Months to Reschedule]	AS Months_To_Rescheduled
								, ROW_NUMBER() OVER (PARTITION BY WOC.[Customer No_] ORDER BY A.[Service End Date] DESC) AS ROW_NO
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] A
							INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = A.No_
							INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Customers] WOC ON WOC.[Work Order No_] = A.No_
						WHERE A.[Service Start Date] < CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
							AND A.service_type = 'AUDIO'
					) C
					WHERE ROW_NO = 1
				) WOH_A ON WOH_A.WOC_Customer_No = F.Facility_No COLLATE Latin1_General_100_CI_AS
			LEFT OUTER JOIN
				(
					SELECT	WOC_Customer_No
							, Next_WO_No
							, Next_Service_Date
							, Months_To_Rescheduled
					FROM
					(
						SELECT	WOC.[Customer No_]			AS WOC_Customer_No
								, A.No_						AS Next_WO_No
								, S.Service_Date			AS Next_Service_Date
								, A.[Months to Reschedule]	AS Months_To_Rescheduled
								, ROW_NUMBER() OVER (PARTITION BY WOC.[Customer No_] ORDER BY A.[Service End Date]) AS ROW_NO
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] A
							INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = A.No_
							INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Customers] WOC ON WOC.[Work Order No_] = A.No_
						WHERE A.[Service Start Date] >= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
							AND A.service_type = 'AUDIO'
					) C
					WHERE ROW_NO = 1
				) WOH_B ON WOH_B.WOC_Customer_No = F.Facility_No COLLATE Latin1_General_100_CI_AS
ORDER BY Facility_name