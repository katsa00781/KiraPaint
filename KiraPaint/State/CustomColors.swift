//
//  CustomColors.swift
//  KiraPaint
//
//  The palette's third row: up to ten colors made with Edit colors.
//

nonisolated struct CustomColors: Equatable, Sendable {
    static let slotCount = 10

    /// One entry per slot from left to right; `nil` is an empty slot.
    private(set) var slots: [PixelColor?] = Array(repeating: nil, count: slotCount)

    /// Puts `color` into the first empty slot. When all slots are used, the
    /// oldest color is dropped and the others move left. A color that is
    /// already there is not added twice.
    mutating func add(_ color: PixelColor) {
        guard !slots.contains(color) else { return }
        if let empty = slots.firstIndex(where: { $0 == nil }) {
            slots[empty] = color
        } else {
            slots.removeFirst()
            slots.append(color)
        }
    }
}
