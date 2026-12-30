import SwiftUI

let pine = Color(red: 0.05, green: 0.30, blue: 0.27)
let mintPaper = Color(red: 0.86, green: 0.93, blue: 0.88)

@main struct MindPalaceApp: App {
    var body: some Scene {
        WindowGroup { Library().tint(pine).preferredColorScheme(.light) }
    }
}

struct Action: View {
    let title: String
    let run: () -> Void
    init(_ title: String, _ run: @escaping () -> Void) {
        self.title = title
        self.run = run
    }
    var body: some View {
        Button(action: run) {
            Text(title).font(.headline).frame(maxWidth: .infinity).padding(.vertical, 7)
        }.buttonStyle(.borderedProminent).buttonBorderShape(.capsule)
    }
}

struct Library: View {
    @State private var palaces = try? Archive.load()
    @State private var editing: Palace?
    @State private var practicing: Palace?
    @State private var deleting: Palace?
    @State private var error = false
    func save(_ items: [Palace]) {
        do {
            try Archive.write(items)
            palaces = items
            UserDefaults.standard.removeObject(forKey: "palaces-v1")
        }
        catch { self.error = true }
    }
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Image(systemName: "building.columns.fill").font(.largeTitle)
                            Spacer()
                            Image(systemName: "point.topleft.down.to.point.bottomright.curvepath.fill").font(.title)
                        }.foregroundStyle(Color.yellow.opacity(0.85))
                        Text("Walk through a memory").font(.system(.title, design: .serif, weight: .bold))
                        Text("Choose a place you know. Picture one idea at each stop, then retrace your steps from memory.")
                        Action("Create a palace") { editing = Palace(name: "", stops: []) }
                            .tint(mintPaper).foregroundStyle(pine)
                    }.padding(22).foregroundStyle(.white).background(pine, in: RoundedRectangle(cornerRadius: 26))
                    if let items = palaces {
                        Text("Your palaces").font(.title2.bold())
                        if items.isEmpty { Text("Your first route will appear here.") }
                        ForEach(items) { item in
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Text(item.name).font(.title3.bold())
                                    Spacer()
                                    Menu {
                                        Button("Edit route") { editing = item }
                                        Button("Delete", role: .destructive) { deleting = item }
                                    } label: { Image(systemName: "ellipsis.circle").font(.title2) }
                                    .accessibilityLabel("Manage " + item.name)
                                }
                                Text("\(item.stops.count) stops  ·  " + (item.score.map { "Last recall \($0)/\(item.stops.count)" } ?? "New route"))
                                    .font(.subheadline).foregroundStyle(.secondary)
                                ForEach(Array(item.stops.prefix(3).enumerated()), id: \.element.id) { index, stop in
                                    HStack {
                                        Text("\(index+1)").font(.caption.bold()).frame(width: 26, height: 26).background(mintPaper, in: Circle())
                                        Text(stop.place)
                                    }
                                }
                                if item.stops.count > 3 { Text("+ \(item.stops.count-3) more").font(.caption) }
                                HStack {
                                    Button("Learn route") { editing = item }.buttonStyle(.bordered)
                                    Spacer()
                                    Button("Practice recall") { practicing = item }.buttonStyle(.borderedProminent)
                                }
                            }.padding(18).background(.white, in: RoundedRectangle(cornerRadius: 22))
                        }
                    } else { Text("Couldn’t read your saved routes. Your data is preserved.") }
                }.padding().disabled(palaces == nil)
            }.background(Color(white: 0.965)).navigationTitle("Mind Palace")
        }
        .sheet(item: $editing) { item in
            Builder(item: item) { updated in
                guard var items = palaces else { return }
                if let i = items.firstIndex(where: { $0.id == updated.id }) { items[i] = updated }
                else { items.insert(updated, at: 0) }
                save(items)
            }
        }
        .fullScreenCover(item: $practicing) { item in
            Recall(item: item) { score in
                guard var items = palaces, let i = items.firstIndex(where: { $0.id == item.id }) else { return }
                items[i].score = score
                save(items)
            }
        }
        .alert("Delete this palace?", isPresented: Binding(get: { deleting != nil }, set: { if !$0 { deleting = nil } })) {
            Button("Delete", role: .destructive) { save((palaces ?? []).filter { $0.id != deleting?.id }) }
            Button("Cancel", role: .cancel) {}
        }
        .alert("Couldn’t save changes", isPresented: $error) {}
    }
}
