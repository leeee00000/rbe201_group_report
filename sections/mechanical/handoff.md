# 机械设计与制造 · 合稿交接

[英文合稿正文](full-en.tex) · [中文审阅正文](full-zh.tex) · [英文预览](preview-en.pdf) · [中文预览](preview-zh.pdf)

本节基于 [he 的原始素材提交 ed10275](https://github.com/leeee00000/rbe201_group_report/commit/ed1027558937c4d71c8316138d1a643a828765fb)。两份独立预览均为 4 页，含 7 组图和 1 张表。原始素材未改，课程模板、主稿和其他章节保持原样。

## 合稿与复现

课程模板由 [template](https://github.com/leeee00000/rbe201_group_report/tree/template) 统一维护。单独编译时，将模板导出到空目录，再按原相对路径放入 `sections/mechanical/`，在该目录根部运行下方的编译步骤。合稿时只复制 `sections/mechanical/`，保留合稿现有的主文件、模板和元数据。请勿将整个 `he` 分支直接合并到合稿，以免同步删除模板。

在仓库根目录的主文已有 section 下选用一个版本。两版共用 mech- 标签，同一文档只引入其中一版。预览入口中的父级计数仅供单章试排，合稿后图表自动重编号。

```tex
\input{sections/mechanical/full-en}
% 中文审阅稿改用以下一行，导言区中文设置见 preview-zh.tex
% \input{sections/mechanical/full-zh}
```

从仓库根目录运行以下命令。使用 XeLaTeX、仓库的 rbe-report.cls 和 metadata.tex，英文为 Times New Roman，中文预览另需 xeCJK、SimSun、Microsoft YaHei Bold。待引用稳定后，将输出的两份 PDF 放回本目录。只编译预览时，无需准备原始图片或重新运行裁图脚本。

```powershell
foreach ($lang in 'en','zh') {
    $entry = "sections/mechanical/preview-$lang.tex"
    foreach ($pass in 1..2) {
        xelatex -interaction=nonstopmode -halt-on-error $entry
        if ($LASTEXITCODE -ne 0) { throw "XeLaTeX failed on $entry" }
    }
    Copy-Item -LiteralPath "preview-$lang.pdf" -Destination sections/mechanical/
}
```

如需重裁，在 Windows PowerShell 7 中从仓库根目录运行 `./sections/mechanical/figures.ps1`。脚本记录各图的原始像素裁切矩形，照片按比例缩放，CAD 保留标注。输出在 figures/ 下。原始目录的 16 张 CAD、8 张照片、1 张商品参考图及 1 份零件文件名清单已在 he 上，目录树 ID 为 `c09925cca945bb6bdf3fd0204adfee7382a8f2ed`。

## 图表与证据

原图路径均相对于 sections/mechanical/assets/，派生图相对于 sections/mechanical/figures/。页码为单章预览。

| 页 | 图表和标签 | 原始材料 | 派生图 |
|---|---|---|---|
| 1 | 图 1 mech-config | photos/无壳.jpg、带提手.jpg、带壳关闭.jpg | open.jpg、handle.jpg、closed.jpg |
| 1 | 图 2 mech-layout | cad/基本组件气泡.png、photos/无壳俯视.jpg | layout.png、plan.jpg |
| 2 | 图 3 mech-views | cad/小车装配 工图.JPG | end-view.png、underside.png、side.png |
| 2 | 图 4 mech-coupler | cad/底盘气泡.png | drive.png、coupler.png |
| 3 | 图 5 mech-guide | cad/滑轨气泡.png、photos/无壳正视.jpg | guide.png、front.jpg |
| 3 | 图 6 mech-handle | cad/提手连接示意.png、photos/手提示意.jpg | pins.png、lift.jpg |
| 4 | 图 7 mech-cover | cad/欧翼开启后视.png、photos/后壳开启 后视.jpg | pivot.png、access.jpg |
| 4 | 表 1 mech-checks | [5 个 STL 模型尺寸记录](model-dimensions.csv) | 正文排表 |

试装碰撞经过、最终场地使用带壳配置、限位块实装及 CAD 省略、材料与学校打印支持均来自组长的设计说明。图 4 展示修正后的驱动结构。112.0 mm 取自装配侧视图前后轮轴心之间的标注。268.1 mm 为跨部件尺寸。商品图 references/mgn7-rail-stop.jpg 仅用于理解型号和限位方式，未作为实车图片或测量证据。零件清单.txt 仅用于核对命名。

表 1 采用 12 月 2 日的 wheelfixer、3 日的 board1、6 日的 motorfixer 和 13 日的两片 shelter，按毫米解释各文件原坐标系的包围盒。CSV 保留日期、文件名及散列值以便追溯。所列尺寸仅代表这些设计版本，未作为成品实测尺寸。

## Summary Table 候选

| Area | Improvement | Figure labels | Engineering evidence under sections/mechanical/assets/ |
|---|---|---|---|
| 1 · Vehicle Design | A common chassis accepts a quick-release handle or a protective shell. A hinged rear cover exposes both batteries for charging. | mech-config, mech-handle, mech-cover | cad/提手连接示意.png, photos/手提示意.jpg, cad/欧翼开启后视.png, photos/后壳开启 后视.jpg |
| 1 · Vehicle Design | Short shaft couplers move the wheels clear of the motor brackets. A vertical slide adjusts all four infrared channels together. | mech-coupler, mech-guide | cad/底盘气泡.png, cad/滑轨气泡.png, photos/无壳正视.jpg |

两行供组长按课程基线选用。若需要声明打印件逐项合规，应补单件尺寸、最薄剖面和配合尺寸。现有资料也不足以给出轮侧实测间隙、探头行程或提手载荷等级。

## 分工与 AI 使用范围

组长负责机械设计及设计经历确认，xi 负责本轮章节图文整理与合稿交接。学校提供 3D 打印支持。OpenAI Codex 辅助查看和筛选原图、编写裁切脚本、核对装配尺寸、起草中英文正文、排版、编译及一致性检查。请组长和 xi 复核后，将实际使用范围汇入全组 AI 声明。
