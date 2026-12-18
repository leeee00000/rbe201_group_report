# 硬件与电气集成 · 合稿交接

英文正文用 `\input{sections/hardware/full-en}`，中文审阅用 `\input{sections/hardware/full-zh}`。放在 System Design 或 Implementation and Integration 的节标题下。两版共享 `hw-integration` 和 `hw-wiring`，一次选一种语言。根目录运行课程模板，中文需 xeCJK。preview-en.pdf、preview-zh.pdf 各 1 页，图号在合稿时自动更新。

课程模板由 [template](https://github.com/leeee00000/rbe201_group_report/tree/template) 统一维护。单独编译时，将模板导出到空目录，再按原相对路径放入 `sections/hardware/`，在该目录根部运行下方的编译步骤。合稿时只复制 `sections/hardware/`，保留合稿现有的主文件、模板和元数据。请勿将整个 `yi` 分支直接合并到合稿，以免同步删除模板。

## 重画接线图

在本目录编辑 `wiring.tex`，用 Tectonic 或 XeLaTeX 分别编译 `wiring-en.tex` 和 `wiring-zh.tex`。依赖 standalone、TikZ、fontspec、Arial，中文另需 Microsoft YaHei。合稿直接引用已提交的矢量 PDF 即可。预览只需在报告根目录按相同引擎编译 `sections/hardware/preview-en.tex` 或 `sections/hardware/preview-zh.tex`。

## 接线核对

- 12 月 17 日组员确认，主板电池经 12 V 转 5 V 接 USB-C，红外 VCC 为 5 V。A、B 仅按用途命名。图按电气网络绘制，未规定电池左右位置、开关内部走线、接口线色或电机前后顺序。
- **请组长确认** 红外 5 V 的实际取电端、X1–X4 到 3.3 V 逻辑输入之间的接口及高电平实测值。供电电压不能用来推断输出幅值。图中空圈表示取电端待核，蓝线表示通道对应关系，未假定存在转换器或已验证电平兼容。地线交叉无点处不连接。记录测量条件和照片后再补引脚。
- 合稿时补入板卡 4 GB 容量的实物或系统记录。如需前后轮逐个定位，须补逐轮点动记录。目前证据只支持按左右分组。保留手册与实车电机不同的说明。

## 证据索引

小车仓库 [newest 查阅快照](https://github.com/leeee00000/rbe201project/tree/680c150d2dbf9d99d8cdf26305b2a991c05e3425)。此哈希仅标识资料版本，不能替代实跑固件版本。

1. `RBE201TC_RDK_Robot_Manual_AY2627.pdf`，第 2–5 页给出传感器、驱动和分路供电示例，第 7 页列出软件默认接口，第 10–12 页说明联调方法。合稿参考文献按课程资料列 RBE201TC, *RDK Robot Laboratory Manual*, AY 2026/27, pp. 2–5, 7, 10–12。
2. `Sources/docs/01_hardware_pinouts.md`，第 24–27、33–64 行。另见同目录的 `02_motor_protocol.md`、`03_sensor_modules.md`。以组员确认为准选用红外 5 V 供电。
3. `Sources/docs/lab_log.md` 记录 6 第 91 行和 `Sources/docs/07_console_progress_and_field_tests.md` 第 17 行、第 4 节。11 月 23 日点动修正左右分组，早期反向标注已作废。
4. `Sources/RBE201TC/line_follower.py` 第 45–52、236–249、294–315、848、953 行。启动先检查模式回执，再按 M1–M4 顺序发送开环指令。DHT11 见同目录 `dht11_rdk_x5_gpio401.c` 第 15、161、219 行。
5. [机械组裸车照片](https://github.com/leeee00000/rbe201_group_report/tree/a192cb51cea26c7ee707e43b7f52d3534e4cd03d/sections/mechanical/assets/photos) 的 `无壳.jpg` 和 `无壳俯视.jpg` 用来核对电池数量、板卡布局和相机排线，照片无法证明引脚电压。图为本组资料重绘，未嵌入照片。

## AI 使用范围

将本次记录与其他组员和前期记录一起纳入参考文献前的声明。作者还需实质审阅和编辑，复核技术细节与资料来源。

| Tool | Purpose | Affected material |
| --- | --- | --- |
| OpenAI Codex | Cross-check team records and controller logic, draft and translate text, draw TikZ diagrams and inspect compiled pages | Hardware and Electrical Integration, vehicle wiring schematic, bilingual Full recovery flowchart and its caption |
