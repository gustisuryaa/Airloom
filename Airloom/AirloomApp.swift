import SwiftUI

@main
struct AirloomApp: App {
    var body: some Scene {
        WindowGroup {
            Journey().preferredColorScheme(.dark)
            #if os(macOS)
                .frame(minWidth: 750, minHeight: 620)
            #endif
        }
        #if os(macOS)
        .defaultSize(width: 1100, height: 780)
        #endif
    }
}

private enum Screen: Hashable {
    case menu, lesson, explore, timeline, summary, quiz, story, access, help, credits, cities, lab
}

private struct ActionStyle: ButtonStyle {
    let primary: Bool
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.font(.headline).multilineTextAlignment(.center)
            .padding(.horizontal,12).padding(.vertical,12)
            .frame(maxWidth:.infinity,minHeight:52)
            .foregroundStyle(primary ? Color.night : Color.white)
            .background(primary ? Color.sea : Color.panel, in:RoundedRectangle(cornerRadius:17))
            .opacity(configuration.isPressed ? 0.72 : 1)
    }
}

// Explicit property-wrapper spelling also works with Command Line Tools without SwiftUIMacros.
private typealias LocalState<Value> = SwiftUI.State<Value>

private struct Journey: View {
    @LocalState private var path: [Screen] = []
    @LocalState private var dusk = false
    @LocalState private var point = 0
    @LocalState private var playing = false
    @LocalState private var sound = true
    @LocalState private var touch = true
    @LocalState private var pace = 2.0
    @LocalState private var answer: Int?
    @LocalState private var hint = false
    @LocalState private var first = City.jakarta
    @LocalState private var second = City.tokyo
    @LocalState private var particles = 20.0
    @StateObject private var feedback = Feedback()
    @Environment(\.scenePhase) private var phase
    @Environment(\.dynamicTypeSize) private var size
    @AccessibilityFocusState private var focused: Bool

    private var screen: Screen { path.last ?? .menu }
    private var sample: Reading { Reading.day[point] }
    private var sceneName: String {
        switch screen {
        case .timeline, .lesson: sample.image
        case .cities: first.image
        case .lab: "Noon"
        case .story, .summary: "Night"
        default: dusk ? "Dusk" : "Dawn"
        }
    }

    private var sky: some View {
        let name = screen == .cities ? first.rawValue : "Jakarta"
        let label = screen == .menu ? (dusk ? "Dusk   /   Show dawn" : "Dawn   /   Show dusk") : name + "   ·   Sample data"
        let count = screen == .lab ? Int(particles) : screen == .cities ? first.value : (screen == .timeline ? sample.index : 30)
        return Skyline(asset:sceneName, dots:count, label:label, change:screen == .menu ? { dusk.toggle() } : nil)
    }

    var body: some View {
        GeometryReader { g in
            if g.size.width >= 740 && !size.isAccessibilitySize {
                HStack(spacing:0) {
                    sky.frame(width:g.size.width * 0.49)
                    ScrollView { content.frame(minHeight:g.size.height) }.id(screen)
                }
            } else {
                ScrollView {
                    VStack(spacing:0) {
                        sky.frame(height:max(180,min(g.size.width * 0.98, g.size.height * (screen == .menu ? 0.46 : 0.27))))
                        content
                    }
                }.id(screen)
            }
        }
        .background(Color.night.ignoresSafeArea())
        .foregroundStyle(.white).tint(Color.sea)
        .onChange(of: phase) { _, state in if state != .active { stop() } }
        .onChange(of: screen) { _, _ in focused = true }
        .onDisappear { stop() }
        .task(id: playing) {
            guard playing else { return }
            for i in point..<Reading.day.count {
                guard playing && !Task.isCancelled else { return }
                play(i)
                do { try await Task.sleep(for:.seconds(pace)) } catch { return }
            }
            if playing && !Task.isCancelled { open(.summary) }
        }
    }

    private var content: some View {
        VStack(alignment:.leading,spacing:15) {
            if screen != .menu {
                HStack {
                    Button { stop(); if !path.isEmpty { path.removeLast() } } label: {
                        Label("Back",systemImage:"chevron.left").frame(minHeight:44)
                    }
                    Spacer()
                    Button("Main menu",action:home).frame(minHeight:44)
                }.buttonStyle(.plain).foregroundStyle(Color.sea)
            }
            pages
            if feedback.audioUnavailable { caption("Audio unavailable. Follow the note labels instead.") }
        }
        .padding(24).frame(maxWidth:540).frame(maxWidth:.infinity)
    }

