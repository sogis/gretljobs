UPDATE
    afu_stoffe_grundwasser_pub_v1.feldprobe probe
SET
    beurteilungsklasse_txt = klasse.dispname
FROM
    afu_stoffe_grundwasser_pub_v1.beurteilungsklasse klasse
WHERE
    probe.beurteilungsklasse = klasse.ilicode;
