SELECT
    surveydate,
	responsibleauthority,
	country,
	canton,
	location,
	locationdescription,
	astraobjectnumber,
	CASE
	    WHEN closurerequiredstatus = 'Required'
	    THEN 'Required'
	    WHEN closurerequiredstatus = 'NotRequiredImpassableStructure'
	    THEN 'NotRequiredImpassableStructure'
	    WHEN closurerequiredstatus = 'NotRequiredLake5kmWide'
	    THEN 'NotRequiredLake5kmWide'
	    WHEN closurerequiredstatus = 'NotRequiredImpassableNaturalBarrier'
	    THEN 'NotRequiredImpassableNaturalBarrier'
	    WHEN closurerequiredstatus = 'NotRequiredRoad10000VehiclesDay'
	    THEN 'NotRequiredRoad10000VehiclesDay'
	    WHEN closurerequiredstatus = 'Pendent'
	    THEN 'Required'
	END AS closurerequiredstatus,
	CASE
		WHEN structuralclosurepossiblestatus = 'Possible'
		THEN 'Possible'
		WHEN structuralclosurepossiblestatus = 'NotPossibleRailUnderpass'
		THEN 'NotPossibleRailUnderpass'
		WHEN structuralclosurepossiblestatus = 'NotPossibleStreamOrLake'
		THEN 'NotPossibleStreamOrLake'
		WHEN structuralclosurepossiblestatus = 'NotPossibleRoad10000VehiclesDay'
		THEN 'NotPossibleRoad10000VehiclesDay'
		WHEN structuralclosurepossiblestatus = 'PartiallyPossible'
		THEN 'PartiallyPossible'
		WHEN structuralclosurepossiblestatus = 'Pendent'
		THEN 'Possible'
	END AS structuralclosurepossiblestatus,
	attachmentspath,
	alternativecanalfencingbothsides,
	alternativewildlifecameramonitoring,
	alternativewildliferepellentscent,
	requiredmateriala1,
	requiredmateriala2,
	requiredmateriala3,
	requiredmateriala4,
	requiredmaterialb1,
	requiredmaterialb2,
	requiredmaterialb3,
	requiredmaterialb4,
	requiredmaterialb5,
	requiredmaterialc1,
	requiredmaterialc2,
	requiredmaterialc3,
	requiredmateriald1,
	requiredmateriald2,
	requiredmateriald3,
	requiredmateriale1,
	requiredmateriale2,
	requiredmaterialf1,
	requiredmaterialf2,
	requiredmaterialf3,
	requiredmaterialg1,
	requiredmaterialg2,
	requiredmaterialg3,
	requiredmaterialg4,
	comments,
	closurepriority,
	t_lastchange,
	t_createdate,
	t_user
FROM
    alw_tiergesundheit_eindaemmungsbarrieren_v2.tiergesundheit_eindaemmungsbarrieren
;
