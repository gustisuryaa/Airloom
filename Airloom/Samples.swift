import Foundation

/// Fictional readings. Pitch is relative to this day.
struct Reading: Identifiable {
    let hour: Int
    let index: Int
    let image: String
    var id: Int { hour }
    var time: String { String(format: "%02d:00", hour) }
    static let day = [
        Reading(hour: 6, index: 42, image: "Dawn"),
        Reading(hour: 14, index: 128, image: "Noon"),
        Reading(hour: 18, index: 76, image: "Dusk"),
        Reading(hour: 22, index: 53, image: "Night")
    ]
    static let peakIndex = day.indices.max { day[$0].index < day[$1].index }!
    static let peak = day[peakIndex]
    static let last = day.count - 1
    var rank: Int { Self.day.filter { $0.index < index }.count }
    var note: String { ["C4", "D4", "E4", "G4"][rank] }
    var frequency: Double { [261.63, 293.66, 329.63, 392.00][rank] }
    var pulses: String { rank == 0 ? "1 pulse" : "\(rank + 1) pulses" }
    var label: String { "\(time), index \(index), note \(note), \(pulses)" }

    var position: Double {
        let start = Self.day[0].hour
        return Double(hour - start) / Double(Self.day[Self.last].hour - start)
    }

    static func nearest(_ fraction: Double) -> Int {
        day.indices.min { abs(day[$0].position - fraction) < abs(day[$1].position - fraction) }!
    }
}

struct Playback {
    private(set) var point = 0
    private(set) var playing = false
    private(set) var finished = false

    mutating func select(_ index: Int) {
        point = min(Reading.last, max(0, index))
        finished = false
        playing = false
    }

    mutating func toggle() {
        if finished { select(0) }
        playing.toggle()
    }

    mutating func pause() { playing = false }

    /// Hold the final reading on screen until the user chooses what to do next.
    mutating func advance() {
        guard playing else { return }
        if point == Reading.last {
            playing = false
            finished = true
        } else {
            point += 1
        }
    }
}

struct Challenge {
    private(set) var preview: Int?
    private(set) var missed = false
    private(set) var solved = false

    mutating func listen(_ index: Int) {
        preview = index
        solved = false
        missed = false
    }

    mutating func choose(_ index: Int) {
        listen(index)
        solved = index == Reading.peakIndex
        missed = !solved
    }
}

enum City: String, CaseIterable, Identifiable {
    case jakarta = "Jakarta", tokyo = "Tokyo", newYork = "New York"
    case london = "London", delhi = "New Delhi", sydney = "Sydney"
    var id: String { rawValue }
    var image: String {
        self == .delhi ? "Delhi" : rawValue.replacingOccurrences(of:" ",with:"")
    }
    /// Fictional PM2.5, never compared with the index.
    var value: Int {
        switch self {
        case .jakarta: 46
        case .tokyo: 10
        case .newYork: 18
        case .london: 14
        case .delhi: 61
        case .sydney: 8
        }
    }
}

struct Comparison {
    var first = City.jakarta
    var second = City.tokyo
    var difference: Int { abs(first.value - second.value) }

    mutating func swapCities() {
        (first, second) = (second, first)
    }

    mutating func select(_ city: City, forFirst: Bool) {
        if forFirst {
            if city == second { swapCities() }
            else { first = city }
        } else {
            if city == first { swapCities() }
            else { second = city }
        }
    }
}

struct Echo {
    static let notes = Reading.day.indices.sorted { Reading.day[$0].rank < Reading.day[$1].rank }
    static let target = Reading.day.map(\.rank)
    var levels = Array(repeating: 1, count: Reading.day.count)

    var mismatch: Int? { levels.indices.first { levels[$0] != Self.target[$0] } }
    private(set) var practiceAt: Int?

    mutating func check() {
        if practiceAt == nil { practiceAt = mismatch }
    }

    // Compare changes between notes so shifting every note by one step preserves shape.
    static func changes(_ values: [Int]) -> [Int] {
        zip(values.dropFirst(), values).map { $0 - $1 }
    }

    static let examples = [
        ("Jakarta’s pattern", target), ("a steady rise", [0,1,2,3]),
        ("a steady fall", [3,2,1,0]), ("a dip", [3,0,1,2]),
        ("a flat line", [0,0,0,0]), ("a late peak", [0,1,3,2])
    ].map { ($0.0, changes($0.1)) }

    var shape: String? {
        let features = Self.changes(levels)
        let distances = Self.examples.map { example in
            zip(features, example.1).reduce(0) { $0 + abs($1.0 - $1.1) }
        }
        let best = distances.min()
        let matches = distances.indices.filter { distances[$0] == best }
        return matches.count == 1 ? Self.examples[matches[0]].0 : nil
    }

    var hint: String {
        guard let i = mismatch else {
            return "You rebuilt Jakarta’s day. The notes rise, then fall twice."
        }
        let prefix = shape.map { "Closest to \($0). " } ?? ""
        let direction = levels[i] < Self.target[i] ? "Raise" : "Lower"
        let steps = abs(levels[i] - Self.target[i])
        return "\(prefix)\(direction) the note at \(Reading.day[i].time) by \(steps) \(steps == 1 ? "step" : "steps")."
    }
}

/// A second simulated day reuses the same scale so the two peaks are comparable.
struct Encore: Hashable {
    let order: [Int]

    init(practiceAt index: Int?) {
        var order = Array(Reading.day.indices)
        let peak = index.flatMap { order.indices.contains($0) && $0 != Reading.peakIndex ? $0 : nil } ?? 2
        order.swapAt(Reading.peakIndex, peak)
        self.order = order
    }

    var peak: Int { order.firstIndex(of: Reading.peakIndex)! }
    var time: String { Reading.day[peak].time }
}
