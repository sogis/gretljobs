WITH
multipoly AS (
    SELECT
        ST_CollectionExtract(ST_Union(poly, 0.001), 3) AS mpoly,
        gef_max,
        charakterisierung,
        hauptprozess
    FROM 
        splited
    GROUP BY
        gef_max,
        charakterisierung,
        hauptprozess
)

,singlepoly AS (
    SELECT 
        (ST_Dump(mpoly)).geom AS spoly,
        gef_max,
        charakterisierung, 
        hauptprozess
    FROM 
        multipoly
)

,ins_merged AS (
    insert into splited(
        id, 
        poly, 
        point, 
        gef_max, 
        charakterisierung,
        hauptprozess
    )
    SELECT 
        -(row_number() over()) AS new_id,
        spoly,
        st_pointonsurface(spoly),
        gef_max,
        charakterisierung, 
        hauptprozess
    FROM 
        singlepoly
)

-- delete old polygons
DELETE FROM 
	splited
WHERE 
	id >= 0
;