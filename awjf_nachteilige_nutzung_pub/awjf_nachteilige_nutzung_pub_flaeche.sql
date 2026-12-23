WITH

-- Aus allen Flächengeometrien berechnete Fläche pro nachteilige Nutzung
flaeche_berechnet AS (
    SELECT
        flaeche.nachteilige_nutzung_r,
        round(sum(ST_Area(flaeche.geometrie))::numeric, 2) AS flaeche_berechnet
    FROM
        awjf_nachteilige_nutzung_v1.flaeche AS flaeche
    GROUP BY
        flaeche.nachteilige_nutzung_r
),

-- Gemeinden, welche von der Fläche überlagert werden (blosses Berühren zählt nicht)
gemeinden AS (
    SELECT
        flaeche.t_id,
        string_agg(DISTINCT gemeinde.gemeindename, ', ' ORDER BY gemeinde.gemeindename) AS gemeindenamen
    FROM
        awjf_nachteilige_nutzung_v1.flaeche AS flaeche
    INNER JOIN agi_hoheitsgrenzen_pub.hoheitsgrenzen_gemeindegrenze AS gemeinde
        ON ST_Relate(flaeche.geometrie, gemeinde.geometrie, '2********')
    GROUP BY
        flaeche.t_id
),

-- Forstkreise und Forstreviere, welche von der Fläche überlagert werden (blosses Berühren zählt nicht)
forstkreise_forstreviere AS (
    SELECT
        flaeche.t_id,
        string_agg(DISTINCT forstkreis.aname, ', ' ORDER BY forstkreis.aname) AS forstkreise,
        string_agg(DISTINCT forstrevier.aname, ', ' ORDER BY forstrevier.aname) AS forstreviere
    FROM
        awjf_nachteilige_nutzung_v1.flaeche AS flaeche
    INNER JOIN awjf_forstreviere.forstreviere_forstreviergeometrie AS forstgeometrie
        ON ST_Relate(flaeche.geometrie, forstgeometrie.geometrie, '2********')
    LEFT JOIN awjf_forstreviere.forstreviere_forstkreis AS forstkreis
        ON forstgeometrie.forstkreis = forstkreis.t_id
    LEFT JOIN awjf_forstreviere.forstreviere_forstrevier AS forstrevier
        ON forstgeometrie.forstrevier = forstrevier.t_id
    GROUP BY
        flaeche.t_id
)

SELECT
    flaeche.t_ili_tid,
    flaeche.geometrie,
    nachteilige_nutzung.vorhaben,
    nachteilige_nutzung.zustaendigkeit,
    zustaendigkeit.dispname AS zustaendigkeit_txt,
    nachteilige_nutzung.nr_kanton,
    nachteilige_nutzung.nutzungsart,
    nachteilige_nutzung.bemerkung AS bemerkung_nachteilige_nutzung,
    nachteilige_nutzung.datum_amtsblatt_gesuch,
    nachteilige_nutzung.entscheid,
    entscheid.dispname AS entscheid_txt,
    nachteilige_nutzung.datum_entscheid,
    nachteilige_nutzung.flaeche_vereinbart,
    flaeche_berechnet.flaeche_berechnet,
    nachteilige_nutzung.datum_rechtskraft,
    forstkreise_forstreviere.forstkreise,
    forstkreise_forstreviere.forstreviere,
    gemeinden.gemeindenamen,
    nachteilige_nutzung.verfahrensstatus,
    verfahrensstatus.dispname AS verfahrensstatus_txt,
    nachteilige_nutzung.art_bewilligungsverfahren,
    art_bewilligungsverfahren.dispname AS art_bewilligungsverfahren_txt,
    nachteilige_nutzung.sobau_id,
    nachteilige_nutzung.ebau_id,
    flaeche.frist,
    flaeche.frist_verlaengerung,
    flaeche.bemerkung AS bemerkung_geometrie
FROM
    awjf_nachteilige_nutzung_v1.flaeche AS flaeche
INNER JOIN awjf_nachteilige_nutzung_v1.nachteilige_nutzung AS nachteilige_nutzung
    ON flaeche.nachteilige_nutzung_r = nachteilige_nutzung.t_id
LEFT JOIN awjf_nachteilige_nutzung_v1.nachteilige_nutzung_zustaendigkeit AS zustaendigkeit
    ON nachteilige_nutzung.zustaendigkeit = zustaendigkeit.ilicode
LEFT JOIN awjf_nachteilige_nutzung_v1.nachteilige_nutzung_entscheid AS entscheid
    ON nachteilige_nutzung.entscheid = entscheid.ilicode
LEFT JOIN awjf_nachteilige_nutzung_v1.nachteilige_nutzung_verfahrensstatus AS verfahrensstatus
    ON nachteilige_nutzung.verfahrensstatus = verfahrensstatus.ilicode
LEFT JOIN awjf_nachteilige_nutzung_v1.nachteilige_nutzung_art_bewilligungsverfahren AS art_bewilligungsverfahren
    ON nachteilige_nutzung.art_bewilligungsverfahren = art_bewilligungsverfahren.ilicode
LEFT JOIN flaeche_berechnet
    ON flaeche.nachteilige_nutzung_r = flaeche_berechnet.nachteilige_nutzung_r
LEFT JOIN gemeinden
    ON flaeche.t_id = gemeinden.t_id
LEFT JOIN forstkreise_forstreviere
    ON flaeche.t_id = forstkreise_forstreviere.t_id
