# PicoRV32 ASIC physical implementation

Physical implementation study of an [existing open-source processor](PROVENANCE.md). The **3 ns (333.33 MHz)** run had **−2.79 ns** synthesis setup slack and final ICC2 paths at **+0.76 ns setup** and **+0.00 ns hold**. These snapshots do not establish independent signoff.

## Fresh RTL smoke test

![Core and signature program](images/architecture.svg)

With Bash and Icarus Verilog 11 (iverilog and vvp on PATH), run `./scripts/test.sh`. The [bench](tb/tb_picorv32.sv) releases reset, serves hand-encoded instructions and inserts stalls. It checks that the processor adds 7 and 35, stores and reloads 42 at byte address 256, branches past an illegal instruction and stores 43 at 260. Passed with two stores, one load and three stalled cycles. This delay-free RTL test establishes neither ISA compliance nor implementation timing.

## Historical physical design

![Flow](images/flow.svg)

The native picorv32 top used 0.1 ns clock uncertainty and transition, 1 ns I/O delays and 0.05 output load. Set `ASIC_DRIVER_CELL` for the staged SDC. The original requested BUFX2 on all inputs. Check library resolution and clock-port suitability locally.

![Setup and hold](images/timing.svg)

[Timing data](results/stages.csv) shows minimum displayed slack per report. Synthesis had 1,562 violating setup paths at the slow 0.70 V, −40 °C condition. ICC2 timing names func::nom and the final power report lists 0.85 V, 125 °C. The slack change cannot be attributed to placement alone.

| Evidence | Historical result |
|---|---|
| DC | 27,813.27 area units, 8,566 cells including 1,625 sequential |
| Floorplan | 35% utilization target, post-placement area 27,783.02, achieved utilization unconfirmed |
| Final QoR | 28,782.06 area units, 9,510 leaf cells, 1,625 sequential, 2,142 buffers/inverters |
| Clock | 1,557 sinks, four levels, 38 repeaters, 0.14 ns maximum latency, 0.11 ns global skew |
| Congestion | 257 overflow units, maximum 6, 204 affected grid cells (0.32%) |
| Routing | Zero reported route violations, open nets and placement legality violations |
| Power | DC about 1.52 mW, ICC2 about 63.0 mW (6.30 × 10¹⁰ pW). Different conditions, propagated activity and extrapolation warnings prevent a power trend claim. |

GDSII, DEF and two SPEFs establish export only. No project-specific independent PrimeTime timing and annotation pair, full DRC, LVS or formal equivalence report was established. Antenna rules were undefined and tie-to-rail checks skipped. Displayed zero hold slack gives no visible guardband. Congestion overflow and detailed route checks measure different properties.

## Optional private ASIC flow

These reconstructed Tcl templates have been checked for syntactic completeness only. No commercial command was rerun. Use authorized libraries, absolute paths and a new working directory outside this tree for each invocation. Use an absolute path to the script with the relevant shell's `-f` switch. Existing stage output directories are rejected.

- **Design Compiler** · `scripts/synthesis.tcl` needs `ASIC_SLOW_DB` and `ASIC_FAST_DB`. Source constraints are under `constraints/`. Review drive assumptions with the selected library.
- **ICC2** · `scripts/physical.tcl` needs `ASIC_NETLIST`, `ASIC_SDC`, `ASIC_REF_NDM`, `ASIC_RC_LATE`, `ASIC_RC_EARLY`, `ASIC_LAYER_MAP`, `ASIC_OFFSET` and `ASIC_PG_TCL`. The offset uses local floorplan units. Supply trusted site scripts for power planning and, optionally, pin assignment and export via `ASIC_PINS_TCL` and `ASIC_EXPORT_TCL`. Confirm reference library technology, scenarios, routing rules and stream mapping locally. The generic flow omits site-specific settings and cannot guarantee identical results.
