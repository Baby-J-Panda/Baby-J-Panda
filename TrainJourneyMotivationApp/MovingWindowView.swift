import SwiftUI

struct MovingWindowView: View {
    let londonMode: Bool

    var body: some View {
        GeometryReader { geo in
            TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
                let t = timeline.date.timeIntervalSinceReferenceDate
                ZStack {
                    sky
                    if londonMode {
                        londonForeground(width: geo.size.width, height: geo.size.height, time: t)
                    } else {
                        fieldForeground(width: geo.size.width, height: geo.size.height, time: t)
                    }

                    RoundedRectangle(cornerRadius: 22)
                        .stroke(.white.opacity(0.8), lineWidth: 8)
                        .padding(6)
                }
                .clipShape(RoundedRectangle(cornerRadius: 22))
            }
        }
        .aspectRatio(4/3, contentMode: .fit)
    }

    private var sky: some View {
        LinearGradient(
            colors: londonMode
            ? [Color(red: 0.45, green: 0.58, blue: 0.75), Color(red: 0.78, green: 0.80, blue: 0.86)]
            : [Color(red: 0.50, green: 0.78, blue: 0.96), Color(red: 0.82, green: 0.93, blue: 1.0)],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    @ViewBuilder
    private func fieldForeground(width: CGFloat, height: CGFloat, time: TimeInterval) -> some View {
        let baseY = height * 0.58
        let speed = 220.0
        let cycle = 160.0

        Rectangle()
            .fill(Color(red: 0.47, green: 0.73, blue: 0.32))
            .frame(height: height * 0.45)
            .offset(y: height * 0.32)

        ForEach(0..<8, id: \.self) { i in
            let x = CGFloat((Double(i) * cycle) - (time * speed).truncatingRemainder(dividingBy: cycle) - cycle)
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(red: 0.36, green: 0.62, blue: 0.22).opacity(0.8))
                .frame(width: 60, height: 24)
                .position(x: x, y: baseY + CGFloat(i % 3) * 18)
        }
    }

    @ViewBuilder
    private func londonForeground(width: CGFloat, height: CGFloat, time: TimeInterval) -> some View {
        let speed = 160.0
        let cycle = 220.0

        Rectangle()
            .fill(Color(red: 0.34, green: 0.40, blue: 0.33))
            .frame(height: height * 0.40)
            .offset(y: height * 0.34)

        ForEach(0..<6, id: \.self) { i in
            let x = CGFloat((Double(i) * cycle) - (time * speed).truncatingRemainder(dividingBy: cycle) - cycle)
            VStack(spacing: 0) {
                Rectangle().fill(Color(red: 0.16, green: 0.18, blue: 0.22)).frame(width: 40, height: 70)
                Rectangle().fill(Color(red: 0.21, green: 0.22, blue: 0.26)).frame(width: 50, height: 40)
            }
            .position(x: x, y: height * 0.58)
        }

        Text("London Bridge approach")
            .font(.caption2.bold())
            .foregroundStyle(.white.opacity(0.9))
            .padding(6)
            .background(.black.opacity(0.35), in: Capsule())
            .position(x: width * 0.5, y: height * 0.15)
    }
}
