# 运动分析合稿说明

[英文 3 页](preview-en.pdf) · [中文 3 页](preview-zh.pdf) · [复现步骤及源文件](README.md)

## 插入位置

单独预览请按 [README](README.md) 使用 [template](https://github.com/leeee00000/rbe201_group_report/tree/template) 分支。合稿只引入章节目录，避免直接合并整个分支带入模板删除记录。

已对照 `main` 与 `newest` 的 `db698f3abec738a40606fe38fbe60ebc04a3f37e`。将整个 `sections/motion/` 保留在仓库内，在 `sections/group/extensions.tex` 的底板静力分析之后、`\input{sections/group/vision-only}` 之前插入

```tex
\input{sections/motion/full-en}
```

正文使用教师模板已有宏包，标签前缀为 `motion-`。无需替换主文件或重设编号。两份预览按第 4.3 节试排，图表编号随主稿更新。若希望复用三页的分隔点，可在合稿中用局部组包住输入。

```tex
\clearpage
\begingroup
\newcommand{\MotionPreviewBreak}{\clearpage}
\input{sections/motion/full-en}
\endgroup
\clearpage
```

中文审阅时改用 `full-zh`，导言区参考 [preview-zh.tex](preview-zh.tex)。两版共用标签与图表，同一稿件仅选一版。若压缩篇幅，请优先保留前向速度图、模型边界和方向偏差。工程包应保留原始文件和复现脚本。

## 组长可用的条目

- 扩展功能汇总表第 2 类 Vehicle Sustainability，可在静力分析行补充 “Open-loop motion analysis predicted 1.039 m of forward travel and 68.51 mm of lateral drift in 5 s.” 证据填 `Section~\ref{motion-study}, Figures~\ref{motion-velocity}--\ref{motion-direction}`。限于仿真设计分析，无节能结论。
- 工程证据索引可用 `git log -1 --format=%H -- sections/motion` 取得本节提交的完整哈希。算例标识为 `car-motion.SLDASM` 中的运动算例 2。运动分析原始交付为 [d689cddaea179527af8d160ca483c04889bfdc81](https://github.com/leeee00000/rbe201_group_report/commit/d689cddaea179527af8d160ca483c04889bfdc81)。请将报告提交与原始求解版本分开记录。
- 按课程要求，由成员核实、实质性编辑并承担责任，在参考文献前的全组 AI Use Declaration 中加入本节用途。建议条目为 “OpenAI Codex | Assisted with CAD dimension extraction, numerical analysis, replay frame selection, figure scripts, bilingual drafting and layout checks. | SolidWorks Motion Analysis, its plots and post-processing scripts.” 原始 CAD、求解和回放由小组提供。附录 A 据实区分这些贡献。

## 待组长确认

| 问题 | 对结论的影响 |
|---|---|
| 调整配合后是否还有约束警告？可否留存求解日志、轮地材料、摩擦及接触参数和原始运行编号？ | 当前可复现回放统计。无法从位姿单独判断滑移或接触力的成因。 |
| 是否有同载荷、同轮速的实车直行记录或独立测得的轮速、位移与航向？ | 如有可与预测对照。现有 60 rpm 仅为输入，不能当作实测。 |
| 课程汇总建议使用 MATLAB 作图，是否要求运动分析也统一用 MATLAB？ | 本版依照任务说明及原始 plot.py 使用 Python 重绘，保留了全部绘图数据和代码。 |
