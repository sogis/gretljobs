SELECT
    verkehrsmittel,
    'Platzhalter' AS verkehrsmittel_txt,
    tunnel,
    'Platzhalter' AS tunnel_txt,
    geometrie
FROM
    avt_oeffentlicher_verkehr_v1.oeffntlchr_vrkehr_netz
WHERE 
    tagnachtverkehr IN ('TagUndNachtverkehr','Nachtverkehr')
;
