"""Produce the five report figures without re-running the motion study."""
import cv2
import matplotlib as mpl
mpl.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.ticker import MultipleLocator, FormatStrFormatter
from PIL import Image
import numpy as np
from analyse import ROOT, analyse

mpl.rcParams.update({"font.family": "DejaVu Sans", "font.size": 8.3, "pdf.fonttype": 42,
                     "axes.spines.top": False, "axes.spines.right": False,
                     "axes.edgecolor": "#657985", "axes.linewidth": .65,
                     "axes.labelpad": 3, "xtick.major.size": 2.5, "ytick.major.size": 2.5,
                     "legend.frameon": False, "legend.fontsize": 7.5, "lines.linewidth": 1.45,
                     "text.color": "#183549", "axes.labelcolor": "#183549",
                     "xtick.color": "#354d5d", "ytick.color": "#354d5d"})
ink, sea, rust, plum = "#183549", "#006d74", "#ae4c12", "#614885"
folder = ROOT / "figures"
t, s, q, yaw, tm, v, ideal = analyse()


def write(fig, name):
    dest = folder / name
    dest.parent.mkdir(exist_ok=True, parents=True)
    fig.savefig(dest.with_suffix(".pdf"), dpi=450, metadata={"CreationDate": None})
    fig.savefig(dest.with_suffix(".png"), dpi=320)
    plt.close(fig)


def replay():
    cap = cv2.VideoCapture(str(ROOT / "video/Motion-preview.mp4"))
    assert cap.isOpened() and cap.get(cv2.CAP_PROP_FPS) == 25
    frames = {}
    for i in range(125):
        ok, frame = cap.read()
        assert ok and frame.shape == (640, 1280, 3)
        if i in [0, 25, 50, 75, 100, 124]:
            assert abs(cap.get(cv2.CAP_PROP_POS_MSEC) - i*40) < 1
            frames[i] = cv2.cvtColor(frame, cv2.COLOR_BGR2RGB)
    assert not cap.read()[0]
    cap.release()
    fig = plt.figure(figsize=(6.1, 2.26))
    a = fig.add_axes([0, .02, .332, .86])
    b = fig.add_axes([.35, .00, .65, .91])
    a.imshow(frames[0][187:472, 90:380], interpolation="none")
    a.annotate("", xy=(263, 27), xytext=(166, 27),
               arrowprops=dict(arrowstyle="-|>", lw=1.2, color="white"))
    a.text(156, 27, "Forward", color="white", va="center", ha="right")
    a.text(145, 263, "Fixed ground", ha="center", color="white", va="center")
    b.imshow(Image.open(folder / "simulation-model/drive.png"), interpolation="none")
    for ax in (a, b):
        ax.axis("off")
    fig.text(.166, .94, "(a)  Motion model", ha="center", weight="bold")
    fig.text(.68, .94, "(b)  Drive assembly", ha="center", weight="bold")
    write(fig, "simulation-model/model")
    fig, axes = plt.subplots(3, 2, figsize=(6.1, 2.68))
    fig.subplots_adjust(0, 0, 1, 1, wspace=.025, hspace=.06)
    for ax, (i, frame) in zip(axes.flat, frames.items()):
        # Identical window in source pixels. No re-centring, rotation or retiming.
        ax.imshow(frame[146:450, 88:1160], interpolation="none")
        ax.text(.014, .945, f"{i/25:.2f} s", color="white", va="top",
                transform=ax.transAxes, weight="bold", fontsize=7.7)
        ax.axis("off")
    write(fig, "motion-sequence/sequence")


def pair(left, right, widths=(1, 1), height=2.02):
    fig, axes = plt.subplots(1, 2, figsize=(6.1, height), width_ratios=widths)
    fig.subplots_adjust(left=.09, right=.98, bottom=.231, top=.846, wspace=.37)
    for ax, title in zip(axes, (left, right)):
        ax.set_title(title, fontsize=8.8, loc="left", weight="bold", pad=7, color=ink)
        ax.set(xlabel="Time (s)", xlim=(0, 5))
        ax.xaxis.set_major_locator(MultipleLocator(1))
        ax.set_axisbelow(True)
        ax.grid(color="#dbe3e7", lw=.5)
    return fig, axes


