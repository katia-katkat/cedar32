#!/usr/bin/env python3
"""Static instruction-stream analysis for the implemented single-cycle core."""
from pathlib import Path
import csv

workloads = {
    "straight_line_alu": {"instructions": 40, "taken_control_transfers": 0},
    "branch_skip_loop": {"instructions": 40, "taken_control_transfers": 10},
}
# The RTL retires one instruction per rising edge. In a single-cycle design a
# branch changes PC in its own cycle, so it has no additional recovery cycles.
rows=[]
for name, data in workloads.items():
    cycles=data["instructions"]; rows.append([name, data["instructions"], cycles, f"{cycles/data['instructions']:.2f}", data["taken_control_transfers"]])
out=Path("results/performance.csv"); out.parent.mkdir(exist_ok=True)
with out.open("w", newline="") as f:
    writer=csv.writer(f); writer.writerow(["workload","retired_instructions","cycles","cpi","taken_control_transfers"]); writer.writerows(rows)
print(out)
for row in rows: print(", ".join(map(str,row)))
