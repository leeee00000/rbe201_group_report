"""Rebuild the four same-pass meshes in section 6.1. No hardware needed."""
import csv
import statistics
from datetime import datetime
from pathlib import Path

import numpy as np
from scipy.spatial import Delaunay

ROOT = Path(__file__).resolve().parent
PASS = "D15_1448"


def rows(path):
    with (ROOT / path).open(encoding="utf-8-sig", newline="") as f:
        return list(csv.DictReader(f))


def support(records, limit=1.85):
    xy = np.array([(float(r["x_m_approx"]), float(r["y_m_approx"])) for r in records])
    faces = Delaunay(xy).simplices
    edges = xy[faces] - xy[faces[:, [1, 2, 0]]]
    faces = faces[(np.linalg.norm(edges, axis=2) <= limit).all(axis=1)]
    vertices = xy[faces]
    area = abs(np.linalg.det(vertices[:, 1:] - vertices[:, :1])).sum() / 2
    unused = [r["physical_station"] for i, r in enumerate(records) if i not in faces]
    return len(faces), area, unused


def main():
    data = rows(f"results/{PASS}/stations.csv")
    assert len(set(r["run_id"] for r in data)) == 1
    data = [r for r in data if r["used_in_map"] == "1" and r["status"] == "success"]
    assert len(data) == len(set(r["physical_station"] for r in data)) == 50
    for bends, retries, count, expected in (
        (False, False, 31, 26.78), (False, True, 34, 31.30),
        (True, False, 44, 42.11), (True, True, 50, 52.41)
    ):
        records = [r for r in data if (bends or r["kind"] == "tape")
                   and (retries or int(r["attempt"]) == 1)]
        faces, area, unused = support(records)
        assert len(records) == count and round(area, 2) == expected
        assert unused == (["T14"] if bends and not retries else [])
        print(f"bends={bends} retries={retries} n={len(records)} "
              f"triangles={faces} area={area:.2f} m2 unused={unused}")
    turns = rows(f"inputs/{PASS}/turns.csv")
    seconds = [(datetime.fromisoformat(t["recenter_at"]) -
                datetime.fromisoformat(t["entry_at"])).total_seconds() for t in turns]
    summary = (len(seconds), min(seconds), statistics.median(seconds), max(seconds))
    assert summary == (15, 3.420, 5.897, 13.784)
    print("Entry to recentring (n, min, median, max in s)", summary)


if __name__ == "__main__":
    main()
