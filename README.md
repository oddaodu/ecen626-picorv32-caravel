# ECEN 626 Final Project: Hierarchical RTL to GDSII Flow for picorv32_wb on Sky130

This repository contains the RTL source code, testbench, LibreLane physical design configurations, Caravel wrapper integration files, and output layout artifacts for implementing the 32-bit `picorv32_wb` RISC-V processor core on the SkyWater 130 nm PDK.

## Tooling and PDK Versions
* **EDA Flow:** LibreLane v3.0.4 (Classic flow) hosted on nanoHUB
* **Process Design Kit:** SkyWater 130 nm (`sky130A`)
* **Standard Cell Library:** `sky130_fd_sc_hd`

## Repository Structure
* `rtl/` — `picorv32.v` processor RTL and functional verification testbench (`testbench.v`)
* `macro_hardening/` — Standalone macro LibreLane configuration (`config.json`), four run PPA sweep summary (`phase2_summary.csv`), and selected Run 3 (55% utilization at 20 ns) signoff outputs (`.gds`, `.lef`, `.lib`, `.nl.v`, `metrics.json`)
* `caravel_integration/` — Caravel `user_project_wrapper` Verilog (`src/user_project_wrapper.v`), top level constraints (`wrapper.sdc`), LibreLane configuration (`config.json`), and wrapper outputs (`run1_caravel`)
* `docs/` — KLayout layout renders for the hardened macro (`fig1_picorv32_macro_run3.png`) and Caravel wrapper (`fig2_caravel_wrapper.png`)

## Reproduction Instructions

### 1. Standalone Macro Hardening (Run 3: 55% Utilization at 20 ns)
From the `macro_hardening/` directory, run LibreLane using the Classic flow configuration:
```bash
librelane config.json --run-tag run3_55_20ns
```

### 2. Caravel `user_project_wrapper` Integration
Ensure the Run 3 macro deliverables (`picorv32_wb.lef`, `picorv32_wb.lib`, `picorv32_wb.nl.v`, and `picorv32_wb.gds`) are referenced by `caravel_integration/config.json`. From the `caravel_integration/` directory, execute:
```bash
librelane config.json --run-tag run1_caravel \
  --skip OpenROAD.RCX \
  --skip OpenROAD.STAPostPNR \
  --skip OpenROAD.IRDropReport \
  --skip Odb.CheckDesignAntennaProperties \
  --skip KLayout.XOR \
  --skip Magic.DRC \
  --skip KLayout.DRC \
  --skip Magic.SpiceExtraction \
  --skip Netgen.LVS
```

## Signoff Scope Note
In the nanoHUB container environment (~4.7 GB RAM limit), full die extraction and physical verification stages (`OpenROAD.RCX`, `KLayout.XOR`, `Magic.DRC`, `KLayout.DRC`, `Magic.SpiceExtraction`, and `Netgen.LVS`) exceeded container memory and were bypassed using `--skip` flags to complete GDSII stream out and timing checks. Full die DRC, LVS, and post extraction parasitic STA should be run on a workstation with at least 32 GB RAM prior to fabrication.

## Final Commit Reference
* **Repository URL:** https://github.com/oddaodu/ecen626-picorv32-caravel
* **Final Commit Hash:** <paste commit hash here after uploading>