import Foundation

/// Чистая арифметика счётчиков, независимая от интерфейса и ОС.
public enum RateMath {
    public static func bitsPerSecond(previous: UInt32, current: UInt32,
                                     interval: TimeInterval) -> Double? {
        guard interval.isFinite, interval > 0, interval < 5 else { return nil }
        let rate = Double(current &- previous) * 8 / interval
        return rate <= 20_000_000_000 ? rate : nil
    }
}
