# 巡线与环境采集

[英文合稿正文](full-en.tex) · [中文审阅稿](full-zh.tex) · [图表复现](full-assets/handoff.md) · [来源索引](full-assets/sources.md)

课程模板由 [template](https://github.com/leeee00000/rbe201_group_report/tree/template) 统一维护。单独编译时，将模板导出到空目录，再按原相对路径放入 `sections/software/`，在该目录根部运行下方的编译步骤。合稿时只复制 `sections/software/`，保留合稿现有的主文件、模板和元数据。请勿将整个 `yi` 分支直接合并到合稿，以免同步删除模板。

在模板的正文中使用 `\input{sections/software/full-en}` 或 `\input{sections/software/full-zh}`，一次只选一个版本。中文预览需加载 `xeCJK` 并设置宋体和微软雅黑粗体。切换到临时模板目录后用 XeLaTeX 编译两次。合稿已有组长编辑过的版本，更新前请对照相关段落。

| 资料 | 内容 |
|---|---|
| [控制流程](full-assets/control-flow.tex) | 中英文控制图共用的 TikZ 源文件 |
| [现场与控制台](figures/field-console/README.md) | 原始照片、界面截图和裁剪位置 |
| [实车图像与事件](figures/log-evidence/README.md) | 原始帧、转向时序、分类证据 |
| [采样明细](evidence/run-0a780535-sampling.csv) | 50 组触发与测量事件的配对结果 |
| [核查记录](review.md) | 代码版本、日志来源及配对方法 |
