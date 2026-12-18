# RBE201TC 小组报告

[合稿 PDF](RBE201TC_GroupProject_Draft.pdf) · [LaTeX 入口](main.tex) · [编译说明](BUILDING.txt) · [提交前核对清单](sections/group/HANDOFF.md)

`main` 保存小组审阅稿，`newest` 保存工作稿。两条分支各自从根目录编译，使用同一套[课程文档类](rbe-report.cls)、[校徽](assets/)、[报告信息](metadata.tex)和[参考文献](references.bib)。在仓库根目录运行 `latexmk main.tex`，输出为 `build/main.pdf`。

## 章节与证据

| 内容 | 正文 | 配套材料 |
|---|---|---|
| 整体设计、扩展功能与讨论 | [小组章节](sections/group/) | [工程证据索引](sections/group/evidence.tex) |
| 机械设计与制造 | [英文](sections/mechanical/full-en.tex) · [中文](sections/mechanical/full-zh.tex) | [机械交接](sections/mechanical/handoff.md) · [FEA](sections/mechanical/assets/fea/) |
| 硬件与电气 | [英文](sections/hardware/full-en.tex) · [中文](sections/hardware/full-zh.tex) | [接线与交接](sections/hardware/handoff.md) |
| 巡线与采集 | [英文](sections/software/full-en.tex) · [中文](sections/software/full-zh.tex) | [控制程序、图像与事件](sections/software/README.md) |
| 温湿度测绘 | [英文](classroom_multirun/report_section.tex) · [中文](classroom_multirun/report_section-zh.tex) | [五轮数据与 MATLAB 脚本](classroom_multirun/README.md) |

[运动分析](https://github.com/leeee00000/rbe201_group_report/tree/xi/sections/motion) 在 `xi` 独立维护，尚未编入合稿。中文稿与各章预览供核对，正式审阅以根目录的合稿 PDF 为准。

## 协作方式

成员在 `he`、`yi`、`hang`、`xi` 更新各自章节，先汇入 `newest`，审阅后再同步到 `main`。[教师原始模板](https://github.com/leeee00000/rbe201_group_report/tree/template) 保留在 `template` 分支。更新章节时沿用根目录模板，保留源数据与复现脚本。
