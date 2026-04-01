import SwiftUI

@available(iOS 17.0, macOS 13.0, *)
struct QuickCreateSheet: View {
    @StateObject var viewModel: QuickCreateViewModel
    let onSave: (QuickCreateDraft) -> Void

    var body: some View {
        NavigationStack {
            Form {
                if let range = viewModel.range {
                    Section("Date") {
                        Text(rangeLabel(range))
                    }
                }

                Section("Title") {
                    TextField("Event title", text: $viewModel.title)
                }

                Section("Details") {
                    Toggle("All-day", isOn: $viewModel.isAllDay)
                    TextField("Notes", text: $viewModel.notes, axis: .vertical)
                        .lineLimit(2...4)
                }
            }
            .navigationTitle("New Event")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(
                            QuickCreateDraft(
                                title: viewModel.trimmedTitle,
                                isAllDay: viewModel.isAllDay,
                                notes: viewModel.notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : viewModel.notes.trimmingCharacters(in: .whitespacesAndNewlines)
                            )
                        )
                    }
                    .disabled(viewModel.isSaveEnabled == false)
                }
            }
        }
    }

    private func rangeLabel(_ range: DateRange) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ko_KR")
        formatter.dateStyle = .medium

        if Calendar.current.isDate(range.start, inSameDayAs: range.end) {
            return formatter.string(from: range.start)
        }

        return "\(formatter.string(from: range.start)) - \(formatter.string(from: range.end))"
    }
}

struct QuickCreateDraft: Equatable {
    let title: String
    let isAllDay: Bool
    let notes: String?
}
