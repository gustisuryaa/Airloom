import Foundation
import AVFoundation

@main
struct SampleTests {
    static func main() throws {
        let samples = Reading.day
        precondition(samples.map(\.note) == ["C4","G4","E4","D4"])
        precondition(samples.map(\.rank) == [0,3,2,1])
        precondition(Reading.peak.time == "14:00")
        precondition(samples.map(\.position) == [0, 0.5, 0.75, 1])
        precondition([-1.0, 0, 0.24, 0.26, 0.62, 0.63, 0.87, 0.88, 1, 2]
            .map(Reading.nearest) == [0, 0, 0, 1, 1, 2, 2, 3, 3, 3])
        for i in samples.indices {
            precondition(Reading.nearest(samples[i].position) == i)
        }
        print("PASS elapsed time and chart selection")
        checkPlayback()
        checkChallenge()
        checkCities()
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

    static func checkPlayback() {
        var player = Playback()
        player.select(-1)
        precondition(player.point == 0)
        player.toggle()
        player.advance()
        player.pause()
        player.advance()
        precondition(player.point == 1 && !player.playing && !player.finished)
        player.toggle()
        player.advance()
        precondition(player.point == 2 && player.playing)
        player.select(99)
        precondition(!player.playing && player.point == Reading.last)
        player.toggle()
        player.advance()
        precondition(player.finished && !player.playing && player.point == Reading.last)
        player.toggle()
        precondition(player.point == 0 && player.playing && !player.finished)
        for i in Reading.day.indices {
            precondition(player.point == i)
            player.advance()
        }
        precondition(player.finished && !player.playing)
        print("PASS playback, pause, bounds, completion and replay")
    }

    static func checkChallenge() {
        var challenge = Challenge()
        for i in Reading.day.indices where i != Reading.peakIndex {
            challenge.choose(i)
            precondition(challenge.missed && !challenge.solved && challenge.preview == i)
            challenge.listen(Reading.peakIndex)
            precondition(!challenge.missed && !challenge.solved)
        }
        challenge.choose(Reading.peakIndex)
        precondition(challenge.solved && !challenge.missed)
        print("PASS previews, incorrect answers and retry")
    }

    static func checkCities() {
        precondition(City.allCases.count == 6)
        var pair = Comparison()
        for a in City.allCases {
            for b in City.allCases where a != b {
                pair.select(a, forFirst: true)
                pair.select(b, forFirst: false)
                precondition(pair.first == a && pair.second == b)
                precondition(pair.difference == abs(a.value - b.value))
                pair.select(b, forFirst: true)
                precondition(pair.first == b && pair.second == a)
                pair.select(b, forFirst: false)
                precondition(pair.first == a && pair.second == b)
                pair.swapCities()
                precondition(pair.first == b && pair.second == a)
            }
        }
        print("PASS all 30 ordered city pairs and swaps")
    }
}
