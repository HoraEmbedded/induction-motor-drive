# G0 review: framing and parameter verification

Date: 2026-12-07. Review: student self-review confirmed in the learning session; repository documentation consolidated by assistant. Decision: GO for numerical development, with reservations below.

## Evidence

- [P0 parameter sheet](../config/parameters_P0.csv): 20 parameters; nominal Lls restored.
- [Static Simulink model](../01_system_model/derived_quantities.slx).
- [TC-01 script](../03_testbench/tc01_parameters.m).
- [Execution evidence](../captures/m1-tc01-pass_Neg.png): screenshot supplied in the learning session shows nominal PASS, physical assertion at t=0, and restored PASS.
- [Tool inventory](../docs/tools-inventory.md): recorded versions and fallback.

TC-01: 17/17 numerical comparisons and 12/12 CDC comparisons passed. Maximum observed relative errors: 4.53e-16 and 1.72e-4 respectively. No new MATLAB execution was performed by the assistant.

## Analytical consistency

| Quantity | Value |
|---|---:|
| Base torque (N.m) | 25.464791 |
| Current magnitude at base torque (A) | 11.063550 |
| Maximum current (A) | 21.213203 |
| Torque command limit (N.m) | 38.197186 |
| q-axis current at torque limit (A) | 14.626810 |
| q-axis current allowed by current circle (A) | 20.559278 |
| Torque allowed by current circle (N.m) | 53.689532 |
| Voltage at base speed and base torque (V) | 320.990858 |
| Voltage at base speed and 1.5 Tb (V) | 336.886424 |
| Nominal voltage limit (V) | 356.513791 |
| Voltage limit at 80% bus (V) | 285.211033 |
| Voltage at 60% base speed and Tb (V) | 203.286471 |

Steady-state rotor-flux orientation assumed; omega_sl=Lm*iq/(tau_r*psi_r), omega_e=p*wm+omega_sl, vd=Rs*id-omega_e*Lsigma*iq, vq=Rs*iq+omega_e*(Lsigma*id+Lm/Lr*psi_r). Voltage norm is hypot(vd,vq). Electromagnetic torque is distinct from load torque plus friction. Results are theoretical.

## Decisions and anomalies

See [decision register](../docs/g0-decisions.md). ANO-001: current ratio 1.5 inferred from 21.21 A peak; documented in CSV. ANO-002: torque cap is more restrictive than current circle at fixed nominal flux; voltage may restrict the operating point further.

## Reservations

P0 is pedagogical; no hardware identification or validation. Dynamic performance and estimator choices remain to be tested. No independent third-party review claimed. Generator script and separate model screenshot are not present in this branch; existing SLX and combined TC-01 evidence retained. Full conventions check remains at G1.

Next: Mission 2, Clarke/Park transformations and TC-02.
