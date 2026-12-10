# glance-activity-detail

Glance 通用活动时序详情组件 —— 单图纵叠带（Intervals.icu 时间线式）。
无地图依赖：轨迹是可选模块，本组件只画与时间同序的数值带。

## 文件

| 文件 | 说明 |
|---|---|
| `detail-widget.yml` | 示例 widget（主请求点列 + 子请求头信息，Grafana 数据源） |
| `detail-template.txt` | 纯模板片段（数据源无关） |
| `detail.css` | KPI 条 + 纵叠带 + 同步悬停样式（并入 `theme.custom-css-file`） |
| `sql/example-detail.sql` | 契约形状示范（业务查询放你的数据仓库） |

## 数据契约

```text
POST {Grafana}/api/ds/query
→ results.<refId>.frames[0].data.values = [
    ts[],      // x: 距活动起点分钟数
    s0[], s1[], s2[],   // 系列数值列（空/null = 缺测断带）
    dists[]    // 累计距离 km（横轴公里刻度）
  ]
子请求 detailHead: [name, type, date, dist_m, dur_s, avg_hr, max_hr, cal, has_gps] 单行
```

- 纵叠带自上而下按数据列顺序出现；无有效数据（<2 点）的系列整带不画。
- 每带独立 min/max 纵轴，面积填到带底，左轴竖排标签；配速类「越小越快」系列倒置填充。
- 横轴双刻度：下轨时间（分钟），上轨累计公里；悬停命中带同步读数（时刻/各系数值/距离）。
- 头信息 → KPI 条（距离·时长·平均配速·平均/最大心率·热量，有则出）。

## 快速接入

1. 把 `detail-widget.yml` 的两条 `rawSql` 换成你的业务查询（契约见上）。
2. Bearer Token 换成你的 `${YOUR_TOKEN}`。
3. 把 `detail.css` 并入 Glance 的 `theme.custom-css-file`。
4. 粘进 `glance.yml` 对应页面的 `columns[].widgets`。

## 设计原则

- 时间是主键，带是投影：与 heatmap/line 同一帧列契约、同一套原生 popover 悬停规范。
- 有什么画什么：系列列数与有数与否决定带数，模板不写业务名、不硬造列。
- 视觉重心由数据决定：把最关心的系列放进填充色最强的一带即可。
