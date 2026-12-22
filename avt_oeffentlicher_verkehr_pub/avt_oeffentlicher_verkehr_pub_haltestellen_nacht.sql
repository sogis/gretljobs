SELECT
    haltestellenname,
    didok,
    verkehrsmittel,
    kategorie,
    geometrie
FROM
    avt_oeffentlicher_verkehr_v1.oeffntlchr_vrkehr_haltestelle
WHERE 
    tagnachtverkehr IN ('TagUndNachtverkehr','Nachtverkehr')
;
