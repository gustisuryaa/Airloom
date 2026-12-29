import SwiftUI

@main
struct AirloomApp: App {
    var body: some Scene {
        WindowGroup {
            Journey()
            #if os(macOS)
                .frame(minWidth: 420, minHeight: 520)
            #endif
        }
        #if os(macOS)
        .defaultSize(width: 1060, height: 740)
        #endif
    }
}

enum Screen: Hashable {
    case encore(Encore), finish(Encore, Bool)
    case menu, lesson, explore, timeline, summary, echo, quiz, story(Bool), access, help, credits, cities, lab
}

// The explicit alias also works with Command Line Tools without SwiftUIMacros.
typealias LocalState<Value> = SwiftUI.State<Value>

struct Journey: View {
    @LocalState private var path: [Screen] = []
    @StateObject private var feedback = Feedback()
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        NavigationStack(path: $path) {
            Page(screen: .menu, path: $path)
                .navigationDestination(for: Screen.self) { screen in
                    Page(screen: screen, path: $path)
                }
        }
        .environmentObject(feedback)
        .tint(scheme == .dark ? Color.sea : Color.pine)
    }
}

struct Page: View {
    let screen: Screen
    @Binding var path: [Screen]
    @EnvironmentObject private var feedback: Feedback
    @Environment(\.scenePhase) private var phase
    @Environment(\.colorScheme) private var scheme
    @Environment(\.dynamicTypeSize) private var size
    @Environment(\.accessibilityReduceMotion) private var reduce
    @LocalState private var playback = Playback()
    @LocalState private var echo = Echo()
    @LocalState private var reference = false
    @LocalState private var checked = false
    @LocalState private var challenge = Challenge()
    @LocalState private var cities = Comparison()
    @LocalState private var particles = 20.0
    @LocalState private var drift = 1.0
    @LocalState private var dusk = false
    @LocalState private var tested = false
    @AccessibilityFocusState private var focusHint: Bool

    private var ink: Color { scheme == .dark ? .sea : .pine }
    private var subtle: Color { Color.primary.opacity(0.78) }
    private var surface: Color { scheme == .dark ? .night : .paper }
    private var sample: Reading { Reading.day[playback.point] }
    private var scene: String {
        switch screen {
        case .lesson, .timeline, .summary: sample.image
        case .finish(let day, _): Reading.day[day.peak].image
        case .story: Reading.peak.image
        case .lab: "Noon"
        case .quiz: "Night"
        case .explore: "Dusk"
        default: dusk ? "Dusk" : "Dawn"
        }
    }

    private var encore: Encore? {
        if case .encore(let day) = screen { return day }
        return nil
    }

    private var activeCue: Int {
        if screen == .echo && !reference { return Echo.notes[echo.levels[playback.point]] }
        return encore?.order[playback.point] ?? playback.point
    }

    private var showsSky: Bool {
        switch screen {
        case .cities, .help, .credits, .access, .echo, .encore: false
        default: true
        }
    }

    var body: some View {
        GeometryReader { g in
            if showsSky && g.size.width >= 800 && !size.isAccessibilitySize {
                HStack(spacing: 0) {
                    panorama.frame(width: g.size.width * 0.49)
                    ScrollView { content.frame(minHeight: g.size.height) }
                }
            } else {
                ScrollView {
                    VStack(spacing: 0) {
                        if showsSky {
                            panorama.frame(height: max(155, min(g.size.width * 0.88,
                                g.size.height * (screen == .menu ? 0.35 : 0.26))))
                        }
                        content
                    }
                }
            }
        }
        .background(surface.ignoresSafeArea())
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .toolbar {
            ToolbarItemGroup(placement: .primaryAction) {
                if screen == .menu {
                    Button { open(.access) } label: { Label("Sensory cues", systemImage: "slider.horizontal.3") }
                        .help("Sensory cues")
                    Button { open(.help) } label: { Label("Help and credits", systemImage: "questionmark.circle") }
                        .help("Help and credits")
                } else {
                    if encore != nil || [.lesson, .timeline, .quiz, .echo, .summary].contains(screen) {
                        Button { open(.access) } label: { Label("Sensory cues", systemImage: "slider.horizontal.3") }
                            .help("Sensory cues")
                    }
                    Button(action: home) { Label("Main menu", systemImage: "house") }.help("Main menu")
                }
            }
        }
        .onChange(of: phase) { _, state in if state != .active { stop() } }
        .onDisappear { stop() }
        .task(id: playback.playing) {
            while playback.playing && !Task.isCancelled {
                feedback.play(activeCue)
                do { try await Task.sleep(for: .seconds(feedback.pace)) }
                catch { return }
                guard !Task.isCancelled else { return }
                playback.advance()
            }
        }
    }

