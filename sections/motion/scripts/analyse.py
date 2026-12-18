"""Rebuild the study-2 measurements from the archived part and chassis poses."""
from pathlib import Path
import hashlib
import struct
import zlib
import numpy as np

ROOT = Path(__file__).resolve().parents[1]
RAW, OUT = ROOT / "data/raw", ROOT / "data/derived"
OUT.mkdir(exist_ok=True, parents=True)


def outside_diameter():
    # Offsets are specific to this revision of wheel.SLDPRT. Do not reuse on a new part.
    part = (ROOT / "CAD/wheel.SLDPRT").read_bytes()
    if hashlib.sha256(part).hexdigest() != "1734a580947b6b27d27f5ef9441c67ecac978ff7818606ba59fd96b338cfa1de":
        raise ValueError("Wheel revision changed. Measure the new part before proceeding.")
    body = zlib.decompress(part[9262:])
    assert len(body) == 7724 and b"TRANSMIT FILE (partition)" in body[:80]
    # Big-endian Parasolid geometry. Cylinder: point, axis, radius, reference.
    # Circles: centre, normal, reference, radius. Coordinates and radii in m.
    cyl, a, b = [struct.unpack_from(">10d", body, k) for k in (1745, 1845, 4243)]
    np.testing.assert_allclose(cyl[:6], [0, 0, .0295, 0, 0, -1])
    np.testing.assert_allclose(a[:6], [0, 0, 0, 0, 0, 1])
    np.testing.assert_allclose(b[:6], [0, 0, .0295, 0, 0, 1])
    np.testing.assert_allclose([a[-1], b[-1]], cyl[6], rtol=1e-12)
    return 2 * cyl[6]


def save(name, header, arr):
    np.savetxt(OUT / name, arr, fmt="%.9f", delimiter=",", header=header, comments="")


def analyse():
    D, rpm = outside_diameter(), 60
    ideal = np.pi * D * rpm / 60
    poses = np.loadtxt(RAW / "poses.csv", delimiter=",", skiprows=1)
    assert poses.shape == (126, 13) and np.isfinite(poses).all()
    t = poses[:, 0]
    np.testing.assert_allclose(t, np.arange(126) / 25)
    dr = poses[:, 1:4] - poses[0, 1:4]
    forward, lateral = -poses[:, 7:10], poses[0, 4:7]
    s, q = dr @ forward[0], dr @ lateral
    yaw = np.degrees(np.arctan2(forward @ lateral, forward @ forward[0]))
    tm, v = (t[1:] + t[:-1]) / 2, np.diff(s) / np.diff(t)
    for name, calc in [("trajectory", np.c_[t, s, q, dr[:, 2], yaw]),
                       ("forward-speed", np.c_[tm, v, t[:-1], t[1:]])]:
        given = np.loadtxt(RAW / (name + ".csv"), delimiter=",", skiprows=1)
        np.testing.assert_allclose(calc, given, rtol=0, atol=5.01e-10)
    path = np.r_[0, np.cumsum(np.hypot(np.diff(s), np.diff(q)))]
    save("motion.csv", "time_s,forward_m,lateral_m,down_m,yaw_deg,path_m,ideal_m,forward_minus_ideal_m",
         np.c_[t, s, q, dr[:, 2], yaw, path, ideal*t, s-ideal*t])
    save("speed.csv", "midpoint_s,forward_m_s,ideal_m_s", np.c_[tm, v, ideal+tm*0])
    rows = []
    for i in range(0, 125, 25):
        j = i+25
        sub = v[i:j]
        rows.append([t[i], t[j], s[j]-s[i], path[j]-path[i], q[j]-q[i],
                     yaw[j]-yaw[i], sub.mean(), sub.std(), tm[i+sub.argmax()], sub.max()])
    save("cycles.csv", "start_s,end_s,forward_m,path_m,lateral_m,yaw_deg,mean_m_s,pop_sd_m_s,peak_s,peak_m_s", rows)
    print(f"D {D*1e3:.3f} mm, ideal {ideal:.7f} m/s, {ideal*t[-1]:.7f} m")
    print(f"Forward {s[-1]:.8f} m, mean {v.mean():.8f} m/s, difference {v.mean()/ideal-1:+.4%}")
    print(f"Peak {v.max():.7f} m/s at {tm[v.argmax()]} s, 1-5 s mean {v[25:].mean():.7f}, SD {v[25:].std():.7f}")
    print(f"Path {path[-1]:.8f} m, final offset {q[-1]*1000:.5f} mm, yaw {yaw[-1]:.6f} deg")
    return t, s, q*1000, yaw, tm, v, ideal


if __name__ == "__main__":
    analyse()
