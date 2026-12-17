/*
Aufbereitung der Eingangsdaten in der Processing-DB, bevor sie verarbeitet werden.
Alle Koordinaten werden auf 1 mm gerundet (ST_ReducePrecision). Ab hier liegen alle Eingangsgeometrien
auf dem 1-mm-Raster. Die Verarbeitungsskripte runden nicht mehr selbst, ihre Verschneidungen rechnen
mit derselben Rasterweite (gridSize 0.001). Neue Eingangstabellen müssen hier ergänzt werden.

Beim Runden kann eine Fläche mit einer Engstelle unter 1 mm in Teile zerfallen. Darum wird die Spalte
auf MultiPolygon umgestellt (in den Modellen meist SURFACE/AREA = Polygon). Das ist unbedenklich, weil die
Processing-DB für jeden Lauf neu aufgebaut wird und aus diesen Schemas nichts exportiert wird
(copy_to_edit liest nur afu_naturgefahren_staging_v1).
Flächen, die schmaler als 1 mm sind, verschwinden beim Runden ganz und werden gelöscht.
Nach dem Typwechsel verwirft PostgreSQL die Statistik der Spalte. ANALYZE erneuert sie, damit die
folgenden Abfragen gut geplant werden.
*/

-- Neudaten: Befunde und Kennwerte

ALTER TABLE afu_naturgefahren_v1.befundabsenkung
    ALTER COLUMN geometrie TYPE geometry(MultiPolygon, 2056)
    USING ST_Multi(ST_ReducePrecision(geometrie, 0.001))
;

DELETE FROM afu_naturgefahren_v1.befundabsenkung
WHERE ST_IsEmpty(geometrie)
;

ANALYZE afu_naturgefahren_v1.befundabsenkung
;

ALTER TABLE afu_naturgefahren_v1.befundeinsturz
    ALTER COLUMN geometrie TYPE geometry(MultiPolygon, 2056)
    USING ST_Multi(ST_ReducePrecision(geometrie, 0.001))
;

DELETE FROM afu_naturgefahren_v1.befundeinsturz
WHERE ST_IsEmpty(geometrie)
;

ANALYZE afu_naturgefahren_v1.befundeinsturz
;

ALTER TABLE afu_naturgefahren_v1.befundbergfelssturz
    ALTER COLUMN geometrie TYPE geometry(MultiPolygon, 2056)
    USING ST_Multi(ST_ReducePrecision(geometrie, 0.001))
;

DELETE FROM afu_naturgefahren_v1.befundbergfelssturz
WHERE ST_IsEmpty(geometrie)
;

ANALYZE afu_naturgefahren_v1.befundbergfelssturz
;

ALTER TABLE afu_naturgefahren_v1.befundsteinblockschlag
    ALTER COLUMN geometrie TYPE geometry(MultiPolygon, 2056)
    USING ST_Multi(ST_ReducePrecision(geometrie, 0.001))
;

DELETE FROM afu_naturgefahren_v1.befundsteinblockschlag
WHERE ST_IsEmpty(geometrie)
;

ANALYZE afu_naturgefahren_v1.befundsteinblockschlag
;

ALTER TABLE afu_naturgefahren_v1.befundhangmure
    ALTER COLUMN geometrie TYPE geometry(MultiPolygon, 2056)
    USING ST_Multi(ST_ReducePrecision(geometrie, 0.001))
;

DELETE FROM afu_naturgefahren_v1.befundhangmure
WHERE ST_IsEmpty(geometrie)
;

ANALYZE afu_naturgefahren_v1.befundhangmure
;

ALTER TABLE afu_naturgefahren_v1.befundpermanenterutschung
    ALTER COLUMN geometrie TYPE geometry(MultiPolygon, 2056)
    USING ST_Multi(ST_ReducePrecision(geometrie, 0.001))
;

DELETE FROM afu_naturgefahren_v1.befundpermanenterutschung
WHERE ST_IsEmpty(geometrie)
;

ANALYZE afu_naturgefahren_v1.befundpermanenterutschung
;

