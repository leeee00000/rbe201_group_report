\input{sections/software/short-en}

# 软件与自动巡线章节

建议放在 Implementation and Integration 的 `\section` 下，从报告仓库根目录编译。一次只接入一版，替换整条 input 即可。共享入口、类和元数据保持原样。基线为 `a13666540b307163b4b65a6e3361353ee127c9e6`。

| 版本 | 命令 | 正文含图表页数 |
|---|---|---:|
| 英文精简（建议统稿） | `\input{sections/software/short-en}` | 3 |
| 中文精简 | `\input{sections/software/short-zh}` | 3 |
| 英文详稿 | `\input{sections/software/full-en}` | 9 |
| 中文详稿 | `\input{sections/software/full-zh}` | 9 |

四版共用 `sw-system`（本节）、`sw-architecture`、`sw-validation`、`sw-flow`（图）、`sw-results`（表）。用 `\ref{sw-results}` 等引用。按 % SW- 标记同步同组译文，改动参数、实测值、结论、标签或 TODO 时核对全部四版。详稿供选材。人工核对项见 [review.md](review.md)。

图源在 `sections/software/figures/flow-en.tex` 和 `flow-zh.tex`，分别由同语言两版共用。图为本组程序流程示意，表据内部记录 09、事件与 CSV 汇总。无外部图片、额外英文宏包或新增文献键。主报告沿用 BibTeX 和 IEEEtran，勿在片段内重复调用。

## 独立复测

Windows 上使用 Tectonic 0.17.0+20260731（XeTeX 引擎）、原 report 类、Times New Roman、A4、12 pt。临时入口从空白正文开始，预置父级编号，含图表至文末，不含父标题、封面、目录和参考文献。四版最终日志未见溢出、缺字、缺图、未定义引用或重复标签。合入主文后分页可能改变。

在仓库根目录的临时副本新建 preview.tex，按上表替换 input。中文预览时仅在这个入口取消下列五行注释。无这些字体时换为本机已安装中文字体，再核对分页。

```tex
\documentclass[report]{rbe-report}
\input{metadata.tex}
\FormatDemofalse
% \usepackage{xeCJK}
% \setCJKmainfont[BoldFont=Microsoft YaHei Bold]{SimSun}
% \setCJKmonofont{SimSun}
% \captionsetup[figure]{name=图}
% \captionsetup[table]{name=表}
\begin{document}
\setcounter{section}{1}
\input{sections/software/short-en}
\end{document}
```

本机无独立 xelatex、bibtex 命令。上述页数用 `tectonic --keep-logs preview.tex` 编译并以 `pdfinfo preview.pdf` 实测。标准环境可运行两次 `xelatex -halt-on-error preview.tex`。整稿含文献时按 XeLaTeX、BibTeX、XeLaTeX、XeLaTeX 顺序编译 main。切回英文时使用原主入口。

## 12 月 15 日图文版

详稿采用 [H01–H07](figures/field-console/README.md) 和 [F01–F05](figures/log-evidence/README.md)，精简稿保留锐角序列和标点进度与测量列表。四版都已接入，无需再追加 figure-snippets。另可引用 sw-v-run（锐角）与 sw-points（新版结果）。详版独有 sw-trace（实车事件）、sw-logic（代码）、sw-route（地图）等。所有路径从仓库根目录解析。

[新版 50 条记录与事件号](evidence/run-0a780535-sampling.csv)按该轮软件编号配对，保留原始时间，取证方法见 [review.md](review.md)。旧版编号与测绘包分别处理。新增图片后重新编译，尤其注意中英文浮动体位置。
