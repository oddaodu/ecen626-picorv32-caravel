# ECEN 626 Final Project: PicoRV32 Wishbone Macro Hardening & Caravel Integration

**Author:** Oluwayanmife David Daodu  
**Course:** ECEN 626 — Electronic Design Automation (North Carolina A&T State University)  
**Target Process:** SkyWater 130 nm (`sky130A`) via LibreLane (`r8`)  

---

## Overview

This repository contains the RTL, timing constraints, LibreLane configurations, automation scripts, and signoff deliverables for hardening the 32-bit RISC-V Wishbone processor core (`picorv32_wb`) as a standalone macro and integrating it into the Caravel `user_project_wrapper`.

* **Selected Macro Signoff (`final_project/config_u55_20ns.json`):** 55% core utilization (`FP_CORE_UTIL = 55`), 20 ns clock period (50 MHz).
* **Caravel Top-Level Integration (`caravel_integration/config.json`):** Hardened `picorv32_wb` macro placed inside the Caravel user project area with top-level power grid routing, static timing analysis, and physical verification.

---

## Repository Structure

```text
├── README.md
├── final_project/
│   ├── picorv32.v
│   ├── config_u35_20ns.json
│   ├── config_u45_12_5ns.json
│   ├── config_u45_20ns.json
│   ├── config_u55_20ns.json
│   ├── extract_phase2.py
│   ├── phase2_summary.csv
│   ├── metrics.json
│   ├── picorv32_wb.gds
│   ├── picorv32_wb.lef
│   ├── picorv32_wb.nl.v
│   └── picorv32_wb__nom_tt_025C_1v80.lib
└── caravel_integration/
    ├── config.json
    ├── wrapper.sdc
    ├── src/
    │   └── user_project_wrapper.v
    └── runs/
        └── run1_caravel/
            └── final/
                ├── metrics.json
                ├── lef/
                │   └── user_project_wrapper.lef
                └── nl/
                    └── user_project_wrapper.nl.zip
