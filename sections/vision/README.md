# 视觉试验与直道避障

第 23 页展示 V04。第 24–31 页为视觉章节，中文和英文分别从 [visual-trials-zh.tex](../group/visual-trials-zh.tex) 和 [visual-trials.tex](../group/visual-trials.tex) 载入。根目录编译直接使用现有图表。

## V04 实车绕行

V04 是小组提供的 15.50 秒原录像在本报告中的编号。原片 544 × 1280，30 fps。原片 SHA-256 为 `e705069c910cfcb0cc9db33597b40c50377a59813cd084a4e577d2dc7277e98a`。仓库保存六张截图。每帧都保留全宽，裁取自顶部起 296 像素开始的 656 行。图中向左侧驶出，对应小车自身的右侧。未从手持相机的画面推算实际间距。

| 输出 | 帧号，从 0 开始 | 片内时间 | 可见动作 |
|---|---:|---:|---|
| V04-1.jpg | 15 | 0.5 s | 接近胶带卷 |
| V04-2.jpg | 114 | 3.8 s | 离开引导线 |
| V04-3.jpg | 213 | 7.1 s | 从胶带卷旁通过 |
| V04-4.jpg | 297 | 9.9 s | 转向原路线 |
| V04-5.jpg | 354 | 11.8 s | 重新接触黑线 |
| V04-6.jpg | 447 | 14.9 s | 继续沿线前进 |

[CV04 源程序和静态输入](https://github.com/leeee00000/rbe201project/tree/4e7ceaaa36d4b8ea33d624cd6c7ed1ae443eabdb/Sources/RBE201TC)提供 clear.jpg 与 blocked.jpg。两张输入与 V04 未对时，具体部署版本、人工介入情况和重复成功率仍需实车日志核验。

## Mingxi 的实验记录

[第 14 组技术报告及原始数据](https://github.com/leeee00000/rbe201project/tree/513f47c710f22e3a5d1a1be9401dc5b4e43acfff/Mingxi_Vision/14_技术报告)提供以下内容。[第 13 组](https://github.com/leeee00000/rbe201project/tree/5787a0605587b3b13982c8891709a5b600fa14cc/Mingxi_Vision/13_CV_VO_迭代证据)保留短时横偏、曝光对照和 R6g 停车补采数据。

| 页码 | 文件来源和用途 |
|---|---|
| 24 | 01 的 live_v1_a、calib_debug、diagnostics 和 02 的 profiles。29 个角点用来比较标定偏差。 |
| 25–26 | 04 的 fork、night，03 的 phase、turn。夜间图像为同帧回放。 |
| 27 | 03 的 latency 和 05 的 timing、delay.csv、aligned.csv。对照来自同一套成像数据。 |
| 28 | 06 的 B15e 记录 F386、F888、F1479。原控制量列在图片下方，排版时裁去次日回放与叠字。 |
| 29 | 04 的 exit 为回放画面，05 的 exit 为 R2 和 R3f-PC 实车记录。 |
| 30 | 05 的 burst 和 06 的 R6h_windows.csv。38 次等待中 37 次得到确认。 |
| 31 | 05 的 climate 和 06 的 R6h/climate_r6h.csv。85 次采样中 78 组有效，位置来源为 44 组运行中、32 组复核、2 组离线。没有并入 12 月 15 日的地图。 |

如需复算，使用 Python、NumPy、Matplotlib 和 PyMuPDF，中文等待时长图使用 Microsoft YaHei。进入本目录后将下方路径替换为第 14 组材料在本机的位置。

```sh
python plot_details.py "/path/to/Mingxi_Vision/14_技术报告"
python plot_trajectories.py --source "/path/to/Mingxi_Vision/14_技术报告"
```

英文图沿用原始观测与画面，调整坐标、图例和图注。转角对照中的未滤波终值取自技术报告的固定输入试验。原始 JPEG、地面投影和实验结果按各轮帧号引用，不跨场次拼接。
