SELECT
    haltestellenname,
    didok,
    verkehrsmittel,
    'Platzhalter' AS verkehrsmittel_txt,
    kategorie,
    'Platzhalter' AS kategorie_txt,
    geometrie
FROM
    avt_oeffentlicher_verkehr_v1.oeffntlchr_vrkehr_haltestelle
WHERE 
    tagnachtverkehr IN ('TagUndNachtverkehr','Nachtverkehr')
;
