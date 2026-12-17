# 实车与控制台图源

本组七份原始 JPEG 保留在 originals/。当前基线 [yi · a13666540b307163b4b65a6e3361353ee127c9e6](https://github.com/leeee00000/rbe201_group_report/tree/a13666540b307163b4b65a6e3361353ee127c9e6/sections/software/figures/field-console/originals)。各局部图的像素坐标、处理方式见 [index.csv](index.csv)，原点为按 EXIF 定向后的左上角，右、下边界不含在内。

| 原件 | 采用内容 | 解释范围 |
|---|---|---|
| H01 | 状态、导航、基础设置、前移、脉冲、搜索、标定、视觉诊断、路线与图例、校正、测量、下载 | 上传的长截图为多块界面。下载栏对应 0a780535，截图时已经停止。P 为横标，T 为拐点。原网页表头截断和 Success 换行保持原貌。 |
| H02 | Live camera | 第 27576 帧，非启动时刻证明。红色参考与蓝色检测点据 field_vision.py 的 observe 核实。 |
| H03 | 实车场地 | 整体裁边并用统一分段曲线提亮暗部、压低高光。保留胶带几何与现场遮挡。 |
| H04、H05 | 锐角双视角 | 裁去手机界面，两个视角与 F03 无同步关系。 |
| H06 | 就绪、指令与编辑值、红外输入 | STOP 状态，不能当作行驶轮速。 |
| H07 | 双标测试工具 | 初始 STOPPED、0/2。板端名义采样周期 20 ms，确认 40 ms，释放 100 ms。 |

在本目录用 Python 3 和 Pillow 执行 `python build.py`。脚本从原件生成 derived/ 和 index.csv。以 Pillow 13.0.0 复测。H03 曲线节点见脚本 knots，未作局部填充或几何校正。所有组合由 LaTeX 并排排版。

## 后续可选图

文件直接放在本目录。两个详版都以 `\IfFileExists` 检查，自动切换图注，共用原标签。精简版不占用这些图位。

| 文件名 | 标签 | 目前采用 |
|---|---|---|
| desktop-overview.png | sw-console | H01 状态与导航。新图宽不超过 0.95 倍行宽，高不超过 0.25 倍正文高度。 |
| turn-trials.png | sw-search | H01 前移计时，旁列保留脉冲和搜索。 |
| video-sensor-logs.png | sw-camera | H01 判定局部，另保留标定卡和 H02。 |

后两处嵌在多栏组图，按所在栏宽适配，高不超过 0.17 倍正文高度。建议上传只含关键参数的横向清晰局部图，并在替换后检查图中文字。