    @ViewBuilder private var pages: some View {
        switch screen {
        case .menu:
            heading("Can you hear a graph?", "Trace a day in Jakarta through sound, touch and four air quality readings.")
            action("Start Experience",true) { point = 0; open(.lesson) }
            route("Free Exploration",.explore)
            if size.isAccessibilitySize {
                route("Accessibility",.access)
                route("Help & Info",.help)
            } else {
                HStack { route("Accessibility",.access); route("Help & Info",.help) }
            }
            Button("About & Credits") { open(.credits) }.frame(maxWidth:.infinity,minHeight:44).buttonStyle(.plain).foregroundStyle(Color.sea)
            caption("Offline   ·   Simulated data")
        case .lesson:
            heading("Listen for the peak", "The higher the reading, the higher the note. Each dot stands for one pulse. Try both samples.")
            reading
            action("Dawn   ·   Low C4") { play(0) }
            action("Afternoon   ·   High G4") { play(1) }
            action("Explore the timeline",true) { point = 0; open(.timeline) }
            route("Adjust cues",.access)
        case .explore:
            heading("Explore the air", "Choose a task. All values are examples.")
            action("Trace the graph",true) { point = 0; open(.timeline) }
            route("City Explorer",.cities)
            route("Atmosphere Lab",.lab)
            action("Practice by ear") { answer = nil; open(.quiz) }
        case .timeline: timeline
        case .summary:
            heading("A rise, then a fall", "The index climbed from 42 to 128 before falling to 76 and then 53. Select any row to replay the note.")
            ForEach(Reading.day.indices,id:\.self) { i in
                let item = Reading.day[i]
                action("\(item.time)      \(item.note)      Index \(item.index)") { play(i) }
            }
            action("Try the challenge",true) { answer = nil; open(.quiz) }
        case .quiz: quiz
        case .story:
            heading("Your air story", "At 14:00 the index reached 128. The G4 note marked the peak, 86 points above dawn.")
            action("Return to Main Menu",true,home)
            route("Compare cities",.cities)
        case .access: preferences
        case .help:
            heading("How to use Airloom", "Start Experience introduces the low and high notes. Free Exploration opens the graph, cities and lab.")
            Text("Read the graph").font(.headline)
            caption("Drag across the line or use Previous and Next. Each sample is one step, even when the time gaps differ. Play from here continues to the end.")
            Text("Read the units").font(.headline)
            caption("ISPU is Indonesia’s air pollution index. City Explorer uses PM2.5 concentrations. Compare only readings with matching units.")
            route("Accessibility",.access)
            route("About & Credits",.credits)
        case .credits:
            heading("About Airloom", "Sonara turns a day of air quality readings into four notes. The goal is to make patterns easier to explore in more than one way.")
            Text("Concept & direction").foregroundStyle(Color.sea)
            Text("Gusti Surya Aditama")
            caption("Prototype design, illustrations, logo and Swift implementation created with AI assistance. Typography uses system fonts.")
            Text("Data & privacy").foregroundStyle(Color.sea)
            caption("All values are fictional. Do not use them to make health or travel decisions. No account, location, analytics or network connection is used.")
            action("Return to Main Menu",true,home)
        case .cities:
            heading("City Explorer", "Simulated PM2.5 in µg/m³ at 14:00 local time. Choose two different cities.")
            cityPicker("First city", $first, excluding:second)
            cityPicker("Second city", $second, excluding:first)
            Text("Difference: \(abs(first.value-second.value)) µg/m³").foregroundStyle(Color.sea)
            action("Swap skylines") { let temp = first; first = second; second = temp }
        case .lab:
            heading("Atmosphere Lab", "Change the number of mint dots. Watch how the same skyline looks at a different density.")
            Text("\(Int(particles)) particles").font(.title2.bold())
            Slider(value:$particles,in:10...100,step:10).accessibilityLabel("Particle count")
            caption("Illustrative model only. Wind and background are fixed. With Reduce Motion, the dots stay still.")
            action("Reset to 20") { particles = 20 }
        }
    }