    private var panorama: some View {
        Skyline(asset: scene, dots: screen == .lab ? Int(particles) : 24, drift: screen == .lab ? drift : 0)
            .overlay(alignment: .bottomLeading) {
                if screen == .menu {
                    Button { dusk.toggle() } label: {
                        Label(dusk ? "Show dawn" : "Show dusk", systemImage: dusk ? "sunrise" : "sunset")
                            .font(.headline).padding(.horizontal, 18).frame(minHeight: 44)
                            .background(.regularMaterial, in: Capsule())
                    }
                    .buttonStyle(.plain).padding(20)
                }
            }
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 20) {
            switch screen {
            case .menu:
                HStack(spacing: 10) {
                    artwork("Mark").resizable().scaledToFit().frame(width: 36, height: 36)
                        .background(Color.night, in: RoundedRectangle(cornerRadius: 10)).accessibilityHidden(true)
                    Text("Airloom").font(.title2.bold())
                }
                Text("Can you hear a graph?")
                    #if os(macOS)
                    .font(.system(size: 46, weight: .bold, design: .rounded)).tracking(-1.1)
                    #else
                    .font(.largeTitle.bold()).fontDesign(.rounded)
                    #endif
                    .fixedSize(horizontal: false, vertical: true).accessibilityAddTraits(.isHeader)
                Text("Learn Jakarta’s four notes. Can you find the peak on a different day?")
                    .font(.title3).foregroundStyle(subtle).fixedSize(horizontal: false, vertical: true)
                primary("Start the lesson", "play.fill") { open(.lesson) }
                route("Explore on your own", "safari", .explore)
                Text("About 3 minutes · Simulated data · Offline").font(.callout).foregroundStyle(subtle)
            case .lesson:
                heading("Hear the difference", "Try dawn and afternoon. As the air pollution index (ISPU) rises, the note gets higher and you feel more pulses on supported phones.")
                reading(sample)
                cueButton(0, title: "Dawn")
                cueButton(Reading.peakIndex, title: "Afternoon")
                primary("Explore the timeline", "chart.xyaxis.line") { open(.timeline) }
            case .explore:
                heading("Explore", "Choose a way to explore the simulated data.")
                route("Jakarta timeline", "chart.xyaxis.line", .timeline)
                route("Compare cities", "building.2", .cities)
                route("Rebuild the day", "slider.horizontal.3", .echo)
                route("Atmosphere Lab", "wind", .lab)
                route("Find the peak", "waveform", .quiz)
            case .timeline: timeline
            case .summary:
                heading("A rise, then a fall", "The index rose from \(Reading.day[0].index) to \(Reading.peak.index), then fell to \(Reading.day[Reading.last].index) by night. Replay any reading.")
                ForEach(Reading.day.indices, id: \.self) { i in cueButton(i) }
                if !path.contains(.echo) {
                    primary("Try the challenge", "waveform") { open(.quiz) }
                }
            case .echo: echoLesson
            case .quiz, .encore: quiz
            case .finish(let day, let solved):
                heading(solved ? "You found a new peak" : "The new peak was at \(day.time)",
                        "Both days reached \(Reading.peak.index) ISPU. The highest note stayed the same, but its time changed.")
                adaptiveRow {
                    peakTrace("First day", order: Array(Reading.day.indices))
                    peakTrace("New day", order: day.order)
                }
                explanation("What the notes tell you", "Four pulses mark the highest reading. They tell you the order, but not how far apart the readings are.")
                if feedback.sound || (feedback.supportsTouch && feedback.touch) {
                    Button { play(Reading.peakIndex) } label: {
                        Label("Replay \(Reading.peak.note) · \(Reading.peak.pulses)", systemImage: cueSymbol)
                            .frame(minHeight: 44)
                    }.buttonStyle(.bordered)
                }
                primary("Finish lesson", "checkmark", home)
            case .story(let solved):
                heading(solved ? "You found the peak" : "The peak was at \(Reading.peak.time)",
                        "At \(Reading.peak.time), the index was \(Reading.peak.index - Reading.day[0].index) points above dawn. The highest note marks that change.")
                reading(Reading.peak)
                cueButton(Reading.peakIndex, title: "Replay peak")
                primary("Rebuild the day", "slider.horizontal.3") { open(.echo) }
                route("Compare cities", "building.2", .cities)
                Button("Return to main menu", action: home).frame(minHeight: 44).buttonStyle(.plain).foregroundStyle(ink)
            case .cities: comparison
            case .lab: lab
            case .access: preferences
            case .help:
                heading("Using Airloom", "Compare two notes, play the timeline, then rebuild the day. Try a different day to find a new peak. You can skip rebuilding and still try the final challenge.")
                explanation("Read the timeline", "Tap or drag along the chart, or use Previous and Next. The gaps represent elapsed time. Playback gives each reading equal time so you can compare the notes.")
                explanation("Follow the cues", "A higher value has a higher pitch and more pulses. Use the sliders icon to change the pace or turn off sound. VoiceOver can move through the chart one point at a time.")
                explanation("Check the units", "ISPU is Indonesia’s air pollution index. City comparisons use PM2.5 in micrograms per cubic meter. The two scales measure different things.")
                route("Sensory cues", "slider.horizontal.3", .access)
                route("About and credits", "info.circle", .credits)
            case .credits:
                heading("About Airloom", "Airloom lets you explore a graph through sight, sound and touch.")
                explanation("Concept and direction", "Gusti Surya Aditama")
                explanation("Design and development", "AI assisted with the prototype, illustrations, logo, interface review, lesson copy, Swift code, pattern classifier, tests and documentation. The interface uses system fonts and SF Symbols.")
                explanation("Data and privacy", "The readings are fictional. Do not use them for health or travel decisions. Airloom requires no account, location or network access and collects no analytics.")
                primary("Main menu", "house", home)
            }
            if feedback.audioUnavailable && feedback.sound {
                Text("Audio unavailable. Follow the note and pulse labels.").font(.callout)
            }
        }
        .padding(.horizontal, 24).padding(.vertical, 28)
        .frame(maxWidth: screen == .cities ? 880 : 550, alignment: .leading)
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder private var timeline: some View {
        heading("Jakarta", "Simulated air pollution index (ISPU) in local time")
        reading(sample)
        if size >= .xxxLarge {
            ForEach(Reading.day.indices, id: \.self) { i in cueButton(i) }
        } else {
            IndexChart(point: playback.point, select: play)
        }
        adaptiveRow {
            stepButton("Previous", "chevron.left", -1)
            stepButton("Next", "chevron.right", 1)
        }
        Button {
            if playback.playing { stop() }
            else { playback.toggle() }
        } label: {
            Label(playback.playing ? "Pause" : playback.finished ? "Replay day" : "Play from here",
                  systemImage: playback.playing ? "pause.fill" : "play.fill")
                .frame(maxWidth: .infinity, minHeight: 44)
        }.buttonStyle(.bordered)
        primary("Rebuild the day", "slider.horizontal.3") { open(.echo) }
        route("Review the pattern", "list.bullet", .summary)
    }