ALTER TABLE afu_naturgefahren_v1.befundspontanerutschung
    ALTER COLUMN geometrie TYPE geometry(MultiPolygon, 2056)
    USING ST_Multi(ST_ReducePrecision(geometrie, 0.001))
;

DELETE FROM afu_naturgefahren_v1.befundspontanerutschung
WHERE ST_IsEmpty(geometrie)
;

ANALYZE afu_naturgefahren_v1.befundspontanerutschung
;

ALTER TABLE afu_naturgefahren_v1.befunduebermurung
    ALTER COLUMN geometrie TYPE geometry(MultiPolygon, 2056)
    USING ST_Multi(ST_ReducePrecision(geometrie, 0.001))
;

DELETE FROM afu_naturgefahren_v1.befunduebermurung
WHERE ST_IsEmpty(geometrie)
;

ANALYZE afu_naturgefahren_v1.befunduebermurung
;

ALTER TABLE afu_naturgefahren_v1.befundueberschwemmungdynamisch
    ALTER COLUMN geometrie TYPE geometry(MultiPolygon, 2056)
    USING ST_Multi(ST_ReducePrecision(geometrie, 0.001))
;

DELETE FROM afu_naturgefahren_v1.befundueberschwemmungdynamisch
WHERE ST_IsEmpty(geometrie)
;

ANALYZE afu_naturgefahren_v1.befundueberschwemmungdynamisch
;

ALTER TABLE afu_naturgefahren_v1.befundueberschwemmungstatisch
    ALTER COLUMN geometrie TYPE geometry(MultiPolygon, 2056)
    USING ST_Multi(ST_ReducePrecision(geometrie, 0.001))
;

DELETE FROM afu_naturgefahren_v1.befundueberschwemmungstatisch
WHERE ST_IsEmpty(geometrie)
;

ANALYZE afu_naturgefahren_v1.befundueberschwemmungstatisch
;

ALTER TABLE afu_naturgefahren_v1.befundufererosion
    ALTER COLUMN geometrie TYPE geometry(MultiPolygon, 2056)
    USING ST_Multi(ST_ReducePrecision(geometrie, 0.001))
;

DELETE FROM afu_naturgefahren_v1.befundufererosion
WHERE ST_IsEmpty(geometrie)
;

ANALYZE afu_naturgefahren_v1.befundufererosion
;

ALTER TABLE afu_naturgefahren_v1.kennwertueberschwemmungfliesstiefe
    ALTER COLUMN geometrie TYPE geometry(MultiPolygon, 2056)
    USING ST_Multi(ST_ReducePrecision(geometrie, 0.001))
;

DELETE FROM afu_naturgefahren_v1.kennwertueberschwemmungfliesstiefe
WHERE ST_IsEmpty(geometrie)
;

ANALYZE afu_naturgefahren_v1.kennwertueberschwemmungfliesstiefe
;

ALTER TABLE afu_naturgefahren_v1.kennwertueberschwemmungfliessgeschwindigkeit
    ALTER COLUMN geometrie TYPE geometry(MultiPolygon, 2056)
    USING ST_Multi(ST_ReducePrecision(geometrie, 0.001))
;

DELETE FROM afu_naturgefahren_v1.kennwertueberschwemmungfliessgeschwindigkeit
WHERE ST_IsEmpty(geometrie)
;

ANALYZE afu_naturgefahren_v1.kennwertueberschwemmungfliessgeschwindigkeit
;

ALTER TABLE afu_naturgefahren_v1.kennwertuebermurungfliesstiefe
    ALTER COLUMN geometrie TYPE geometry(MultiPolygon, 2056)
    USING ST_Multi(ST_ReducePrecision(geometrie, 0.001))
;

DELETE FROM afu_naturgefahren_v1.kennwertuebermurungfliesstiefe
WHERE ST_IsEmpty(geometrie)
;

ANALYZE afu_naturgefahren_v1.kennwertuebermurungfliesstiefe
;

ALTER TABLE afu_naturgefahren_v1.kennwertuebermurungfliessgeschwindigkeit
    ALTER COLUMN geometrie TYPE geometry(MultiPolygon, 2056)
    USING ST_Multi(ST_ReducePrecision(geometrie, 0.001))
