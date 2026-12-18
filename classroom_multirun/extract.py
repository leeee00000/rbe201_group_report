"""Audit the pinned data tree and regenerate inputs. Python 3.10+, git; no pip dependencies."""
from datetime import datetime
import argparse, csv, hashlib, io, json, math, re, statistics, subprocess, zipfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
SHA = "7911ba45fbc4843c2f8a2d62c65f68c278e79d8f"
DATA = HERE / "inputs"
ARCHIVES = {
    "run_20261214_143106_048088_0c45d461": "42c41d93223f4fc5e9d4132868f5757be961a3fea4a1695fee9983fc98956e1d",
    "run_20261214_143421_381801_458fff70": "e6d2ad309f68a636fe11ed6018533857b93323fed4e5eea6effcb47d1c594def",
    "run_20261214_145319_591644_3d9ac395": "ad5dd3dee9b5e32615968f6f6d64dcde9977801d7fe3ac67bb46cfede40fb669",
    "run_20261215_144215_000567_89f3e254": "0332dd763c895614c2b6102a053d074b2149088858c18d72d24ab9972e6dde22",
    "run_20261215_144858_297041_0a780535": "6f0c82d30294b2677fd38e3e0b3839139141924210014a2137018f8f5f47a8bb",
}
# Reviewed tape-only frames. Keep unmodified bytes, not debug overlays.
FRAMES = {
 "D14_1431":[6032,6604,6750,7140,7214,7623], "D14_1434":[9521,11483],
 "D14_1453":[3073,3837,4518,4900,4987,6006],
 "D15_1442":[14879,14899,14965,15189,15274,15343,15410,16993,19361],
 "D15_1448":[21882,24190]}
ts = datetime.fromisoformat
def digest(b):
    return hashlib.sha256(b).hexdigest()

def table(path,rows):
    with path.open("w", encoding="utf-8", newline="") as f:
        w = csv.DictWriter(f,fieldnames=list(rows[0]),lineterminator="\n")
        w.writeheader()
        w.writerows(rows)

def collect(repo,run):
    def show(path):
        # The offline submission preserves the pinned blobs in data/raw/logs.
        local = repo / "logs" / path
        if local.is_file() and not (repo / ".git").exists():
            return local.read_bytes()
        return subprocess.check_output(["git","-C",str(repo),"show",SHA+":logs/"+path])
    if run.startswith("run_20261214"):
        meta=json.loads(show(run+"/archive_index.json"))
        chunks=[]
        for i,part in enumerate(meta["parts"],1):
            assert part["path"]==f"archive.zip.part{i:03}"
            b=show(run+"/"+part["path"])
            assert len(b)==part["size"] and digest(b)==part["sha256"]
            chunks.append(b)
        buf=b"".join(chunks)
        assert digest(buf)==meta["sha256"] and len(buf)==meta["size"]
        path=run+"/archive_index.json"
    else:
        path=run+".zip"
        buf=show(path)
        meta={"parts":[]}
    assert digest(buf)==ARCHIVES[run]
    return path,buf,meta

def num(s):
    try:
        return float(s)
    except (ValueError,TypeError):
        return math.nan

def pair(events):
    """One row per distinct ordinal + trigger time inside this RunID."""
    groups={}; marks=[]; check={}; turns=[]; phase=None
    for e in events:
        k=e["event"]; d=e["details"]; seq=e["sequence"]
        if k=="measurement":
            r=d["result"]
            groups.setdefault((str(r["ordinal"]),r["triggered_at"]),[]).append(e)
        elif k=="marker":
            marks.append(e)
        elif k=="turn_decision":
            j=d["decision"]
            if j["phase"]=="entry" and phase!="entry":
                turns.append(dict(entry_event=seq,entry_at=e["timestamp"],kind=j["turn_kind"],
                                  recenter_event=None,recenter_at="",marker_count_so_far=len(marks)))
            phase=j["phase"]
        elif k=="output":
            a=re.search(r"Checkpoint\s*(\d+)",e["message"])
            if a:
                check.setdefault(a[1],[]).append(e)
            if "内探头持续回中" in e["message"] and turns and turns[-1]["recenter_event"] is None:
                turns[-1].update(recenter_event=seq,recenter_at=e["timestamp"])
    rows=[]
    for (n,t),batch in sorted(groups.items(),key=lambda x:ts(x[0][1])):
        wait=[e for e in batch if e["details"]["result"]["status"]=="pending"]
        end=[e for e in batch if e["details"]["result"]["status"]!="pending"]
        r=end[0]["details"]["result"] if end else {}
        stamp=r.get("measured_at","")
        lag=round((ts(stamp)-ts(t)).total_seconds(),3) if stamp else math.nan
        temp,rh=num(r.get("temperature_c")),num(r.get("humidity_rh"))
        msg=r.get("message","")
        match=re.search(r"第\s*(\d+)\s*次读取成功",msg)
        status=r.get("status","missing_terminal")
        reason=""
        if not wait:
            reason="orphan_terminal"
        elif not end:
            reason="no_terminal"
        elif any(e["details"]["result"]!=r for e in end[1:]):
            reason="conflicting_terminals"
        elif status!="success":
            reason=status
        elif not (math.isfinite(temp) and 0<=rh<=100 and math.isfinite(lag) and lag>=0):
            reason="invalid_value_or_time"
        first_try=(int(match[1]) if match else 1) if not reason else 0
        hits=[m for m in marks if str(m["details"]["marker_count"])==n and abs((ts(m["timestamp"])-ts(t)).total_seconds())<=.5]
        cp=[e for e in check.get(n,[]) if abs((ts(e["timestamp"])-ts(t)).total_seconds())<=.5]
        rows.append(dict(software_ordinal=n,kind="tape" if n.isdigit() else "turn",
            triggered_at=t,result_at=stamp,delay_s=lag,status=status,attempt=first_try,
            temperature_c=temp if not reason else math.nan,humidity_rh=rh if not reason else math.nan,
            qc=reason or ("retry" if first_try>1 else "first"),
            marker_event=hits[0]["sequence"] if len(hits)==1 else None,
            checkpoint_event=cp[0]["sequence"] if len(cp)==1 else None,
            pending_event=wait[0]["sequence"] if wait else None,result_event=end[0]["sequence"] if end else None,
            extra_pending=max(0,len(wait)-1),extra_terminal=max(0,len(end)-1),
            all_events="|".join(str(e["sequence"]) for e in batch),message=msg))
    return rows,turns,marks

