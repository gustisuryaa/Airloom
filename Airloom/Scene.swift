import SwiftUI

extension Color {
    static let night = Color(red: 0.039, green: 0.098, blue: 0.141)
    static let sea = Color(red: 0.56, green: 0.957, blue: 0.84)
    static let panel = Color(red: 0.095, green: 0.201, blue: 0.26)
    static let apricot = Color(red: 1, green: 0.75, blue: 0.52)
}

// A local preview built without actool uses loose SVG resources.
private func artwork(_ name: String) -> Image {
    #if os(macOS)
    if let url = Bundle.main.url(forResource: name, withExtension: "svg"),
       let art = NSImage(contentsOf: url) {
        return Image(nsImage: art)
    }
    #endif
    return Image(name)
}

struct Skyline: View {
    let asset: String
    let dots: Int
    let label: String
    var change: (() -> Void)?
    @Environment(\.accessibilityReduceMotion) private var reduce
    @Environment(\.scenePhase) private var phase

    var body: some View {
        GeometryReader { g in
            ZStack {
                artwork(asset).resizable().scaledToFill()
                    .frame(width: g.size.width, height: g.size.height)
                    .id(asset).transition(.opacity)
                    .accessibilityHidden(true)
                TimelineView(.animation(minimumInterval: 1.0 / 30, paused: reduce || phase != .active)) { clock in
                    Canvas { context, size in
                        let t = reduce ? 0 : clock.date.timeIntervalSinceReferenceDate
                        for i in 0..<dots {
                            let seed = Double(i)
                            let fraction = (seed * 0.618 + t * (0.012 + Double(i % 5) * 0.003)).truncatingRemainder(dividingBy: 1)
                            let x = fraction * size.width
                            let y = (0.47 + 0.12 * cos(seed * 47) + 0.1 * sin(fraction * 6 + t * 0.24 + seed)) * size.height
                            let r = 1.2 + Double(i % 4)
                            context.fill(Path(ellipseIn: CGRect(x:x,y:y,width:r,height:r)), with:.color(.sea.opacity(0.82)))
                        }
                    }
                }.accessibilityHidden(true)
                LinearGradient(colors:[.black.opacity(0.3), .clear, .clear, .night], startPoint:.top, endPoint:.bottom)
                VStack(alignment:.leading) {
                    Label {
                        Text("Airloom").font(.headline)
                    } icon: {
                        artwork("Mark").resizable().frame(width:30,height:30).accessibilityHidden(true)
                    }.padding(.horizontal,13).padding(.vertical,8).background(Color.night, in: Capsule())
                    Spacer()
                    if let change {
                        Button(action: change) {
                            Label(label, systemImage:"sun.horizon").padding(.horizontal,15).frame(minHeight:46)
                                .background(Color.night, in: Capsule())
                        }.buttonStyle(.plain)
                    } else {
                        Text(label).font(.headline).shadow(radius:3)
                    }
                }.frame(maxWidth:.infinity, alignment:.leading).padding(22)
            }.clipped().animation(reduce ? nil : .easeInOut(duration:0.65), value:asset)
        }
    }
}

struct IndexChart: View {
    let point: Int
    let select: (Int) -> Void
    var body: some View {
        VStack(spacing:4) {
            GeometryReader { g in
                let w = max(1, g.size.width - 56)
                let coords = Reading.day.enumerated().map { i,s in
                    CGPoint(x:28 + w * Double(i) / 3, y:120 - 0.8 * Double(s.index))
                }
                ZStack {
                    Path { path in path.addLines(coords) }
                        .stroke(Color.sea, style: StrokeStyle(lineWidth:3,lineJoin:.round))
                    ForEach(coords.indices, id:\.self) { i in
                        Circle().fill(i == point ? Color.apricot : Color.white)
                            .frame(width:i == point ? 19 : 10).position(coords[i])
                    }
                }
                .frame(width:g.size.width,height:125)
                .contentShape(Rectangle())
                .gesture(DragGesture(minimumDistance:0).onChanged { event in
                    let i = Reading.nearest((event.location.x - 28) / w)
                    if i != point { select(i) }
                })
            }.frame(height:125)
            HStack(spacing:0) {
                ForEach(Reading.day.indices,id:\.self) { i in
                    if i > 0 { Spacer(minLength:0) }
                    Button(Reading.day[i].time) { select(i) }
                        .font(.footnote.monospacedDigit())
                        .foregroundStyle(i == point ? Color.sea : Color.white)
                        .frame(width:56,height:44).minimumScaleFactor(0.65)
                }
            }.buttonStyle(.plain)
        }
        .accessibilityElement(children:.ignore)
        .accessibilityLabel("Jakarta air quality chart")
        .accessibilityValue(Reading.day[point].label)
        .accessibilityHint("Adjust to move one reading at a time.")
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: select(min(3,point+1))
            case .decrement: select(max(0,point-1))
            @unknown default: break
            }
        }
    }
}
