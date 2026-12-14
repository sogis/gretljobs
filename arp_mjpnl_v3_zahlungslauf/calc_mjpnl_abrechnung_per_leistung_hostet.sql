INSERT INTO ${DB_Schema_MJPNL}.mjpnl_abrechnung_per_leistung (
    t_basket,
    vereinbarung,
    leistung_beschrieb,
    abgeltungsart,
    betrag_per_einheit,
    anzahl_einheiten,
    betrag_total,
    auszahlungsjahr,
    status_abrechnung
)
WITH alle_hostet AS (
    -- alle relevanten beurteilungen
    SELECT
        *,
        hostet.t_basket AS beurteilung_t_basket,
        hostet.vereinbarung AS beurteilung_vereinbarung
    FROM 
        ${DB_Schema_MJPNL}.mjpnl_beurteilung_hostet AS hostet
    JOIN
        ${DB_Schema_MJPNL}.mjpnl_vereinbarung AS vereinbarung
        ON 
        hostet.vereinbarung = vereinbarung.t_id
    WHERE
        hostet.mit_bewirtschafter_besprochen IS TRUE
        AND vereinbarung.status_vereinbarung = 'aktiv' AND vereinbarung.bewe_id_geprueft IS TRUE AND vereinbarung.ist_nutzungsvereinbarung IS NOT TRUE
        -- und berücksichtige nur die neusten (sofern mehrere existieren)
        AND hostet.beurteilungsdatum = (SELECT MAX(beurteilungsdatum) FROM ${DB_Schema_MJPNL}.mjpnl_beurteilung_hostet b WHERE b.mit_bewirtschafter_besprochen IS TRUE AND b.vereinbarung = hostet.vereinbarung)
),
united_hostet_leistungen AS (
    -- union aller leistungen
    SELECT -- Abgeltung generisch 
        beurteilung_t_basket AS t_basket,
        beurteilung_vereinbarung AS vereinbarung,
        /* Indiviuelle Werte */
        'Hostet: Abgeltung generisch' AS leistung_beschrieb,
        'pauschal' AS abgeltungsart,
        abgeltung_generisch_betrag AS betrag_per_einheit,
        1 AS anzahl_einheiten,
        abgeltung_generisch_betrag AS betrag_total,
        kantonsintern
    FROM
        alle_hostet
    WHERE
        abgeltung_generisch_betrag > 0

    UNION

    SELECT -- Hostet: Grundbeitrag
        beurteilung_t_basket AS t_basket,
        beurteilung_vereinbarung AS vereinbarung,
        'Hostet: Grundbeitrag' AS leistung_beschrieb,
        'per_stueck' AS abgeltungsart,
        25 AS betrag_per_einheit,
        grundbeitrag_baum_anzahl AS anzahl_einheiten,
        -- hier wird der betrag anhand der anzahl und des einheitsbetrag kalkuliert,
        -- um ungleichheiten mit früheren erntepflicht und ökoplus berechnungen abzufangen
        betrag_per_einheit*anzahl_einheiten AS betrag_total,
        kantonsintern
    FROM
        alle_hostet
    WHERE
        grundbeitrag_baum_anzahl > 0

    UNION

    SELECT -- Hostet: BaumAb40cmDurchmesser
        beurteilung_t_basket AS t_basket,
        beurteilung_vereinbarung AS vereinbarung,
        'Hostet: BaumAb40cmDurchmesser' AS leistung_beschrieb,
        'per_stueck' AS abgeltungsart,
        40 AS betrag_per_einheit,
        beitrag_baumab40cmdurchmesser_anzahl AS anzahl_einheiten,
        beitrag_baumab40cmdurchmesser_total AS betrag_total,
        kantonsintern
    FROM
        alle_hostet
    WHERE
        beitrag_baumab40cmdurchmesser_anzahl > 0

    UNION
    
    SELECT -- Hostet: Öko Maxi
        beurteilung_t_basket AS t_basket,
        beurteilung_vereinbarung AS vereinbarung,
        left(('Hostet: Öko Maxi (' ||
                (SELECT CONCAT_WS(', ',
                    CASE WHEN anzahl_kleinstruktur_sandhaufen>0 THEN 'Kl-Struktur Sandhaufen:'||anzahl_kleinstruktur_sandhaufen END,
                    CASE WHEN anzahl_kleinstruktur_trockensteinmauer>0 THEN 'Kl-Struktur Trockensteinmauer:'||anzahl_kleinstruktur_trockensteinmauer END,
                    CASE WHEN anzahl_kleinstruktur_offene_bodenstellen>0 THEN 'Kl-Struktur Offene Bodenstellen:'||anzahl_kleinstruktur_offene_bodenstellen END,
                    CASE WHEN anzahl_kleinstruktur_steinhaufen>0 THEN 'Kl-Struktur Steinhaufen:'||anzahl_kleinstruktur_steinhaufen END,
                    CASE WHEN anzahl_kleinstruktur_asthaufen>0 THEN 'Kl-Struktur Asthaufen:'||anzahl_kleinstruktur_asthaufen END,
                    CASE WHEN anzahl_kleinstruktur_scheiterbeige>0 THEN 'Kl-Struktur Scheiterbeige:'||anzahl_kleinstruktur_scheiterbeige END,
                    CASE WHEN anzahl_kleinstruktur_lebhag>0 THEN 'Kl-Struktur Lebhag:'||anzahl_kleinstruktur_lebhag END,
                    CASE WHEN anzahl_kleinstruktur_gestufter_waldrand_mit_dornen>0 THEN 'Kl-Struktur Gestufter Waldrand mit Dornen:'||anzahl_kleinstruktur_gestufter_waldrand_mit_dornen END,
                    CASE WHEN anzahl_kleinstruktur_feldbaum_und_insektenbaum>0 THEN 'Kl-Struktur Feldbaum und Insektenbaum:'||anzahl_kleinstruktur_feldbaum_und_insektenbaum END,
                    CASE WHEN anzahl_kleinstruktur_baum_mit_bhd_groesser_40>0 THEN 'Kl-Struktur Baum mit BHD groesser 40:'||anzahl_kleinstruktur_baum_mit_bhd_groesser_40 END,
                    CASE WHEN anzahl_kleinstruktur_totholzbaum_mit_bhd_groesser_25>0 THEN 'Kl-Struktur Totholzbaum mit BHD groesser 25:'||anzahl_kleinstruktur_totholzbaum_mit_bhd_groesser_25 END,
                    CASE WHEN anzahl_kleinstruktur_gepflegte_beerenstraeucher>0 THEN 'Kl-Struktur Gepflegte Beerenstraeucher:'||anzahl_kleinstruktur_gepflegte_beerenstraeucher END,
                    CASE WHEN anzahl_kleinstruktur_feuchtstellen>0 THEN 'Kl-Struktur Feuchtstellen:'||anzahl_kleinstruktur_feuchtstellen END,
                    CASE WHEN anzahl_kleinstruktur_offener_wassergraben>0 THEN 'Kl-Struktur Offener Wassergraben:'||anzahl_kleinstruktur_offener_wassergraben END,
                    CASE WHEN anzahl_kleinstruktur_gemulchte_baumscheiben>0 THEN 'Kl-Struktur Gemulchte Baumscheiben:'||anzahl_kleinstruktur_gemulchte_baumscheiben END,
                    CASE WHEN anzahl_kleinstruktur_gepflegte_beete>0 THEN 'Kl-Struktur Gepflegte Beete:'||anzahl_kleinstruktur_gepflegte_beete END,
                    CASE WHEN anzahl_kleinstruktur_fruehschnitt_drittel_vor_mai>0 THEN 'Kl-Struktur Fruehschnitt drittel vor Mai:'||anzahl_kleinstruktur_fruehschnitt_drittel_vor_mai END,
                    CASE WHEN anzahl_kleinstruktur_fruehbestossung_viertel_vor_mai>0 THEN 'Kl-Struktur Fruehbestossung viertel vor Mai:'||anzahl_kleinstruktur_fruehbestossung_viertel_vor_mai END,
                    CASE WHEN anzahl_kleinstruktur_artenreiche_wiese_bff_ii>0 THEN 'Kl-Struktur Artenreiche Wiese BFF II:'||anzahl_kleinstruktur_artenreiche_wiese_bff_ii END,
                    CASE WHEN anzahl_kleinstruktur_artenreiche_weide_bff_ii>0 THEN 'Kl-Struktur Artenreiche Weide BFF II:'||anzahl_kleinstruktur_artenreiche_weide_bff_ii END,
                    CASE WHEN anzahl_kleinstruktur_nisthilfen_nisthoehlen>0 THEN 'Kl-Struktur Nisthilfen Nisthoehlen:'||anzahl_kleinstruktur_nisthilfen_nisthoehlen END,
                    CASE WHEN anzahl_kleinstruktur_teich_weiher>0 THEN 'Kl-Struktur Teich Weiher:'||anzahl_kleinstruktur_teich_weiher END,
                    CASE WHEN anzahl_kleinstruktur_diverse>0 THEN 'Kl-Struktur Diverse:'||anzahl_kleinstruktur_diverse END,
                    CASE WHEN anzahl_grossstruktur_dornige_strauchgruppe>0 THEN 'Gr-Struktur Dornige Strauchgruppe:'||anzahl_grossstruktur_dornige_strauchgruppe END,
                    CASE WHEN anzahl_grossstruktur_dornige_niederhecke>0 THEN 'Gr-Struktur Dornige Niederhecke:'||anzahl_grossstruktur_dornige_niederhecke END,
                    CASE WHEN anzahl_grossstruktur_mit_saum>0 THEN 'Gr-Struktur mit Saum:'||anzahl_grossstruktur_mit_saum END,
                    CASE WHEN anzahl_grossstruktur_teich_weiher>0 THEN 'Gr-Struktur Teich Weiher:'||anzahl_grossstruktur_teich_weiher END,
                    CASE WHEN anzahl_grossstruktur_diverse>0 THEN 'Gr-Struktur Diverse:'||anzahl_grossstruktur_diverse END
                )) ||
            ')'),2000) AS leistung_beschrieb,
        'per_stueck' AS abgeltungsart,
        10 AS betrag_per_einheit,
        grundbeitrag_baum_anzahl AS anzahl_einheiten,
        beitrag_oekomaxi_total AS betrag_total,
        kantonsintern
    FROM
        alle_hostet
    WHERE
        beitrag_oekomaxi IS TRUE
)
SELECT
    t_basket,
    vereinbarung,
    leistung_beschrieb,
    abgeltungsart,
    betrag_per_einheit,
    anzahl_einheiten,
    betrag_total,
    /* Statisch kalkulierte und gleiche Werte */
    -- aktuelles Jahr
    ${AUSZAHLUNGSJAHR}::integer AS auszahlungsjahr,
    -- Ursprungsstatus mit Ausnahme der kantonsinternen Vereinbarungen
    CASE
        WHEN kantonsintern THEN 'intern_verrechnet'
        ELSE 'freigegeben'
    END AS status_abrechnung
FROM
    united_hostet_leistungen
WHERE
    (
    -- prüft, ob es bereits ausbezahlte nicht-einmalige und nicht-migrierte Leistungen gibt - wenn ja, dann wurde die Auszahlung bereits gemacht und es soll nicht erneut kalkulieren
    SELECT COUNT(*) 
    FROM ${DB_Schema_MJPNL}.mjpnl_abrechnung_per_leistung 
    WHERE auszahlungsjahr = ${AUSZAHLUNGSJAHR}::integer 
    AND status_abrechnung = 'ausbezahlt' 
    AND (einmalig = FALSE OR einmalig IS NULL)
    AND (migriert = FALSE OR migriert IS NULL)
    ) < 5; --Tolleranz, falls fälschlicherweise nicht-einmalige ausbezahlt wurden
