UPDATE
    afu_stoffe_feststoffe_pub_v1.feldprobe probe
SET
    abfallklasse_vvea_txt = klasse.dispname
FROM
    afu_stoffe_feststoffe_pub_v1.abfallklasse_vvea klasse
WHERE
    probe.abfallklasse_vvea = klasse.ilicode;
