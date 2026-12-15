-- Datenumbau von Modell DM01AVSO24LV95 ins neue DMAV
-- Temporere Lösung bis das Modell DMAV im ganze Kanton eingeführt ist


DELETE FROM
    agi_dm01avso24.nomenklatur_flurname
	WHERE
		t_datasetname::int4 = ${bfsnr_param}
;

DELETE FROM
    agi_dm01avso24.nomenklatur_flurnamepos
	WHERE
		t_datasetname::int4 = ${bfsnr_param}
;

DELETE FROM
    agi_dm01avso24.nomenklatur_gelaendename
	WHERE
		t_datasetname::int4 = ${bfsnr_param}
;

DELETE FROM
    agi_dm01avso24.nomenklatur_gelaendenamepos
	WHERE
		t_datasetname::int4 = ${bfsnr_param}
;

DELETE FROM
    agi_dm01avso24.nomenklatur_nknachfuehrung
	WHERE
		t_datasetname::int4 = ${bfsnr_param}
;

DELETE FROM
    agi_dm01avso24.nomenklatur_ortsname
	WHERE
		t_datasetname::int4 = ${bfsnr_param}
;

DELETE FROM
    agi_dm01avso24.nomenklatur_ortsnamepos 
	WHERE
		t_datasetname::int4 = ${bfsnr_param}
;

