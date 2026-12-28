# AcheTrail

AcheTrail is a prototype of a headache diary. It helps a person show where the pain is and how the pain feels, between clinic visits.

AcheTrail is not a medical device. It does not diagnose. It does not recommend treatment.

## App prototype

<img src="docs/images/pain-location.png" width="320" alt="A 3D wire head with two pain points on the forehead. The bar shows a severe point on the left side at the surface and deep.">

The picture shows the app in the iOS simulator with synthetic data. The user puts a severe point on the left side of the forehead at the two depths. The user puts a mild point on the right side at the surface.

## Problem

Headache is difficult to describe. Two persons can say "my head hurts" and mean different pain. At a clinic visit, a patient must also remember the pain of many weeks.

## Research plan

The working title is "The Shape of Pain". The aim is to make pain visible, so that a person can record it and discuss it with a physician. The plan has three methods. Each method is for a different ability to describe pain.

| Method | Persons | Question | Status |
|---|---|---|---|
| 1. Active description (main part) | Adults with headache who can describe the pain | Do records of the pain location during many weeks show changes and useful information for a physician? | App prototype |
| 2. Unclear description (small test) | The same adults, when they cannot describe the pain clearly | Can language analysis change their own words into a location and a quality that they agree with? | Not started |
| 3. Passive recognition (second part) | Newborns, who cannot speak | Can AI recognize pain from the face in an existing research dataset? Can it also show the level of pain? | Not started |

The records can show which conditions occur together with pain. They cannot show the cause. A physician must find the cause.

No patient data is collected at this time. A study with patients starts only after the approval of an ethics committee.

## Parts

| Part | Content | Status |
|---|---|---|
| `eval/` | Early exploration of stress detection on two public datasets. It is not a part of the research plan. | Exploration only |
| `app/` | Swift app (SwiftUI and RealityKit) for method 1. 3D head to select the pain location, headache diary, and pre-visit summary. | Prototype: 3D wire head with pain points and 11 pain regions at two depths (surface and deep). The user can record the pain pattern and the state on the day before, and keep each attack in a local diary. The daily record, the view of changes with time, and the pre-visit summary are not in the app yet. |
| `supabase/` | Tables and RLS policies for users who give consent. | Planned |
| `firmware/` | Stress ball firmware (C++ and PlatformIO). Reads grip pressure, acceleration, and skin conductance. Sends the values through USB. | Prototype. It is not a part of the research plan. The PlatformIO build passes. No test on the hardware. No Bluetooth and no connection to the app. |

## Data and privacy

- All data stays on the phone by default.
- When the user gives consent, the app uploads diary entries and daily summaries to Supabase. The app does not upload raw HealthKit data.
- The user can withdraw consent and delete all server data.
- This repository contains synthetic data only. Download WESAD and SWELL from their owners.

## Run the early exploration

This code tests if a stress model is correct for a person that the model did not see before. The results are preliminary.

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