def process(repo,run):
    key="D"+run[10:12]+"_"+run[13:17]
    folder=DATA/key
    folder.mkdir(parents=True,exist_ok=True)
    path,blob,meta=collect(repo,run)
    z=zipfile.ZipFile(io.BytesIO(blob))
    assert z.testzip() is None
    def raw(name):
        k,=[k for k in z.namelist() if k.split("/")[-1]==name]
        return z.read(k)
    m=json.loads(raw("manifest.json"))
    ev=[json.loads(x) for x in raw("events.jsonl").splitlines() if x.strip()]
    obs=[json.loads(x) for x in raw("observations.jsonl").splitlines() if x.strip()]
    assert m["run_id"]==run and m["events"]==len(ev) and m["observations"]==len(obs)
    assert m["options"]["enable_dht"] and m["options"]["direction"]=="A"
    assert all(a["sequence"]<b["sequence"] for a,b in zip(ev,ev[1:]))
    rows,turns,marks=pair(ev)
    assert len({x["marker_event"] for x in rows if x["marker_event"]})==len(marks)
    assert all(x["details"]["direction"]=="A" for x in marks)
    table(folder/"requests.csv",rows)
    table(folder/"turns.csv",turns)
    # Map monotonic camera time to event time via common observation IDs.
    offsets=[ts(e["timestamp"]).timestamp()-e["details"]["observation"]["captured_at"]
             for e in ev if e["event"]=="field_observation"]
    off=statistics.median(offsets)
    images={int(k.split("/")[-1].split("_")[1]):k for k in z.namelist() if k.endswith("_raw.jpg")}
    assert m["images"]==len(images)
    evidence=[]
    for fid in FRAMES[key]:
        a=next(o for o in obs if o["frame_id"]==fid)
        f=images[fid]; b=z.read(f); name=f"{fid}.jpg"
        (folder/name).write_bytes(b)
        dt=lambda r:a["captured_at"]+off-ts(r["triggered_at"]).timestamp()
        near=min(rows,key=lambda r:abs(dt(r)))
        evidence.append(dict(frame=fid,archive_path=f,sha256=digest(b),kind=a["kind"],
            nearest_ordinal=near["software_ordinal"],estimated_frame_minus_request_s=round(dt(near),3)))
    table(folder/"frames.csv",evidence)
    status=dict(run_id=run,source_sha=SHA,archive=path,sha256=digest(blob),parts=meta["parts"],
        events_sha256=digest(raw("events.jsonl")),observations_sha256=digest(raw("observations.jsonl")),
        manifest=m,clock_offset_range_s=round(max(offsets)-min(offsets),3),
        stop=[e["sequence"] for e in ev if e["event"]=="stop_requested"],
        recovery_after_last_marker=next((e["sequence"] for e in ev if e["sequence"]>marks[-1]["sequence"] and "丢线回线" in e["message"]),None))
    (folder/"index.json").write_text(json.dumps(status,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
    print(key,len(marks),len(rows),sum(x["attempt"]>0 for x in rows))
    return dict(key=key,run_id=run,source_sha=SHA,archive_path="logs/"+path,sha256=digest(blob),parts=len(meta["parts"]),
        events=len(ev),observations=len(obs),raw_images=len(images),markers=len(marks),requests=len(rows),start=m["started_at"],end=m["ended_at"])

if __name__=="__main__":
    cli=argparse.ArgumentParser()
    cli.add_argument("data_repo",type=Path,help="Package data/raw directory or Git checkout of the data archive")
    args=cli.parse_args()
    table_rows=[process(args.data_repo,run) for run in ARCHIVES]
    table(DATA/"index.csv",table_rows)
