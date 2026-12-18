# 软件章节统稿核对

源码基线 [newest · 680c150d2dbf9d99d8cdf26305b2a991c05e3425](https://github.com/leeee00000/rbe201project/tree/680c150d2dbf9d99d8cdf26305b2a991c05e3425)。实车清单未记录板端哈希。全场能力来自开发者一手说明，选定日志仅核查本轮表现。

| 内容 | 来源与范围 |
|---|---|
| 最终架构 | [网页入口](https://github.com/leeee00000/rbe201project/blob/680c150d2dbf9d99d8cdf26305b2a991c05e3425/Sources/RBE201TC/web_controller.py)、[实车入口](https://github.com/leeee00000/rbe201project/blob/680c150d2dbf9d99d8cdf26305b2a991c05e3425/Sources/RBE201TC/line_follower.py)、[直行](https://github.com/leeee00000/rbe201project/blob/680c150d2dbf9d99d8cdf26305b2a991c05e3425/Sources/RBE201TC/line_control.py)、[运行路径](https://github.com/leeee00000/rbe201project/blob/680c150d2dbf9d99d8cdf26305b2a991c05e3425/Sources/RBE201TC/route_runtime.py)。实车由视觉引导层调用普通巡线，左右分组开环 PWM。 |
| 转弯迭代 | [现场记录 07 §29、33、34](https://github.com/leeee00000/rbe201project/blob/680c150d2dbf9d99d8cdf26305b2a991c05e3425/Sources/docs/07_console_progress_and_field_tests.md)、[判弯和回线](https://github.com/leeee00000/rbe201project/blob/680c150d2dbf9d99d8cdf26305b2a991c05e3425/Sources/RBE201TC/field_vision.py)。对照 [3fb3a1d9](https://github.com/leeee00000/rbe201project/commit/3fb3a1d9)、[b0397052](https://github.com/leeee00000/rbe201project/commit/b0397052)、[ba585d0d](https://github.com/leeee00000/rbe201project/commit/ba585d0d)。171430 回到旧线，离线回放只验证时序。 |
| 采集 | [请求队列](https://github.com/leeee00000/rbe201project/blob/680c150d2dbf9d99d8cdf26305b2a991c05e3425/Sources/RBE201TC/dht_reading.py)、[点号映射](https://github.com/leeee00000/rbe201project/blob/680c150d2dbf9d99d8cdf26305b2a991c05e3425/Sources/RBE201TC/console_navigation.py)、[前端](https://github.com/leeee00000/rbe201project/blob/680c150d2dbf9d99d8cdf26305b2a991c05e3425/Sources/RBE201TC/console_navigation.js)、[归档](https://github.com/leeee00000/rbe201project/blob/680c150d2dbf9d99d8cdf26305b2a991c05e3425/Sources/RBE201TC/run_recording.py)、[场地图说明 08](https://github.com/leeee00000/rbe201project/blob/680c150d2dbf9d99d8cdf26305b2a991c05e3425/Sources/docs/08_track_svg_and_dht11_summary_20261213.md)。间隔至少 2 s，至多 3 次，自动请求期限 10 s。 |
| 现场成果 | [记录 09](https://github.com/leeee00000/rbe201project/blob/680c150d2dbf9d99d8cdf26305b2a991c05e3425/Sources/docs/09_successful_run_and_valid_dht11_20261214.md)、[有效 CSV](https://github.com/leeee00000/rbe201project/blob/680c150d2dbf9d99d8cdf26305b2a991c05e3425/Sources/docs/data/run_20261214_143421_381801_458fff70_valid_dht11.csv)、[data 归档](https://github.com/leeee00000/rbe201project/tree/3a8efc312d75f4830116f8e2aa167e9b54e327ec/logs/run_20261214_143421_381801_458fff70)。探头越线计时，接近上限 2 s，前移 PWM 500，普通/锐角 0.25/0.20 s，转向 PWM 600，通断各 300 ms，上限 PWM 900。15 次回中，31 组成功终态。 |

RunID 为 `run_20261214_143421_381801_458fff70`。口述 114334 与记录不一致，未据此认定演示轮次。两分支有效 CSV 内容一致，31 个不同序号。用 measured_at 减 triggered_at，首次成功 28 条为 82–213 ms，第二次成功 3 条均为 2093 ms（序号 21、22、26，源事件 15169、15763、16777）。已核实原始分片及完整 ZIP 校验值，15 次回中与记录 09 一致。

## 新版采集与独立测绘数据

[12 月 15 日归档](https://github.com/leeee00000/rbe201project/blob/7911ba45fbc4843c2f8a2d62c65f68c278e79d8f/logs/run_20261215_144858_297041_0a780535.zip) · data SHA `7911ba45fbc4843c2f8a2d62c65f68c278e79d8f`。按 H01 下载栏核对 RunID。通过 GitHub 按段读取 ZIP 前部，解压 manifest、events、observations、reference 并分别验证长度与 CRC32。未下载该轮全部帧，正文连续画面均来自 14 日的独立实车归档。

[配对明细](evidence/run-0a780535-sampling.csv) 来自 7802 条事件。提取 100 条 measurement，以 ordinal 配对，要求 pending 在 success 之前且触发时间一致。50 个不同编号各一对，34 条 marker 事件。5 条有第二次成功说明，T02 第三次成功。其余 44 条无重读备注。间隔取相邻 measured_at 的差，不能直接当作传感器命令间距。

H01 菱形 T01 位于 P01 与 P02 之间，对应事件 7674、7681，附近事件 7676 为 follow。T02–T16 的 triggered_at 与 15 次 entry 转 turn 的首次日志时间相差 0–2 ms，详见 CSV 后两列。T02 的事件为 8042、8045、8095。没有根据时间差推断代码级去重、精确位置或板端版本。15303 是停止请求。归档源码只解释此前控制逻辑。新增点位依据开发者说明、截图与事件。

[hang 的测绘包](https://github.com/leeee00000/rbe201_group_report/blob/c3b3e9519d096adafd11818118e54f83a600c468/RBE201_Classroom_20261214_1453.zip) 属于 14 日 14:53，未并入 458fff70 或 0a780535。覆盖面积提升未量化。

## 统稿提示

Summary Table 候选，尚未核实手册基线。核对后再决定是否列为超出基线的功能。

| Area | 候选功能 | 章节标签与证据 |
|---|---|---|
| 3 | Camera-guided corner entry with separate acute-turn timing and IR exit confirmation | sw-validation，07、09 及回中事件 |
| 4 | Asynchronous marker sampling with retries and separate trigger and result times | sw-results、sw-points，09 及两轮分别核对的读数 |

本章使用 OpenAI Codex（通过 GitHub 插件读取项目）核对源码、比较历史实现、复算 CSV、起草和翻译四版正文、编写图表及交接文件，按实拍原件编写裁切和亮度处理脚本，配对 12 月 15 日事件，并用 Tectonic 试排。请组员实质审核和修改后，将实际用途与影响范围并入参考文献前的统一 AI 声明。代码开发阶段的工具使用由开发者另行据实说明。Appendix A 分列代码、实车测试及写作审校的实际成员贡献。

## 人工核对

| ID | 问题 | 影响 | 答复 |
|---|---|---|---|
| Q1 | 最终演示有无遥控驾驶或其他干预？如有，请给出方式、起止位置和自主路段。 | SW-OUTCOME，正文与视频同步披露。停止信号只能证明停车。 | |
| Q2 | 如需证明全场覆盖或绑定点位，哪次运行对应演示，实际起点、方向、重复经过和点位对应关系如何？ | SW-MAP，核实前保留空白点位。 | |
| Q3 | 有无按统一成功判据统计的成功数、总尝试数及主要失败原因？ | SW-LIMITS，缺资料时仅保留案例。成功和失败任务能耗由统稿人另核。 | |
