import AppKit
import CoreGraphics
import Foundation

enum NotchStatus: Equatable {
    case closed
    case opened
    case popping
}

enum NotchOpenReason: Equatable {
    case click
    case hover
    case notification
    case boot
}

enum TrackedEventIngress {
    case bridge
    case rollout
}

// MARK: - Island appearance

enum IslandAppearanceMode: String, CaseIterable, Identifiable {
    case `default`
    case custom

    var id: String { rawValue }
}

enum IslandClosedDisplayStyle: String, CaseIterable, Identifiable {
    case minimal
    case detailed

    var id: String { rawValue }
}

enum IslandPixelShapeStyle: String, CaseIterable, Identifiable {
    /// Blinking low-res face (default in personalization).
    case face
    case bars
    case steps
    case blocks
    case custom

    var id: String { rawValue }
}

// MARK: - Closed island (compact / 静息) chrome

/// Voice capture / STT pipeline should update this so the closed island center
/// capsule can expand and show ripples while listening.
enum ClosedIslandVoiceInputPhase: Equatable, Sendable {
    case idle
    case listening
    case awaitingResponse
}

/// One finalized line in the expanded virtual-keyboard voice transcript history.
/// STT / dictation layers append by updating `AppModel.voiceInputLiveTranscript` while
/// `closedIslandVoiceInputPhase == .listening`, then move text into history on `.awaitingResponse`.
struct VoiceInputHistoryEntry: Identifiable, Equatable, Sendable {
    let id: UUID
    let createdAt: Date
    var text: String
}

enum ClosedIslandRightSlotDisplay: String, CaseIterable, Identifiable, Sendable {
    case sessionCount
    case proxy
    case hidden

    var id: String { rawValue }
}
