# AcheTrail rules

Obey these rules for all work in this repository.

## Rules

1. Write all documentation in ASD-STE100 Simplified Technical English. This includes the README, `docs/`, and commit messages.
2. Do not write comments in code. Read the code to answer questions. Use clear names. Use test names as the specification.
3. Keep the architecture simple. Do not add services, layers, or packages that the current task does not need.
4. Use Supabase as the database. Do not put keys or the project URL in the repository.

## Structure

- `eval/`: Python. Offline evaluation of stress detection on public datasets.
- `app/`: Swift. SwiftUI and RealityKit. Xcode project `AcheTrail.xcodeproj`. Display name "AcheTrail". 3D head to select the pain location, headache diary, HealthKit import, let-down detector, MOH rules, pre-visit summary.
- `supabase/`: Migrations and row-level security (RLS) policies.
- `firmware/`: C++. PlatformIO project `firmware/stressball` for the Seeed XIAO nRF52840 Sense. Stress ball prototype. Reads grip pressure, acceleration, and skin conductance. Sends the values through USB.
- `docs/`: Evidence, research proposal, and design decisions.

## Limits

- Do not make diagnostic claims. Do not use the words "diagnose", "treat", or "predict your migraine" in the app.
- Do not put real health data in the repository. Use synthetic data only.
- Do not upload raw HealthKit data. Upload diary entries and daily summaries only, and only after the user gives consent.

## Definition of done

- `cd eval && uv run pytest -q` passes.
- `cd app && xcodebuild test -project AcheTrail.xcodeproj -scheme AcheTrail -destination 'platform=iOS Simulator,name=AcheTrail check'` passes. `AcheTrail check` is an iPhone 18 Pro simulator that only this project uses. `app/README.md` tells you how to make it.
