-- Datenumbau von Modell DM01AVSO24LV95 ins neue DMAV
-- Temporäre Lösung bis das Modell DMAV im ganzen Kanton eingeführt ist
-- nomenklatur_flurnamepos neu leer: Es wird kein Umbau gemacht
-- nomenklatur_ortsnamepos neu leer: Es wird kein Umbau gemacht

-- Nomenklatur-Nachführung
WITH basket AS (
    SELECT
        b.t_id AS t_basket,
        d.datasetname AS t_datasetname
    FROM agi_dm01avso24.t_ili2db_dataset AS d
    LEFT JOIN agi_dm01avso24.t_ili2db_basket AS b
        ON d.t_id = b.dataset
    WHERE d.datasetname::int4 = ${bfsnr_param}
      AND b.topic = 'DM01AVSO24LV95.Nomenklatur'
)
INSERT INTO agi_dm01avso24.nomenklatur_nknachfuehrung
SELECT
    nextval('agi_dm01avso24.t_ili2db_seq'::regclass) AS t_id,
    basket.t_basket,
    basket.t_datasetname,
    nf.nbident,
    nf.identifikator,
    nf.beschreibung,
    nf.perimeter,
    nf.gueltigereintrag::date,
    NULL AS datum1
FROM agi_dmav_nomenklatur_v1.nomenklatur_nknachfuehrung AS nf
CROSS JOIN basket
WHERE nf.t_datasetname::int4 = ${bfsnr_param};

-- Flurname
WITH basket AS (
    SELECT
        b.t_id AS t_basket,
        d.datasetname AS t_datasetname
    FROM agi_dm01avso24.t_ili2db_dataset AS d
    LEFT JOIN agi_dm01avso24.t_ili2db_basket AS b
        ON d.t_id = b.dataset
    WHERE d.datasetname::int4 = ${bfsnr_param}
      AND b.topic = 'DM01AVSO24LV95.Nomenklatur'
)
INSERT INTO agi_dm01avso24.nomenklatur_flurname
SELECT
    nextval('agi_dm01avso24.t_ili2db_seq'::regclass) AS t_id,
    basket.t_basket,
    basket.t_datasetname,
    nk.aname,
    nk.geometrie,
    nf_dm01.t_id AS entstehung
FROM basket
CROSS JOIN agi_dmav_nomenklatur_v1.nomenklatur_flurname AS nk
LEFT JOIN agi_dmav_nomenklatur_v1.nomenklatur_nknachfuehrung AS nf_dmav
    ON nk.entstehung = nf_dmav.t_id
LEFT JOIN agi_dm01avso24.nomenklatur_nknachfuehrung AS nf_dm01
    ON nf_dmav.nbident = nf_dm01.nbident
   AND nf_dmav.identifikator = nf_dm01.identifikator
WHERE nk.t_datasetname::int4 = ${bfsnr_param}
  AND nk.untergang IS NULL;

-- Geländename
WITH basket AS (
    SELECT
        b.t_id AS t_basket,
        d.datasetname AS t_datasetname
    FROM agi_dm01avso24.t_ili2db_dataset AS d
    LEFT JOIN agi_dm01avso24.t_ili2db_basket AS b
        ON d.t_id = b.dataset
    WHERE d.datasetname::int4 = ${bfsnr_param}
      AND b.topic = 'DM01AVSO24LV95.Nomenklatur'
)
INSERT INTO agi_dm01avso24.nomenklatur_gelaendename
SELECT
    nextval('agi_dm01avso24.t_ili2db_seq'::regclass) AS t_id,
    basket.t_basket,
    basket.t_datasetname,
    gn.aname,
    nf_dm01.t_id AS entstehung
FROM basket
CROSS JOIN agi_dmav_nomenklatur_v1.nomenklatur_gelaendename AS gn
LEFT JOIN agi_dmav_nomenklatur_v1.nomenklatur_nknachfuehrung AS nf_dmav
    ON gn.entstehung = nf_dmav.t_id
LEFT JOIN agi_dm01avso24.nomenklatur_nknachfuehrung AS nf_dm01
    ON nf_dmav.nbident = nf_dm01.nbident
   AND nf_dmav.identifikator = nf_dm01.identifikator
WHERE gn.t_datasetname::int4 = ${bfsnr_param}
  AND gn.untergang IS NULL;

-- Geländename-Position
WITH basket AS (
    SELECT
        b.t_id AS t_basket,
        d.datasetname AS t_datasetname
    FROM agi_dm01avso24.t_ili2db_dataset AS d
    LEFT JOIN agi_dm01avso24.t_ili2db_basket AS b
        ON d.t_id = b.dataset
    WHERE d.datasetname::int4 = ${bfsnr_param}
      AND b.topic = 'DM01AVSO24LV95.Nomenklatur'
)
INSERT INTO agi_dm01avso24.nomenklatur_gelaendenamepos
SELECT
    nextval('agi_dm01avso24.t_ili2db_seq'::regclass) AS t_id,
    basket.t_basket,
    basket.t_datasetname,
    gnp.geometrie
FROM basket
CROSS JOIN agi_dmav_nomenklatur_v1.nomenklatur_gelaendenamepos AS gnp
WHERE gnp.t_datasetname::int4 = ${bfsnr_param}
  AND gnp.untergang IS NULL;

-- Ortsname
WITH basket AS (
    SELECT
        b.t_id AS t_basket,
        d.datasetname AS t_datasetname
    FROM agi_dm01avso24.t_ili2db_dataset AS d
    LEFT JOIN agi_dm01avso24.t_ili2db_basket AS b
        ON d.t_id = b.dataset
    WHERE d.datasetname::int4 = ${bfsnr_param}
      AND b.topic = 'DM01AVSO24LV95.Nomenklatur'
)
INSERT INTO agi_dm01avso24.nomenklatur_ortsname
SELECT
    nextval('agi_dm01avso24.t_ili2db_seq'::regclass) AS t_id,
    basket.t_basket,
    basket.t_datasetname,
    ona.aname,
    ona.geometrie,
    ona.typ,
    nf_dm01.t_id AS entstehung
FROM basket
CROSS JOIN agi_dmav_nomenklatur_v1.nomenklatur_ortsname AS ona
LEFT JOIN agi_dmav_nomenklatur_v1.nomenklatur_nknachfuehrung AS nf_dmav
    ON ona.entstehung = nf_dmav.t_id
LEFT JOIN agi_dm01avso24.nomenklatur_nknachfuehrung AS nf_dm01
    ON nf_dmav.nbident = nf_dm01.nbident
   AND nf_dmav.identifikator = nf_dm01.identifikator
WHERE ona.t_datasetname::int4 = ${bfsnr_param}
  AND ona.untergang IS NULL;
