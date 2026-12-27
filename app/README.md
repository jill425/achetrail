# AcheTrail app

Swift app for iOS 18 and later. The app uses SwiftUI and RealityKit. It has no third-party packages.

## Run the tests

The tests use a simulator with the name `AcheTrail check`. Only this project uses this simulator, thus other apps cannot come to the front during a UI test. Make the simulator one time:

```sh
xcrun simctl create "AcheTrail check" "iPhone 18 Pro"
```

Then run the tests:

```sh
xcodebuild test -project AcheTrail.xcodeproj -scheme AcheTrail -destination 'platform=iOS Simulator,name=AcheTrail check'
```

## Head model

The app makes the head model from code in `AcheTrail/Head/HeadShape.swift`. The model is a placeholder. `AcheTrail/Head/PainRegion.swift` gives the region for each direction from the center of the head. This rule does not depend on the model.

The positive X side of the model is the left side of the patient.

## Pain record

The user records where the pain is and how deep the pain feels. There are two depths: surface and deep. The depth is what the user feels. It is not an anatomical layer.

- A tap on the head puts a pain point at that position. A pinch makes the head larger for a more accurate tap.
- A region button selects a full region. The "whole head" button selects all regions.
- Each point and each region can be at the surface, deep, or the two depths at the same time. The bar below the head sets the depth of the item in focus.
- A hold on the head puts a pain point and sets its intensity. There are three intensities: mild, moderate, and severe. A longer hold gives a higher intensity. A point with a higher intensity is larger. During the hold, a red glow comes out from the position of the finger. The glow is larger than the finger and becomes larger with the intensity. After the hold starts, a movement of the finger does not turn the head.
- Each point becomes larger and smaller at a slow rhythm. The pulse button in the bar sets the rhythm of the point in focus. The user taps the button at the rhythm of the pain. One tap after a stop of more than 2 seconds sets the slow rhythm again.
- A region has no intensity and no pulse.

The model has two layers:

- The surface layer is the outer shape. The app draws it as a wire grid. A surface point is a dot on the grid.
- The deep layer is a smaller solid shape in the surface layer. A deep point is a soft sphere on this shape, because deep pain has no accurate position. The deep layer is not a model of an organ.

`AcheTrail/Head/PainRecord.swift` keeps the points, the regions, and the item in focus.

## Pain pattern

After the user sets the location, the "下一步" button opens the pain pattern screen. All answers are optional. One set of answers applies to the full attack, not to each point.

| Question | Values | Answers |
|---|---|---|
| Quality | stabbing, throbbing, pressing, tightening, burning, electric | More than one |
| Extent | one spot, one patch, a band around the head, along a line | One |
| Edge | sharp, diffuse | One |
| Change with time | steady, throbbing, one flash, waves | One |
| Signs during the attack | tears, red eye, swollen eyelid, flush or sweat, blocked nose | More than one |
| Pain in other places | jaw, shoulder, upper back, arm, elsewhere | More than one |
| Pain when the user touches the scalp | yes, no | One |
| State on the day before | high stress, stress decrease, poor sleep, caffeine, alcohol, period, schedule change, painkiller | More than one |

Each quality has a small animation. The user selects the animation that is most like the pain. The app does not show the quality on the 3D head yet. If "Reduce Motion" is on, the animations do not move.

The app shows the answers. It does not give a headache type.

## Diary

`AcheTrail/Diary/DiaryStore.swift` keeps all entries in the file `diary.json` in the Application Support folder of the app. The app does not upload this file. If the app cannot read the file, it does not write to the file.

A tap on an entry in the diary opens the entry. The screen shows the saved record on the 3D head and all the answers. The strongest pain point is at the front. The user can turn the head and make it larger, but cannot change the record there.

The "編輯" button lets the user change the record, then the answers and the start time. The app replaces the saved entry only when the user saves. The "取消" button keeps the saved entry.

The app does not keep a record before the user saves it. If the app stops before that, the record is lost.

The diary shows how frequently each state occurs on the day before an attack. It shows this for all attacks and for each quality. A group must have a minimum of 3 entries. The diary has no days without headache. Thus the counts show which states occur together with headache. They do not show a cause.
