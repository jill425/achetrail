import Testing
import simd
@testable import AcheTrail

struct PainRegionTests {
    @Test func thePositiveXSideIsThePatientsLeft() {
        #expect(PainRegion.containing([1, 0.2, 0.3]) == .templeLeft)
        #expect(PainRegion.containing([-1, 0.2, 0.3]) == .templeRight)
    }

    @Test func theFaceLooksAlongPositiveZ() {
        #expect(PainRegion.containing([0.3, 0.4, 1]) == .foreheadLeft)
        #expect(PainRegion.containing([-0.3, 0.4, -1]) == .occiputRight)
    }

    @Test func theTopOfTheHeadIsOneRegionForBothSides() {
        #expect(PainRegion.containing([0.2, 1, 0]) == .vertex)
        #expect(PainRegion.containing([-0.2, 1, 0]) == .vertex)
    }

    @Test func theEyeAreaIsOrbitAndTheNoseBridgeIsNotSelectable() {
        #expect(PainRegion.at(azimuth: 20, elevation: -6) == .orbitLeft)
        #expect(PainRegion.at(azimuth: -20, elevation: -6) == .orbitRight)
        #expect(PainRegion.at(azimuth: 0, elevation: -6) == nil)
    }

    @Test func theLowerFaceAndTheEarAreNotSelectable() {
        #expect(PainRegion.at(azimuth: 0, elevation: -40) == nil)
        #expect(PainRegion.at(azimuth: 60, elevation: -30) == nil)
        #expect(PainRegion.at(azimuth: 95, elevation: 0) == nil)
        #expect(PainRegion.at(azimuth: -95, elevation: 0) == nil)
    }

    @Test func theAreaAboveTheEarIsTemple() {
        #expect(PainRegion.at(azimuth: 95, elevation: 20) == .templeLeft)
        #expect(PainRegion.at(azimuth: -95, elevation: 20) == .templeRight)
    }

    @Test func theBackOfTheHeadIsOcciputAndBelowTheNuchalLineIsNeck() {
        #expect(PainRegion.at(azimuth: 150, elevation: 0) == .occiputLeft)
        #expect(PainRegion.at(azimuth: -150, elevation: 0) == .occiputRight)
        #expect(PainRegion.at(azimuth: 150, elevation: -40) == .neckLeft)
        #expect(PainRegion.at(azimuth: -150, elevation: -40) == .neckRight)
    }

    @Test func eachRegionContainsTheDirectionItFaces() {
        for region in PainRegion.allCases {
            #expect(PainRegion.at(azimuth: region.facing.azimuth, elevation: region.facing.elevation) == region)
        }
    }

    @Test func eachRegionHasADifferentChineseName() {
        #expect(Set(PainRegion.allCases.map(Copy.name)).count == PainRegion.allCases.count)
    }
}
