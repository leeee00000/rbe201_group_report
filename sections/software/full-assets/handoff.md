# 软件 Full 双语交接

本轮基于 [yi 27bfd08](https://github.com/leeee00000/rbe201_group_report/commit/27bfd08eb4b6cc10e3487713f8f73f08bba2262b)，新增 sw-robust 与双语控制图。上一轮合并了验收包 RBE201_Yi_Full.zip（自报本地版本 cfa6c91，基于 afbdee1）及 [yi 的 V03 增量](https://github.com/leeee00000/rbe201_group_report/commit/8b9b67bc54219e71bb13e8729ebc5eced0cede28)。只更新两份 Full、专用图像及 full-assets。Short、公共模板及其他章节保持原样。旧版 README、review.md 和 figure-snippets 仅作历史参考，当前证据见[资料索引](sources.md)。

## 接入和复现

1. 从 yi 的仓库根目录编译，保留 full-assets 目录。主文件通过同语言的 corrections 和 recovery 文件引入图 9 说明、换位案例与测绘结论。图像均为本地依赖，编译时不用重新取帧。
2. 从仓库根目录编译。在已有 section 下任选一个入口 `\input{sections/software/full-en}` 或 `\input{sections/software/full-zh}`。同稿仅引入一个版本，避免与 Short 重复标签。中文预览按上层 README 加载 xeCJK。独立包根目录下的 Full-en.tex 与 Full-zh.tex 可直接编译。用 Tectonic 0.17.0 或 XeLaTeX 两遍。字体采用 Times New Roman，中文为中易宋体与微软雅黑粗体。
3. 中英文独立预览各 11 页。第 3 页依次为图 5 直线参考、图 6 横标计数。第 4、5 页保留直角与锐角，第 6 页为正常转弯判断。第 7 页为 1.1.4 巡线鲁棒性优化与丢线恢复、图 13 控制流程，第 8 页为图 14 换位外拍与图 15 高亮代码，第 9 页为表 2 独立右弯和图 16 短暂回线。第 10 页图 17 比较两种采样方案，第 11 页给出读数与测绘衔接。合稿后请使用标签引用。
4. 正文直接载入 control-en.pdf 与 control-zh.pdf。编辑共享 TikZ 源文件 [control-flow.tex](control-flow.tex) 后，在 sections/software/full-assets 下分别运行 `tectonic control-en.tex` 和 `tectonic control-zh.tex`。图源依赖 standalone、TikZ、fontspec、xeCJK、Arial 与微软雅黑。两种语言使用相同箭头，虚线表示重试或重新判断，底部列出对应的停车条件。
5. 配图已生成。需要重取帧时在仓库根目录执行 `python sections/software/full-assets/frames.py`，使用 opencv-python、PyAV 和 Pillow，程序会依次处理 V01、V02 和 V03。仅重新提取 V03 可运行同目录的 extract_v03.py。重绘路线时在 MATLAB 运行 `run('sections/software/full-assets/sampling.m')`，已用 R2026b 测试。两份计划图 PDF 为编译依赖，请与源码一起保留。
6. 测绘使用 [配对表](../evidence/run-0a780535-sampling.csv)。延迟取 measured_at 减 triggered_at。保留 label、ordinal、源事件及 run_id，遇到缺测勿顺移编号。

## Summary Table 建议行

| Area | Improvement | Evidence | Location |
|---|---|---|---|
| Area 3 – Line following and navigation | Added short fore-and-aft searches for missed exits and stalled alignment, with separate checks for turns and straight-line loss. | sw-flowchart, sw-search, sw-reposition, sw-adjust, sw-loss. A logged right turn returned to tracking in 4.761 s. | sections/software/full-assets/ under recovery-en.tex, recovery-zh.tex, control-flow.tex and recovery-events.jsonl |

## 统稿位置

| 用途 | 章节或图表标签 |
|---|---|
| 系统设计 | sw-system、sw-architecture、sw-flow |
| 实现 | sw-validation、sw-camera、sw-test、sw-turns、sw-logic、sw-robust、sw-flowchart、sw-search、sw-reposition、sw-adjust、sw-loss |
| 扩展 | sw-sampling、sw-route、sw-results |
| 测试与限制 | sw-field-right、sw-right、sw-field-acute、sw-v-run、sw-trace、sw-points、sw-limits |

组长如要声明全程自主，需要确认录像与演示轮次、遥控或其他干预的方式及起止位置、其余自主路段。若要据此定位或量化覆盖，需要实际起点、方向、重复经过情况和位置校验。未核实前保留正文的个案表述。

本轮使用 OpenAI Codex 复核程序调用路径和事件时间、重写双语鲁棒性小节、编写 TikZ 矢量图、编译并逐页检查两份 PDF，以及整理证据与交接材料。本轮复用了已核验的原片截图，未生成新的实车图像。

前轮使用 OpenAI Codex 核读原稿及项目资料、查看视频并选帧、编写取帧和 MATLAB 脚本、核对事件与采集表、重写双语正文和图注、整理代码节选、编译并检查排版。请组员实质复核，按课程要求合入全组统一 AI 声明。原程序开发及现场测试的人员贡献另据实填写。
