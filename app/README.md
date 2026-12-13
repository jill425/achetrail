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
