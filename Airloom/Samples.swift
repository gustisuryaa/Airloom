import Foundation

/// Fictional readings. Pitch rank is relative to this day, not a health threshold.
struct Reading: Identifiable {
    let time: String
    let index: Int
    let image: String
    var id: String { time }
    static let day = [
        Reading(time: "06:00", index: 42, image: "Dawn"),
        Reading(time: "14:00", index: 128, image: "Noon"),
        Reading(time: "18:00", index: 76, image: "Dusk"),
        Reading(time: "22:00", index: 53, image: "Night")
    ]
    var rank: Int { min(3, Self.day.filter { $0.index < index }.count) }
    var note: String { ["C4", "D4", "E4", "G4"][rank] }
    var frequency: Double { [261.63, 293.66, 329.63, 392.00][rank] }
    var label: String { "\(time), index \(index), note \(note), \(rank+1) \(rank == 0 ? "pulse" : "pulses")" }
    static var peak: Reading { day.max { $0.index < $1.index }! }
    static func nearest(_ fraction: Double) -> Int {
        Int((min(1, max(0, fraction)) * Double(day.count-1)).rounded())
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