    @ViewBuilder private var timeline: some View {
        heading("Jakarta", "Simulated ISPU   /   Local time")
        reading
        IndexChart(point:point) { i in stop(); play(i) }
        HStack {
            action("Previous") { stop(); play(max(point-1,0)) }.disabled(point==0).opacity(point==0 ? 0.45 : 1)
            action("Next") { stop(); play(min(point+1,3)) }.disabled(point==3).opacity(point==3 ? 0.45 : 1)
        }
        action(playing ? "Pause" : "Play from here",true) { if playing { stop() } else { playing = true } }
        route("Review pattern",.summary)
        route("Adjust cues",.access)
    }

    @ViewBuilder private var preferences: some View {
        heading("Sensory cues", "You can complete every task with the time and value labels. Use VoiceOver to adjust the chart one point at a time.")
        Toggle("Sound",isOn:$sound).onChange(of:sound) { _,_ in stop() }
        if feedback.supportsTouch { Toggle("Pulses",isOn:$touch).onChange(of:touch) { _,_ in stop() } }
        Text("Seconds per note")
        Picker("Seconds per note",selection:$pace) {
            Text("1.5").tag(1.5); Text("2").tag(2.0); Text("3").tag(3.0)
        }.pickerStyle(.segmented).labelsHidden()
        caption("Motion follows your system’s Reduce Motion setting.")
        action("Test the high note",true) { feedback.play(1,sound:sound,touch:touch) }
        action("Reset cues") { stop(); sound = true; touch = true; pace = 2 }
        caption("Preferences last only for this session.")
    }

    @ViewBuilder private var quiz: some View {
        heading("Find the peak", "Which sample has the highest note? Play the samples, then choose the time.")
        ForEach(Reading.day.indices,id:\.self) { i in
            let item = Reading.day[i]
            HStack {
                action(sound ? "Listen" : "Show cue") { play(i); answer = i; hint = false }
                    .accessibilityLabel("Preview \(item.time)")
                action("Pick \(item.time)") {
                    if item.id == Reading.peak.id { open(.story) }
                    else { answer = i; play(i); hint = true }
                }
            }
        }
        if let i = answer {
            let item = Reading.day[i]
            Text("\(item.time)  ·  \(item.note)   /   \(item.index) ISPU").foregroundStyle(Color.sea)
        }
        if hint { Text("Try again. Listen for the highest pitch or look for the largest index.") }
        route("Show answer",.story)
    }

    private func cityPicker(_ title:String,_ city:Binding<City>,excluding other:City) -> some View {
        VStack(alignment:.leading) {
            Picker(title,selection:city) {
                ForEach(City.allCases.filter { $0 != other }) { c in Text(c.rawValue).tag(c) }
            }.pickerStyle(.menu)
            ProgressView(value:Double(city.wrappedValue.value),total:65)
                .accessibilityValue("\(city.wrappedValue.value) micrograms per cubic meter")
            Text("\(city.wrappedValue.value) µg/m³").font(.title2.bold())
        }.padding().background(Color.panel,in:RoundedRectangle(cornerRadius:18))
    }

    private var reading: some View {
        VStack(alignment:.leading,spacing:10) {
            Text("\(sample.time)   ·   \(sample.index) ISPU").font(.title.bold()).monospacedDigit()
            HStack {
                Text(sample.note)
                ForEach(0...sample.rank,id:\.self) { _ in Circle().fill(Color.sea).frame(width:12,height:12) }
            }
        }.accessibilityElement(children:.ignore).accessibilityLabel(sample.label)
    }
    private func heading(_ title:String,_ detail:String) -> some View {
        VStack(alignment:.leading,spacing:12) {
            Text(title).font(.largeTitle.bold()).accessibilityAddTraits(.isHeader).accessibilityFocused($focused)
            caption(detail)
        }
    }
    private func caption(_ text:String) -> some View {
        Text(text).foregroundStyle(Color.white.opacity(0.82)).fixedSize(horizontal:false,vertical:true)
    }
    private func action(_ label:String,_ primary:Bool = false,_ perform:@escaping () -> Void) -> some View {
        Button(action:perform) { Text(label) }.buttonStyle(ActionStyle(primary:primary))
    }
    private func route(_ label:String,_ destination:Screen) -> some View {
        action(label) { open(destination) }
    }
    private func open(_ next:Screen) {
        stop()
        hint = false
        path.append(next)
    }
    private func home() {
        stop()
        point = 0
        answer = nil
        hint = false
        dusk = false
        path.removeAll()
    }
    private func play(_ i:Int) {
        point = i
        feedback.play(i,sound:sound,touch:touch)
    }
    private func stop() {
        playing = false
        feedback.stop()
    }
}
