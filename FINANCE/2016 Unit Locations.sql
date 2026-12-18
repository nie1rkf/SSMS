SELECT	B.Unit_No
		, WOH.No_ AS WO_No
		, WOH.[Service End Date] AS Service_Date
		, [Customer No_]
		, [Customer Name]
		, [Service Address]
		, [Service City]
		, [Service State]
		, [Service Post Code]
		, service_type
		

FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN
		(
			SELECT	DISTINCT No_ AS Unit_No
					, [Work Order No_] AS WO_No
			from dbo.[Examinetics$Resource Schedule Entry] RSE
				INNER JOIN
					(
							select	No_ AS Unit_No
									--, [Work Order No_] AS WO_No
									, MAX(Date) AS MAX_Date
							from dbo.[Examinetics$Resource Schedule Entry]
							where year(Date) = 2016
								and No_ in (
							SELECT	No_ AS RES_No
							FROM dbo.[Examinetics$Fixed Asset]
							WHERE Blocked = 0
								AND Inactive = 0
								AND [Resource Type] = 2
								AND [Resource Group No_] IN ('4-MAN UNIT', '8-MAN UNIT', 'MMP-UNIT'))
							GROUP BY No_
					) A ON A.Unit_No = RSE.No_
						AND A.MAX_Date = RSE.Date
					--, [Work Order No_]
		) B ON B.WO_No = WOH.No_