;

DELETE FROM afu_naturgefahren_v1.kennwertuebermurungfliessgeschwindigkeit
WHERE ST_IsEmpty(geometrie)
;

ANALYZE afu_naturgefahren_v1.kennwertuebermurungfliessgeschwindigkeit
;

-- Neudaten: Abklärungsperimeter
-- Kein DELETE: Die Zuordnungstabelle zu den Teilaufträgen verweist auf diese Tabelle.
-- Das Modell verlangt mindestens 100 m² pro Fläche. Ein vollständiges Verschwinden beim Runden ist damit ausgeschlossen.

ALTER TABLE afu_naturgefahren_v1.abklaerungsperimeter
    ALTER COLUMN geometrie TYPE geometry(MultiPolygon, 2056)
    USING ST_Multi(ST_ReducePrecision(geometrie, 0.001))
;

ANALYZE afu_naturgefahren_v1.abklaerungsperimeter
;

-- Beurteilungsgebiete (Erhebungsgebiete pro Teilprozess)

ALTER TABLE afu_naturgefahren_beurteilungsgebiet_v1.erhebungsgebiet_absenkung
    ALTER COLUMN geometrie TYPE geometry(MultiPolygon, 2056)
    USING ST_Multi(ST_ReducePrecision(geometrie, 0.001))
;

DELETE FROM afu_naturgefahren_beurteilungsgebiet_v1.erhebungsgebiet_absenkung
WHERE ST_IsEmpty(geometrie)
;

ANALYZE afu_naturgefahren_beurteilungsgebiet_v1.erhebungsgebiet_absenkung
;

ALTER TABLE afu_naturgefahren_beurteilungsgebiet_v1.erhebungsgebiet_einsturz
    ALTER COLUMN geometrie TYPE geometry(MultiPolygon, 2056)
    USING ST_Multi(ST_ReducePrecision(geometrie, 0.001))
;

DELETE FROM afu_naturgefahren_beurteilungsgebiet_v1.erhebungsgebiet_einsturz
WHERE ST_IsEmpty(geometrie)
;

ANALYZE afu_naturgefahren_beurteilungsgebiet_v1.erhebungsgebiet_einsturz
;

ALTER TABLE afu_naturgefahren_beurteilungsgebiet_v1.erhebungsgebiet_fels_berg_sturz
    ALTER COLUMN geometrie TYPE geometry(MultiPolygon, 2056)
    USING ST_Multi(ST_ReducePrecision(geometrie, 0.001))
;

DELETE FROM afu_naturgefahren_beurteilungsgebiet_v1.erhebungsgebiet_fels_berg_sturz
WHERE ST_IsEmpty(geometrie)
;

ANALYZE afu_naturgefahren_beurteilungsgebiet_v1.erhebungsgebiet_fels_berg_sturz
;

ALTER TABLE afu_naturgefahren_beurteilungsgebiet_v1.erhebungsgebiet_hangmure
    ALTER COLUMN geometrie TYPE geometry(MultiPolygon, 2056)
    USING ST_Multi(ST_ReducePrecision(geometrie, 0.001))
;

DELETE FROM afu_naturgefahren_beurteilungsgebiet_v1.erhebungsgebiet_hangmure
WHERE ST_IsEmpty(geometrie)
;

ANALYZE afu_naturgefahren_beurteilungsgebiet_v1.erhebungsgebiet_hangmure
;

ALTER TABLE afu_naturgefahren_beurteilungsgebiet_v1.erhebungsgebiet_permanente_rutschung
    ALTER COLUMN geometrie TYPE geometry(MultiPolygon, 2056)
    USING ST_Multi(ST_ReducePrecision(geometrie, 0.001))
;

DELETE FROM afu_naturgefahren_beurteilungsgebiet_v1.erhebungsgebiet_permanente_rutschung
WHERE ST_IsEmpty(geometrie)
;

ANALYZE afu_naturgefahren_beurteilungsgebiet_v1.erhebungsgebiet_permanente_rutschung
;

