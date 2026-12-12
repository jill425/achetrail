import Testing
@testable import AcheTrail

struct PainSelectionTests {
    @Test func aNewSelectionIsEmpty() {
        #expect(PainSelection().isEmpty)
    }

    @Test func aRegionIsSelectedAtOneDepthOnly() {
        var selection = PainSelection()
        selection.toggle(.templeLeft, at: .deep)
        #expect(selection.contains(.templeLeft, at: .deep))
        #expect(!selection.contains(.templeLeft, at: .surface))
    }

    @Test func theSameRegionCanBeSelectedAtBothDepths() {
        var selection = PainSelection()
        selection.toggle(.orbitRight, at: .surface)
        selection.toggle(.orbitRight, at: .deep)
        #expect(selection.regions(at: .surface) == [.orbitRight])
        #expect(selection.regions(at: .deep) == [.orbitRight])
    }

    @Test func aSecondToggleRemovesTheRegion() {
        var selection = PainSelection()
        selection.toggle(.vertex, at: .surface)
        selection.toggle(.vertex, at: .surface)
        #expect(selection.isEmpty)
    }

    @Test func regionsAreListedInAFixedOrder() {
        var selection = PainSelection()
        selection.toggle(.occiputRight, at: .surface)
        selection.toggle(.foreheadLeft, at: .surface)
        #expect(selection.regions(at: .surface) == [.foreheadLeft, .occiputRight])
    }

    @Test func theWholeHeadSelectsEveryRegionAtThatDepthOnly() {
        var selection = PainSelection()
        selection.toggle(.neckLeft, at: .deep)
        selection.toggleWholeHead(at: .deep)
        #expect(selection.coversWholeHead(at: .deep))
        #expect(selection.regions(at: .surface).isEmpty)
    }

    @Test func theWholeHeadToggleRemovesEveryRegionAtThatDepthWhenAllAreSelected() {
        var selection = PainSelection()
        selection.toggle(.vertex, at: .surface)
        selection.toggleWholeHead(at: .deep)
        selection.toggleWholeHead(at: .deep)
        #expect(selection.regions(at: .deep).isEmpty)
        #expect(selection.regions(at: .surface) == [.vertex])
    }

    @Test func clearRemovesBothDepths() {
        var selection = PainSelection(surface: [.vertex], deep: [.orbitLeft])
        selection.clear()
        #expect(selection.isEmpty)
    }

    @MainActor
    @Test func anEntityNameGivesItsRegionAndDepth() {
        let spot = PainSpot(region: .templeRight, depth: .deep)
        #expect(HeadEntity.spot(named: HeadEntity.name(of: spot)) == spot)
        #expect(HeadEntity.spot(named: "deep-rest") == nil)
        #expect(HeadEntity.spot(named: HeadEntity.wireName) == nil)
    }
}
