//
//  ZephyrGameConstellation.swift
//  QuestPuzzle
//
//  Mahjong Puzzle Quest - Game Configuration & Constants
//

import SpriteKit
import UIKit

// MARK: - Nebula Configuration Nexus
/// Central configuration hub for all game constants and settings
struct NebulaConfigNexus {

    // MARK: - Prismatic Color Palette
    struct PrismaticPalette {
        // Primary gradient colors
        static let velvetDusk = UIColor(red: 0.15, green: 0.08, blue: 0.28, alpha: 1.0)
        static let cosmicIndigo = UIColor(red: 0.22, green: 0.12, blue: 0.45, alpha: 1.0)
        static let auroraViolet = UIColor(red: 0.35, green: 0.18, blue: 0.55, alpha: 1.0)
        static let celestialPurple = UIColor(red: 0.45, green: 0.25, blue: 0.65, alpha: 1.0)

        // Accent colors
        static let emberGold = UIColor(red: 1.0, green: 0.78, blue: 0.20, alpha: 1.0)
        static let radiantAmber = UIColor(red: 1.0, green: 0.65, blue: 0.15, alpha: 1.0)
        static let neonCyan = UIColor(red: 0.0, green: 0.92, blue: 0.95, alpha: 1.0)
        static let electricTeal = UIColor(red: 0.18, green: 0.85, blue: 0.82, alpha: 1.0)

        // UI colors
        static let pearlWhite = UIColor(red: 0.98, green: 0.97, blue: 1.0, alpha: 1.0)
        static let mistGray = UIColor(red: 0.85, green: 0.83, blue: 0.90, alpha: 1.0)
        static let shadowOnyx = UIColor(red: 0.10, green: 0.08, blue: 0.15, alpha: 1.0)

        // Status colors
        static let verdantSuccess = UIColor(red: 0.20, green: 0.85, blue: 0.45, alpha: 1.0)
        static let crimsonAlert = UIColor(red: 0.95, green: 0.25, blue: 0.35, alpha: 1.0)

        // Tile background
        static let jadeSerenity = UIColor(red: 0.12, green: 0.50, blue: 0.45, alpha: 1.0)
        static let ivoryMist = UIColor(red: 0.95, green: 0.92, blue: 0.88, alpha: 1.0)
    }

    // MARK: - Dimensional Metrics
    struct DimensionalMetrics {
        // Screen adaptation
        static var canvasWidth: CGFloat = 375
        static var canvasHeight: CGFloat = 667
        static var scaleFactor: CGFloat = 1.0

        // Calculate adaptive scaling based on screen size
        static func recalibrate(forSize size: CGSize) {
            canvasWidth = size.width
            canvasHeight = size.height
            // Base scale on width for consistent sizing
            scaleFactor = min(size.width / 375.0, size.height / 667.0)
        }

        // Tile dimensions
        static var tileBaseDimension: CGFloat { 80 * scaleFactor }
        static var puzzleFragmentSize: CGFloat { 40 * scaleFactor }
        static var advancedFragmentSize: CGFloat { 30 * scaleFactor }

        // Spacing
        static var elementSpacing: CGFloat { 16 * scaleFactor }
        static var sectionPadding: CGFloat { 24 * scaleFactor }

        // Button dimensions
        static var buttonWidth: CGFloat { 220 * scaleFactor }
        static var buttonHeight: CGFloat { 56 * scaleFactor }
        static var smallButtonSize: CGFloat { 44 * scaleFactor }

        // Font sizes
        static var titleFontSize: CGFloat { 42 * scaleFactor }
        static var headingFontSize: CGFloat { 28 * scaleFactor }
        static var bodyFontSize: CGFloat { 18 * scaleFactor }
        static var captionFontSize: CGFloat { 14 * scaleFactor }
    }

    // MARK: - Ludic Parameters (Game Settings)
    struct LudicParameters {
        // Beginner mode
        static let beginnerPuzzleCount = 4
        static let beginnerGridSize = 2
        static let beginnerChoiceCount = 10