ALTER TABLE afu_naturgefahren_beurteilungsgebiet_v1.erhebungsgebiet_spontane_rutschung
    ALTER COLUMN geometrie TYPE geometry(MultiPolygon, 2056)
    USING ST_Multi(ST_ReducePrecision(geometrie, 0.001))
;

DELETE FROM afu_naturgefahren_beurteilungsgebiet_v1.erhebungsgebiet_spontane_rutschung
WHERE ST_IsEmpty(geometrie)
;

ANALYZE afu_naturgefahren_beurteilungsgebiet_v1.erhebungsgebiet_spontane_rutschung
;

ALTER TABLE afu_naturgefahren_beurteilungsgebiet_v1.erhebungsgebiet_stein_block_schlag
    ALTER COLUMN geometrie TYPE geometry(MultiPolygon, 2056)
    USING ST_Multi(ST_ReducePrecision(geometrie, 0.001))
;

DELETE FROM afu_naturgefahren_beurteilungsgebiet_v1.erhebungsgebiet_stein_block_schlag
WHERE ST_IsEmpty(geometrie)
;

ANALYZE afu_naturgefahren_beurteilungsgebiet_v1.erhebungsgebiet_stein_block_schlag
;

ALTER TABLE afu_naturgefahren_beurteilungsgebiet_v1.erhebungsgebiet_uebermurung
    ALTER COLUMN geometrie TYPE geometry(MultiPolygon, 2056)
    USING ST_Multi(ST_ReducePrecision(geometrie, 0.001))
;

DELETE FROM afu_naturgefahren_beurteilungsgebiet_v1.erhebungsgebiet_uebermurung
WHERE ST_IsEmpty(geometrie)
;

ANALYZE afu_naturgefahren_beurteilungsgebiet_v1.erhebungsgebiet_uebermurung
;

ALTER TABLE afu_naturgefahren_beurteilungsgebiet_v1.erhebungsgebiet_ueberschwemmung
    ALTER COLUMN geometrie TYPE geometry(MultiPolygon, 2056)
    USING ST_Multi(ST_ReducePrecision(geometrie, 0.001))
;

DELETE FROM afu_naturgefahren_beurteilungsgebiet_v1.erhebungsgebiet_ueberschwemmung
WHERE ST_IsEmpty(geometrie)
;

ANALYZE afu_naturgefahren_beurteilungsgebiet_v1.erhebungsgebiet_ueberschwemmung
;

ALTER TABLE afu_naturgefahren_beurteilungsgebiet_v1.erhebungsgebiet_ufererosion
    ALTER COLUMN geometrie TYPE geometry(MultiPolygon, 2056)
    USING ST_Multi(ST_ReducePrecision(geometrie, 0.001))
;

DELETE FROM afu_naturgefahren_beurteilungsgebiet_v1.erhebungsgebiet_ufererosion
WHERE ST_IsEmpty(geometrie)
;

ANALYZE afu_naturgefahren_beurteilungsgebiet_v1.erhebungsgebiet_ufererosion
;

-- Altdaten Gefahrenkartierung

ALTER TABLE afu_gefahrenkartierung.gefahrenkartirung_gk_hangmure
    ALTER COLUMN geometrie TYPE geometry(MultiPolygon, 2056)
    USING ST_Multi(ST_ReducePrecision(geometrie, 0.001))
;

DELETE FROM afu_gefahrenkartierung.gefahrenkartirung_gk_hangmure
WHERE ST_IsEmpty(geometrie)
;

ANALYZE afu_gefahrenkartierung.gefahrenkartirung_gk_hangmure
;

ALTER TABLE afu_gefahrenkartierung.gefahrenkartirung_gk_rutsch_kont_sackung
    ALTER COLUMN geometrie TYPE geometry(MultiPolygon, 2056)
    USING ST_Multi(ST_ReducePrecision(geometrie, 0.001))
;

DELETE FROM afu_gefahrenkartierung.gefahrenkartirung_gk_rutsch_kont_sackung
WHERE ST_IsEmpty(geometrie)
;

