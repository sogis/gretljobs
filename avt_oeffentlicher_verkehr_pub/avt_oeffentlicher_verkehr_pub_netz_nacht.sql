SELECT
    verkehrsmittel,
    tunnel,
    geometrie
FROM
    avt_oeffentlicher_verkehr.oeffntlchr_vrkehr_netz
WHERE 
    tagnachtverkehr IN ('TagUndNachtverkehr','Nachtverkehr')
;
