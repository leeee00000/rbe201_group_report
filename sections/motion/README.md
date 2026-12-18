# SolidWorks Motion Analysis

[English section](full-en.tex) · [English PDF](preview-en.pdf) · [中文审阅](full-zh.tex) · [中文 PDF](preview-zh.pdf) · [组长合稿说明](handoff.md)

The team's SOLIDWORKS 2025 Motion Analysis study 2 drives four wheels at 60 rpm for 5 s. The chassis origin advances 1.03894 m along its initial forward axis and ends 68.51 mm off that axis, with 13.02° of yaw. These values describe the archived open-loop replay of the simplified model. The record contains no physical speed test, wheel power or battery energy measurement.

## Build the previews

For a standalone build, export the [course template](https://github.com/leeee00000/rbe201_group_report/tree/template) to an empty directory. Copy this chapter into it as `sections/motion/` and run the commands below from the template root. To integrate into an existing report, copy only `sections/motion/` and keep the report's root files. Merging the entire `xi` branch could remove the template files.

The previews use the course class, metadata and Times New Roman. The Chinese preview also uses xeCJK, SimSun and Microsoft YaHei Bold. In PowerShell with XeLaTeX installed, run

```powershell
New-Item -ItemType Directory -Force build-motion | Out-Null
foreach ($lang in 'en','zh') {
    foreach ($pass in 1..2) {
        xelatex -halt-on-error -interaction=nonstopmode -output-directory=build-motion "sections/motion/preview-$lang.tex"
        if ($LASTEXITCODE) { throw "Build failed" }
    }
    Copy-Item "build-motion/preview-$lang.pdf" sections/motion/
}
```

The checked previews used Tectonic 0.17.0 (XeTeX), reading the wrapper from the repository root. The following equivalent command uses the same root for the class, metadata and image paths.

```powershell
foreach ($lang in 'en','zh') {
    Get-Content -Raw -Encoding utf8 "sections/motion/preview-$lang.tex" | tectonic -o sections/motion -
    if ($LASTEXITCODE) { throw "Build failed" }
    Move-Item -LiteralPath sections/motion/texput.pdf -Destination "sections/motion/preview-$lang.pdf" -Force
}
```

## Reproduce the measurements and figures

Run from the repository root in a Python 3.12 environment. No SOLIDWORKS installation is needed for this step.

```sh
python -m pip install -r sections/motion/scripts/requirements.txt
python sections/motion/scripts/figures.py
```

[analyse.py](scripts/analyse.py) can also run on its own with NumPy. It reads the raw poses, recomputes every column of the two supplied exports and checks agreement within their nine-decimal rounding. It writes [pose projections](data/derived/motion.csv), [interval velocities](data/derived/speed.csv) and [one-second summaries](data/derived/cycles.csv). Standard deviations use the complete set of intervals in each window, with divisor N. The first second separates launch from the four subsequent complete input revolutions. It is a reporting window, not a fitted settling time.

- The fixed forward and lateral unit vectors are the initial local −Y and +X axes. For the moving −Y axis **f**, yaw is atan2(**f** · **lateral**, **f** · **forward**) in degrees. Planar travel sums the lengths of adjacent projected chords. Velocities are signed forward differences at the interval midpoints. The 0.04 s interval is replay sampling, independent of the solver's internal steps.
- The part-specific reader checks the SHA-256 of [wheel.SLDPRT](CAD/wheel.SLDPRT) before reading its embedded Parasolid partition. The outer cylinder and coaxial circles at axial coordinates 0 and 29.5 mm all give radius 32.5 mm. The radius is independent of the chassis speeds. With a revised part, measure the outside diameter again. An independent check in SOLIDWORKS is to select the cylindrical tread in Evaluate → Measure.
- [figures.py](scripts/figures.py) decodes the 125-frame, 25 fps replay and checks the timestamps of frames 0, 25, 50, 75, 100 and 124. The same source pixel window, columns [88,1160) and rows [146,450), is applied throughout the sequence. The video ends one sample before the last CSV pose. The two image panels retain raster sources. All three data plots use vector PDF paths and text. PNG copies are provided alongside them.

| Figure | Source | Output |
|---|---|---|
| M01 | Replay frame 0 and the team's [drive detail](https://github.com/leeee00000/rbe201_group_report/blob/adaf59f35c4251647c43b8b46842d3d6f7f8eba1/sections/mechanical/figures/drive.png) from the mechanical chapter | [Model](figures/simulation-model/model.pdf) |
| M02 | [Study replay](video/Motion-preview.mp4) | [Sequence](figures/motion-sequence/sequence.pdf) |
| M03 | [Poses](data/raw/poses.csv) and [speed export](data/raw/forward-speed.csv) | [Velocity](figures/velocity/forward.pdf) |
| M04 | [Trajectory export](data/raw/trajectory.csv) and CAD diameter | [Travel and path](figures/trajectory/path.pdf) |
| M05 | Chassis positions and local axis directions | [Offset and yaw](figures/stability/direction.pdf) |

## Archive and limitations

The supplied `Motion-results.zip` has SHA-256 `39c62d8cc7669b58f2a87d09ef43241ed8583054e3fbffb2f2c2a91786fe8063`. All 15 original files are retained in [CAD](CAD/), [video](video/) and [data/raw](data/raw/), including the [study notes](data/raw/说明.txt), [original script](data/raw/plot.py) and original [PDF](data/raw/forward-speed.pdf) and [PNG](data/raw/forward-speed.png). The original script overwrites exports in its working directory. Run it only on a copy of the raw folder.

Open [car-motion.SLDASM](CAD/car-motion.SLDASM) with all six part files together and inspect motion study 2. Wheel and coupler rotation is prescribed relative to the chassis. The team reports that the calculation completed after constraint changes. The remaining warning status and exact contact properties need confirmation before a sensitivity study. A new solve may differ from this replay. The archive identifies the input by study name and file hashes. No original solver RunID or solver-time Git revision was supplied.
