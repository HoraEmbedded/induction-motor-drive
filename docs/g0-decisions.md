# G0 decision register

Review G0 freezes the configuration before the main work.

| ID | Decision | Proposal in VDX-CDC-002 | Status |
|---|---|---|---|
| D-01 | Motor parameter set | P0 (educational set) or documented real motor | CLOSED: P0 pedagogical |
| D-02 | Tools and versions | See tools-inventory.md | CLOSED: inventory recorded; versions student-reported |
| D-03 | Current and voltage limits | I_max 21.21 A peak, I_trip 25.46 A peak | CLOSED for P0 simulation |
| D-04 | Rr estimation method | Augmented-state EKF | PROPOSED |
| D-05 | Sensorless method | MRAS as separate demonstrator | PROPOSED |
| D-06 | Performance targets T0 | Chapter 14.7 | PROPOSED |
| D-07 | Reference scenarios | SC-01 to SC-14 | PROPOSED |
| D-08 | Hardware extension | Optional, after G5 | DEFERRED |

D-04 through D-07 remain design proposals pending implementation and verification; D-08 remains deferred.

D-09: standard Simulink blocks first, MATLAB for data, analysis and tests (accepted working method).

See [G0 review](../06_reports/G0-review.md).