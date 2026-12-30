import SwiftUI

struct Builder: View {
    @Environment(\.dismiss) var dismiss
    let item: Palace
    let save: (Palace) -> Void
    @State private var name: String
    @State private var notes: String
    @State private var stops: [Stop]
    @State private var index: Int
    @FocusState private var typing: Bool

    init(item: Palace, save: @escaping (Palace) -> Void) {
        self.item = item
        self.save = save
        _name = State(initialValue: item.name)
        _notes = State(initialValue: item.stops.map(\.fact).joined(separator: "\n"))
        _stops = State(initialValue: item.stops)
        _index = State(initialValue: item.stops.isEmpty ? -1 : 0)
    }

    var body: some View {
        NavigationStack {
            Form {
                if index < 0 {
                    Section("Name your palace") {
                        TextField("e.g. Biology in my apartment", text: $name)
                    }
                    Section {
                        TextField("Mercury\nVenus\nEarth", text: $notes, axis: .vertical).lineLimit(5...10)
                    } header: { Text("What do you want to remember?") }
                    footer: { Text("Type or paste one idea per line in recall order. Each line becomes a stop. Locations and scenes stay in position when you edit the list.") }
                    Section {
                        Action("Plan route (\(notes.lines.count) stops)") {
                            typing = false
                            stops = notes.lines.enumerated().map { i, fact in
                                var stop = stops.indices.contains(i) ? stops[i] : Stop(place: "", fact: fact, scene: "")
                                if stop.fact != fact { stop.scene = ""; stop.fact = fact }
                                return stop
                            }
                            index = 0
                        }.disabled(name.clean.isEmpty || notes.lines.isEmpty)
                    }
                } else {
                    let stop = stops[index]
                    Section {
                        ProgressView(value: Double(index+1), total: Double(stops.count))
                        Text(stop.fact).font(.system(.title, design: .serif, weight: .bold))
                    }
                    Section {
                        TextField("e.g. Front door", text: $stops[index].place)
                    } header: { Text("Choose a landmark") }
                    footer: { Text(index == 0 ? "Start at the entrance of a familiar place." : "Walk onward from \(stops[index-1].place). Pick a distinct landmark you pass next.") }
                    Section {
                        TextField("Imagine the idea moving, making noise or changing size…", text: $stops[index].scene, axis: .vertical).lineLimit(3...8)
                    } header: { Text("Make a vivid scene") }
                    footer: { Text("Connect the idea to the landmark. For Mercury, imagine silver droplets pouring out of the keyhole. Close your eyes and picture your scene.") }
                    Coach(stop: $stops[index]).id(stop.id)
                    Section {
                        Action(index+1 == stops.count ? "Save palace" : "Next stop") {
                            typing = false
                            if index+1 < stops.count { index += 1 }
                            else {
                                var result = item
                                result.name = name.clean
                                result.stops = stops
                                if item.stops != stops { result.score = nil }
                                save(result)
                                dismiss()
                            }
                        }.disabled(stop.place.clean.isEmpty || stop.scene.clean.isEmpty)
                        Button(index == 0 ? "Edit ideas" : "Previous stop") { typing = false; index -= 1 }
                    }
                }
            }.focused($typing).scrollDismissesKeyboard(.interactively)
            .navigationTitle(index < 0 ? "Your ideas" : "Stop \(index+1) of \(stops.count)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItemGroup(placement: .keyboard) { Spacer(); Button("Done") { typing = false } }
            }
        }.interactiveDismissDisabled()
    }
}
