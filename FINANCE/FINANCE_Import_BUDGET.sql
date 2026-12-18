--select	a.month_date
--		, a.plan_type
--		, a.entry_type
update a
set		a.rev_audio							= round(a.rev_audio, 2)				
		, a.rev_mmp							= round(a.rev_mmp, 2)							
		, a.rev_ness						= round(a.rev_ness, 2)						
		, a.rev_clearance					= round(a.rev_clearance, 2)					
		, a.rev_dataservices				= round(a.rev_dataservices, 2)				
		, a.rev_prosvcs						= round(a.rev_prosvcs, 2)						
		, a.rev_other						= round(a.rev_other, 2)						
		, a.ops_audioWO						= round(a.ops_audioWO, 2)						
		, a.ops_audiounitdays				= round(a.ops_audiounitdays, 2)				
		, a.ops_audioOHSdays				= round(a.ops_audioOHSdays, 2)				
		, a.ops_mmpWO						= round(a.ops_mmpWO, 2)						
		, a.ops_mmpunitdays					= round(a.ops_mmpunitdays, 2)					
		, a.ops_mmpOHSdays					= round(a.ops_mmpOHSdays, 2)					
		, a.budg_audio_per_diems			= round(a.budg_audio_per_diems, 2)			
		, a.budg_audio_lodging				= round(a.budg_audio_lodging, 2)				
		, a.budg_audio_car_rentals			= round(a.budg_audio_car_rentals, 2)			
		, a.budg_audio_flights				= round(a.budg_audio_flights, 2)				
		, a.plan_audio_per_diems			= round(a.plan_audio_per_diems, 2)			
		, a.plan_audio_lodging				= round(a.plan_audio_lodging, 2)				
		, a.plan_audio_car_rentals			= round(a.plan_audio_car_rentals, 2)			
		, a.plan_audio_flights				= round(a.plan_audio_flights, 2)				
		, a.budg_audio_HH					= round(a.budg_audio_HH, 2)					
		, a.budg_audio_HA					= round(a.budg_audio_HA, 2)					
		, a.budg_audio_Routed				= round(a.budg_audio_Routed, 2)				
		, a.budg_audio_Rail					= round(a.budg_audio_Rail, 2)					
		, a.budg_audio_avg_flight			= round(a.budg_audio_avg_flight, 2)			
		, a.budg_MMP_per_diems				= round(a.budg_MMP_per_diems, 2)				
		, a.budg_MMP_lodging				= round(a.budg_MMP_lodging, 2)				
		, a.budg_MMP_flights				= round(a.budg_MMP_flights, 2)				
		, a.budg_MMP_car_rentals			= round(a.budg_MMP_car_rentals, 2)			
		, a.budg_lodging_default			= round(a.budg_lodging_default, 2)			
		, a.budg_audio_breakfast			= round(a.budg_audio_breakfast, 2)			
		, a.budg_audio_lunch				= round(a.budg_audio_lunch, 2)				
		, a.budg_audio_dinner				= round(a.budg_audio_dinner, 2)				
		, a.budg_audio_flight_wchg			= round(a.budg_audio_flight_wchg, 2)
		
select *	
from dbo.Examinetics$EXM_Budget_NEW a
	--inner join [framauro\delta].exm_navision.dbo.Examinetics$Budget_2018 b on b.[Period Start] = a.month_date
	--													and b.[Plan Code] = a.plan_type
	--													and b.entry = a.entry_type
where a.plan_type in ('2018_Q2_FC')
order by a.entry_type, a.plan_type, a.month_date

AUDIO Rev
MMP Rev
NESS Rev
CLEARANCE Rev
DATASVCS Rev
PROSVCS Rev
OTHER Rev
Audio Work Orders
Audio Unit Prod Days
Audio OHS Prod Days
OPS MMP WO
OPS MMP Unit Days
OPS MMP OHS Days
Budg Audio Per Diems
Budg Audio Lodging
Budg Audio Car Rental
Budg Audio Car Flights
Plan Audio Per Diem
Plan Audio Lodging
Plan Audio Car Rental
Plan Audio Flights
Budg Audio HH
Budg Audio HA
Budg Audio Routed
Budg Audio Rail
Budg Audio Avg Flight
Budg MMP Per Diem
Budg MMP Lodging
Budg MMP Flights
Budg MMP Car Rental
Budg Lodging Default
Budg Audio Breakfast
Budg Audio Lunch
Budg Audio Dinner
Budg Audio Flight Wchg
