# AcheTrail app

Swift app for iOS 18 and later. The app uses SwiftUI and RealityKit. It has no third-party packages.

## Run the tests

```sh
xcodebuild test -project AcheTrail.xcodeproj -scheme AcheTrail -destination 'platform=iOS Simulator,name=iPhone 18 Pro'
```

## Head model

The app makes the head model from code in `AcheTrail/Head/HeadShape.swift`. The model is a placeholder. `AcheTrail/Head/PainRegion.swift` gives the region for each direction from the center of the head. This rule does not depend on the model.

The positive X side of the model is the left side of the patient.

## Pain record

The user records where the pain is and how deep the pain feels. There are two depths: surface and deep. The depth is what the user feels. It is not an anatomical layer.

- A tap on the head puts a pain point at that position. A pinch makes the head larger for a more accurate tap.
- A region button selects a full region. The "whole head" button selects all regions.
- Each point and each region can be at the surface, deep, or the two depths at the same time. The bar below the head sets the depth of the item in focus.

The model has two layers:

- The surface layer is the outer shape. The app draws it as a wire grid. A surface point is a dot on the grid.
- The deep layer is a smaller solid shape in the surface layer. A deep point is a soft sphere on this shape, because deep pain has no accurate position. The deep layer is not a model of an organ.

`AcheTrail/Head/PainRecord.swift` keeps the points, the regions, and the item in focus.
