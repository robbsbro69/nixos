#!/usr/bin/env python3
"""headphone-battery-report.py — endurance + battery-condition report for paired Bluetooth devices.

Reads ~/.local/state/headphone-battery/ (written by headphone-battery-sample.sh):
  devices.tsv      one line per paired device (name, kind, battery, state …)
  dev-<MAC>.tsv    per-device history: epoch, iso, battery, state, profile

Reconstructs discharge cycles per device: active/idle time, %/h burn, projected
runtime per charge, charging sessions and a health trend against the rated runtime.

  headphone-battery-report.py                 report for the active device
  headphone-battery-report.py --device MAC    another device (MAC or name substring)
  headphone-battery-report.py --list          every device with a battery reading
  headphone-battery-report.py --all           every cycle
  headphone-battery-report.py --since DATE    only data from YYYY-MM-DD
  headphone-battery-report.py --json          one JSON object (Quickshell panel)
"""
import json
import os
import sys
import time

STATE_DIR = os.path.join(
    os.environ.get("XDG_STATE_HOME", os.path.expanduser("~/.local/state")),
    "headphone-battery")
GAP = 20 * 60          # no sample for this long = session/cycle boundary
FRESH = 5 * 60         # a manifest snapshot older than this is ignored
SPECS = {"A8:E6:E8:47:34:E5": 35.0}   # WH-CH720N rated runtime, hours
ACTIVE = ("play", "on")


def devices():
    out = []
    try:
        with open(os.path.join(STATE_DIR, "devices.tsv"), encoding="utf-8", errors="replace") as fh:
            for line in fh:
                if not line.strip() or line.startswith("#"):
                    continue
                f = line.rstrip("\n").split("\t")
                if len(f) < 8:
                    continue
                try:
                    batt = int(f[4])
                except ValueError:
                    batt = None
                if batt is not None and not 0 <= batt <= 100:
                    batt = None
                ts = int(f[8]) if len(f) > 8 and f[8].strip().isdigit() else 0
                out.append({"id": f[0], "name": f[1], "icon": f[2], "kind": f[3],
                            "battery": batt, "connected": f[5] == "1",
                            "state": f[6], "profile": f[7], "ts": ts})
    except FileNotFoundError:
        pass
    return out


def ledger_path(dev_id):
    return os.path.join(STATE_DIR, "dev-%s.tsv" % dev_id.replace(":", "_"))


def load(dev_id, since=None):
    rows = []
    try:
        with open(ledger_path(dev_id), encoding="utf-8", errors="replace") as fh:
            for line in fh:
                line = line.rstrip("\n")
                if not line or line.startswith("#"):
                    continue
                f = line.split("\t")
                if len(f) < 4:
                    continue
                try:
                    t = int(f[0])
                except ValueError:
                    continue
                if since and t < since:
                    continue
                try:
                    batt = int(f[2])
                except ValueError:
                    batt = None
                if batt is not None and not 0 <= batt <= 100:
                    batt = None
                state = f[3].strip() or "idle"
                prof = f[4].strip() if len(f) > 4 else ""
                rows.append({"t": t, "batt": batt, "state": state, "prof": prof})
    except FileNotFoundError:
        pass
    rows.sort(key=lambda r: r["t"])
    out, last = [], None
    for r in rows:                                  # drop duplicate timestamps
        if last and r["t"] == last["t"]:
            out[-1] = r
        else:
            out.append(r)
        last = r
    return out


