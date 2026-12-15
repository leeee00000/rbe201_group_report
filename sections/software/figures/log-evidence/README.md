# 实车巡线图像与事件

建议先看 [18 组原图与标注图](contact-sheet.jpg)，再按下表选择。五张图版覆盖六个问题，F06 共用 F01。详稿可按段落择用，精简版优先 F03。现有四份正文未改。

| 项目 | 状态 | 详稿建议插在段落后 | 精简稿建议 | 证据 |
|---|---|---|---|---|
| [F01 视觉分类](composites/F01.jpg) | 找到 | SW-MARKER | 需要强调视觉分类时替代 F03 | 每行同一帧，左为转正原图，右为板端标注。按类别排列。 |
| [F02 普通右弯](composites/F02.jpg) | 找到 | SW-ANCHOR | 可作 F03 的对照 | 事件 10086 接近，10161 前移，10176 起转，10195 见出口，10207 回中。10150 为后续相机帧号。 |
| [F03 锐角左弯](composites/F03.jpg) | 找到 | SW-SHAPE | **首选 SW-SHAPE 后** | 第 9600 帧为 split_v，9605 的单帧分类为 left。事件 9130 保留 acute_left。9259 首次触边，9272 开始确认，9274 中断，9307 回中。 |
| [F04 暂时回线](composites/F04.jpg) | 部分找到 | SW-CONFIRM | 仅在讨论局限时选用 | 18043 双源丢线，18097 两侧 PWM 为 −500，18103 暂时恢复，18113 再丢线。图中始终未识别出黑线，不能以画面证明稳定回线。 |
| [F05 弯中调整](composites/F05.jpg) | 部分找到 | SW-RECOVERY | 可替代一般恢复机制说明 | 对照 F02 的右弯。此次相机分类反复，17451 后退，17522 前移，17600 回中。两次条件不同，无法量化算法改进。 |
| F06 横标与弯道 | 找到 | SW-MARKER，复用 F01 的 b、c、d 行 | 与 F01 合用 | 8962 对应横标帧 9521，8972 四路见黑，8974 计数到 1。另一次右弯中 10148 同为 0000，处于 entry，10095、10148、10213 计数均为 5。 |

## 接入和双语图注

在 [英文片段](../../figure-snippets/evidence-en.tex) 或 [中文片段](../../figure-snippets/evidence-zh.tex) 复制对应的 % SW-F0x 整块，连同解释段使用。每个标签 sw-log-f01 至 sw-log-f05 在同一文件中仅用一次。片段采用仓库根目录相对路径，图号由模板生成。已有的 171430 历史案例和本轮图像要分开表述。

**F01 · 车载视觉分类 / Camera classifications**

左列为按行进方向摆正的相机图像，右列为同帧原始标注。自上而下依次为直线、普通右弯、锐角左弯和横标。

Each row pairs a camera image (left) with its recorded overlay (right). The rows show a straight, a right turn, an acute left turn and a marker.

**F02 · 普通右弯 / Ordinary right turn**

接近、旋转、右侧边缘重新见线及后续巡线。各帧时间相对本组首帧。

Approach, rotation, tape at the right edge and subsequent tracking. Times are relative to the first frame.

**F03 · 锐角左弯 / Acute left turn**

V 形两支、尖端、扫转及后续直线。时间相对第 9600 帧。

V-shaped approach, tip, sweep and subsequent straight. Times are relative to frame 9600.

**F04 · 红外短暂回线 / Brief IR reacquisition**

相机对四帧的分类均为 none。时间相对第 14040 帧。

All four camera frames were classified as none. Times are relative to frame 14040.

**F05 · 另一处右弯的换位调整 / Repositioning on a later right turn**

黑线靠近画面边缘时分类反复变化，随后逐渐靠近中央。时间相对第 13718 帧。

The line stays near the edge as the classification alternates, then returns towards the centre. Times are relative to frame 13718.

上述图注的共同来源为本组实车运行 `run_20261214_143421_381801_458fff70`，各面板标示帧号。连续帧为同次动作的非等间隔选帧，依次从左至右，时间单位 s。片段已在每个图注中单列来源。

