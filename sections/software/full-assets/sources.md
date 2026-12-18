# Full 实验资料索引

以下编号对应 Full 的 LaTeX 标签，页码见 [交接说明](handoff.md)。两种语言用同一组实验事实。正文原稿 [8371772463f7216b6d8d1b2db417ada4f76c2df8](https://github.com/leeee00000/rbe201_group_report/commit/8371772463f7216b6d8d1b2db417ada4f76c2df8)，录像基线 [afbdee1427616be4a3f04c95dd9996b77cfb80f6](https://github.com/leeee00000/rbe201_group_report/commit/afbdee1427616be4a3f04c95dd9996b77cfb80f6)。

## 外部录像与裁切

[原件目录](../figures/field-console/originals/) · [逐帧索引与原片 SHA-256](frames.csv) · [取帧脚本](frames.py) · [十三张输出](../figures/field-console/derived/turns/)

| 标签 | 文件 | 从零开始的帧号 | 片内时间 s | 左上角 x, y |
|---|---|---|---|---|
| sw-field-right | V02-right-angle-turn.mp4 | 8, 75, 124, 214 | 0.27, 2.50, 4.13, 7.13 | 575, 60 |
| sw-field-acute | V01-acute-turn.mp4 | 0, 91, 208, 279 | 0.00, 3.03, 6.93, 9.30 | 395, 60 |
| sw-search | V03-right-angle-recovery.mp4 | 102, 186, 237, 306, 384 | 3.40, 6.20, 7.90, 10.20, 12.80 | 见逐帧索引 |

V02 和 V01 使用 OpenCV 顺序解码 216 和 280 帧，原片均为 2560 × 1080、30 fps，逐帧核对所选帧的显示时间。左上为原点，向右、向下各截取 1540、960 像素。不旋转、补画或拼接。文字与时间在 TeX 中排于相片下方。外部相机随车移动，裁切尺寸一致不代表地面比例固定。V02 出口在画面左侧，F02 为另一次右转。V01 离开时沿画面下支行驶。两片均没有板端时钟映射。

## 控制依据与现场照片

[程序 newest](https://github.com/leeee00000/rbe201project/tree/680c150d2dbf9d99d8cdf26305b2a991c05e3425/Sources) 固定到 680c150d2dbf9d99d8cdf26305b2a991c05e3425。板端清单没有部署哈希。该版本早于新增拐点采样。模块与历史提交的逐项链接见 [原始核查记录](../review.md)。本次用 Git 对象 ID 核对了同版本控制文件的本地副本，其他模块依据已归档的项目记录。

| 标签 | 可复核材料 |
|---|---|
| sw-architecture、sw-flow、sw-io | Sources/RBE201TC 下的 web_controller.py、line_follower.py、line_control.py、route_runtime.py。电机分组、三次同向跨 40 ms、取消 80 ms 点刹见原稿联调记录。 |
| sw-track、sw-console、sw-camera、sw-points | [裁切表](../figures/field-console/index.csv) 与 [图源说明](../figures/field-console/README.md)。H01-mobile-console.jpg 为参数、模式、读数和历史，H02-live-straight.jpg 为实时直线，H03-track-overview.jpg 为场地。3.6/5.4 s、30 s 与 0.7 s 是界面参数，不能据此外推录像配置。 |
| sw-test、sw-acute | H06-manual-calibration.jpg 对应 sw-io。H07-two-marker-test.jpg 为初态，按图内上下区域裁切，同屏保留 0/2 和 50 Hz、40 ms。释放 100 ms 见图源说明。F01.jpg 仅取 b、d 行。H04-acute-top.jpg、H05-acute-side.jpg 均为静态示意。 |
| sw-turns | [现场记录 07](https://github.com/leeee00000/rbe201project/blob/680c150d2dbf9d99d8cdf26305b2a991c05e3425/Sources/docs/07_console_progress_and_field_tests.md) 第 29、33、34 节。12 月 2 日 171430 早期右弯，前移 0.50 s 后误回原线。沿用来源提供的短编号，未推定完整 ID。 |
| sw-logic、sw-trace | [field_vision.py](https://github.com/leeee00000/rbe201project/blob/680c150d2dbf9d99d8cdf26305b2a991c05e3425/Sources/RBE201TC/field_vision.py#L966-L1182)，blob fbd32a8cd917dda47ef74bd8ddd288cd0ae53f72。锁向需两帧、同侧、间隔不超过 0.6 s、置信度至少 0.70。[摘录](../evidence/code-excerpts.txt) 对应 984–989、1061–1066，984 折行，1063 略去诊断更新。1113–1122、1182 给出进入及中断条件。 |
| sw-sampling | dht_reading.py 队列与原始核查记录给出 2 s、10 s、最多三次读取。横标门控 0.45 s 见原稿 SW-LATCH。新版 P/T 以实车记录为准。 |

## 两轮板端证据

[data 快照](https://github.com/leeee00000/rbe201project/tree/7911ba45fbc4843c2f8a2d62c65f68c278e79d8f/logs) 为 7911ba45fbc4843c2f8a2d62c65f68c278e79d8f。原稿依据报告库中的事件、图像和配对表。本轮另查了 14 日完整原始归档中的恢复记录。板端事件为 UTC+8，车载图内秒数按各自首帧的 captured_at_s 相减。

**run_20261214_143421_381801_458fff70** · [车载帧与哈希](../figures/log-evidence/index.csv) · [事件](../evidence/turn-events.txt) · [观测](../evidence/turn-observations.jsonl) · [现场记录 09](https://github.com/leeee00000/rbe201project/blob/680c150d2dbf9d99d8cdf26305b2a991c05e3425/Sources/docs/09_successful_run_and_valid_dht11_20261214.md)

| 图或表 | 事件与含义 |
|---|---|
| sw-test、sw-right | 横标 8972–8975，右弯 10095、10148、10213。F02 在 10086 接近，10161 开始前移，10176 起转，10195 右外触黑，10207 回中，10214 视觉直线。 |
| sw-v-run、sw-trace | F03 第 9600 帧与 9122 对应接近，9130 锁定，9202 前移，9214 起转，9259 触线。9272 至 9274 为 38 ms，9302 至 9307 为 220 ms。该轮越线确认 40 ms、接近上限 2.0 s，PWM 500 前移 0.25/0.20 s，PWM 600 转动，通断各 300 ms。 |
| sw-adjust、sw-loss | F05 使用 17451、17522、17600。F04 使用 18103、18113，相差 161 ms。人工停车见原稿 SW-LIMITS。 |

**run_20261215_144858_297041_0a780535** · [原 ZIP](https://github.com/leeee00000/rbe201project/blob/7911ba45fbc4843c2f8a2d62c65f68c278e79d8f/logs/run_20261215_144858_297041_0a780535.zip) · [逐点明细](../evidence/run-0a780535-sampling.csv) · [配对口径](../review.md)

- sw-route 使用 [console_navigation.py 的 DEFAULT_LAYOUT](https://github.com/leeee00000/rbe201project/blob/02c1d695f28423ff5e329aed9eb9890c31dadb78/Sources/RBE201TC/console_navigation.py)（blob 1ab23598d3565b4de897011d0e774eb5e765a186）。该历史路线与 H01 的 map.jpg 一致。[sampling.m](sampling.m) 用四行与折线的交点生成 P，用内部顶点生成 T，校验编号顺序与配对表相同。两图使用相同方向与坐标范围。A、B 仅为示意端点。
- sw-results 的 34 次 marker 事件来自归档核查记录，独立于 50 组 measurement 配对。sw-points 中 T01 对应 7674、7681。T02 对应 8042、8045、8095。T02–T16 对比 triggered_at 与 rotation_logged_at。停止请求 15303 不能单独证明遥控驾驶。另一个 [12 月 14 日 14:53 测绘包](https://github.com/leeee00000/rbe201_group_report/blob/c3b3e9519d096adafd11818118e54f83a600c468/RBE201_Classroom_20261214_1453.zip) 未并入。

## 实车外拍 V03

[原片](../figures/field-console/originals/V03-right-angle-recovery.mp4) 原名“直角抽搐.mp4”，Git blob 970bf77e4e69831aaa52513ed7b959f3d6a47bfb。2560 × 1080，30 帧/秒，429 帧，14.30 s。显示时间戳从 0 到 428，时基 1/30 s。按解码显示顺序从 0 编号，帧号乘以时基即相对片头秒数。拍摄时钟、RunID 和控制指令均未取得，不能按外观将外拍和 F05 对时。

第 102 和 186 帧车身斜置，比较后轮与横向入线的距离。第 237 帧车头向出线接近。第 306 和 384 帧可见车身转正并远离折角。镜头也在移动，故以胶带和地砖接缝作参照。短距离前后调整是实车观察，分帧不标注未经证实的电机换向时刻。胶带局部翘边和厚度差来自现场描述，无法归因到这次动作。

[frames.csv](frames.csv) 逐帧记录原图左上角像素坐标、宽高、相对时间和原片 SHA-256。以 Python、PyAV 19.1、Pillow 13 运行 `python sections/software/full-assets/extract_v03.py`。脚本核对源文件、时基和帧数，再以 960 × 900 的裁切窗口等比缩为 512 × 480。未加绘轨迹。不同编解码库版本的 JPEG 字节可能不同。

## 右弯 F05 与短暂回线 F04

[程序仓库 data 原始记录](https://github.com/leeee00000/rbe201project/tree/7911ba45fbc4843c2f8a2d62c65f68c278e79d8f/logs) 中的 `run_20261214_143421_381801_458fff70`。重组 ZIP 的 SHA-256 为 `e6d2ad309f68a636fe11ed6018533857b93323fed4e5eea6effcb47d1c594def`。交叉核对 [原证据](../evidence/turn-events.txt)、[车载图](../figures/log-evidence/README.md) 及原始 events.jsonl、observations.jsonl、manifest.json。

[recovery-events.jsonl](recovery-events.jsonl) 从 events.jsonl 节选 34 条，保留原序号、当地时间（UTC+8）、事件、消息及相关决策和遥测字段。中间事件与无关字段省略。视觉分类取 decision 或 visual_decision 内的 raw_kind。四位红外依次为 X1–X4，0 为黑色。PWM 是指令，无法直接换算实车距离。

| 事件 | 当地时间 | 证据 |
|---|---|---|
| 17400 | 14:38:19.175 | turn、first_exit_seen、exit_stalled，1000，视觉 none。右外侧仍黑，先观察。 |
| 17412–17418 | 14:38:19 内 | 外侧见线插入弧行，开始确认后又退回换位搜索。 |
| 17433/17440、17454/17461、17473/17485 | 后退阶段 | 每对事件先为 1001 触发前行确认，后为 1000 返回后退搜索。 |
| 17451 | 14:38:20.259 | 1000，straight，backtrack_reverse，四路 −500。 |
| 17493、17508、17522 | 至 14:38:21.517 | 经停车和弧行，17522 为 1000、none、backtrack_forward，四路 +500。 |
| 17584、17597、17600 | 至 14:38:23.936 | 再扫线。23.698 开始前行确认，23.936 报 aligned、follow，1001、straight。4.761 s 含观察、弧行及多次确认，无法由此求得相对正常转弯的净延迟。 |
| 17608–17676 | 14:38:24.037–26.137 | 全部 11 条遥测均为 follow、straight。头两条为 1001，四路 +574，随后也出现 0001 和 1101。17690 已进入下一弯。 |
| 18103、18113 | 14:38:39.196、39.357 | 另一段 F04，1001、reacquired 后变成 1111、both_lost，视觉均为 none，相隔 0.161 s。 |

F02 的 10103、10136 是相机帧号，分类均为 none。10136 右边缘已见带，之后 10141 恢复 straight，图版末帧 10150 仍为 straight。红外见出口的 10195 和视觉返回直线的 10214 是事件序号。

## 本轮控制流程图与判据核验

- sw-robust 与 sw-flowchart 位于两份 recovery 子文件。图源为本组按下列控制分支绘制的 [TikZ 矢量图](control-flow.tex)，[中文](control-zh.pdf) 与 [英文](control-en.pdf) 共用布局。本轮核对的程序 newest 为 680c150d2dbf9d99d8cdf26305b2a991c05e3425，field_vision.py 与 line_follower.py 的 Git blob 分别为 fbd32a8cd917dda47ef74bd8ddd288cd0ae53f72、07594993e90df01225e5502a39d468444fc011c6。没有实车部署版本的证据。
- 扫线预算用尽仍未见出口为 missed_sweep，已见出口但对正无进展为 exit_stalled。左侧直接通路为正常出弯，虚线概括再扫线、回中中断后恢复当前判断或修正。转弯到时进入额外的有限搜索。右侧的 6 s 限时只适用于本例直段前后搜索。
- 视觉直线的条件见 1178–1185 行。来自现场相机的帧龄在 0 至 0.6 s，直线可见且置信度至少为 0.70。仅在视觉辅助摆动后重新见黑可先停车检查红外接触。双源丢失或已开始前后搜索时必须居中。等待中恢复视觉可摆动，正在前后搜索时不因相机单独恢复立即切换，轮次用完时视觉可靠则可以重新摆动。详见 694–712、771–850 行。
- 表 2 的 0、1.084、2.342、4.761 s 按 17400、17451、17522、17600 的当地时间相减。17433（14:38:19.896，1001）至 17440（14:38:20.096，1000）相隔 200 ms，右外探头再见黑，比 220 ms 的前行确认门槛早 20 ms。17600 至 17676 为 2.201 s。F04 为同一归档中稍后另一段搜索。外拍 V03 与两段事件均不能逐帧对齐。
- 现场重复扫线未触及出口、对正停滞、直段丢线及胶带厚薄、翘边、光照与人员走动等条件来自团队反馈。它们用于解释设计动机，不能给特定视频帧定因。

## 程序路径与适用条件

核查 [newest 参考快照](https://github.com/leeee00000/rbe201project/blob/680c150d2dbf9d99d8cdf26305b2a991c05e3425/Sources/RBE201TC/field_vision.py#L653-L1228)。两轮清单都未记录部署哈希。上述运行设置来自 manifest 的 options，无法转用于 V03。

- [line_follower.py 733–749](https://github.com/leeee00000/rbe201project/blob/680c150d2dbf9d99d8cdf26305b2a991c05e3425/Sources/RBE201TC/line_follower.py#L733-L749) 中，vision 模式、四路值合法时交给 VisualTurnGuide.step。全白仍是合法输入。此路径优先于通用 control_lost_line。
- field_vision.py 1181–1228 区分转弯与直行。有效直线要求观测新鲜、可见、分类 straight 且置信度至少 0.7。直行全白但有直线时用左右摆动。双源不足持续 0.5 s 后开始前后找线，居中停车确认 40 ms。此轮前后搜索上限为两轮或 6 s，时间上限只作用于 follow 的前后搜索。若轮次用尽时视觉已有直线，可返回摆动，否则失败停车。
- 653–668、694–712、769–860 给出观察、换向和退出。该轮设定倒退和前进各 0.70 s，停 0.20、0.20、0.25 s，未被修正打断的一轮为 2.05 s。输出受 min(500, PWM 上限) 限制。转弯中弧行与居中确认会改变实际经过时间。
- 1061–1066、1102–1160 规定出口确认和触发。两外白且至少一内黑，前行保持 220 ms，中断重计。该轮转向 PWM 600，通断各 300 ms。普通弯、锐角首次扫线预算 3.6、5.4 s 只计通电，换位后仍未见出口则再扫四周期；见出口后停滞按完成的一或两周期判断。实际转弯用时达到 30 s 后重置预算进入 turn_recovery，两轮仍失败则停车。正文节录 1146–1150，省略前后文和共同缩进，折行显示 1148。

## 测绘衔接

[hang 测绘正文](https://github.com/leeee00000/rbe201_group_report/blob/0257ab8a696776adfc71ed6117a3899da4bd17d8/classroom_multirun/report_section.tex#L41-L70) 使用 `run_20261215_144858_297041_0a780535` 的同轮数据，固定插值方法和最大三角边长 1.80 m，比较保留与剔除 16 条转弯读数时的可插值面积。面积和参数敏感性留在测绘章节。14 日 14:53 的另一轮数据未混入本例。
