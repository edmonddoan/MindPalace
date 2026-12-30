import SwiftUI

struct Recall: View {
    @Environment(\.dismiss) var dismiss
    let item: Palace
    let record: (Int) -> Void
    @State private var round: [Stop]
    @State private var missed = [Stop]()
    @State private var index = 0
    @State private var revealed = false

    init(item: Palace, record: @escaping (Int) -> Void) {
        self.item = item
        self.record = record
        _round = State(initialValue: item.stops)
    }

    func rate(_ correct: Bool) {
        if !correct { missed.append(round[index]) }
        revealed = false
        index += 1
        if index == round.count && round.count == item.stops.count {
            record(round.count - missed.count)
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    ProgressView(value: Double(index), total: Double(round.count))
                    if index < round.count {
                        let stop = round[index]
                        Text("STOP \(index+1) OF \(round.count)").font(.caption.bold()).tracking(2)
                        Image(systemName: "mappin.and.ellipse").font(.largeTitle).foregroundStyle(pine)
                        Text(stop.place).font(.system(.largeTitle, design: .serif, weight: .bold))
                        if revealed {
                            VStack(spacing: 12) {
                                Text(stop.fact).font(.title2.bold())
                                ScenePicture(stop: stop)
                                Text(stop.scene)
                            }.padding(24).frame(maxWidth: .infinity).background(mintPaper, in: RoundedRectangle(cornerRadius: 24))
                            Action("Remembered") { rate(true) }
                            Button("Practice again") { rate(false) }
                        } else {
                            Text("Picture yourself here. What happened at this spot? Say the idea aloud before checking.")
                            Action("Reveal answer") { revealed = true }
                        }
                    } else {
                        Image(systemName: "checkmark.circle.fill").font(.largeTitle).foregroundStyle(pine)
                        Text("You recalled \(round.count - missed.count) of \(round.count)").font(.title.bold())
                        if !missed.isEmpty {
                            Action("Retry missed stops") {
                                round = missed
                                missed = []
                                index = 0
                            }
                        }
                        Action("Finish") { dismiss() }
                    }
                }.multilineTextAlignment(.center).padding(24)
            }.navigationTitle(item.name).navigationBarTitleDisplayMode(.inline)
            .toolbar { Button("Close") { dismiss() } }
        }
    }
}
