import SwiftUI

@available(iOS 17.0, macOS 13.0, *)
struct EventDetailSheet: View {
    @State private var draft: CalendarEvent

    let onSave: (CalendarEvent) -> Void
    let onDelete: () -> Void

    init(event: CalendarEvent, onSave: @escaping (CalendarEvent) -> Void, onDelete: @escaping () -> Void) {
        _draft = State(initialValue: event)
        self.onSave = onSave
        self.onDelete = onDelete
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Title") {
                    TextField("Event title", text: $draft.title)
                }

                Section("Schedule") {
                    DatePicker("Start", selection: $draft.startDate, displayedComponents: .date)
                    DatePicker("End", selection: $draft.endDate, displayedComponents: .date)
                    Toggle("All-day", isOn: $draft.isAllDay)
                }

                Section {
                    Button(role: .destructive) {
                        onDelete()
                    } label: {
                        Text("Delete Event")
                    }
                }
            }
            .navigationTitle("Event")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(draft)
                    }
                }
            }
        }
    }
}
