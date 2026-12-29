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
