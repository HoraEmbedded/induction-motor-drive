# Changelog

Format inspired by Keep a Changelog.
## [Unreleased]

## [0.3.0-M2] - 2026-12-09

- Added amplitude-invariant Clarke/Park transforms and inverse voltage reconstruction in Simulink.
- Added TC-02: 2,000 random matrix cases, four scenarios (52/52 checks), two fault tests and nominal restoration; all passed.
- Maximum normalized errors: 1.457e-12 (non-rotation) and 5.020e-12 (signed rotation).
- Updated VDX-004 and VDX-005 traceability and added a validation figure.
- Kept intermediate model generation scripts local.

## [0.2.0-G0] - 2026-12-09

- Added P0 parameter sheet, MATLAB loader and startup, static Simulink model, physical assertions, TC-01 and G0 review.
- Verified 17/17 MATLAB/Simulink comparisons and 12/12 CDC references; maximum relative errors 4.53e-16 and 1.72e-4.
- Verified physical assertion on fault injection and nominal restoration on student-provided MATLAB evidence.
- Documented current, torque and steady-state voltage consistency and limitations.
- Static educational milestone only; dynamic and hardware validation pending.


## [0.1.1-G0-draft] - 2026-11-26
### Added
- Project plan with method, schedule, gates and RAID (Mission 0 bis)
- Task issue form, pull request checklist
- EditorConfig and Changelog
- Project board, 12 milestones, 5 labels, 3 initial issues
- Badges in README, board and milestones captures
- Tag v0.1.1-G0-draft

## [0.1.0-G0-draft] - 2026-11-24
### Added
- Repository structure, license, bilingual README
- Conventions, G0 decisions draft, tools inventory, learning journal
- Specification baseline VDX-CDC-002 v2.0 and requirements skeleton
- Project plan, issue form, pull request checklist
