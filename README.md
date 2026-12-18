# RBE201TC 小组报告

[英文 PDF](RBE201TC_GroupProject_Draft.pdf) · [中文 PDF](RBE201TC_GroupProject_Draft_ZH.pdf) · [英文入口](main.tex) · [中文入口](main-zh.tex) · [编译说明](BUILDING.txt) · [提交前核对清单](sections/group/HANDOFF.md)

两份审阅稿页码一致。第 3 页的表 2 汇总额外功能、验证状态和观测结果。点击右栏页码查看证据，点击正文页眉即可回到表格。第 32 页列出版本和场次。

| 页码 | 阅读顺序 | 正文与材料 |
|---|---|---|
| 2–3 | 项目目标与额外功能 | [目标与判断依据](sections/group/objectives.tex) · [中文功能表](sections/group/extensions-zh.tex) · [英文功能表](sections/group/extensions.tex) |
| 4–8 | 机械设计、装配和底盘减重 | [机械章节](sections/mechanical/) · [减重对照](sections/group/lightweight.tex) · [有限元分析](sections/mechanical/assets/fea/) |
| 9–12 | 四轮直行仿真 | [双语图文](sections/motion/straight60/) · [Straight60 原始记录](https://github.com/leeee00000/rbe201_group_report/tree/15f51d402ea36467d75a39b2339ca309bf32cf98/sections/mechanical/assets/motion/Straight60) |
| 13–16 | 电气集成、网页控制台和联调 | [接线](sections/hardware/) · [车载控制](sections/software/control-en.tex) |
| 17–23 | 视觉辅助巡线、丢线后的找回、纯视觉巡线的验证范围和漏点补采 | [实车证据](sections/software/README.md) · [视觉试验](sections/group/visual-trials.tex) |
| 24–28 | 温湿度采集与测绘 | [采集策略](sections/software/sampling-en.tex) · [五轮数据与 MATLAB 脚本](classroom_multirun/README.md) |
| 29–32 | 讨论、结论、声明、参考文献与工程证据索引 | [小组章节](sections/group/) · [文献](references.bib) · [版本与场次](sections/group/evidence.tex) |

## 协作方式

`main` 保存小组审阅稿，`newest` 保存合稿工作稿。成员在 `he`、`yi`、`hang`、`xi` 更新各自章节，先汇入 `newest`，审阅后再同步到 `main`。[教师原始模板](https://github.com/leeee00000/rbe201_group_report/tree/template) 保留在 `template` 分支。更新章节时沿用根目录模板，保留源数据与复现脚本。
