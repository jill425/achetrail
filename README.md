# AcheTrail

AcheTrail records stress-related headache (migraine and tension-type headache) and stress let-down events between clinic visits.

AcheTrail is not a medical device. It does not diagnose. It does not recommend treatment.

## App prototype

<img src="docs/images/pain-location.png" width="320" alt="A 3D wire head with two pain points on the forehead. The bar shows a severe point on the left side at the surface and deep.">

The picture shows the app in the iOS simulator with synthetic data. The user puts a severe point on the left side of the forehead at the two depths. The user puts a mild point on the right side at the surface.

## Problem

Stress can trigger headache. The risk can increase when stress decreases after a stress peak (the "let-down" effect). Consumer watches give a stress score, but most published accuracy values are too high. Many studies put data from one person in both the training set and the test set.

AcheTrail answers two questions:

1. Can a consumer watch detect stress let-down reliably?
2. If it can, how strongly does let-down relate to headache on the next day?

## Parts

| Part | Content | Status |
|---|---|---|
| `eval/` | Offline evaluation on WESAD and SWELL. Compares random split, leave-one-subject-out, and cross-dataset tests. Finds data leakage. | In progress |
| `app/` | Swift app (SwiftUI and RealityKit). 3D head to select the pain location, headache diary, Apple Watch data through HealthKit, let-down alert, MOH alert, pre-visit summary. | Prototype: 3D wire head with pain points and 11 pain regions at two depths (surface and deep). The diary, the local storage, and the MOH alert are not in the Swift app yet. |
| `supabase/` | Tables and RLS policies for users who give consent. | Planned |
| `firmware/` | Stress ball firmware (C++ and PlatformIO). Reads grip pressure, acceleration, and skin conductance. Sends the values through USB. | Prototype: the source file compiles. No test on the hardware. No Bluetooth and no connection to the app. |

## Data and privacy

- All data stays on the phone by default.
- When the user gives consent, the app uploads diary entries and daily summaries to Supabase. The app does not upload raw HealthKit data.
- The user can withdraw consent and delete all server data.
- This repository contains synthetic data only. Download WESAD and SWELL from their owners.

## Run the evaluation

```sh
cd eval
uv run pytest -q
uv run achetrail-eval --synthetic
```

To use WESAD, download it and give its folder:

```sh
uv run achetrail-eval --wesad /path/to/WESAD
```

To use SWELL-KW, download the file "D - Physiology features (HR_HRV_SCL - final).csv" from https://doi.org/10.17026/DANS-X55-69ZP and give its path:

```sh
uv run achetrail-eval --wesad /path/to/WESAD --swell /path/to/physiology.csv
```

The results on real data are in `docs/results.md`.
