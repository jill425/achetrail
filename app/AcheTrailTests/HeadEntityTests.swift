import RealityKit
import Testing
@testable import AcheTrail

@MainActor
struct HeadEntityTests {
    func show(_ record: PainRecord, on head: Entity) {
        HeadEntity.show(record, zoom: 1, regionColors: false, palette: .light, on: head)
    }

    func marks(on head: Entity) -> Int? {
        head.findEntity(named: HeadEntity.marksName)?.children.count
    }

    @Test func twoHeadsKeepTheirOwnMarks() async throws {
        let mesh = HeadMesh.generate()
        let first = try await HeadEntity.make(from: mesh)
        let second = try await HeadEntity.make(from: mesh)
        var record = PainRecord()
        record.tapHead(azimuth: 62, elevation: 14)
        show(record, on: first)
        show(record, on: second)
        #expect(marks(on: first) == 1)
        #expect(marks(on: second) == 1)
        show(PainRecord(), on: second)
        show(PainRecord(), on: first)
        #expect(marks(on: first) == 0)
        #expect(marks(on: second) == 0)
    }
}
