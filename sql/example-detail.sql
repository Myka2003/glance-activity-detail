-- glance-activity-detail 契约形状示范（业务查询放你的数据仓库，模板仓只留形状）
-- 主请求: 时序点列。列序固定: t(分钟), s0, s1, s2, dist(km)。
-- 子请求 detailHead: 单行头信息。缺测列用 NULL（模板按空串断带）。
WITH picked AS (
  SELECT id FROM activity.session s
  WHERE EXISTS (SELECT 1 FROM geo.track_points tp WHERE tp.session_id = s.id)
  ORDER BY s.started_at DESC LIMIT 1
),
pts AS (
  SELECT hr, speed_mps, elevation_m, distance_m, observed_at,
         row_number() OVER (ORDER BY observed_at) AS rn,
         extract(epoch FROM observed_at - min(observed_at) OVER ()) / 60.0 AS tmin
  FROM geo.track_points WHERE session_id = (SELECT id FROM picked)
),
tot AS (SELECT count(*) AS n FROM pts)
SELECT round(tmin::numeric, 1) AS t,
       hr AS s0,
       CASE WHEN speed_mps IS NULL OR speed_mps = 0 THEN NULL
            ELSE round((1000.0 / speed_mps / 60.0)::numeric, 2) END AS s1,
       elevation_m AS s2,
       CASE WHEN distance_m IS NULL THEN NULL
            ELSE round((distance_m / 1000.0)::numeric, 2) END AS dist
FROM pts, tot
WHERE rn % GREATEST(1, floor(tot.n / 120.0)::int) = 1 OR rn = tot.n
ORDER BY rn;
