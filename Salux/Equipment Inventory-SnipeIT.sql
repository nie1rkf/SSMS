
	select *
	from 
	--OPENQUERY([SNIPEIT_PROD], 
	--OPENQUERY([SNIPEIT_TEST], 
	OPENQUERY([SNIPEIT], 
	'SELECT	Kit.id			KitAssetID
			, KMdl.name		KitName
			, Kit.asset_tag KitAssetTag
			, KMdl.id		KitModelID
			, A.ID			AssetID
			, A.name		AssetName
			, Amdl.id		AssetModelID
			, Acat.name		AudType
			, Amfr.name		MfrName
			, Amdl.name		ModelName
			, A.serial		SerialNumber
			, CASE WHEN Acat.name = ''AUD'' AND Amfr.name = ''Examinetics'' AND Amdl.name = ''salux'' THEN REPLACE(REPLACE(A.serial, ''A'', ''''), ''B'', '''') ELSE A.serial END CleanSerialNumber
			, A.asset_tag	AssetTag 
			, A.name		Status_Label

			, ActLog.action_type
			, ActLog.created_at AssignedDateTime
			, concat(usr.first_name , '' '' , usr.last_name , '' ('', usr.username , '')'') as ''ActionUser''

			, ABSKit.id		AbsID
			, ABSKit.name		AbsName
			, ABSKitcat.name	AbsType
			, ABSKitmfr.name	AbsMfrName
			, ABSKitmdl.name	AbsModelName
			, ABSKit.serial		AbsSerialNumber
			, ABSkitMic.Serial	MicSerialNumber
			, ABSkitMic.name	MicName

			, TBLT.asset_tag	TabletAssetTag
			, TBLTMfr.name		TabletMfrName
			, TBLTMdl.name		TabletModelName
			, TBLT.Serial		TabletSerialNumber

	FROM assets A
		JOIN models Amdl on Amdl.id = A.model_id 	
						and Amdl.name = ''salux''
		JOIN manufacturers Amfr on Amfr.id = Amdl.manufacturer_id
		JOIN categories Acat on Acat.id = Amdl.category_id 
							and Acat.name = ''AUD''
		JOIN status_labels S on S.id = A.status_id

	left outer join assets Kit
		join models Kmdl on Kmdl.id = Kit.model_id

		left outer join assets ABSKit
				join models ABSKitmdl on ABSKitmdl.id = ABSKit.model_id 
				join manufacturers ABSKitmfr on ABSKitmfr.id = ABSKitmdl.manufacturer_id
				join categories ABSKitcat on ABSKitcat.id = ABSKitmdl.category_id 
										and ABSKitcat.name = ''ABS''

				left outer join assets ABSkitMic 
						join models ABSKitMicmdl on ABSKitMicmdl.id = ABSkitMic.model_id
					on ABSkitMic.assigned_to  = ABSKit.id
						and ABSkitMic.assigned_type = ''App\\Models\\Asset'' 
						and ABSkitMic.deleted_at is null

			on ABSKit.assigned_to = Kit.id 
				and ABSKit.deleted_at is null 
				and absKit.model_id = 167

		left outer join assets TBLT
				join models TBLTmdl on TBLTmdl.id = TBLT.model_id 
				join manufacturers TBLTmfr on TBLTmfr.id = TBLTmdl.manufacturer_id
				join categories TBLTcat on TBLTcat.id = TBLTmdl.category_id 
										and TBLTcat.id = 10 
			on TBLT.assigned_to = Kit.id 
				and TBLT.assigned_type = ''App\\Models\\Asset'' 
				and TBLT.model_id = 141
				and TBLT.deleted_at is null 

		left outer join action_logs ActLog 
				join
					(
						select	item_id
								, max(id) lastActionID 
						from action_logs 
						where item_type = ''App\\Models\\Asset'' 
							and target_type = ''App\\Models\\WorkOrder'' 
						group by Item_ID
					) la on la.lastActionID = actlog.id
				left outer join users usr on usr.id = ActLog.user_id
				left outer join work_orders WO on WO.ID = ActLog.Target_ID
		on ActLog.item_id = Kit.ID 




	on Kit.id = a.assigned_to 
		and Kit.deleted_at is null 
		and (kmdl.id is null or kmdl.id = 165 )
	where a.assigned_type = ''App\\Models\\Asset'' 

		
	') oda 
		--where Kit.id in (3973)

	--AND a.asset_tag = 04632
/*
	select *
	from 
	--OPENQUERY([SNIPEIT_PROD], 
	--OPENQUERY([SNIPEIT_TEST], 
	OPENQUERY([SNIPEIT], 
	'SELECT Kmdl.id				KitModelID
			, Kit.id			KitAssetID
			, Kmdl.name			KitName
			, Kit.asset_tag		KitAssetTag
			, Kmdl.model_number KitModelNumber
			, KCat.name			KitCategory
			, KMfr.name			KitMfr


			, Amdl.id			AssetModelID
			, A.id				AssetAssetID
			, Amdl.name			AssetName
			, A.asset_tag		AssetTag
			, Amdl.model_number AssetModelNumber
			, ACat.name			AssetCategory
			, AMfr.name			AssetMfr
			, A.serial			AssetSerialNumber



	FROM assets Kit
		join models Kmdl on Kmdl.id = Kit.model_id
		join categories KCat on KCat.id = Kmdl.category_id 
		join manufacturers KMfr on KMfr.id = Kmdl.manufacturer_id

		join assets A on A.assigned_to = Kit.id
		join models Amdl on Amdl.id = A.model_id
		join categories ACat on ACat.id = Amdl.category_id 
		join manufacturers AMfr on AMfr.id = Amdl.manufacturer_id



	WHERE Kit.id = 6227 
	') oda 
	order by AssetName
*/
	--select *
	--FROM Snipeit...assets
	--where assigned_to = 3973