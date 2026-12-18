# 室内温湿度测绘 | 组长交接单

## 合并到小组报告

课程模板由 [template](https://github.com/leeee00000/rbe201_group_report/tree/template) 统一维护。单独编译时，将模板导出到空目录，再按原相对路径放入 `classroom_multirun/`，在该目录根部运行下方的编译步骤。合稿时只复制 `classroom_multirun/`，保留合稿现有的主文件、模板和元数据。请勿将整个 `hang` 分支直接合并到合稿，以免同步删除模板。

将 `classroom_multirun/` 保持在报告根目录。在 Testing, Mapping and Results 中、采集软件介绍之后插入 `\input{classroom_multirun/report_section}`。引用 `\ref{sec:hang-room}`，不要写死预览编号。英文稿只依赖课程模板及 `results/D15_1448/` 内的 `map.pdf`、`bend_effect.pdf`。中文核对稿共用标签，单独编译。两个预览均为 3 页，合并后按总报告的页码和浮动体重新检查。

- [英文正文](report_section.tex) · [英文预览](results/comparison/report_preview.pdf)
- [中文核对稿](report_section-zh.tex) · [中文预览](results/comparison/report_preview-zh.pdf)
- [五轮定位依据及复现说明](README.md) · [请求明细](results/comparison/all_requests.csv)

### 12 月 17 日更新

请一并替换英文正文、两张主图及汇总表的面积数字。主轮 50 对有效读数中，原先仅 44 对参与三角形插值。右侧 T02 仅参与下方一个三角形，T05、T06、T09、T10、T13、T14 未参与。按右侧相邻网格的对角线选择 1.85 m 后，全部 50 对均参与插值。原始输入、时间戳、坐标、超时和重试统计未变。历史 S18 核查留在工程文件中。

- [右侧七点核验](results/D15_1448/right_edge_check.png) 与 [逐点核验表](results/comparison/interpolation_audit.csv) 对照相同 50 个点在不同门限下的实际参与情况。门限从 1.80 调整到 1.85 m 时，63 个三角形增至 75 个，42.45 m² 增至 52.41 m²，增加 9.96 m²。
- [正式采样方案对照](results/D15_1448/bend_effect.pdf) 固定 1.85 m，对比同一轮的 34 个横标和 34 个横标加 16 个拐点，增加 21.11 m²。这项差值用于 Area 5。两项差值来自不同的比较，不能合计。

### Summary Table 建议行

| Assessment area | Extension | Measured benefit | Evidence |
|---|---|---|---|
| 5 · Temperature and Humidity Mapping | Floor-plan maps with a distance limit on interpolation and a same-run comparison of sampling plans | Adding 16 bend readings to 34 crossings increased the supported area from 31.30 to 52.41 m² (+67.4%) at a 1.85 m edge limit. Both outer strips gained coverage. | Section `\ref{sec:hang-room}`, Table `\ref{tab:hang-qc}`, Figures `\ref{fig:hang-map}` and `\ref{fig:hang-bends}` |

Area 4 由采集软件章节说明如何在拐点发起带独立编号的请求、重读和记录时间戳。Area 5 使用同一批观测复核位置，比较保留与移除拐点后的地图。两处可相互引用，67.4% 的增幅只在 Area 5 计一次。它描述可插值面积，不代表任务成功率、精度或节能收益。

## 组长优先补证

1. **现场几何。** 团队原图标为“实测点距”的 ED、PC、UA、VB 分别为 110、122、122、133 cm。图注另给行距 120 cm、S02 至 DC 和 F 至 AB 的垂距 35、20 cm。未找到带日期的原始量尺表或完整墙长。请优先量 S05–T02、S12–T05、S13–T06 等右侧横向间距及相邻行距，并复核偏差较大的 PC、VB。按同一 O、OP 基准记录四角和侧墙沿程偏移、AB/BC/CD/DA 各段、OP、OU 及探头相对触发点的位置。图上右侧约 1.38 m 宽，配合 1.20 m 行距，对角线约 1.83 m，接近判定门限。取得修订尺寸后应更新几何函数、重算两种方案和门限敏感性，并同步更新正文、图表和核验基准。现有 81.75 m² 仅为图纸面积。
2. **部署与读数来源。** 请采集负责人按 RunID 提供实际部署的完整提交号、未提交改动和配置备份，核对驱动是否返回缓存值。五轮归档的 `manifest.json` 和 `measurement` 结果未提供部署哈希或 DHT11 新鲜度标记。`vision_fresh` 仅涉及视觉。没有额外证据时保留现稿限定，不能把 176 对读数声明成 176 次独立的传感器转换。

## 工程证据与版本

- 数据和车载帧来自团队 [rbe201project 的 data 归档](https://github.com/leeee00000/rbe201project/tree/7911ba45fbc4843c2f8a2d62c65f68c278e79d8f/logs)，固定提交 `7911ba45fbc4843c2f8a2d62c65f68c278e79d8f`。它只标识数据版本。压缩包路径、SHA-256、时间及事件计数见 [inputs/index.csv](inputs/index.csv)。
- 房间图由团队提供，标尺 76.085 px/m。几何函数沿用 [旧工程归档](https://github.com/leeee00000/rbe201_group_report/tree/c3b3e9519d096adafd11818118e54f83a600c468) `c3b3e9519d096adafd11818118e54f83a600c468` 的 `RBE201_Classroom_20261214_1453.zip`。像素坐标和标尺保存在 [floorDrawing.m](floorDrawing.m)。四段均方根偏差 4.88 cm 仅衡量与图注的一致性。
- 五轮数据分析基线为 [0257ab8](https://github.com/leeee00000/rbe201_group_report/commit/0257ab8a696776adfc71ed6117a3899da4bd17d8)，上版报告为 [eb366ba](https://github.com/leeee00000/rbe201_group_report/commit/eb366ba0a61fe709067f2de9250a1e526d532627)。本次核对 46 个输入文件和各轮站点表，与上版完全一致。重算后两轮的三角网格、更新覆盖面积、逐点核验与图表。用 `git log -1 --format=%H -- classroom_multirun/report_section.tex` 查询报告正文版本。

| 时间（2026 年，UTC+8） | RunID | 位置核验要点 |
|---|---|---|
| 12-14 14:31 | `run_20261214_143106_048088_0c45d461` | 起点不唯一，12 对仅分析时序 |
| 12-14 14:34 | `run_20261214_143421_381801_458fff70` | 首标 S04，软件 #15 在 S18 |
| 12-14 14:53 | `run_20261214_145319_591644_3d9ac395` | S18 的结果事件 4507 超时 |
| 12-15 14:42 | `run_20261215_144215_000567_89f3e254` | #5、#6 位置不明，S07 经过但未触发 |
| 12-15 14:48 | `run_20261215_144858_297041_0a780535` | 34 个横标和 16 个拐点均有读数 |

五轮 `inputs/<key>/index.json` 中的 `manifest.options` 一致。视觉模式，方向和起点选项均为 A，DHT 开启，PWM 上限 900，转弯 PWM 600，定时入弯 0.25 s，锐角入弯 0.20 s，转弯开、关各 300 ms。完整配置见[主轮清单](inputs/D15_1448/index.json)。导航标记匹配窗口为 ±0.5 s。Delaunay 三角形三边上限 1.85 m。敏感性试算使用 1.70、1.80、1.85、1.90 m。色标统一为 13.9–16.1 °C 和 51–56% RH。

| 需追溯的结论 | 文件与检查方式 |
|---|---|
| 五轮请求、首读、重读、有效和定位 | [汇总](results/comparison/summary.csv) 对照 `inputs/<key>/requests.csv`、`results/<key>/stations.csv` 和 `excluded_from_map.csv`。一条请求最多计一次。 |
| 横标和拐点 | [S18 核对](results/comparison/S18_check.csv)、[车载帧](results/comparison/frame_evidence.pdf) 及各轮 `turns.csv`、`frames.csv`。复核 14:42 的帧 14899、14965、15343，14:48 的帧 21882。 |
| 平面图、时间与位置 | [距离残差](results/comparison/geometry_checks.csv)、[轮廓](results/comparison/drawn_boundary.csv)、[规划路径](results/comparison/planned_route.csv)、[主轮 50 行](results/D15_1448/stations.csv)。第 26、27 行为 S18、S19，时间列用 `triggered_at`。 |
| 配对与覆盖 | [配对差值](results/comparison/paired_points.csv)、[配对汇总](results/comparison/paired_summary.csv) 取 15 日两轮的 33 个共同横标，后减前。[三角形](results/D15_1448/triangles.csv) 引用站点表从 1 开始的行号。[门限试算](results/comparison/edge_sensitivity.csv) 中 primary=1 为正文方案。另有 1.80 m 的 42.45 m² 供检验门限敏感性。 |

## 复现

在工程副本的 `classroom_multirun/` 目录运行。已随附输入，离线重算可以跳过第一行。原始提取需要含上述固定提交的本地数据仓库、Git 和 Python 3.10+，仅用标准库。本次使用 Python 3.12 和 MATLAB R2026b Update 3。

```sh
python extract.py PATH_TO_DATA_REPO
matlab -batch "build_multirun()"
python verify.py
```

MATLAB 桌面可直接运行 `summary = build_multirun();`。仅核对数据表可用 `build_multirun(false)`。脚本会重写同名结果。`verify.py` 复核请求异常、定位、时间、温度变化点、跨轮差值、面积、每个站点实际参与的三角形数和 15 套图形文件。

在报告根目录的临时副本中创建以下两个独立入口。使用 Tectonic 编译 `tectonic preview-en.tex` 和 `tectonic preview-zh.tex`，或使用 XeLaTeX 各跑两遍。需课程的 `rbe-report.cls`、`metadata.tex`、Times New Roman，中文另需 xeCJK、宋体和黑体。生成文件分别对应 `results/comparison/report_preview.pdf` 和 `report_preview-zh.pdf`。仅独立预览定义 `\HangPreviewBreak`。

**preview-en.tex**

```tex
\documentclass[report]{rbe-report}
\input{metadata.tex}

\newcommand{\HangPreviewBreak}{\clearpage}
\begin{document}
\input{classroom_multirun/report_section}
\end{document}
```

**preview-zh.tex**

```tex
\documentclass[report]{rbe-report}
\input{metadata.tex}
\usepackage{xeCJK}
\setCJKmainfont[BoldFont=SimHei]{SimSun}
\captionsetup[table]{name=表}
\captionsetup[figure]{name=图}
\newcommand{\HangPreviewBreak}{\clearpage}
\begin{document}
\input{classroom_multirun/report_section-zh}
\end{document}
```

## Appendix A 与 AI 声明素材

注册姓名、学号及贡献分配由本人和组长按实际分工与互评表核对。下列内容仅覆盖测绘部分。

| Member contribution record | Draft for review |
|---|---|
| Role and tasks | Reconstruct the five selected runs, check station identities and timing, analyse the effect of bend observations and prepare the mapping section. |
| Report sections | Indoor Temperature and Relative Humidity Mapping, Section `\ref{sec:hang-room}`. |
| Technical artefacts | `extract.py`, `build_multirun.m`, `verify.py`, `roomPlot.m`, `bendEffect.m`, `edgeCheck.m`, the comparison tables, both main-run plots and `report_section.tex`. |
| Joint work | The team provided the robot, acquisition software, field logs, camera frames and classroom drawing. The mapping analysis uses these shared inputs and the earlier project geometry. |
| Supporting evidence | `classroom_multirun/inputs/index.csv`, `results/comparison/interpolation_audit.csv`, `results/comparison/edge_sensitivity.csv`, `results/D15_1448/` and the report commits identified above. |

请在参考文献前将下列内容合入模板的 **If generative AI was used** 声明，补齐其他成员使用情况并去除未用选项和说明文字。作者需亲自核查代码、证据与文字，完成必要修改后再确认模板中的作者责任声明。

| Field | Declaration details |
|---|---|
| Tool | OpenAI Codex |
| Purpose | Assisted with developing and checking the log extraction, MATLAB analysis, plotting and verification code, auditing the interpolation mesh and edge limit, interpreting the results, drafting the English text and captions, preparing the Chinese review copy and checking typesetting. |
| Affected material | Section `\ref{sec:hang-room}`, Table `\ref{tab:hang-qc}`, Figures `\ref{fig:hang-map}` and `\ref{fig:hang-bends}`, the analysis scripts and generated artefacts in `classroom_multirun/`, both review PDFs and the handover notes. |
