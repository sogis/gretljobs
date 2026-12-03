SELECT 
    signalstandort,
    nummer,
    beschreibung,
    replace(objektblatt,'G:\documents\ch.so.amb.verkehrskonzept_kkw\', 'https://geo.so.ch/docs/cch.so.amb.verkehrskonzept_kkw/') AS dokument
FROM amb_verkehrskonzept_kkw_goesgen_v1.verkehrsknzpt_kkw_sperrstellen;