        // Advanced mode
        static let advancedPuzzleCount = 6
        static let advancedGridSize = 3
        static let advancedChoiceCount = 10

        // Scoring
        static let perfectScoreBonus = 100
        static let minimumScore = 10
        static let scoreDecrementPerMistake = 15

        // Calculate score based on mistakes
        static func calculateScore(mistakes: Int, isAdvanced: Bool) -> Int {
            let baseScore = isAdvanced ? 150 : 100
            let deduction = mistakes * scoreDecrementPerMistake
            return max(baseScore - deduction, minimumScore)
        }
    }

    // MARK: - Temporal Durations
    struct TemporalDurations {
        static let sceneTransition: TimeInterval = 0.5
        static let tileFlip: TimeInterval = 0.3
        static let shuffleAnimation: TimeInterval = 0.4
        static let feedbackPulse: TimeInterval = 0.2
        static let celebrationDuration: TimeInterval = 1.5
    }

    // MARK: - Typographic Styles
    struct TypographicStyles {
        static let primaryFontFamily = "Avenir-Heavy"
        static let secondaryFontFamily = "Avenir-Medium"
        static let accentFontFamily = "Avenir-Black"
        static let lightFontFamily = "Avenir-Light"
    }

    // MARK: - Persistence Keys
    struct PersistenceKeys {
        static let leaderboardData = "VortexLeaderboardData"
        static let playerName = "ZephyrPlayerIdentity"
        static let soundEnabled = "AuralToggleState"
        static let hapticEnabled = "TactileToggleState"
        static let highestLevel = "ApexLevelAchieved"
    }
}

// MARK: - Mahjong Tile Taxonomy
enum MahjongTileTaxonomy: String, CaseIterable {
    case viqos = "viqos"      // 筒 (Dots)
    case teyavv = "teyavv"    // 万 (Characters)
    case koainu = "koainu"    // 条 (Bamboo)
    case vmoaie = "vmoaie"    // Special tiles

    var valueRange: ClosedRange<Int> {
        switch self {
        case .vmoaie:
            return 1...7
        default:
            return 1...9
        }
    }

    var displayName: String {
        switch self {
        case .viqos: return "Dots"
        case .teyavv: return "Characters"
        case .koainu: return "Bamboo"
        case .vmoaie: return "Special"
        }
    }
}

// MARK: - Difficulty Echelon
enum DifficultyEchelon: String {
    case neophyte = "Beginner"
    case virtuoso = "Advanced"

    var puzzleCount: Int {
        switch self {
        case .neophyte: return NebulaConfigNexus.LudicParameters.beginnerPuzzleCount
        case .virtuoso: return NebulaConfigNexus.LudicParameters.advancedPuzzleCount
        }
    }

    var gridDimension: Int {
        switch self {
        case .neophyte: return NebulaConfigNexus.LudicParameters.beginnerGridSize
        case .virtuoso: return NebulaConfigNexus.LudicParameters.advancedGridSize
        }
    }

    var choiceCount: Int {
        switch self {
        case .neophyte: return NebulaConfigNexus.LudicParameters.beginnerChoiceCount
        case .virtuoso: return NebulaConfigNexus.LudicParameters.advancedChoiceCount
        }
    }
}

// MARK: - Zephyr Extensions
extension SKColor {
    convenience init(hexadecimal: String) {
        var hexSanitized = hexadecimal.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")

        var rgb: UInt64 = 0
        Scanner(string: hexSanitized).scanHexInt64(&rgb)

        let red = CGFloat((rgb & 0xFF0000) >> 16) / 255.0
        let green = CGFloat((rgb & 0x00FF00) >> 8) / 255.0
        let blue = CGFloat(rgb & 0x0000FF) / 255.0

        self.init(red: red, green: green, blue: blue, alpha: 1.0)
    }
}

extension CGPoint {
    func translatedBy(dx: CGFloat, dy: CGFloat) -> CGPoint {
        return CGPoint(x: x + dx, y: y + dy)
    }
}
