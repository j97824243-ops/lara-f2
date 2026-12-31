import SwiftUI
import Darwin

public struct PulseHUD: View {
    private struct Sample {
        let rx: UInt32
        let tx: UInt32
    }
    @State private var previous: [String: Sample] = [:]
    @State private var previousTime: TimeInterval?
    @State private var download: Double?
    @State private var upload: Double?

    public init() {}

    private func counters() -> [String: Sample]? {
        var head: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&head) == 0, let first = head else { return nil }
        defer { freeifaddrs(first) }
        var result: [String: Sample] = [:]
        var cursor: UnsafeMutablePointer<ifaddrs>? = first
        while let current = cursor {
            let item = current.pointee
            cursor = item.ifa_next
            guard let addr = item.ifa_addr, Int32(addr.pointee.sa_family) == AF_LINK,
                  let namePointer = item.ifa_name, let data = item.ifa_data else { continue }
            let name = String(cString: namePointer)
            // Только физические Wi-Fi и сотовые интерфейсы; исключаем VPN/loopback.
            guard name == "en0" || name.hasPrefix("pdp_ip") else { continue }
            let stats = data.assumingMemoryBound(to: if_data.self).pointee
            result[name] = Sample(rx: UInt32(truncatingIfNeeded: stats.ifi_ibytes),
                                  tx: UInt32(truncatingIfNeeded: stats.ifi_obytes))
        }
        return result
    }

    private func update() {
        let now = ProcessInfo.processInfo.systemUptime
        guard let current = counters() else {
            previous = [:]; previousTime = nil; download = nil; upload = nil
            return
        }
        defer { previous = current; previousTime = now }
        guard let before = previousTime, now > before, now - before < 5 else {
            download = nil; upload = nil; return
        }
        var rx: Double = 0, tx: Double = 0
        var comparable = false
        for (name, value) in current {
            guard let old = previous[name] else { continue }
            guard let down = RateMath.bitsPerSecond(previous: old.rx, current: value.rx, interval: now - before),
                  let up = RateMath.bitsPerSecond(previous: old.tx, current: value.tx, interval: now - before) else { continue }
            comparable = true
            rx += down
            tx += up
        }
        guard comparable else { download = nil; upload = nil; return }
        let down = rx
        let up = tx
        // Отбрасываем неправдоподобный скачок при сбросе счётчика.
        download = down <= 20_000_000_000 ? down : nil
        upload = up <= 20_000_000_000 ? up : nil
    }

    private func format(_ bps: Double?) -> String {
        guard let bps else { return "—" }
        return bps >= 1_000_000
            ? String(format: "%.1f Mbps", bps / 1_000_000)
            : String(format: "%.1f Kbps", bps / 1_000)
    }

    public var body: some View {
        HStack(spacing: 10) {
            Text("↓ " + format(download)).foregroundColor(.green)
            Text("↑ " + format(upload)).foregroundColor(.cyan)
        }
        .font(.system(size: 11, weight: .semibold, design: .monospaced))
        .padding(8)
        .background(Color.black.opacity(0.8), in: Capsule())
        .accessibilityLabel("Скорость сети")
        .task {
            previous = [:]; previousTime = nil
            update()
            while !Task.isCancelled {
                do { try await Task.sleep(nanoseconds: 1_000_000_000) } catch { return }
                update()
            }
        }
    }
}
