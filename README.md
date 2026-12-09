# induction-motor-drive

![License](https://img.shields.io/github/license/HoraEmbedded/induction-motor-drive)
![Last commit](https://img.shields.io/github/last-commit/HoraEmbedded/induction-motor-drive)
![MATLAB](https://img.shields.io/badge/MATLAB-Simulink-orange)

**VECTOR-DRIVE X+** : modeling, control and validation of a three-phase induction motor drive in MATLAB/Simulink.

> Status: **Mission 2 validated (TC-02 PASS)**. Parameter baseline and coordinate transforms verified. Next: dynamic machine model (M3 / G1).

## Goal

Build a reproducible digital test bench to understand, implement and compare five control strategies on one common machine:

| Variant | Full name | Description |
|---|---|---|
| VF | Voltage/Frequency control | Open-loop scalar V/f control |
| FOC | Field-Oriented Control | Indirect rotor-flux-oriented vector control, measured speed |
| DTC | Direct Torque Control | Classical direct torque control |
| FOC-A | FOC with Adaptive rotor resistance | FOC with online rotor resistance (Rr) adaptation |
| FOC-S | FOC Sensorless | FOC with sensorless speed estimation (MRAS), Rr fixed |

**MRAS** = Model Reference Adaptive System. **Rr** = rotor resistance.

**Research question:** under which conditions does adapting Rr actually improve FOC speed regulation, and at what cost in computation, noise sensitivity and robustness?

## Repository layout

| Folder | Content |
|---|---|
| `00_requirements` | Specification, requirements, traceability |
| `01_system_model` | Machine, inverter, loads, physical validation |
| `02_controllers` | vf, foc, dtc, foc_adaptive, foc_sensorless |
| `03_testbench` | Scenarios, KPI (Key Performance Indicator) scripts, campaigns |
| `04_results` | Run outputs, manifests, figures |
| `05_safety` | Risk analysis, conditional hardware file |
| `06_reports` | Calculation notes, reviews G0 to G7, final report |
| `07_portfolio` | Case study and summary figures |
| `config` | Plant, control, estimator and campaign parameters |
| `docs` | Conventions, decisions, learning journal |
| `captures` | Screenshots of progress |

## Roadmap

Missions 0 to 11 follow the 10 work packages (WP0 to WP9) and the 8 gate reviews (G0 to G7) of the specification VDX-CDC-002. A gate review is a decision point (GO, REWORK or NO-GO) based on evidence, not on elapsed time.

See [docs/PLAN.md](docs/PLAN.md) for method, schedule and gates.

## G0 verification

P0 contains 20 documented parameters. The Simulink model computes 17 derived quantities. TC-01 execution evidence supplied by the student confirms:

| Check | Result |
|---|---|
| MATLAB/Simulink comparisons | 17/17 PASS |
| CDC reference comparisons | 12/12 PASS |
| Maximum relative error (MATLAB/Simulink) | 4.53e-16 |
| Maximum relative error (CDC) | 1.72e-4 |
| Physical assertion fault injection | PASS at t = 0 |
| Nominal restoration | PASS |

From the repository root in MATLAB:

```matlab
addpath("config");
startup_project;
tc01_parameters;
```

Expected output: `TC-01 PASS`.

See [G0 review](06_reports/G0-review.md) and [execution evidence](captures/m1-tc01-pass_Neg.png). P0 is a simulation baseline; hardware validation is outside the current scope.

## M2: Clarke and Park transforms

Amplitude-invariant transforms, inverse voltage reconstruction and instantaneous power balance in balanced three-wire operation.

| Check | Result |
|---|---|
| Matrix checks (2,000 random cases) | 9/9 PASS |
| Simulink scenarios | 4/4 PASS, 52/52 checks |
| Maximum normalized error (excluding rotation) | 1.457e-12 (limit 1e-9) |
| Maximum normalized signed rotation error | 5.020e-12 (limit 1e-6) |
| Fault detection and nominal restoration | 2/2 PASS; restoration PASS |

Run from the repository root in MATLAB:

```matlab
addpath("config");
startup_project;
report = tc02_transforms;
```

Expected output: `TC-02 PASS`. Tested in MATLAB R2024b.

[Simulink model](01_system_model/transforms.slx) | [Test](03_testbench/tc02_transforms.m)

![Clarke and Park validation](captures/m2-transforms.png)

## Requirements

MATLAB, Simulink and Motor Control Blockset (versions in `docs/tools-inventory.md`).

## License

MIT. See `LICENSE`.

---

# Version française

**VECTOR-DRIVE X+** : modélisation, commande et validation d'un entraînement à moteur asynchrone triphasé sous MATLAB/Simulink.

> Statut : **Mission 2 validée (TC-02 PASS)**. Paramètres et transformations de Clarke/Park vérifiés. Prochaine étape : modèle dynamique du moteur (M3 / G1).

## Objectif

Construire un banc d'essai numérique reproductible pour comprendre, implanter et comparer cinq commandes sur une même machine : V/f ouverte, FOC, DTC, FOC adaptative (adaptation de Rr) et FOC sans capteur mécanique (MRAS).

| Variante | Nom complet | Description |
|---|---|---|
| VF | Commande tension/fréquence | Commande scalaire V/f en boucle ouverte |
| FOC | Commande vectorielle à flux orienté (Field-Oriented Control) | Commande vectorielle indirecte, vitesse mesurée |
| DTC | Commande directe du couple (Direct Torque Control) | Commande directe du couple classique |
| FOC-A | FOC avec adaptation de la résistance rotorique | Adaptation en ligne de Rr |
| FOC-S | FOC sans capteur mécanique | Estimation de vitesse par MRAS, Rr figée |

**MRAS** = système adaptatif à modèle de référence (Model Reference Adaptive System). **Rr** = résistance rotorique.

**Question de recherche :** dans quelles conditions l'adaptation de la résistance rotorique améliore-t-elle réellement la régulation de vitesse d'une FOC, et à quel coût en calcul, sensibilité au bruit et robustesse ?

## Licence

MIT. Voir `LICENSE`.
