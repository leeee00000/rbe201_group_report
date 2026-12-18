# RBE201TC 小组报告

[英文 PDF](RBE201TC_GroupProject_Draft.pdf) · [中文 PDF](RBE201TC_GroupProject_Draft_ZH.pdf) · [英文入口](main.tex) · [中文入口](main-zh.tex) · [编译说明](BUILDING.txt) · [提交前核对清单](sections/group/HANDOFF.md)

两份审阅稿页码一致。第 3 页的表 2 汇总额外功能、验证状态和观测结果。点击右栏页码查看证据，点击正文页眉即可回到表格。第 40 页为附录 A，列出个人贡献、版本和场次。公开版使用成员编号，提交版通过本地文件载入姓名及学号。

| 页码 | 阅读顺序 | 正文与材料 |
|---|---|---|
| 2–3 | 项目目标与额外功能 | [目标与判断依据](sections/group/objectives.tex) · [中文功能表](sections/group/extensions-zh.tex) · [英文功能表](sections/group/extensions.tex) |
| 4–8 | 机械设计、装配和底盘减重 | [机械章节](sections/mechanical/) · [减重对照](sections/group/lightweight.tex) · [有限元分析](sections/mechanical/assets/fea/) |
| 9–12 | 四轮直行仿真 | [双语图文](sections/motion/straight60/) · [Straight60 原始记录](https://github.com/leeee00000/rbe201_group_report/tree/15f51d402ea36467d75a39b2339ca309bf32cf98/sections/mechanical/assets/motion/Straight60) |
| 13–16 | 电气集成、网页控制台和联调 | [接线](sections/hardware/) · [车载控制](sections/software/control-en.tex) |
| 17–23 | 视觉辅助巡线、丢线后的找回与直道避障 | [实车证据](sections/software/README.md) · [V04 取帧记录](sections/vision/) |
| 24–31 | 视觉巡线与位置估计、停车复驶、带位置的连续采样 | [中文](sections/group/visual-trials-zh.tex) · [英文](sections/group/visual-trials.tex) · [图表及复算](sections/vision/) |
| 32–36 | 温湿度采集与测绘 | [采集策略](sections/software/sampling-en.tex) · [五轮数据与 MATLAB 脚本](classroom_multirun/README.md) |
| 37–40 | 局限性与后续改进、结论、声明、参考文献、个人贡献与工程证据索引 | [小组章节](sections/group/) · [文献](references.bib) · [版本与场次](sections/group/evidence.tex) |

## 分支导航

| 分支 | 用途 | 在哪里核对 |
|---|---|---|
| [main](https://github.com/leeee00000/rbe201_group_report/tree/main) | 小组共同审阅的双语版本 | 仓库根目录的两份 PDF |
| [newest](https://github.com/leeee00000/rbe201_group_report/tree/newest) | 汇总各成员的更新，同步中英文正文、图表和交叉引用 | main.tex、main-zh.tex |
| [he](https://github.com/leeee00000/rbe201_group_report/tree/he/sections/mechanical) | 机械设计、制造、有限元和本稿采用的直行仿真 | [Straight60 原始算例](https://github.com/leeee00000/rbe201_group_report/tree/15f51d402ea36467d75a39b2339ca309bf32cf98/sections/mechanical/assets/motion/Straight60) |
| [yi](https://github.com/leeee00000/rbe201_group_report/tree/yi/sections) | 接线、车载控制、巡线与环境采集 | hardware 和 software |
| [hang](https://github.com/leeee00000/rbe201_group_report/tree/hang/classroom_multirun) | 温湿度测绘、各轮数据及脚本 | classroom_multirun |
| [xi](https://github.com/leeee00000/rbe201_group_report/tree/xi/sections/motion) | 保留早期运动分析资料供追溯 | 首次装配存在问题，合稿只使用上方 Straight60 |
| [template](https://github.com/leeee00000/rbe201_group_report/tree/template) | 教师原始模板 | 课程文档类、校徽及元信息 |

成员从各自分支提交对应章节与复现材料。整合时在 newest 核对双语 PDF 的页码、证据链接和原始数据版本，审阅后将同一提交同步到 main。成员分支仅保留各自负责的材料。

视觉控制的迭代记录在[小车仓库的 mingxi 分支](https://github.com/leeee00000/rbe201project/tree/mingxi/Mingxi_Vision)。第 23–31 页和第 40 页标明了本稿使用的实验场次和版本。补充新场次时请同时标注红外在转向、停车和采样中的作用。

## 补充核验

第 33 页表 17 用同一轮数据比较四种筛选结果。运行 `python classroom_multirun/check_retries.py` 或在 MATLAB 中进入 `classroom_multirun` 执行 `check_retries`。全程自主巡线 5/5 是定版后的实车负责人反馈，五轮历史采集日志另计。纯视觉与绕障分别验证。
