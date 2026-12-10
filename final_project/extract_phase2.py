import json, csv

runs = [
    ("Run 1 (35% @ 20ns)",   "runs/run1_u35_20ns/final/metrics.json"),
    ("Run 2 (45% @ 20ns)",   "runs/run_u45_20ns/final/metrics.json"),
    ("Run 3 (55% @ 20ns)",   "runs/run_u55_20ns/final/metrics.json"),
    ("Run 4 (45% @ 12.5ns)", "runs/run_u45_12_5ns/final/metrics.json"),
]

fields = [
    ("Cells", "design__instance__count__stdcell"),
    ("CellArea", "design__instance__area__stdcell"),
    ("CoreArea", "design__core__area"),
    ("Util%", "design__instance__utilization"),
    ("WireLen", "route__wirelength"),
    ("Skew(ns)", "clock__skew__worst_setup"),
    ("SetupWNS", "timing__setup__ws"),
    ("SetupTNS", "timing__setup__tns"),
    ("HoldWNS", "timing__hold__ws"),
    ("MagicDRC", "magic__drc__error__count"),
    ("KLayoutDRC", "klayout__drc__error__count"),
    ("LVS_Err", "design__lvs__error__count"),
    ("Ant_Err", "antenna__violating__nets"),
]

header = ["Run"] + [f[0] for f in fields]
print(" | ".join(f"{h:>11}" for h in header))
print("-" * (14 * len(header)))

with open("phase2_summary.csv", "w", newline="") as f_out:
    writer = csv.writer(f_out)
    writer.writerow(header)
    for label, path in runs:
        try:
            with open(path) as jf:
                m = json.load(jf)
            row = [label]
            for _, key in fields:
                val = m.get(key, "N/A")
                if isinstance(val, float):
                    val = round(val * 100, 2) if "utilization" in key else round(val, 3)
                row.append(val)
            writer.writerow(row)
            print(" | ".join(f"{str(x):>11}" for x in row))
        except Exception as e:
            print(f"{label}: ERROR ({e})")
