
SELECT T.EMPLOYEE_ID
		, T.ORG9_ID AS NEW_ORG9_ID
		,  O_NEW.ORG_NAME AS NEW_ORG_NAME
		, Z.ORG9_ID AS OLD_ORG9_ID
		, Z.ORG_NAME AS OLD_ORG_NAME
FROM dbO.PERSONNEL T
	INNER JOIN dbo.EXM_ORGINFO O_NEW ON O_NEW.ORG_ID = T.ORG9_ID
	INNER JOIN 
		(
			SELECT R.EMPLOYEE_ID
					, R.ORG9_ID
					, O_NEW.ORG_NAME
			FROM
			(
				select EMPLOYEE_ID
						, parms.parm.query('.').value('(/PERSONNEL/ORG9_ID)[1]', 'varchar(max)') ORG9_ID
				from
				(
					select mod.EMPLOYEE_ID
							, mod.BeforeImage
							,  mod.MOD_DATE_TIME
					from PERSONNEL P 
						INNER JOIN DataPipe_MOD.dbo.MOD ON MOD.EMPLOYEE_ID = P.EMPLOYEE_ID
														and mod.TABLE_NAME = 'PERSONNEL'
														AND mod.MOD_USR_NAME = 'TPA\rfrain'
														and mod.Cols_Updated_List = '[ORG9_ID]'
					where p.ORG2_ID = '110390'
						and convert(datetime, convert(date, mod.MOD_DATE_TIME)) = '11/2/2017'
						AND MOD.MOD_DATE_TIME = '2017-11-02 08:37:17.033'
						--AND P.EMPLOYEE_ID = '14270871'
				) x
				CROSS APPLY BeforeImage.nodes('/PERSONNEL/.') Parms (parm)
			) R
				INNER JOIN dbo.EXM_ORGINFO O_NEW ON O_NEW.ORG_ID = R.ORG9_ID
		) Z ON Z.EMPLOYEE_ID = T.EMPLOYEE_ID
--order by mod.MOD_DATE_TIME


--select * from EXM_ORGINFO where ORG_ID in ('231570', '210191')

