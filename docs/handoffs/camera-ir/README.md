# 摄像头与四路红外探头 | Camera and IR modelling handoff

[查看四页标注报告](Camera_IR.pdf) · [下载建模参数](model.json) · [下载完整复算包（29.4 MiB）](RBE201_camera_handoff.zip)

本目录供建模和仿真组查阅。报告主文件无需引用这些文件。

以四路感应点横排中心的地面投影为原点，X 向车右、Y 向前、Z 向上。光心初值取 **(0, −38, 139.1) mm**，光轴相对水平向下 **37°**。在水平地面上，画面中心应落在探头前方约 146.6 mm。

The camera centre starts 38 mm behind the IR row and 139.1 mm above the floor, pitched 37° downward. The model uses right, forward and up axes. Lateral offset, yaw and roll are provisionally zero. The 38 mm setback is a modelling estimate from one tape crossing. A one-frame timing offset could shift it by about 4 mm.

## 复核方法

解压完整包，在含有 `replay.py` 的目录运行以下命令。无需连接小车。

```sh
python -m pip install numpy opencv-python
python replay.py
```

检查 `replay.csv` 中 Project H 的第 147 和 148 帧。中央探头从检黑切换为全白，横带远边相对光心的距离从 41.84 mm 变为 37.79 mm。此时横带已进入盲区，远边位置由视觉里程计推算。该区间未补偿曝光与 GPIO 采样时差，不能作为机械公差。

压缩包内含安装照片、四帧原始 NV12、34 帧处理后的光流输入、红外与 VO 记录、标定文件、脚本和校验清单。使用旧 H 时请传入原始像素，展示用 JPEG 已旋转 180°。
