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
    case menu, lesson, explore, timeline, summary, quiz, story(Bool), access, help, credits, cities, lab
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
        case .story: Reading.peak.image
        case .lab: "Noon"
        case .quiz: "Night"
        case .explore: "Dusk"
        default: dusk ? "Dusk" : "Dawn"
        }
    }

    private var showsSky: Bool {
        switch screen {
        case .cities, .help, .credits, .access: false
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
                    if [.lesson, .timeline, .quiz, .summary].contains(screen) {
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
                feedback.play(playback.point)
                do { try await Task.sleep(for: .seconds(feedback.pace)) }
                catch { return }
                guard !Task.isCancelled else { return }
                playback.advance()
            }
        }
    }

    private var panorama: some View {
        Skyline(asset: scene, dots: screen == .lab ? Int(particles) : 24, drift: screen == .lab ? drift : 1)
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
                Text("Listen to four readings from Jakarta. Can you tell when air pollution peaks?")
                    .font(.title3).foregroundStyle(subtle).fixedSize(horizontal: false, vertical: true)
                primary("Start the lesson", "play.fill") { open(.lesson) }
                route("Explore on your own", "safari", .explore)
                Text("All readings are simulated. No internet required.").font(.callout).foregroundStyle(subtle)
            case .lesson:
                heading("Hear the difference", "A higher air pollution index (ISPU) means a higher note and more pulses. Try both readings.")
                reading(sample)
                cueButton(0, title: "Dawn")
                cueButton(Reading.peakIndex, title: "Afternoon")
                primary("Explore the timeline", "chart.xyaxis.line") { open(.timeline) }
            case .explore:
                heading("Explore", "Choose a way to explore the simulated data.")
                route("Jakarta timeline", "chart.xyaxis.line", .timeline)
                route("Compare cities", "building.2", .cities)
                route("Atmosphere Lab", "wind", .lab)
                route("Find the peak", "waveform", .quiz)
            case .timeline: timeline
            case .summary:
                heading("A rise, then a fall", "The index rose from \(Reading.day[0].index) to \(Reading.peak.index), then fell to \(Reading.day[Reading.last].index) by night. Replay any reading.")
                ForEach(Reading.day.indices, id: \.self) { i in cueButton(i) }
                primary("Try the challenge", "waveform") { open(.quiz) }
            case .quiz: quiz
            case .story(let solved):
                heading(solved ? "You found the peak" : "The peak was at \(Reading.peak.time)",
                        "At \(Reading.peak.time), the index was \(Reading.peak.index - Reading.day[0].index) points above dawn. The highest note marks that change.")
                reading(Reading.peak)
                cueButton(Reading.peakIndex, title: "Replay peak")
                primary("Compare cities", "building.2") { open(.cities) }
                Button("Return to main menu", action: home).frame(minHeight: 44).buttonStyle(.plain).foregroundStyle(ink)
            case .cities: comparison
            case .lab: lab
            case .access: preferences
            case .help:
                heading("Using Airloom", "Start the lesson to learn the cues. Explore on your own takes you straight to the timeline, cities, lab or challenge.")
                explanation("Read the timeline", "Tap or drag along the chart, or use Previous and Next. The gaps represent elapsed time. Playback gives each reading equal time so you can compare the notes.")
                explanation("Follow the cues", "A higher value has a higher pitch and more pulses. Use the sliders icon to change the pace or turn off sound. VoiceOver can move through the chart one point at a time.")
                explanation("Check the units", "ISPU is Indonesia’s air pollution index. City comparisons use PM2.5 in micrograms per cubic meter. The two scales measure different things.")
                route("Sensory cues", "slider.horizontal.3", .access)
                route("About and credits", "info.circle", .credits)
            case .credits:
                heading("About Airloom", "Airloom lets you explore a graph through sight, sound and touch.")
                explanation("Concept and direction", "Gusti Surya Aditama")
                explanation("Design and development", "AI assisted with the prototype, illustrations, logo, Swift code and tests. The interface uses system fonts and SF Symbols.")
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
        if size.isAccessibilitySize {
            ForEach(Reading.day.indices, id: \.self) { i in cueButton(i) }
        } else {
            IndexChart(point: playback.point, select: play)
        }
        adaptiveRow {
            stepButton("Previous", "chevron.left", -1)
            stepButton("Next", "chevron.right", 1)
        }
        primary(playback.playing ? "Pause" : playback.finished ? "Replay day" : "Play from here",
                playback.playing ? "pause.fill" : "play.fill") {
            if playback.playing { stop() }
            else { playback.toggle() }
        }
        route("Review the pattern", "list.bullet", .summary)
    }

    @ViewBuilder private var quiz: some View {
        heading("Find the peak", "Which time has the highest index? Preview each reading, then choose a time.")
        ForEach(Reading.day.indices, id: \.self) { i in
            let item = Reading.day[i]
            VStack(alignment: .leading, spacing: 6) {
                adaptiveRow {
                    Button {
                        play(i)
                        challenge.listen(i)
                    } label: {
                        Label(item.time, systemImage: cueSymbol).font(.headline.monospacedDigit())
                            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    }.buttonStyle(.plain).foregroundStyle(ink).accessibilityLabel("Preview \(item.time)")
                    Button {
                        challenge.choose(i)
                        if challenge.solved { open(.story(true)) }
                        else { play(i) }
                    } label: {
                        Text("Pick \(item.time)").frame(minHeight: 44)
                    }
                }.buttonStyle(.bordered)
                if challenge.preview == i {
                    Text("\(item.index) ISPU, \(item.note), \(item.pulses)").font(.headline).foregroundStyle(ink)
                    if challenge.missed {
                        Text("Try a higher value. Listen for a higher note or count more pulses.")
                            .accessibilityFocused($focusHint)
                            .onAppear { focusHint = true }
                    }
                }
            }
        }
        route("Show the answer", "lightbulb", .story(false))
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
