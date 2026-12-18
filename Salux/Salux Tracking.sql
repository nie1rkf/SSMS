/****** Script for SelectTopNRows command from SSMS  ******/
SELECT	DISTINCT M.TrackingNumber
		, M.ServiceCode
		, M.ShipperNumber
		, M.ShipperName
		, M.ShipperAddressLine
		, M.ShipperCity
		, M.ShipperState
		, M.ShipperPostalCode
		, M.ShipperCountry
		, M.ConsigneeName
		, M.AttentionName
		, M.ShipToAddressLine1
		, M.ShipToAddressLine2
		, M.ShipToCity
		, M.ShipToState
		, M.ShipToPostalCode
		, M.PkgDescription
		, CONVERT(DATETIME, CONVERT(DATE, M.ManifestDate)) AS ManifestDate
		, CONVERT(DATETIME, CONVERT(DATE, M.PickupDate)) AS PickupDate
		, CASE WHEN O.TrackingNumber IS NOT NULL THEN 'Origin Scanned on ' + CONVERT(VARCHAR(10), OriginDate) END AS Origin_Scan
		, CASE G.[ActivityType]
				WHEN 'VM' THEN 'Void for Manifest'
				WHEN 'UR' THEN 'Undeliverable Returns'
				WHEN 'IR' THEN 'Invoice Removal Successful'
				WHEN 'TC' THEN 'Transport Company USPS scan'
				WHEN 'PS' THEN 'Postal Service Possession Scan'
				WHEN 'FN' THEN 'UPS Access Point/Alternate Delivery Location'
				WHEN 'DS' THEN 'Destination Scan'
				WHEN 'AG' THEN 'Package is in transit to a UPS facility'
				WHEN 'RE' THEN 'UPS Returns Exchange'
				WHEN 'RP' THEN 'Retail Pickup'
				WHEN 'UD' THEN 'Updated delivery date'
				WHEN 'OD' THEN 'Out for Delivery'
				WHEN 'SD' THEN 'Scheduled for Delivery'
				WHEN 'FM' THEN 'Tendered to FMP'
				WHEN 'PT' THEN 'UPS Courier Handoff (Package Tendered)' END  + ' on ' + CONVERT(VARCHAR(10), G.GenericActivityDate) AS ActivityStatus
		, CONVERT(DATETIME, CONVERT(DATE, G.[RescheduledDeliveryDate])) AS [RescheduledDeliveryDate]
		, CASE WHEN D.TrackingNumber IS NOT NULL THEN 'Delivered on ' + CONVERT(VARCHAR(10), DeliveryDate) END AS Delivery_Status
FROM MIS_Reports.dbo.EXM_UPS_QuantumView_Manifest M
	LEFT OUTER JOIN MIS_Reports.dbo.EXM_UPS_QuantumView_Origin O ON O.TrackingNumber = M.TrackingNumber
	LEFT OUTER JOIN MIS_Reports.dbo.EXM_UPS_QuantumView_Generic G ON G.TrackingNumber = M.TrackingNumber
	LEFT OUTER JOIN MIS_Reports.dbo.EXM_UPS_QuantumView_Delivery D ON D.TrackingNumber = M.TrackingNumber
WHERE M.ShipperNumber IN ('0E80Y8', 'C1Y213')
	--AND D.TrackingNumber IS NULL
	 AND DATEDIFF(DAY, CONVERT(DATETIME, CONVERT(DATE, M.PickupDate)), GETDATE()) < 120
	--AND M.TrackingNumber = '1Z0E80Y80357712520'
ORDER BY CONVERT(DATETIME, CONVERT(DATE, M.ManifestDate))
--ORDER BY M.ManifestReferenceNumber, M.PkgReferenceNumber

--SELECT *
--FROM MIS_Reports.dbo.EXM_UPS_QuantumView_Origin
--where TrackingNumber = '1Z0E80Y80357712520'


