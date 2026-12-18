IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

select b.WO_No
		, O.ORG_NAME
		, e.Table_Ref
		, CONVERT(DATETIME, CONVERT(DATE, E.CreatedDateTime)) AS CreatedDateTime
		, e.Batch_ID
		, BS.ID AS BasestateID
		, bs.Name AS BaseStateName
		, A.DisplayName
into #tbl_temp
from dbo.EXMFLW_Entities e
	inner join dbo.batch b on b.batch_id = e.batch_id
			INNER JOIN dbo.EXM_ORGINFO O ON O.ORG_ID = B.Company_No
	inner join dbo.EXMFLW_BaseStates bs on bs.id = e.CurrentBaseStateID
	inner join dbo.EXMFLW_UserAccounts ua on ua.id = e.CurrentOwnerID
	LEFT OUTER JOIN 
	(
		SELECT	B1.WO_No
				, E1.ID AS EntityID
				, ESH1.CreatedDateTime
				, FS.BaseStateID
				, BS.Name AS BaseStateName
				, B.DisplayName
		FROM dbo.EXMFLW_Entities E1
			inner join dbo.batch b1 on b1.BATCH_ID = E1.Batch_ID
			INNER JOIN dbo.EXMFLW_EntityStateHistory ESH1 ON ESH1.EntityID = E1.ID	
			INNER JOIN dbo.EXMFLW_FlowStates FS ON FS.ID = ESH1.CurrentFlowStateID
												AND FS.BaseStateID = 75
												AND FS.Deleted = 0
			INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID
												AND BS.Deleted = 0
			LEFT OUTER JOIN
				(
					SELECT	EOH.EntityID
							, EOH.OwnerUserAccountID
							, EOH.OwnerDateTime AS EOH_StartDate
							, COALESCE(LEAD(EOH.OwnerDateTime) OVER (PARTITION BY EOH.EntityID ORDER BY EOH.OwnerDateTime), '1/1/2100') AS EOH_EndDate
							, UA.DisplayName
					FROM dbo.EXMFLW_EntityOwnershipHistory EOH
						INNER JOIN dbo.EXMFLW_UserAccounts UA ON UA.ID = EOH.OwnerUserAccountID
															AND UA.Deleted = 0
				) B ON B.EntityID = ESH1.EntityID
					AND ESH1.CreatedDateTime BETWEEN B.EOH_StartDate AND B.EOH_EndDate
	) A ON A.WO_No = B.WO_No

where e.EntityTypeID NOT IN (1,8)
	and b.WO_No in (
 '643175'
, '610566'
, '598388'
, '608915'
, '523509'
, '609579'
, '627389'
, '625599'
, '616686'
, '626956'
, '626959'
, '626957'
, '637586'
, '615667'
, '615120'
, '625571'
, '579049'
, '646608'
, '616537'
, '616328'
, '413823'
, '612901'
, '649653'
, '613382'
, '615506'
, '413623'
, '619401'
, '584650'
, '619243'
, '650130'
, '650071'
, '621175'
, '621063'
, '621004'
, '619404'
, '619016'
, '622124'
, '622281'
, '622436'
, '621786'
, '624508'
, '620815'
, '616084'
, '627830'
, '616112'
, '621970'
, '622754'
, '627263'
, '633088'
, '637518'
, '583199'
, '624516'
, '627601'
, '624760'
, '618296'
, '657262'
, '592310'
, '627842'
, '661183'
, '631325'
, '627999'
, '624749'
, '627143'
, '628293'
, '661273'
, '532836'
, '628789'
, '629816'
, '664180'

)
  

select	WO_No
		, ORG_NAME
		, min(CreatedDateTime) as CreatedDateTime
		, STUFF((	SELECT DISTINCT ', ' + Table_Ref
					FROM #tbl_temp 
					WHERE WO_No = T.WO_No
						and BasestateID = 2
					FOR XML PATH('')),1,1,''
				) AS Table_Ref
		--, Table_Ref
		--, DisplayName
		, BaseStateName
		, STUFF((	SELECT DISTINCT ', ' + BATCH_ID
					FROM #tbl_temp 
					WHERE WO_No = T.WO_No
						and BasestateID = 2
					FOR XML PATH('')),1,1,''
				) AS BATCH_ID
		, STUFF((	SELECT DISTINCT ', ' + DisplayName
					FROM #tbl_temp 
					WHERE WO_No = T.WO_No
					FOR XML PATH('')),1,1,''
				) AS DisplayName
from #tbl_temp t
WHERE BasestateID = 2
group by WO_No
		, ORG_NAME
		, BaseStateName
ORDER BY min(CreatedDateTime)



IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(

	WO_No	varchar(20)
)

insert into #TBL_TEMP
values
('695937')
, ('726145')
, ('695258')
, ('713472')
, ('695745')
, ('731885')
, ('699777')
, ('695496')
, ('718647')
, ('698592')
, ('696475')
, ('699113')
, ('731500')
, ('695367')
, ('695378')
, ('695482')
, ('698455')
, ('695750')
, ('699639')
, ('695771')
, ('695920')
, ('695602')
, ('696215')
, ('683999')
, ('699986')
, ('698872')
, ('692995')
, ('732186')
, ('709190')
, ('694831')
, ('695752')



insert into EXM_NAVISION.dbo.[Examinetics$Work Order Comment]([Document No_], [Document Line No_], [Code], [Group], [Line No_], [Date], [Comment], [Creator], [Format], [Inactive])
select	t.WO_No
		, coalesce(m.doc_lineno  + 10000, 0) as [Document Line No_]
		, 'ALL' as [Code]
		, '' as [Group]
		, coalesce(m.max_lineno + 10000, 10000) as [Line No_]
		, '6/17/2025' as Date
		, 'Processed without paperwork due to tech/ROMs did not supply Complete datapack. ' as Comment
		, 'TPA\INGRID.SINCLAIR' as Creator
		, 'NORMAL' as [Format]
		, 0 as [Inactive]
from #TBL_TEMP t
	--left outer join EXM_NAVISION.dbo.[Examinetics$Work Order Comment] woc 
			left outer join
				(
					select [Document No_] as WO_No
							, max([Document Line No_]) as doc_lineno
							, max([Line No_]) as max_lineno
					from EXM_NAVISION.dbo.[Examinetics$Work Order Comment]
					group by [Document No_]
				) m on m.WO_No = t.WO_No collate Latin1_General_100_CI_AS
--where t.WO_No = '620618'				
		--on woc.[Document No_] = t.WO_No collate Latin1_General_100_CI_AS


select * 
from EXM_NAVISION.dbo.[Examinetics$Work Order Comment]
					where [Document No_] = '711589'

--select WO_No
--		, '\\zebi\departments\Operations\Shared\Work_Orders_V2' as Directory
--from #TBL_TEMP

select * from  EXM_NAVISION.dbo.[Examinetics$Work Order Comment] where [Document No_] = '713472'