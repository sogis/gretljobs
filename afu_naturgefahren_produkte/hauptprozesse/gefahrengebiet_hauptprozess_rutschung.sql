WITH
basket AS (
     SELECT 
         t_id,
         attachmentkey 
     FROM 
         afu_naturgefahren_staging_v1.t_ili2db_basket
), 

-- zuerst müssen Überlappungen der Teilprozesse "spontane Rutschung" und "Hangmuren" miteinander verschnitten werden. 
-- Grund: Beide haben den Charakterisierungs-Buchstaben H. Es darf in einer Fläche aber kein H1 und H2 (als Beispiel) geben. 
-- Deshalb werden die Polygone gemäss ihrer Charakterisierung (= Priorisierung) miteinander verschnitten. 
 
teilprozesse_spont_rutsch_und_hangmuren AS (
    SELECT 
        gefahrenstufe,
        charakterisierung, 
        teilprozess,
        (ST_Dump(geometrie)).geom AS geometrie
    FROM 
        afu_naturgefahren_staging_v1.gefahrengebiet_teilprozess_spontane_rutschung 
    WHERE 
        datenherkunft = 'Neudaten'
    UNION ALL 
    SELECT 
        gefahrenstufe,
        charakterisierung, 
        teilprozess,
        (ST_Dump(geometrie)).geom AS geometrie
    FROM 
        afu_naturgefahren_staging_v1.gefahrengebiet_teilprozess_hangmure 
    WHERE 
        datenherkunft = 'Neudaten'
)

-- Der erste Verschnitt erfolgt gemäss den Gefahrenstufen. Dies ist wichtig, weil bei diesen Prozessen ein H2 "mittel" 
-- und ein H4 "gering" sein kann (geteilte Kästchen).

,teilprozesse_spont_rutsch_und_hangmuren_prio AS (
    SELECT 
        gefahrenstufe, 
        charakterisierung, 
        teilprozess,
        geometrie,
        CASE 
            WHEN gefahrenstufe = 'restgefaehrdung' 
            THEN 0 
            WHEN gefahrenstufe = 'gering' 
            THEN 1 
            WHEN gefahrenstufe = 'mittel' 
            THEN 2 
            WHEN gefahrenstufe = 'erheblich' THEN 3
        END AS prio  
    FROM 
        teilprozesse_spont_rutsch_und_hangmuren
)

,teilprozesse_spont_rutsch_und_hangmuren_prio_clip AS (
    SELECT 
        a.gefahrenstufe, 
        a.charakterisierung, 
        teilprozess,
        ST_Multi(COALESCE(
            ST_CollectionExtract(ST_Difference(a.geometrie, blade.geometrie, 0.001), 3),
            a.geometrie
        )) AS geometrie
    FROM  
        teilprozesse_spont_rutsch_und_hangmuren_prio AS a
    CROSS JOIN LATERAL (
        SELECT 
            ST_CollectionExtract(ST_Union(geometrie, 0.001), 3) AS geometrie
        FROM   
            teilprozesse_spont_rutsch_und_hangmuren_prio AS b
        WHERE 
            a.geometrie && b.geometrie 
            AND 
            a.prio < b.prio              
    ) AS blade      
)

-- Dann werden die Gebiete noch gemäss ihrer Charakteristik verschnitten, damit sichergestellt ist, dass wirklich nur noch 
-- eine H - Fläche übrig ist (bei anderen Hauptprozessen ist dies nicht nötig, weil unterschiedliche Buchstaben)

,teilprozesse_spont_rutsch_und_hangmuren_2_prio AS (
    SELECT 
        gefahrenstufe, 
        charakterisierung, 
        teilprozess,
        geometrie,
        CASE 
            WHEN charakterisierung = 'H10' THEN 0::integer 
            ELSE substring(charakterisierung FROM 2 FOR 1)::integer 
        END AS prio 
    FROM 
        teilprozesse_spont_rutsch_und_hangmuren_prio_clip
)

,teilprozesse_spont_rutsch_und_hangmuren_2_prio_clip AS (
    SELECT 
        a.gefahrenstufe, 
        a.charakterisierung, 
        teilprozess,
        ST_Multi(COALESCE(
            ST_CollectionExtract(ST_Difference(a.geometrie, blade.geometrie, 0.001), 3),
            a.geometrie
        )) AS geometrie
    FROM  
        teilprozesse_spont_rutsch_und_hangmuren_2_prio AS a
    CROSS JOIN LATERAL (
        SELECT 
            ST_CollectionExtract(ST_Union(geometrie, 0.001), 3) AS geometrie
        FROM   
            teilprozesse_spont_rutsch_und_hangmuren_2_prio AS b
        WHERE 
            a.geometrie && b.geometrie 
            AND 
            a.prio < b.prio              
    ) AS blade      
)

