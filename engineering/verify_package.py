"""Offline integrity and kinematic checks. Run before regenerating inputs."""
import csv
import hashlib
import math
from pathlib import Path

ROOT = Path(__file__).resolve().parent
STUDY = ROOT / "mechanical" / "Straight60"


def read(name):
    with (STUDY / name).open(encoding="utf-8-sig", newline="") as f:
        return list(csv.DictReader(f))


def verify():
    records = (ROOT / "SHA256SUMS.txt").read_text(encoding="utf-8").splitlines()
    for record in records:
        expected, name = record.split("  ", 1)
        p = (ROOT / name).resolve()
        if not p.is_relative_to(ROOT) or not p.is_file():
            raise ValueError(name)
        with p.open("rb") as stream:
            if hashlib.file_digest(stream, "sha256").hexdigest() != expected:
                raise ValueError(name)
    print("Verified SHA-256 for", len(records), "files")
    poses = read("poses.csv")
    speeds = read("forward-speed.csv")
    assert (len(poses), len(speeds), len(read("axles.csv"))) == (126, 125, 504)
    first = poses[0]

    def project(row, axis):
        return sum((float(row[k + "_m"]) - float(first[k + "_m"])) *
                   float(first[axis + k]) for k in "xyz")
    # Forward is local negative Y in the exported body frame.
    travel = [-project(row, "f") for row in poses]
    for a, b, record in zip(travel, travel[1:], speeds):
        assert math.isclose((b-a)/0.04, float(record["forward_speed_m_s"]), abs_tol=1e-8)
    lateral = 1000 * project(poses[-1], "b")
    assert round(travel[-1], 6) == 1.010458 and round(lateral, 3) == -0.176
    print(f"Straight60 | {travel[-1]:.6f} m forward | {lateral:.3f} mm lateral")


if __name__ == "__main__":
    verify()
