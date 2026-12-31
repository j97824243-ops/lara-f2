import SwiftUI

public struct AoiPet: View {
    private enum Mood: CaseIterable {
        case idle, walk, jump, blink, sleep, dance, drag
    }
    @State private var mood: Mood = .idle
    @State private var position = CGPoint(x: 70, y: 130)
    @GestureState private var translation = CGSize.zero
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init() {}

    private func nextMood() {
        mood = Mood.allCases.filter { $0 != .drag && $0 != mood }.randomElement() ?? .idle
    }

    private func bounded(_ p: CGPoint, in size: CGSize) -> CGPoint {
        CGPoint(x: min(max(p.x, 30), max(30, size.width - 30)),
                y: min(max(p.y, 30), max(30, size.height - 30)))
    }

    public var body: some View {
        GeometryReader { geo in
            TimelineView(.animation(minimumInterval: 1.0 / 60, paused: reduceMotion)) { timeline in
                let t = timeline.date.timeIntervalSinceReferenceDate
                let phase = sin(t * 3)
                let dx = mood == .walk && !reduceMotion ? CGFloat(phase * 16) : 0
                let dy = mood == .jump && !reduceMotion ? CGFloat(-abs(sin(t * 5)) * 20) : 0
                let tilt = mood == .dance && !reduceMotion ? sin(t * 8) * 12 : 0
                let closed = mood == .sleep || (mood == .blink && phase > 0)
                let center = bounded(CGPoint(x: position.x + translation.width + dx,
                                             y: position.y + translation.height + dy), in: geo.size)
                ZStack {
                    RoundedRectangle(cornerRadius: 24)
                        .fill(LinearGradient(colors: [.cyan, .blue], startPoint: .topLeading, endPoint: .bottomTrailing))
                    HStack(spacing: 12) {
                        Capsule().fill(Color(red: 0.08, green: 0.15, blue: 0.3)).frame(width: 6, height: closed ? 2 : 11)
                        Capsule().fill(Color(red: 0.08, green: 0.15, blue: 0.3)).frame(width: 6, height: closed ? 2 : 11)
                    }.offset(y: -5)
                    Image(systemName: mood == .sleep ? "moon.stars.fill" : "mouth.fill")
                        .font(.system(size: 10)).foregroundColor(.white).offset(y: 12)
                }
                .frame(width: 60, height: 60)
                .rotationEffect(.degrees(tilt))
                .position(center)
                .accessibilityLabel("Аой, питомец")
                .onTapGesture { nextMood() }
                .gesture(DragGesture().updating($translation) { value, state, _ in
                    state = value.translation
                }.onChanged { _ in
                    mood = .drag
                }.onEnded { value in
                    position = bounded(CGPoint(x: position.x + value.translation.width,
                                               y: position.y + value.translation.height), in: geo.size)
                    mood = .idle
                })
            }
        }
        .task {
            while !Task.isCancelled {
                do { try await Task.sleep(nanoseconds: 5_000_000_000) } catch { return }
                if mood != .drag { nextMood() }
            }
        }
    }
}
