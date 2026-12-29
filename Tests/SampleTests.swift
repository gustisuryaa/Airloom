import Foundation
import AVFoundation

@main
struct SampleTests {
    static func main() throws {
        let samples = Reading.day
        precondition(samples.map(\.note) == ["C4","G4","E4","D4"])
        precondition(samples.map(\.rank) == [0,3,2,1])
        precondition(Reading.peak.time == "14:00")
        precondition([-1.0,0,0.33,0.66,1,2].map(Reading.nearest) == [0,0,1,2,3,3])
        precondition(City.allCases.count == 6)
        for sample in samples {
            let bytes = Tone.wave(sample.frequency)
            precondition(bytes.count == 35324)
            let audio = try AVAudioPlayer(data: bytes)
            precondition(abs(audio.duration - 0.8) < 0.001)
            var crossings = 0
            var prior: Int16 = 0
            for i in stride(from:44,to:bytes.count,by:2) {
                let v = Int16(bitPattern: UInt16(bytes[i]) | UInt16(bytes[i+1]) << 8)
                if prior <= 0 && v > 0 { crossings += 1 }
                prior = v
            }
            precondition(abs(Double(crossings) / audio.duration - sample.frequency) < 2)
            print("PASS",sample.label)
        }
    }
}