ANALYZE afu_gefahrenkartierung.gefahrenkartirung_gk_rutsch_kont_sackung
;

ALTER TABLE afu_gefahrenkartierung.gefahrenkartirung_gk_rutsch_spontan
    ALTER COLUMN geometrie TYPE geometry(MultiPolygon, 2056)
    USING ST_Multi(ST_ReducePrecision(geometrie, 0.001))
;

DELETE FROM afu_gefahrenkartierung.gefahrenkartirung_gk_rutsch_spontan
WHERE ST_IsEmpty(geometrie)
;

ANALYZE afu_gefahrenkartierung.gefahrenkartirung_gk_rutsch_spontan
;

ALTER TABLE afu_gefahrenkartierung.gefahrenkartirung_gk_sturz
    ALTER COLUMN geometrie TYPE geometry(MultiPolygon, 2056)
    USING ST_Multi(ST_ReducePrecision(geometrie, 0.001))
;

DELETE FROM afu_gefahrenkartierung.gefahrenkartirung_gk_sturz
WHERE ST_IsEmpty(geometrie)
;

ANALYZE afu_gefahrenkartierung.gefahrenkartirung_gk_sturz
;

ALTER TABLE afu_gefahrenkartierung.gefahrenkartirung_gk_wasser
    ALTER COLUMN geometrie TYPE geometry(MultiPolygon, 2056)
    USING ST_Multi(ST_ReducePrecision(geometrie, 0.001))
;

DELETE FROM afu_gefahrenkartierung.gefahrenkartirung_gk_wasser
WHERE ST_IsEmpty(geometrie)
;

ANALYZE afu_gefahrenkartierung.gefahrenkartirung_gk_wasser
;

ALTER TABLE afu_gefahrenkartierung.gefahrenkartirung_ik_synoptisch_mgdm
    ALTER COLUMN geometrie TYPE geometry(MultiPolygon, 2056)
    USING ST_Multi(ST_ReducePrecision(geometrie, 0.001))
;

DELETE FROM afu_gefahrenkartierung.gefahrenkartirung_ik_synoptisch_mgdm
WHERE ST_IsEmpty(geometrie)
;

ANALYZE afu_gefahrenkartierung.gefahrenkartirung_ik_synoptisch_mgdm
;

ALTER TABLE afu_gefahrenkartierung.gefahrenkartirung_ueberflutungskarte
    ALTER COLUMN geometrie TYPE geometry(MultiPolygon, 2056)
    USING ST_Multi(ST_ReducePrecision(geometrie, 0.001))
;

DELETE FROM afu_gefahrenkartierung.gefahrenkartirung_ueberflutungskarte
WHERE ST_IsEmpty(geometrie)
;

ANALYZE afu_gefahrenkartierung.gefahrenkartirung_ueberflutungskarte
;

-- Gemeindegrenzen

ALTER TABLE agi_hoheitsgrenzen_pub.hoheitsgrenzen_gemeindegrenze
    ALTER COLUMN geometrie TYPE geometry(MultiPolygon, 2056)
    USING ST_Multi(ST_ReducePrecision(geometrie, 0.001))
;

DELETE FROM agi_hoheitsgrenzen_pub.hoheitsgrenzen_gemeindegrenze
WHERE ST_IsEmpty(geometrie)
;

ANALYZE agi_hoheitsgrenzen_pub.hoheitsgrenzen_gemeindegrenze
;

-- Punkte (Fliessrichtungen): Beim Runden bleibt ein Punkt ein Punkt, der Typ ändert sich nicht.

UPDATE afu_naturgefahren_v1.fliessrichtungspfeil
SET geometrie = ST_ReducePrecision(geometrie, 0.001)
;

ANALYZE afu_naturgefahren_v1.fliessrichtungspfeil
;

UPDATE afu_gefahrenkartierung.gefahrenkartirung_punktsignatur
SET geometrie = ST_ReducePrecision(geometrie, 0.001)
;

ANALYZE afu_gefahrenkartierung.gefahrenkartirung_punktsignatur
;
