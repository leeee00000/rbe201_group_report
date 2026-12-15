# 直角弯换位与回线证据 · 2026-12-16

## 版本与合并范围

报告基线为 [yi 24dbb94](https://github.com/leeee00000/rbe201_group_report/tree/24dbb947c2777ee8ee92dc3831fa4de37f713bad/sections/software)。此版本有 V01–V03 原片，未含交接记录所述 cfa6c91 的 Full、V01/V02 取帧表或 34/50 对照图。以下为独立增量，保留现有 Full 入口。预览采用 24dbb94 的 F02/F03 车载序列，不能替代上一轮验收包。

取得上轮稿件后，在对应语言的 Full 中用 `\input{sections/software/full-assets/recovery-zh}` 或 `recovery-en` 替换 SW-RECOVERY 至 SW-LOSS 的旧图文，保留其后的采样内容。若仍有引用旧 sw-loss 图的文字，应一并调整。用同语言的 `corrections-zh.tex` 或 `corrections-en.tex` 引入两个宏。将 `\swRightObservation` 放在 sw-right 图前，将 `\swInterpolationResult` 放在 SW-LIMITS 处，仅替换已过时的判断。保留人工干预说明和独立的 34/50 图。若原稿已有同等修订，保留原文。合并取帧表和索引时保留 V01、V02 的原条目。

## 实车外拍 V03

[原片](../figures/field-console/originals/V03-right-angle-recovery.mp4) 原名“直角抽搐.mp4”，Git blob 970bf77e4e69831aaa52513ed7b959f3d6a47bfb。2560 × 1080，30 帧/秒，429 帧，14.30 s。显示时间戳从 0 到 428，时基 1/30 s。按解码显示顺序从 0 编号，帧号乘以时基即相对片头秒数。拍摄时钟、RunID 和控制指令均未取得，不能按外观将外拍和 F05 对时。

第 102 和 186 帧车身斜置，比较后轮与横向入线的距离。第 237 帧车头向出线接近。第 306 和 384 帧可见车身转正并远离折角。镜头也在移动，故以胶带和地砖接缝作参照。短距离前后调整是实车观察，分帧不标注未经证实的电机换向时刻。胶带局部翘边和厚度差来自现场描述，无法归因到这次动作。

[frames.csv](frames.csv) 逐帧记录原图左上角像素坐标、宽高、相对时间和输出校验值。以 Python、PyAV 19.1、Pillow 13 运行 `python sections/software/full-assets/extract_v03.py`。脚本核对源文件、时基和帧数，再以 960 × 900 的裁切窗口等比缩为 512 × 480。未加绘轨迹。不同编解码库版本的 JPEG 字节可能不同。

## 右弯 F05 与短暂回线 F04

[程序仓库 data 原始记录](https://github.com/leeee00000/rbe201project/tree/7911ba45fbc4843c2f8a2d62c65f68c278e79d8f/logs) 中的 `run_20261214_143421_381801_458fff70`。重组 ZIP 的 SHA-256 为 `e6d2ad309f68a636fe11ed6018533857b93323fed4e5eea6effcb47d1c594def`。交叉核对 [原证据](../evidence/turn-events.txt)、[车载图](../figures/log-evidence/README.md) 及原始 events.jsonl、observations.jsonl、manifest.json。

[recovery-events.jsonl](recovery-events.jsonl) 从 events.jsonl 节选 28 条，保留原序号、当地时间（UTC+8）、事件、消息及相关决策和遥测字段。中间事件与无关字段省略。视觉分类取 decision 或 visual_decision 内的 raw_kind。四位红外依次为 X1–X4，0 为黑色。PWM 是指令，无法直接换算实车距离。

| 事件 | 当地时间 | 证据 |
|---|---|---|
| 17400 | 14:38:19.175 | turn、first_exit_seen、exit_stalled，1000，视觉 none。右外侧仍黑，先观察。 |
| 17412–17418 | 14:38:19 内 | 外侧见线插入弧行，开始确认后又退回换位搜索。 |
| 17451 | 14:38:20.259 | 1000，straight，backtrack_reverse，四路 −500。 |
| 17493、17508、17522 | 至 14:38:21.517 | 经停车和弧行，17522 为 1000、none、backtrack_forward，四路 +500。 |
| 17584、17597、17600 | 至 14:38:23.936 | 再扫线。23.698 开始前行确认，23.936 报 aligned、follow，1001、straight。4.761 s 含观察、弧行及多次确认，无法由此求得相对正常转弯的净延迟。 |
| 17608–17676 | 14:38:24.037–26.137 | 全部 11 条遥测均为 follow、straight。头两条为 1001，四路 +574，随后也出现 0001 和 1101。17690 已进入下一弯。 |
| 18103、18113 | 14:38:39.196、39.357 | 另一段 F04，1001、reacquired 后变成 1111、both_lost，视觉均为 none，相隔 0.161 s。 |

F02 的 10103、10136 是相机帧号，分类均为 none。10136 右边缘已见带，之后 10141 恢复 straight，图版末帧 10150 仍为 straight。红外见出口的 10195 和视觉返回直线的 10214 是事件序号。

## 程序路径与适用条件

核查 [newest 参考快照](https://github.com/leeee00000/rbe201project/blob/680c150d2dbf9d99d8cdf26305b2a991c05e3425/Sources/RBE201TC/field_vision.py#L653-L1228)。两轮清单都未记录部署哈希。上述运行设置来自 manifest 的 options，无法转用于 V03。

- [line_follower.py 733–749](https://github.com/leeee00000/rbe201project/blob/680c150d2dbf9d99d8cdf26305b2a991c05e3425/Sources/RBE201TC/line_follower.py#L733-L749) 中，vision 模式、四路值合法时交给 VisualTurnGuide.step。全白仍是合法输入。此路径优先于通用 control_lost_line。
- field_vision.py 1181–1228 区分转弯与直行。有效直线要求观测新鲜、可见、分类 straight 且置信度至少 0.7。直行全白但有直线时用左右摆动。双源不足持续 0.5 s 后开始前后找线，居中停车确认 40 ms。此轮前后搜索上限为两轮或 6 s，时间上限只作用于 follow 的前后搜索。若轮次用尽时视觉已有直线，可返回摆动，否则失败停车。
- 653–668、694–712、769–860 给出观察、换向和退出。该轮设定倒退和前进各 0.70 s，停 0.20、0.20、0.25 s，未被修正打断的一轮为 2.05 s。输出受 min(500, PWM 上限) 限制。转弯中弧行与居中确认会改变实际经过时间。
- 1061–1066、1102–1160 规定出口确认和触发。两外白且至少一内黑，前行保持 220 ms，中断重计。该轮转向 PWM 600，通断各 300 ms。普通弯、锐角首次扫线预算 3.6、5.4 s 只计通电，换位后仍未见出口则再扫四周期；见出口后停滞按完成的一或两周期判断。实际转弯用时达到 30 s 后重置预算进入 turn_recovery，两轮仍失败则停车。正文节录 1146–1153，省略前后文和共同缩进。

## 测绘衔接

[hang 测绘正文](https://github.com/leeee00000/rbe201_group_report/blob/0257ab8a696776adfc71ed6117a3899da4bd17d8/classroom_multirun/report_section.tex#L41-L70) 使用 `run_20261215_144858_297041_0a780535` 的同轮数据，固定插值方法和最大三角边长 1.80 m，比较保留与剔除 16 条转弯读数时的可插值面积。面积和参数敏感性留在测绘章节。14 日 14:53 的另一轮数据未混入本例。
