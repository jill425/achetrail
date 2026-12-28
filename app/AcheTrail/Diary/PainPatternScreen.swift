import SwiftUI

struct PainPatternScreen: View {
    let record: PainRecord
    @Binding var details: AttackDetails
    let save: (Date) throws -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var startedAt: Date
    @State private var saveFailed = false

    init(record: PainRecord, details: Binding<AttackDetails>, startedAt: Date = .now, save: @escaping (Date) throws -> Void) {
        self.record = record
        _details = details
        _startedAt = State(initialValue: startedAt)
        self.save = save
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text(Copy.summary(of: record))
                    DatePicker(Copy.startedAt, selection: $startedAt, in: ...Date.now)
                        .accessibilityIdentifier("started-at")
                }
                Section {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) {
                        ForEach(PainQuality.allCases, id: \.self) { quality in
                            QualityCard(quality: quality, isOn: details.pattern.qualities.contains(quality)) {
                                details.pattern.qualities.formSymmetricDifference([quality])
                            }
                        }
                    }
                } header: {
                    Text(Copy.qualityQuestion)
                } footer: {
                    Text(Copy.qualityHint)
                }
                Section {
                    choice(Copy.extentQuestion, PainExtent.allCases, $details.pattern.extent, name: Copy.name)
                        .accessibilityIdentifier("extent")
                    choice(Copy.edgeQuestion, PainEdge.allCases, $details.pattern.edge, name: Copy.name)
                        .accessibilityIdentifier("edge")
                    choice(Copy.timeCourseQuestion, PainTimeCourse.allCases, $details.pattern.timeCourse, name: Copy.name)
                        .accessibilityIdentifier("time-course")
                }
                Section(Copy.autonomicQuestion) {
                    checks(AutonomicSign.allCases, $details.autonomicSigns, name: Copy.name)
                }
                Section(Copy.otherPlacesQuestion) {
                    checks(BodyPlace.allCases, $details.otherPlaces, name: Copy.name)
                }
                Section {
                    choice(Copy.scalpQuestion, [true, false], $details.scalpIsTender, name: Copy.yesOrNo)
                        .accessibilityIdentifier("scalp")
                }
                Section {
                    checks(DayBeforeFactor.allCases, $details.dayBefore, name: Copy.name)
                } header: {
                    Text(Copy.dayBeforeQuestion)
                } footer: {
                    Text(Copy.notMedicalAdvice)
                }
            }
            .navigationTitle(Copy.patternTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(Copy.back) { dismiss() }
                        .accessibilityIdentifier("pattern-back")
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(Copy.save) {
                        do {
                            try save(startedAt)
                            dismiss()
                        } catch {
                            saveFailed = true
                        }
                    }
                    .accessibilityIdentifier("pattern-save")
                }
            }
            .alert(Copy.saveFailed, isPresented: $saveFailed) {}
        }
    }

    private func choice<Option: Hashable>(_ title: String, _ options: [Option], _ selection: Binding<Option?>, name: @escaping (Option) -> String) -> some View {
        Picker(title, selection: selection) {
            Text(Copy.notAnswered).tag(Option?.none)
            ForEach(options, id: \.self) { option in
                Text(name(option)).tag(Option?.some(option))
            }
        }
    }

    private func checks<Option: Hashable & RawRepresentable>(_ options: [Option], _ selection: Binding<Set<Option>>, name: @escaping (Option) -> String) -> some View where Option.RawValue == String {
        ForEach(options, id: \.self) { option in
            let isOn = selection.wrappedValue.contains(option)
            Button {
                selection.wrappedValue.formSymmetricDifference([option])
            } label: {
                HStack {
                    Text(name(option)).foregroundStyle(Color.primary)
                    Spacer()
                    if isOn { Image(systemName: "checkmark") }
                }
            }
            .accessibilityIdentifier("check-\(option.rawValue)")
            .accessibilityAddTraits(isOn ? .isSelected : [])
        }
    }
}

struct QualityCard: View {
    let quality: PainQuality
    let isOn: Bool
    let tap: () -> Void

    var body: some View {
        Button(action: tap) {
            VStack(spacing: 4) {
                QualityPreview(quality: quality).frame(height: 72)
                Text(Copy.name(quality)).font(.subheadline)
            }
            .padding(8)
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .background(isOn ? Color(PainDepth.surface.color).opacity(0.18) : Color(.tertiarySystemFill), in: RoundedRectangle(cornerRadius: 12))
        .overlay {
            if isOn {
                RoundedRectangle(cornerRadius: 12).strokeBorder(Color(PainDepth.surface.color), lineWidth: 2)
            }
        }
        .accessibilityIdentifier("quality-\(quality.rawValue)")
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}
