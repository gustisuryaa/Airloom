import SwiftUI

extension Color {
    static let night = Color(red: 10/255, green: 32/255, blue: 44/255)
    static let sea = Color(red: 145/255, green: 242/255, blue: 216/255)
    static let pine = Color(red: 0, green: 107/255, blue: 93/255)
    static let paper = Color(red: 246/255, green: 250/255, blue: 248/255)
}

// Command Line Tools builds use loose SVGs. Xcode uses the asset catalog.
func artwork(_ name: String) -> Image {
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
    var drift: Double = 1
    @Environment(\.accessibilityReduceMotion) private var reduce
    @Environment(\.scenePhase) private var phase
    @LocalState private var start = Date()
    @LocalState private var elapsed = 0.0

    private var speed: Double { reduce || phase != .active ? 0 : drift }

    var body: some View {
        GeometryReader { g in
            ZStack {
                artwork(asset).resizable().scaledToFill()
                    .frame(width: g.size.width, height: g.size.height)
                    .id(asset).transition(.opacity)
                TimelineView(.animation(minimumInterval: 1.0 / 24, paused: speed == 0)) { clock in
                    Canvas { context, size in
                        let t = elapsed + max(0, clock.date.timeIntervalSince(start)) * speed
                        for i in 0..<dots {
                            let seed = Double(i)
                            let fraction = (seed * 0.618 + t * (0.012 + Double(i % 5) * 0.003)).truncatingRemainder(dividingBy: 1)
                            let x = fraction * size.width
                            let y = (0.47 + 0.12 * cos(seed * 47) + 0.1 * sin(fraction * 6 + t * 0.24 + seed)) * size.height
                            let r = 1.2 + Double(i % 4)
                            let rect = CGRect(x: x, y: y, width: r, height: r)
                            context.fill(Path(ellipseIn: rect), with: .color(.sea.opacity(0.85)))
                        }
                    }
                }
            }
            .clipped()
            .animation(reduce ? nil : .easeInOut(duration: 0.45), value: asset)
        }
        .onChange(of: speed) { previous, _ in
            let now = Date()
            elapsed += max(0, now.timeIntervalSince(start)) * previous
            start = now
        }
        .accessibilityHidden(true)
    }
}

struct IndexChart: View {
    let point: Int
    var order = Array(Reading.day.indices)
    let select: (Int) -> Void
    @Environment(\.colorScheme) private var scheme
    private var ink: Color { scheme == .dark ? .sea : .pine }

    var body: some View {
        GeometryReader { g in
            let width = max(1, g.size.width - 56)
            let positions = order.indices.map { i in
                CGPoint(x: 28 + width * Reading.day[i].position, y: 132 - Double(Reading.day[order[i]].index) * 0.8)
            }
            ZStack(alignment: .topLeading) {
                ForEach([0, 75, 150], id: \.self) { mark in
                    let y = 132 - Double(mark) * 0.8
                    Path { path in
                        path.move(to: CGPoint(x: 28, y: y))
                        path.addLine(to: CGPoint(x: width + 28, y: y))
                    }.stroke(.secondary.opacity(0.3), style: StrokeStyle(lineWidth: 1, dash: [3, 4]))
                    Text("\(mark)").font(.system(size: 11)).foregroundStyle(.secondary)
                        .position(x: 11, y: y)
                }
                Path { path in
                    path.addLines(positions)
                    path.addLine(to: CGPoint(x: width + 28, y: 132))
                    path.addLine(to: CGPoint(x: 28, y: 132))
                    path.closeSubpath()
                }.fill(LinearGradient(colors: [ink.opacity(0.22), .clear], startPoint: .top, endPoint: .bottom))
                Path { $0.addLines(positions) }
                    .stroke(ink, style: StrokeStyle(lineWidth: 3, lineJoin: .round))
                Rectangle().fill(ink.opacity(0.6)).frame(width: 1, height: 132 - positions[point].y)
                    .position(x: positions[point].x, y: (positions[point].y + 132) / 2)
                ForEach(positions.indices, id: \.self) { i in
                    Circle().fill(ink).frame(width: 10, height: 10)
                        .overlay { if i == point { Circle().stroke(ink, lineWidth: 2).frame(width: 21, height: 21) } }
                        .position(positions[i])
                    Text(Reading.day[i].time)
                        .font(.system(size: 13, weight: i == point ? .bold : .regular).monospacedDigit())
                        .foregroundStyle(i == point ? ink : .primary)
                        .position(x: positions[i].x, y: 155)
                }
            }
            .frame(width: g.size.width, height: 178)
            .contentShape(Rectangle())
            .onTapGesture { location in select(Reading.nearest((location.x - 28) / width)) }
            .simultaneousGesture(DragGesture(minimumDistance: 8).onChanged { event in
                guard abs(event.translation.width) > abs(event.translation.height) else { return }
                let i = Reading.nearest((event.location.x - 28) / width)
                if i != point { select(i) }
            })
        }
        .frame(height: 178)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Jakarta air pollution index by local time")
        .accessibilityValue(Reading.day[point].label)
        .accessibilityHint("Adjust to move one reading at a time.")
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: select(min(Reading.last, point + 1))
            case .decrement: select(max(0, point - 1))
            @unknown default: break
            }
        }
    }
}