以报告仓库 yi 的 13f2c58b 为基线，原 report 模板、A4、12 pt、Tectonic 0.17.0 的 XeTeX 引擎。中英文片段合集分别按三页分组试排。临时将 F03 插入两份 short 的 SW-SHAPE 后，两版均实测 3 页，含末尾浮动体。未见缺图、未定义引用或溢出。整稿分页如有变化，优先合并与 SW-ANCHOR 重复的时序描述，保留图注和限制。

## 来源与核对方法

- [data · 7911ba45fbc4843c2f8a2d62c65f68c278e79d8f](https://github.com/leeee00000/rbe201project/tree/7911ba45fbc4843c2f8a2d62c65f68c278e79d8f/logs/run_20261214_143421_381801_458fff70)。逐一核对 18 片的长度和 SHA-256，依 archive_index.json 顺序重组。完整 ZIP 为 12,738,191 字节，SHA-256 为 `e6d2ad309f68a636fe11ed6018533857b93323fed4e5eea6effcb47d1c594def`。1935 个文件，9415 个事件、1719 条观测、643 个已存图像对。只使用本次运行。现场日志经过筛选，无法计算总体成功率。
- [newest · 680c150d2dbf9d99d8cdf26305b2a991c05e3425](https://github.com/leeee00000/rbe201project/blob/680c150d2dbf9d99d8cdf26305b2a991c05e3425/Sources/RBE201TC/field_vision.py) 与上一版引用一致。定位到 entry_step 和 confirm_exit 的[两段代码](../../evidence/code-excerpts.txt)仅说明实现。manifest 未记板端哈希，不能断言该版本逐字节运行在实车上。
- [面板索引](index.csv)以 RunID 和 frame_id 对应[原始观测行](../../evidence/turn-observations.jsonl)。zip_path 对应 ZIP 内原文件，本目录 originals/RunID 下保持文件名不变。F01 为分类对照，delta_s 留空。其他组按 captured_at 单调时钟计算相对秒。配对的 debug 文件只在 F01 和审阅总览使用。原 JPEG 全部保留。reference.json 是 rotate180 标定参数和参考行，未把它当作网页截图。
- [事件摘录](../../evidence/turn-events.txt)按原序号、UTC+8 时间保留字段，省略中间记录及非关键键。frame_event 仅在 field_observation 的帧号相同才填写。near_decision 是估算邻近的控制记录。将 130 个有帧号的事件中最小的“事件 Unix 秒减 captured_at”作为偏移，最大和最小相差约 125 ms。该方法无法消除接收延迟。estimated_gap_ms 为决策时间减估算帧时刻，不能作处理延迟。ir_X1_X4 为邻近决策 X1 至 X4 的读数，前缀 X 保留前导零，0 为黑。PWM 为遥测指令，不同于轮速。图像、事件与物理路线分别核查，不能据此确认实际点位或整场覆盖。
- 在本目录用 Python 3 和 Pillow 运行 `python build_figures.py`。脚本先校验原图，按参考方向将 raw 转 180°，debug 保持存档方向。未裁切、重绘或补帧。额外类别、帧号和时间在照片外排版。审阅总览按比例缩小，字体优先 Arial Bold。图版由真实素材拼排。
- 本轮使用 OpenAI Codex 辅助整理日志、选帧、编写脚本、索引和中英文图注，供统稿人合并至 AI 使用声明。

## 人工待补与缺口

| ID | 状态 | 建议 |
|---|---|---|
| H01 | 未提供 | 在 SW-START 后预留实车网页控制台全景，展示真实配置与启动控件。 |
| H02 | 未提供 | 在 SW-BENCH 后预留启动前直线标定界面，保留参考线与车载画面。 |
| H03 | 未提供 | 在 SW-OUTCOME 附近预留实际场地全景，标示经确认的行驶方向。 |
| F05-H | 未找到 | 12 月 2 日 171430 仅查到[回放输入](https://github.com/leeee00000/rbe201project/blob/680c150d2dbf9d99d8cdf26305b2a991c05e3425/Sources/RBE201TC/tests/fixtures/field_20261202_recovery/entry_171430.json)和记录。若留有原始归档，可补当时起转与返回原线的连续画面。 |