def label(ax, x, y, text, dx, dy, align="right"):
    ax.scatter(x, y, s=11, color=sea, zorder=6, clip_on=False)
    ax.annotate(text, (x, y), xytext=(dx, dy), textcoords="offset points", ha=align,
                va="center", fontsize=7.7, color=ink,
                arrowprops=dict(arrowstyle="-", lw=.6, color=ink, shrinkA=1, shrinkB=3))


def speed():
    fig, (a, b) = pair("(a)  Full run", "(b)  One revolution", (1.65, 1), 2.13)
    fig.subplots_adjust(left=.096, right=.98, bottom=.216, wspace=.40)
    for ax in (a, b):
        ax.plot(tm, v, color=sea, label="Simulation")
        ax.axhline(v.mean(), color=rust, ls=(0, (5, 2)), lw=1.1, label="5 s mean")
        ax.axhline(ideal, color=plum, ls=(0, (1.3, 1.5)), lw=1.1, label="No slip")
        ax.set_ylabel("Forward velocity (m/s)")
    a.set(ylim=(-.025, .269), yticks=np.arange(0, .26, .05))
    a.axvspan(2, 3, color="#e9eff3", zorder=-1)
    a.legend(loc="lower right", handlelength=2.9)
    label(a, .02, v[0], "−0.0082", 13, 9, "left")
    b.set(xlim=(2, 3), ylim=(.185, .255), yticks=[.19,.21,.23,.25])
    b.xaxis.set_major_locator(MultipleLocator(.25))
    b.xaxis.set_major_formatter(FormatStrFormatter("%.2f"))
    label(b, tm[v.argmax()], v.max(), "0.2399 at 2.66 s", 12, 13)
    write(fig, "velocity/forward")


def paths():
    fig, (a, b) = pair("(a)  Forward displacement", "(b)  Plan view")
    a.set(ylabel="Forward displacement (m)", ylim=(-.045, 1.12))
    a.yaxis.set_major_locator(MultipleLocator(.2))
    a.plot(t, s, color=sea, label="Simulation", lw=1.9)
    a.plot(t, t*ideal, color=rust, lw=1.15, ls="--", label="No slip")
    a.legend(loc="upper left")
    label(a, 5, s[-1], "1.039 m", -3, -25)
    b.set(xlim=(0, 1.08), xlabel="Forward displacement (m)", ylabel="Lateral offset (mm)",
          ylim=(-10, 80), yticks=[0,20,40,60,80])
    b.xaxis.set_major_locator(MultipleLocator(.2))
    b.plot(s, q, color=sea, label="Simulation")
    b.axhline(0, color=rust, ls="--", lw=1.1, label="Straight path")
    b.legend(loc="upper left")
    label(b, s[-1], q[-1], "68.51 mm", -14, -1)
    write(fig, "trajectory/path")
    fig, (a, b) = pair("(a)  Lateral offset", "(b)  Heading relative to launch")
    a.set(ylabel="Lateral offset (mm)", ylim=(-10, 80), yticks=[0,20,40,60,80])
    b.set(ylabel="Yaw (°)", ylim=(-2.5, 15.5), yticks=[0,3,6,9,12,15])
    for ax, y in [(a,q), (b,yaw)]:
        ax.plot(t, y, color=sea)
        ax.axhline(0, color=rust, ls="--", lw=1)
    label(a, t[q.argmin()], q.min(), "−5.40 mm", 2, 24, "left")
    label(a, 5, q[-1], "68.51 mm", -18, 0)
    label(b, .4, yaw[10], "−1.27°", 0, 26, "left")
    label(b, 5, yaw[-1], "13.02°", -30, 6)
    write(fig, "stability/direction")


if __name__ == "__main__":
    replay()
    speed()
    paths()
