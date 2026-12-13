import CoreGraphics
import Testing
@testable import AcheTrail

struct HoldGlowTests {
    @Test func aHigherIntensityGivesAWiderGlow() {
        #expect(HoldGlow.side(for: .mild) == 120)
        #expect(HoldGlow.side(for: .moderate) == 150)
        #expect(HoldGlow.side(for: .severe) == 180)
    }

    @Test func theGlowBecomesLargerAndSmallerOnceInEachRhythm() {
        #expect(abs(HoldGlow.scale(at: 0, seconds: 1.6) - 1) < 0.0001)
        #expect(abs(HoldGlow.scale(at: 0.8, seconds: 1.6) - (1 + HoldGlow.swell)) < 0.0001)
        #expect(abs(HoldGlow.scale(at: 1.6, seconds: 1.6) - 1) < 0.0001)
    }
}

struct PointMarkTests {
    @Test func aHigherIntensityGivesALargerMark() {
        #expect(PainIntensity.mild.markScale == 1)
        #expect(PainIntensity.moderate.markScale == 1.3)
        #expect(PainIntensity.severe.markScale == 1.6)
    }

    @Test func aMarkBecomesLargerAndSmallerOnceInEachRhythm() {
        let pulse = PulseComponent(restScale: 2, seconds: 1.6)
        #expect(abs(pulse.scale(at: 0) - 2) < 0.0001)
        #expect(abs(pulse.scale(at: 0.8) - 2 * (1 + PulseComponent.swell)) < 0.0001)
        #expect(abs(pulse.scale(at: 1.6) - 2) < 0.0001)
    }

    @Test func aPointWithNoTappedRhythmUsesTheSlowRhythm() {
        var record = PainRecord()
        record.tapHead(azimuth: 62, elevation: 14)
        #expect(record.points[0].pulseSeconds == nil)
        #expect(PainPulse.restingSeconds == 1.6)
    }
}
