WITH
basket AS (
     SELECT 
         t_id 
     FROM 
         afu_naturgefahren_staging_v1.t_ili2db_basket
)

,attribute_mapping AS (
    SELECT 
        'fels_bergsturz' AS teilprozess, 
        CASE 
            WHEN gef_stufe = 'keine' 
            THEN 'nicht_gefaehrdet'
    	    WHEN gef_stufe = 'vorhanden' 
            THEN 'restgefaehrdung'
            WHEN gef_stufe = 'gering' 
            THEN 'gering'
            WHEN gef_stufe = 'mittel' 
            THEN 'mittel' 
            WHEN gef_stufe = 'erheblich' 
            THEN 'erheblich'
        END AS gefahrenstufe, 
        replace(aindex, '_', '') AS charakterisierung, 
        ST_Multi(ST_ReducePrecision(geometrie, 0.001)) AS geometrie --Im neuen Modell sind Multi-Polygone
    FROM 
        afu_gefahrenkartierung.gefahrenkartirung_gk_sturz
    WHERE 
        prozessa = 'Felssturz'
    AND 
        publiziert is true
)

INSERT INTO afu_naturgefahren_staging_v1.gefahrengebiet_teilprozess_fels_bergsturz (
    t_basket,
    teilprozess, 
    gefahrenstufe, 
    charakterisierung, 
    geometrie, 
    datenherkunft, 
    auftrag_neudaten
)
 SELECT
    basket.t_id AS t_basket, 
    teilprozess,
    gefahrenstufe,
    charakterisierung,
    geometrie, 
    'Altdaten' AS datenherkunft,
    null AS auftrag_neudaten
FROM 
    attribute_mapping,
    basket basket
WHERE 
    teilprozess is not null
    AND 
    NOT ST_IsEmpty(geometrie)
;