    private func peakTrace(_ title: String, order: [Int]) -> some View {
        let peak = order.firstIndex(of: Reading.peakIndex)!
        let time = Reading.day[peak].time
        return VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.headline)
            Canvas { context, bounds in
                let points = order.indices.map { i in
                    CGPoint(x: 6 + Reading.day[i].position * max(0, bounds.width - 12),
                            y: bounds.height - 6 - Double(Reading.day[order[i]].index) / 150 * (bounds.height - 12))
                }
                context.stroke(Path { $0.addLines(points) }, with: .color(ink), lineWidth: 2)
                let marker = CGRect(x: points[peak].x - 5, y: points[peak].y - 5, width: 10, height: 10)
                context.fill(Path(ellipseIn: marker), with: .color(ink))
            }.frame(height: 64)
            Text(time).font(.title2.bold().monospacedDigit()).foregroundStyle(ink)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title), peak at \(time), \(Reading.peak.note), \(Reading.peak.pulses)")
    }

    @ViewBuilder private var echoLesson: some View {
        heading("Rebuild the day", "Move each slider to match the first day. One step adds one pulse. Replay either version to compare.")
        adaptiveRow {
            replayButton("First day", original: true)
            replayButton("My day", original: false)
        }
        playbackCaption("Each slider starts at two pulses.")
        ForEach(Reading.day.indices, id: \.self) { i in
            let time = Reading.day[i].time
            let playing = playback.playing && playback.point == i
            let note = Reading.day[Echo.notes[echo.levels[i]]]
            let original = Reading.day[i]
            VStack(alignment: .leading, spacing: 4) {
                Text("\(playing ? "▶ " : "")\(time)   \(note.note) · \(note.pulses)").font(.headline.monospacedDigit())
                    .accessibilityHidden(true)
                    .foregroundStyle(playing ? ink : Color.primary)
                Slider(value: Binding(get: { Double(echo.levels[i]) }, set: { value in
                    let level = Int(value.rounded())
                    guard level != echo.levels[i] else { return }
                    checked = false
                    echo.levels[i] = level
                    play(Echo.notes[level])
                }), in: 0...3, step: 1)
                .accessibilityLabel(time)
                .accessibilityValue("\(note.note), \(note.pulses)")
                .accessibilityHint("Adjust one step per pulse. First day at \(time), \(original.note), \(original.pulses).")
                .accessibilityAction { play(Echo.notes[echo.levels[i]]) }
                .accessibilityAction(named: "Play original note") { play(i) }
            }
        }
        if checked {
            Text(echo.hint).font(.headline).foregroundStyle(ink)
                .onAppear { focusHint = true }
                .accessibilityFocused($focusHint)
        }
        if checked && echo.mismatch == nil {
            primary("Try a different day", "waveform") { open(.encore(Encore(practiceAt: echo.practiceAt))) }
        } else {
            primary("Check my notes", "checkmark") {
                stop()
                echo.check()
                checked = true
                focusHint = true
            }
            route("Skip to a different day", "waveform", .encore(Encore(practiceAt: echo.practiceAt)))
        }
        route("Review the pattern", "list.bullet", .summary)
    }

    private func playbackCaption(_ idle: String) -> some View {
        let item = Reading.day[activeCue]
        return Text(playback.playing ? "\(sample.time) · \(item.note) · \(item.pulses)" : idle)
            .font(.callout.monospacedDigit()).foregroundStyle(ink)
            .frame(minHeight: 36, alignment: .leading)
    }

    private func replayButton(_ title: String, original: Bool) -> some View {
        let running = playback.playing && reference == original
        return Button {
            if playback.playing { stop() }
            else {
                challenge = Challenge()
                reference = original
                playback.select(0)
                playback.toggle()
            }
        } label: {
            Label(running ? "Stop" : title, systemImage: running ? "stop.fill" : "play.fill")
                .frame(maxWidth: .infinity, minHeight: 44)
        }.buttonStyle(.bordered).disabled(playback.playing && !running)
    }

    @ViewBuilder private var quiz: some View {
        if encore != nil {
            heading("A different day", "The same four readings have changed places. Which time has the highest note or the most pulses?")
            replayButton("Play the new day", original: false)
            playbackCaption("Preview any time to repeat its cue.")
        } else {
            heading("Find the peak", "Which time has the highest index? Preview each reading, then choose a time.")
        }
        ForEach(Reading.day.indices, id: \.self) { i in
            let time = Reading.day[i].time
            let cue = encore?.order[i] ?? i
            let item = Reading.day[cue]
            VStack(alignment: .leading, spacing: 6) {
                adaptiveRow {
                    Button {
                        play(cue)
                        challenge.listen(cue)
                    } label: {
                        Label(time, systemImage: playback.playing && playback.point == i ? "play.fill" : cueSymbol).font(.headline.monospacedDigit())
                            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    }.buttonStyle(.plain).foregroundStyle(ink).accessibilityLabel("Preview \(time)")
                    .accessibilityValue(challenge.preview == cue ? "\(item.note), \(item.pulses)" : "")
                    Button {
                        challenge.choose(cue)
                        if challenge.solved { open(encore.map { .finish($0, true) } ?? .story(true)) }
                        else { play(cue) }
                    } label: {
                        Text("Pick \(time)").frame(maxWidth: .infinity, minHeight: 44)
                    }
                }.buttonStyle(.bordered)
                if challenge.preview == cue {
                    Text("\(item.index) ISPU, \(item.note), \(item.pulses)").font(.headline).foregroundStyle(ink)
                    if challenge.missed {
                        Text("Try a note above \(item.note) or listen for more pulses.")
                            .accessibilityFocused($focusHint)
                            .onAppear { focusHint = true }
                    }
                }
            }
        }
        route("Show the answer", "lightbulb", encore.map { .finish($0, false) } ?? .story(false))
    }

    @ViewBuilder private var comparison: some View {
        heading("Compare cities", "Simulated PM2.5 at 14:00 local time in each city. Choose a city name to change the view.")
        ViewThatFits(in: .horizontal) {
            if !size.isAccessibilitySize {
                HStack(alignment: .top, spacing: 24) {
                    cityView(cities.first, first: true).frame(minWidth: 240)
                    cityView(cities.second, first: false).frame(minWidth: 240)
                }
            }
            VStack(alignment: .leading, spacing: 24) {
                cityView(cities.first, first: true)
                cityView(cities.second, first: false)
            }
        }
        Divider()
        let higher = cities.first.value > cities.second.value ? cities.first : cities.second
        let lower = higher == cities.first ? cities.second : cities.first
        Text("\(higher.rawValue) is \(cities.difference) µg/m³ higher than \(lower.rawValue) in this example.")
            .font(.title3.weight(.medium))
        Button { cities.swapCities() } label: {
            Label("Swap cities", systemImage: "arrow.left.arrow.right").frame(minHeight: 44)
        }.buttonStyle(.bordered)
    }

    private func cityView(_ city: City, first: Bool) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Skyline(asset: city.image, dots: city.value)
                .aspectRatio(1.85, contentMode: .fit)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            Picker(first ? "First city" : "Second city", selection: Binding(
                get: { first ? cities.first : cities.second },
                set: { cities.select($0, forFirst: first) }
            )) {
                ForEach(City.allCases) { option in Text(option.rawValue).tag(option) }
            }.pickerStyle(.menu).labelsHidden().controlSize(.large).frame(minHeight: 44)
            Text("\(city.value) µg/m³").font(.title2.bold()).monospacedDigit()
                .accessibilityLabel("\(city.rawValue), \(city.value) micrograms per cubic meter")
            GeometryReader { bounds in
                Capsule().fill(ink.opacity(0.14))
                    .overlay(alignment: .leading) {
                        Capsule().fill(ink).frame(width: bounds.size.width * Double(city.value) / 65)
                    }
            }.frame(height: 6).accessibilityHidden(true)
        }
    }

    @ViewBuilder private var lab: some View {
        heading("Atmosphere Lab", "Change the number of dots over Jakarta and watch how they move. This is a visual experiment with no air quality units.")
        Text("\(Int(particles)) particles").font(.title2.bold()).monospacedDigit()
        Slider(value: $particles, in: 10...100, step: 10)
            .accessibilityLabel("Particle count").accessibilityValue("\(Int(particles))")
        if reduce {
            Text("Particles stay still while Reduce Motion is on.")
        } else {
            Text("Drift speed").font(.headline)
            let speeds = Picker("Drift speed", selection: $drift) {
                Text("Still").tag(0.0)
                Text("Slow").tag(1.0)
                Text("Fast").tag(2.5)
            }.labelsHidden()
            if size.isAccessibilitySize { speeds.pickerStyle(.menu) }
            else { speeds.pickerStyle(.segmented) }
        }
        Button("Reset experiment") {
            particles = 20
            drift = 1
        }.buttonStyle(.bordered).controlSize(.large)
    }

    @ViewBuilder private var preferences: some View {
        heading("Sensory cues", "Time, value and pulse labels are always available. Your choices last for this session.")
        Toggle("Sound", isOn: $feedback.sound).onChange(of: feedback.sound) { _, _ in stop() }
        if feedback.supportsTouch {
            Toggle("Haptic pulses", isOn: $feedback.touch).onChange(of: feedback.touch) { _, _ in stop() }
        }
        Text("Seconds per reading").font(.headline)
        let intervals = Picker("Seconds per reading", selection: $feedback.pace) {
            Text("1.5").tag(1.5)
            Text("2").tag(2.0)
            Text("3").tag(3.0)
        }.labelsHidden()
        if size.isAccessibilitySize { intervals.pickerStyle(.menu) }
        else { intervals.pickerStyle(.segmented) }
        Text("Animations follow Reduce Motion on your device.").foregroundStyle(subtle)
        if tested { reading(Reading.peak) }
        primary("Test the high note", cueSymbol) {
            tested = true
            feedback.play(Reading.peakIndex)
        }
        Button("Reset cues") {
            stop()
            feedback.sound = true
            feedback.touch = true
            feedback.pace = 2
            tested = false
        }.buttonStyle(.bordered).controlSize(.large)
    }

    private func reading(_ item: Reading) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            adaptiveRow {
                Text(item.time).foregroundStyle(subtle)
                Text("\(item.index) ISPU").fontWeight(.bold)
            }.font(.title).monospacedDigit()
            adaptiveRow {
                Text(item.note).font(.headline)
                HStack(spacing: 5) {
                    ForEach(0...item.rank, id: \.self) { _ in
                        Circle().fill(ink).frame(width: 10, height: 10)
                    }
                }
                Text(item.pulses).foregroundStyle(subtle)
            }
        }
        .accessibilityElement(children: .ignore).accessibilityLabel(item.label)
    }

    private var cueSymbol: String { feedback.sound ? "speaker.wave.2" : "eye" }

    private func cueButton(_ i: Int, title: String? = nil) -> some View {
        let item = Reading.day[i]
        return Button { play(i) } label: {
            HStack(spacing: 12) {
                Image(systemName: cueSymbol).foregroundStyle(ink)
                VStack(alignment: .leading, spacing: 4) {
                    Text(title ?? item.time).font(.headline)
                    Text(title == nil ? "\(item.index) ISPU, \(item.note)" : "\(item.time), \(item.note)")
                        .foregroundStyle(subtle)
                }
                Spacer(minLength: 0)
                if playback.point == i { Image(systemName: "checkmark").foregroundStyle(ink) }
            }.frame(minHeight: 48).padding(.vertical, 6).contentShape(Rectangle())
        }.buttonStyle(.plain).accessibilityLabel("Preview \(item.label)")
            .accessibilityAddTraits(playback.point == i ? .isSelected : [])
    }

    private func stepButton(_ title: String, _ icon: String, _ offset: Int) -> some View {
        let destination = playback.point + offset
        return Button { play(destination) } label: {
            Label(title, systemImage: icon).frame(maxWidth: .infinity, minHeight: 44)
        }.buttonStyle(.bordered).disabled(!Reading.day.indices.contains(destination))
    }

    private func adaptiveRow<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        let layout = size >= .xxxLarge
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
            : AnyLayout(HStackLayout(spacing: 12))
        return layout { content() }
    }

    private func heading(_ title: String, _ detail: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title).font(.largeTitle.bold()).fontDesign(.rounded).accessibilityAddTraits(.isHeader)
            Text(detail).foregroundStyle(subtle).fixedSize(horizontal: false, vertical: true)
        }
    }

    private func explanation(_ title: String, _ detail: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.headline).accessibilityAddTraits(.isHeader)
            Text(detail).fixedSize(horizontal: false, vertical: true)
        }
    }

    private func primary(_ label: String, _ symbol: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(label, systemImage: symbol).font(.headline)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 16).padding(.vertical, 12)
                .frame(maxWidth: .infinity, minHeight: 52)
                .foregroundStyle(scheme == .dark ? Color.night : .white)
                .background(ink, in: Capsule())
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    private func route(_ label: String, _ symbol: String, _ destination: Screen) -> some View {
        Button { open(destination) } label: {
            HStack(spacing: 14) {
                Image(systemName: symbol).frame(width: 24).foregroundStyle(ink)
                Text(label).font(.headline)
                Spacer(minLength: 4)
                Image(systemName: "chevron.right").font(.callout.bold()).foregroundStyle(subtle)
            }.frame(minHeight: 48).contentShape(Rectangle())
        }.buttonStyle(.plain)
    }

    private func open(_ next: Screen) {
        stop()
        path.append(next)
    }

    private func home() {
        stop()
        path.removeAll()
    }

    private func play(_ i: Int) {
        playback.select(i)
        feedback.play(playback.point)
    }

    private func stop() {
        playback.pause()
        feedback.stop()
    }
}
