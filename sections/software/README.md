# 巡线与环境采集

[英文合稿正文](full-en.tex) · [中文审阅稿](full-zh.tex) · [图表复现](full-assets/handoff.md) · [来源索引](full-assets/sources.md)

[主文件](../../main.tex) 已经引入 `\input{sections/software/full-en}`。合稿通过 `\GroupDraft` 在巡线验证之后载入[扩展功能](../group/extensions.tex)。独立预览时只选一个语言版本，在根目录使用课程模板编译。中文预览需加载 `xeCJK` 并设置宋体和微软雅黑粗体。

| 资料 | 内容 |
|---|---|
| [控制流程](full-assets/control-flow.tex) | 中英文控制图共用的 TikZ 源文件 |
| [现场与控制台](figures/field-console/README.md) | 原始照片、界面截图和裁剪位置 |
| [实车图像与事件](figures/log-evidence/README.md) | 原始帧、转向时序、分类证据 |
| [采样明细](evidence/run-0a780535-sampling.csv) | 50 组触发与测量事件的配对结果 |
| [核查记录](review.md) | 代码版本、日志来源及配对方法 |