,hauptprozess_rutschung AS ( 
    SELECT
        gefahrenstufe, 
        charakterisierung, 
        teilprozess,
        (st_dump(geometrie)).geom AS geometrie  
    FROM 
        afu_naturgefahren_staging_v1.gefahrengebiet_teilprozess_permanente_rutschung
    WHERE 
        datenherkunft = 'Neudaten'
    UNION ALL 
    SELECT 
        gefahrenstufe,
        charakterisierung, 
        teilprozess,
        (ST_Dump(geometrie)).geom AS geometrie
    FROM 
        teilprozesse_spont_rutsch_und_hangmuren_2_prio_clip
)

,hauptprozess_rutschung_clean AS (
    SELECT 
        gefahrenstufe, 
        charakterisierung, 
        teilprozess,
        geometrie 
    FROM 
        hauptprozess_rutschung 
)

,hauptprozess_rutschung_clean_prio AS (
    SELECT 
        gefahrenstufe, 
        charakterisierung, 
        teilprozess,
        geometrie,
        CASE 
            WHEN gefahrenstufe = 'restgefaehrdung' THEN 0 
            WHEN gefahrenstufe = 'gering' THEN 1 
            WHEN gefahrenstufe = 'mittel' THEN 2 
            WHEN gefahrenstufe = 'erheblich' THEN 3
        END AS prio 
    FROM 
        hauptprozess_rutschung_clean
)

,hauptprozess_rutschung_clean_prio_clip AS (
    SELECT 
        a.gefahrenstufe, 
        a.charakterisierung, 
        teilprozess,
        ST_Multi(COALESCE(
            ST_CollectionExtract(ST_Difference(a.geometrie, blade.geometrie, 0.001), 3),
            a.geometrie
        )) AS geometrie
    FROM  
        hauptprozess_rutschung_clean_prio AS a
    CROSS JOIN LATERAL (
        SELECT 
            ST_CollectionExtract(ST_Union(geometrie, 0.001), 3) AS geometrie
        FROM   
            hauptprozess_rutschung_clean_prio AS b
        WHERE 
            a.geometrie && b.geometrie 
            AND 
            a.prio < b.prio              
    ) AS blade      
)

,hauptprozess_rutschung_boundary AS (
    SELECT 
        ST_Union(ST_Boundary(geometrie), 0.001) AS geometrie
    FROM
        hauptprozess_rutschung_clean_prio_clip
)

,hauptprozess_rutschung_split_poly AS (
    SELECT 
        (ST_dump(ST_polygonize(geometrie))).geom AS geometrie
    FROM
        hauptprozess_rutschung_boundary
)

,hauptprozess_rutschung_split_poly_points AS (
    SELECT 
        ROW_NUMBER() OVER() AS id,
        geometrie AS poly,
        ST_pointonsurface(geometrie) AS point
    FROM
        hauptprozess_rutschung_split_poly
)
    
,hauptprozess_rutschung_point_on_polygons AS (
    SELECT 
        s.id,
        p.gefahrenstufe,
        string_agg(p.charakterisierung,', ') AS charakterisierung,
        string_agg(p.teilprozess,', ') AS teilprozess
    FROM
        hauptprozess_rutschung_split_poly_points s
    JOIN
        hauptprozess_rutschung_clean_prio_clip p ON st_within(s.point, p.geometrie)
    GROUP BY 
        s.id,
        p.gefahrenstufe
)

,hauptprozess_rutschung_charakterisierung_agg AS (
    SELECT 
        polygone.gefahrenstufe,
        polygone.charakterisierung,
        polygone.teilprozess,
        point.poly AS geometrie
    FROM 
        hauptprozess_rutschung_split_poly_points point 
    LEFT JOIN 
        hauptprozess_rutschung_point_on_polygons polygone 
        ON 
        polygone.id = point.id
)

-- Flächen mit gleicher Gefahrenstufe und gleicher Charakterisierung können zusammengefasst werden

,hauptprozess_rutschung_union AS (
    SELECT 
        gefahrenstufe,
        charakterisierung,
        teilprozess,
        ST_CollectionExtract(ST_Union(geometrie, 0.001), 3) AS geometrie
    FROM 
        hauptprozess_rutschung_charakterisierung_agg
    group by 
        gefahrenstufe,
        charakterisierung,
        teilprozess 
)

--Die Flächen müssen wieder getrennt werden.

,hauptprozess_rutschung_dump AS (
    SELECT 
        gefahrenstufe,
        charakterisierung,
        teilprozess,
        (st_dump(geometrie)).geom AS geometrie
    FROM 
        hauptprozess_rutschung_union
)

INSERT INTO afu_naturgefahren_staging_v1.gefahrengebiet_hauptprozess_rutschung (
    t_basket, 
    hauptprozess, 
    gefahrenstufe, 
    charakterisierung, 
    teilprozess,
    geometrie, 
    datenherkunft, 
    auftrag_neudaten
)

SELECT 
    basket.t_id AS t_basket,
    'rutschung' AS hauptprozess,
    gefahrenstufe,
    charakterisierung,
    teilprozess,
    st_multi(geometrie) AS geometrie,
    'Neudaten' AS datenherkunft, 
    basket.attachmentkey AS auftrag_neudaten   
FROM 
    basket,
    hauptprozess_rutschung_dump
WHERE 
    charakterisierung is not null 
;