def hms(sec):
    sec = int(max(0, round(sec)))
    h, m = divmod(sec // 60, 60)
    return ("%dh %02dm" % (h, m)) if h else ("%dm" % m)


def day(ts):
    return time.strftime("%a %d %b", time.localtime(ts))


def analyze(rows, kind, spec_h):
    intervals = []
    for a, b in zip(rows, rows[1:]):
        dt = b["t"] - a["t"]
        if dt <= 0:
            continue
        intervals.append({
            "t0": a["t"], "t1": b["t"], "dt": dt, "b0": a["batt"], "b1": b["batt"],
            "state": a["state"], "gap": dt > GAP,
        })

    # ── discharge rates per state. Battery reports in 10% steps, so each observed
    #    drop is charged to the state of the interval it showed up in; every
    #    interval's time goes to its state while a discharge cycle is running.
    acc = {"play": [0.0, 0.0], "idle": [0.0, 0.0], "on": [0.0, 0.0]}   # seconds, drop%
    cycles, charges = [], []
    cycle = charge = pending = None

    def close_cycle():
        nonlocal cycle
        if not cycle:
            return
        c = cycle
        cycle = None
        if c["drop"] < 3:
            return
        span_h = (c["t1"] - c["t0"]) / 3600.0
        drop = c["drop"]
        c["play_h"] = c["play"] / 3600.0
        c["idle_h"] = c["idle"] / 3600.0
        c["hours"] = span_h
        c["play_est_h"] = (c["play"] / 3600.0) * 100.0 / drop if c["play"] > 1800 else None
        c["est_h"] = span_h * 100.0 / drop
        c["full"] = (c["from_b"] >= 90 and c["drop"] >= 60 and c["to_b"] <= 25)
        cycles.append(c)

    def close_charge():
        nonlocal charge
        if not charge:
            return
        c = charge
        charge = None
        dur = (c["t1"] - c["t0"]) / 3600.0
        if dur <= 0 or c["gain"] < 5:
            return
        c["hours"] = dur
        c["rate"] = c["gain"] / dur
        charges.append(c)

    def add_time(c, it):
        if it["state"] in ACTIVE:
            c["play"] += it["dt"]
        elif it["state"] == "idle":
            c["idle"] += it["dt"]

    for it in intervals:
        if it["gap"]:
            close_charge()
            close_cycle()
            pending = None
            continue
        b0, b1 = it["b0"], it["b1"]
        if b0 is None or b1 is None:
            continue
        drop = b0 - b1
        if drop < 0:                                  # charging
            close_cycle()
            pending = None
            if charge is None:
                charge = {"t0": it["t0"], "t1": it["t1"], "from_b": b0,
                          "to_b": b1, "gain": -drop}
            else:
                charge["t1"] = it["t1"]
                charge["to_b"] = b1
                charge["gain"] += -drop
            continue
        if drop == 0:                                 # no step: only time moves
            if charge is not None:
                charge["t1"] = it["t1"]
                continue
            if it["state"] not in ACTIVE and it["state"] != "idle":
                continue
            acc[it["state"]][0] += it["dt"]
            if cycle is not None:
                add_time(cycle, it)
                cycle["t1"] = it["t1"]
            else:
                if pending is None:
                    pending = {"t0": it["t0"], "t1": it["t1"], "from_b": b0,
                               "to_b": b1, "play": 0.0, "idle": 0.0, "drop": 0.0}
                add_time(pending, it)
                pending["t1"] = it["t1"]
            continue
        # drop > 0: a discharge step
        close_charge()
        if it["state"] not in ACTIVE and it["state"] != "idle":
            continue
        if cycle is None:
            cycle = pending or {"t0": it["t0"], "t1": it["t1"], "from_b": b0,
                                "to_b": b1, "play": 0.0, "idle": 0.0, "drop": 0.0}
            pending = None
        cycle["t1"] = it["t1"]
        cycle["to_b"] = b1
        cycle["drop"] += drop
        add_time(cycle, it)
        acc[it["state"]][0] += it["dt"]
        acc[it["state"]][1] += drop
    close_charge()
    close_cycle()

    def rate(k):
        sec, dr = acc[k]
        if sec < 900 or dr <= 0:                    # need 15 min + a drop
            return None
        return dr / (sec / 3600.0)

    r_play, r_idle, r_on = rate("play"), rate("idle"), rate("on")
    r_active = r_play if kind != "input" else r_on
    if r_active is None:                            # fall back to whichever exists
        r_active = r_play or r_on

    tot_active = acc["play"][0] + acc["on"][0]
    tot = tot_active + acc["idle"][0]
    active_share = (tot_active / tot) if tot > 0 else None
    est_full = 100.0 / r_active if r_active else None
    est_mixed = None
    if r_play and r_idle and active_share is not None:
        blend = r_play * active_share + r_idle * (1 - active_share)
        est_mixed = 100.0 / blend if blend > 0 else None

    # ── health trend: projected active endurance per cycle over time ──
    pts = [(c["t0"], c["play_est_h"]) for c in cycles if c["play_est_h"]]
    slope_day = None
    if len(pts) >= 3:                 # 2 points say nothing but noise
        n = len(pts)
        mx = sum(p[0] for p in pts) / n
        my = sum(p[1] for p in pts) / n
        den = sum((p[0] - mx) ** 2 for p in pts)
        if den > 0:
            slope_day = sum((p[0] - mx) * (p[1] - my) for p in pts) / den * 86400

    # ── current session ──
    now_t = rows[-1]["t"] if rows else int(time.time())
    still = None
    if rows and rows[-1]["state"] != "off":
        s = len(rows) - 1
        while s > 0 and rows[s - 1]["state"] != "off" and rows[s]["t"] - rows[s - 1]["t"] <= GAP:
            s -= 1
        sess = rows[s:]
        play_sec = on_sec = 0.0
        for a, b in zip(sess, sess[1:]):
            if a["state"] == "play":
                play_sec += b["t"] - a["t"]
            elif a["state"] == "on":
                on_sec += b["t"] - a["t"]
        still = {"session_min": (now_t - sess[0]["t"]) / 60.0,
                 "session_play_min": play_sec / 60.0,
                 "session_on_min": on_sec / 60.0}
    today = time.strftime("%Y-%m-%d")
    today_play = today_on = 0.0
    for it in intervals:
        if it["gap"]:
            continue
        if time.strftime("%Y-%m-%d", time.localtime(it["t0"])) != today:
            continue
        if it["state"] == "play":
            today_play += it["dt"]
        elif it["state"] == "on":
            today_on += it["dt"]

    last = rows[-1] if rows else None
    stale = bool(last and time.time() - last["t"] > GAP)   # sampler heartbeat missing
    now = {
        "battery": next((r["batt"] for r in reversed(rows) if r["batt"] is not None), None),
        "connected": bool(last and last["state"] != "off" and not stale),
        "playing": bool(last and last["state"] == "play" and not stale),
        "profile": last["prof"] if last and not stale else "",
        "session_min": still["session_min"] if still else 0,
        "session_play_min": still["session_play_min"] if still else 0,
        "session_on_min": still["session_on_min"] if still else 0,
        "today_play_min": today_play / 60.0,
        "today_on_min": today_on / 60.0,
    }
    cur_rate = r_play if now["playing"] else (r_on if kind == "input" else r_idle)
    now["rate"] = cur_rate
    now["est_left_h"] = (now["battery"] / cur_rate) if (cur_rate and now["battery"] is not None) else None

    def cyc_json(c):
        return {
            "start": day(c["t0"]), "end": day(c["t1"]),
            "from_b": c["from_b"], "to_b": c["to_b"],
            "play_h": round(c["play_h"], 2), "idle_h": round(c["idle_h"], 2),
            "drop": c["drop"], "play_est_h": c["play_est_h"] and round(c["play_est_h"], 1),
            "est_h": round(c["est_h"], 1), "full": c["full"],
        }

    return {
        "rows": len(rows),
        "first_seen": day(rows[0]["t"]) if rows else None,
        "now": now,
        "rates": {"play": r_play, "idle": r_idle, "on": r_on,
                  "active_share": active_share,
                  "play_min": acc["play"][0] / 60.0,
                  "idle_min": acc["idle"][0] / 60.0,
                  "on_min": acc["on"][0] / 60.0},
        "est": {"full_h": est_full, "full_play_h": est_full if kind != "input" else None,
                "full_mixed_h": est_mixed},
        "health": {
            "h": est_full,
            "pct": (est_full / spec_h * 100) if (est_full and spec_h) else None,
            "slope_h_per_cycle": slope_day,
            "n_cycles": len(cycles),
            "n_full": sum(1 for c in cycles if c["full"]),
        },
        "cycles": [cyc_json(c) for c in cycles],
        "charges": [{"start": day(c["t0"]), "end": day(c["t1"]),
                     "from_b": c["from_b"], "to_b": c["to_b"],
                     "hours": round(c["hours"], 2), "rate": round(c["rate"], 1)}
                    for c in charges],
    }


def pick(devs, want):
    if want:
        w = want.lower()
        for d in devs:
            if d["id"].lower() == w or w in d["name"].lower():
                return d
        return {"id": want, "name": want, "icon": "", "kind": "audio",
                "battery": None, "connected": False, "state": "off",
                "profile": "", "ts": 0}
    try:                                   # last device picked in the panel
        with open(os.path.join(STATE_DIR, "selected"), encoding="utf-8") as fh:
            want = fh.read().strip()
        for d in devs:
            if want and d["id"] == want:
                return d
    except OSError:
        pass
    for d in devs:
        if d["connected"] and d["battery"] is not None:
            return d
    for d in devs:
        if os.path.exists(ledger_path(d["id"])):
            return d
    return devs[0] if devs else None


def pct(v, digits=1):
    return "?" if v is None else ("%." + str(digits) + "f") % v


def text(d, dev, ncycles):
    kind = dev["kind"]
    now = d["now"]
    r = d["rates"]
    spec = dev["spec_h"]
    label = "connected" if kind == "input" else "playing"
    state_txt = "connected" if kind == "input" else ("playing" if now["playing"] else "idle")
    print("%s — %s%%%s%s" % (
        dev["name"],
        "?" if now["battery"] is None else now["battery"],
        (" · " + state_txt) if now["connected"] else " · off",
        (" · connected " + hms(now["session_min"] * 60)) if (now["connected"] and kind != "input") else ""))
    if not d["rows"]:
        print("  no samples yet — the sampler writes every 2 min while it is connected")
        return
    if now["rate"]:
        print("  burn now       %5s %%/h   → %s left" % (
            pct(now["rate"]), hms(now["est_left_h"] * 3600) if now["est_left_h"] else "?"))
    if kind == "input":
        if r["on"]:
            print("  connected      %5s %%/h   (%s connected, not asleep)" % (
                pct(r["on"]), hms(r["on_min"] * 60)))
    else:
        if r["play"]:
            print("  playing        %5s %%/h   (%s of playback sampled)" % (
                pct(r["play"]), hms(r["play_min"] * 60)))
        if r["idle"]:
            print("  idle           %5s %%/h   (%s connected, not playing)" % (
                pct(r["idle"]), hms(r["idle_min"] * 60)))
    e = d["est"]
    if e["full_h"]:
        line = "  full charge    ~%s %s" % (hms(e["full_h"] * 3600), label)
        if e["full_mixed_h"] and r["active_share"] is not None:
            line += " · ~%s at your %d%% active mix" % (
                hms(e["full_mixed_h"] * 3600), round(r["active_share"] * 100))
        print(line)
    today = now["today_play_min"] if kind != "input" else now["today_on_min"]
    print("  today          %s %s" % (hms(today * 60), label))

    h = d["health"]
    if h["h"]:
        trend = ""
        if h["slope_h_per_cycle"] is not None:
            trend = " · trend %+.1f h/month" % (h["slope_h_per_cycle"] * 30)
        rated = (" vs %g h rated (%d%%)" % (spec, round(h["pct"]))) if spec else ""
        print("\nHEALTH  ~%s per charge%s%s" % (hms(h["h"] * 3600), rated, trend))
        if h["n_full"] == 0:
            print("  no full 100→off cycle yet — numbers are projections")
    elif d["rows"]:
        print("\nHEALTH  need a bit more data (15+ min of use with a battery drop)")

    cyc = d["cycles"][-ncycles:] if ncycles else d["cycles"]
    if cyc:
        print("\nCYCLES")
        for c in cyc:
            print("  %-13s → %-13s %3d→%-3d %5s on %5s idle  ~%s%s" % (
                c["start"], c["end"], c["from_b"], c["to_b"],
                hms(c["play_h"] * 3600), hms(c["idle_h"] * 3600),
                hms(c["est_h"] * 3600) if c["est_h"] else "?",
                "" if c["full"] else "  partial"))
    if d["charges"]:
        print("\nCHARGES")
        for c in d["charges"][-5:]:
            print("  %-13s → %-13s %3d→%-3d %6s  %4.1f %%/h" % (
                c["start"], c["end"], c["from_b"], c["to_b"],
                hms(c["hours"] * 3600), c["rate"]))
    print("\n  %d samples since %s" % (d["rows"], d["first_seen"]))


def list_devices(devs):
    if not devs:
        print("no devices in the manifest — is the sampler running?")
        return
    print("%-18s %-22s %-8s %-4s %s" % ("MAC", "NAME", "KIND", "BATT", "STATE"))
    for d in devs:
        print("%-18s %-22s %-8s %-4s %s" % (
            d["id"], d["name"][:22], d["kind"],
            ("%d%%" % d["battery"]) if d["battery"] is not None else "—",
            d["state"] if d["connected"] else "off"))


def main():
    args = sys.argv[1:]
    want = os.environ.get("HP_DEVICE", "")
    if "--device" in args:
        i = args.index("--device")
        if i + 1 >= len(args):
            print("--device needs a MAC or name", file=sys.stderr)
            return 2
        want = args[i + 1]
    since = None
    if "--since" in args:
        i = args.index("--since")
        try:
            since = int(time.mktime(time.strptime(args[i + 1], "%Y-%m-%d")))
        except (IndexError, ValueError):
            print("usage: headphone-battery-report.py [--device ID] [--since YYYY-MM-DD] [--all|--json|--list]",
                  file=sys.stderr)
            return 2

    devs = devices()
    if "--list" in args:
        list_devices(devs)
        return 0

    dev = pick(devs, want)
    if dev is None:
        print("no paired devices found", file=sys.stderr)
        return 1

    rows = load(dev["id"], since)
    spec = SPECS.get(dev["id"])
    if spec is None and dev["kind"] != "input":
        spec = float(os.environ["HP_SPEC_H"]) if "HP_SPEC_H" in os.environ else None
    d = analyze(rows, dev["kind"], spec)

    # the sampler's 2-min snapshot is fresher than the ledger heartbeat (10 min)
    if dev["ts"] and abs(time.time() - dev["ts"]) <= FRESH:
        if dev["battery"] is not None:
            d["now"]["battery"] = dev["battery"]
        d["now"]["connected"] = dev["connected"]
        d["now"]["playing"] = dev["state"] == "play"
        if dev["profile"]:
            d["now"]["profile"] = dev["profile"]
        if d["now"]["battery"] is not None and d["now"]["rate"]:
            d["now"]["est_left_h"] = d["now"]["battery"] / d["now"]["rate"]
        else:
            d["now"]["est_left_h"] = None

    out = {"ok": True, "device_id": dev["id"], "device": dev["name"],
           "kind": dev["kind"], "spec_h": spec, "devices": devs}
    out.update(d)
    if "--json" in args:
        print(json.dumps(out, ensure_ascii=False, separators=(",", ":")))
    else:
        text(d, {"name": dev["name"], "kind": dev["kind"], "spec_h": spec},
             0 if "--all" in args else 8)
    return 0


if __name__ == "__main__":
    sys.exit(main())
