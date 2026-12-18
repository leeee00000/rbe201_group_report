# Group 25 | Classroom mapping robot

This engineering package accompanies the RBE201TC group report. Extract it to a short path such as D:/RBE25 with a UTF-8 capable ZIP tool. Keep directory names intact. The private report source includes the registered member information. Please restrict distribution to the assessment team.

## Start with an offline check

From the package root, use Python 3.12 with NumPy and SciPy. The supplied checks were run on Python 3.12.14, NumPy 2.5.5 and SciPy 1.18.1. No robot, Git credentials, network or MATLAB licence is needed for these checks. The first command validates the received files. Run it before regenerating anything.

~~~sh
python -B verify_package.py
python -B data/derived/classroom_multirun/verify.py
python -B data/derived/classroom_multirun/check_retries.py
python -B vision/Mingxi_Vision/14_技术报告/verify.py
~~~

The release includes source snapshots, measured data, derived results and the report source. File hashes are in SHA256SUMS.txt. See docs/versions.csv for the Git versions. An archive hash identifies the reviewed files. The actual deployed revision was not recorded for every field run.

## Evidence by report section

| Report | Location and check |
|---|---|
| 2.1 | mechanical/assembly, mechanical/model-dimensions.csv and report/sections/mechanical/assets/cad. Compare the three configurations, coupler and adjustable probe mount with the photographs. The dimension list records the print envelopes. The supplied editable drive assembly is the simplified Motion model. A complete native assembly of the shell, handle and electronics was unavailable. |
| 2.2 | mechanical/FEA/design contains the topology study and original comparison material. BoardP-Grounded.zip includes the selected design, solver results, verification code and its own README. BoardX contains comparison files. Use SOLIDWORKS Simulation 2025 to inspect the stored results. Compare common loads, support locations, stress and displacement. Distinguish slicer estimates from solid-equivalent mass. |
| 2.3 | Open mechanical/Straight60/CAD/straight.SLDASM in SOLIDWORKS Motion 2025. Select Straight60 only. The saved study may request an update. The report uses the archived replay and 126 poses, 125 speed intervals and 504 axle records. The check script below independently validates travel and lateral drift. |
| 3 and 4 | See docs/wiring/wiring-en.pdf, code/newest/Sources/docs and tests/clips. V01 is the acute turn, V02 the right angle, V03 repositioning and V04 one tape-roll bypass. See tests/V01-V03-frames.csv and report/sections/vision/README.md for frame times. The static CV04 inputs were recorded separately. |
| 5 | Begin with vision/Mingxi_Vision/14_技术报告/技术报告.pdf and its reproduction notes. Directory 13 contains the earlier trials and directory 12 supplies the referenced source data. Keep all relative paths. See code/mingxi for its supporting source snapshot. |
| 6 | data/raw/logs preserves three split archives and two complete ZIPs. data/derived/classroom_multirun contains the paired event tables, five MATLAB runs, figures, support triangles and independent checks. The final room maps use D15_1448 only. |
| 7 and Appendix A | docs/trials.md separates the operator's report of five autonomous attempts from the five measurement archives. The files ending in -settings.json contain the archived options for each measurement run. |

## Reproduce the classroom maps

Work on a copy. To regenerate the inputs from the raw logs, run the following from the package root. The extractor checks raw SHA-256 digests, joins the split runs and preserves failed observations.

~~~sh
python -B data/derived/classroom_multirun/extract.py data/raw
~~~

In MATLAB R2026b use the package root as the initial working directory.

~~~matlab
cd data/derived/classroom_multirun
build_multirun(true)
check_retries()
~~~

The five selected runs contain 177 requests, 176 valid pairs and 162 usable positions across all runs. For the 15 December 14:48 run, rebuild Delaunay triangles after every selection, with all three edges at most 1.85 m. The crossing-only areas are 26.78 and 31.30 square metres for first attempts and all successes respectively. Including bends gives 42.11 and 52.41 square metres. The two comparisons overlap. The new four-way comparison was verified separately in Python. MATLAB code is supplied for reproduction.

The 15 turn intervals use entry_at and recenter_at in inputs/D15_1448/turns.csv. Their median is 5.897 s. The 14:42 run produced 50 valid pairs but only 48 usable positions. The separate R6h experiment in section 5 contributes no points to the room map.

## Motion and visual tests

The top-level verification script projects the displacement in poses.csv onto the starting forward and lateral axes, checks each interval against forward-speed.csv and checks all four wheels. For the archived result, expect 1.010458 m forward and about -0.176 mm lateral at 5 s. These values describe a prescribed 60 rpm simulation. No measured energy saving is inferred.

The Mingxi archive includes a separate Python environment description in 14_技术报告/复算说明.md. Its original replay used Python 3.14, OpenCV, NumPy, SciPy, Pillow and Matplotlib. Video generation also needs imageio-ffmpeg. Use its verify.py before the chapter scripts. The calibration result concerns board corners. The delay test uses another estimate from the same images. R6h recorded 78 valid pairs, 44 positioned during the run, 32 reviewed at stops and two positioned offline.

## Hardware and control

Read docs/wiring and code/newest/Sources/docs/01_hardware_pinouts.md with the physical board before connecting power. The robot uses an RDK X5 with the course OS, a serial motor driver, four TT motors, four infrared channels, a DHT11 on GPIO 401 and a CSI camera. Two 12 V packs feed separate circuits. The board uses a regulated 5 V input. Check GPIO compatibility separately from sensor supply voltage. Control depends on the board's Python 3, Hobot.GPIO, hobot_vio, pySerial, NumPy, OpenCV, gcc, chrt and taskset. See the branch docs for the course image and device settings.

Copy the selected Sources/RBE201TC directory to the board as a unit. Keep other versions separate. With the wheels raised and the motor supply isolated, compile the sensor service in that directory, then start the console using the course board permissions.

~~~sh
gcc -O2 -o dht11_rdk_x5_gpio401_server dht11_rdk_x5_gpio401.c
python3 web_controller.py --components all
~~~

Open the board's local address on port 8080. Verify channel order, sensing and stop operation before floor tests. Select start, direction, sampling and drive limits in the console. Only the primary branch is used for the full-route performance claim. Its archived controller predates the logged bend extension. Use the captured events for the bend analysis. To inspect the separate obstacle mode use the CV04 code directory, README_CV04.md and web_cv04.py on port 8181. Do not start competing processes on the same hardware. The original video alone does not establish the controller revision used in V04.

## Report source

The report directory contains both LaTeX entry points, local roster, classes, bibliography and artwork. See BUILDING.txt in that directory. Build with XeLaTeX and BibTeX using latexmk. The grading copy is the English report. The Chinese edition uses the same pagination. Both PDFs are included under report/. The report and package should stay together. Project video, slide deck and peer assessments are separate submission items.
