import AVFoundation
import SwiftUI
#if os(iOS)
import UIKit
import CoreHaptics
#endif

enum Tone {
    /// Mono 16-bit PCM. Fade both ends to avoid clicks.
    static func wave(_ frequency: Double) -> Data {
        let rate = 22050
        let count = rate * 4 / 5
        var data = Data(capacity: 44 + count * 2)
        func write<T: FixedWidthInteger>(_ value: T) {
            var little = value.littleEndian
            withUnsafeBytes(of: &little) { data.append(contentsOf: $0) }
        }
        data.append(contentsOf: "RIFF".utf8)
        write(UInt32(36 + count * 2))
        data.append(contentsOf: "WAVEfmt ".utf8)
        write(UInt32(16))
        write(UInt16(1))
        write(UInt16(1))
        write(UInt32(rate))
        write(UInt32(rate * 2))
        write(UInt16(2))
        write(UInt16(16))
        data.append(contentsOf: "data".utf8)
        write(UInt32(count * 2))
        for i in 0..<count {
            let t = Double(i) / Double(rate)
            let gain = min(1, t * 40, (0.8 - t) * 5)
            let phase = 2 * Double.pi * frequency * t
            write(Int16(9000 * gain * (sin(phase) + 0.12 * sin(2 * phase))))
        }
        return data
    }
}

@MainActor
final class Feedback: ObservableObject {
    @Published var sound = true
    @Published var touch = true
    @Published var pace = 2.0
    @Published var audioUnavailable = false
    private var player: AVAudioPlayer?
    private var sequence: Task<Void, Never>?
    private let tones = Reading.day.map { Tone.wave($0.frequency) }

    var supportsTouch: Bool {
        #if os(iOS)
        CHHapticEngine.capabilitiesForHardware().supportsHaptics
        #else
        false
        #endif
    }
    func stop() {
        player?.stop()
        sequence?.cancel()
    }
    func play(_ i: Int) {
        stop()
        audioUnavailable = false
        if sound {
            do {
                player = try AVAudioPlayer(data: tones[i])
                audioUnavailable = player?.play() != true
            } catch { audioUnavailable = true }
        }
        #if os(iOS)
        if touch && supportsTouch {
            sequence = Task {
                let tap = UIImpactFeedbackGenerator(style: .soft)
                for _ in 0...Reading.day[i].rank {
                    guard !Task.isCancelled else { return }
                    tap.impactOccurred()
                    try? await Task.sleep(for: .milliseconds(185))
                }
            }
        }
        #endif
    }
}
