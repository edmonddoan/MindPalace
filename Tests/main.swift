import Foundation

precondition("  One \r\n\n Two  \n".lines == ["One", "Two"])
precondition("  \n  ".lines.isEmpty)
var palace = Palace.example
palace.score = 2
let data = try JSONEncoder().encode([palace])
let saved = try JSONDecoder().decode([Palace].self, from: data)
precondition(saved.count == 1 && saved[0].id == palace.id)
precondition(saved[0].stops == palace.stops && saved[0].score == 2)
print("Note parsing and palace storage passed")

let file = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
defer { try? FileManager.default.removeItem(at: file) }
precondition(saved[0].stops[0].picture == nil)
palace.stops[0].picture = Data([1,2,3])
try Archive.write([palace], to: file)
var loaded = try Archive.load(from: file)
precondition(loaded[0].stops == palace.stops)
loaded[0].stops[0].scene += "!"
precondition(loaded[0].stops[0].picture == nil)
loaded[0].stops[0].picture = Data([4])
loaded[0].stops[0].place = "Desk"
precondition(loaded[0].stops[0].picture == nil)
print("Picture storage and invalidation passed")
