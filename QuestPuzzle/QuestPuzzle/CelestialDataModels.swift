//
//  CelestialDataModels.swift
//  QuestPuzzle
//
//  Mahjong Puzzle Quest - Data Models
//

import Foundation
import SpriteKit

// MARK: - Mahjong Tessera Model
/// Represents a single mahjong tile with its properties
struct MahjongTessera: Equatable, Hashable {
    let taxonomyType: MahjongTileTaxonomy
    let numeralValue: Int

    var assetIdentifier: String {
        return "\(taxonomyType.rawValue)\(numeralValue)"
    }

    var displayLabel: String {
        return "\(taxonomyType.displayName) \(numeralValue)"
    }

    static func == (lhs: MahjongTessera, rhs: MahjongTessera) -> Bool {
        return lhs.taxonomyType == rhs.taxonomyType && lhs.numeralValue == rhs.numeralValue
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(taxonomyType.rawValue)
        hasher.combine(numeralValue)
    }
}

// MARK: - Puzzle Fragment Coordinate
/// Represents a position within a puzzle grid
struct FragmentCoordinate: Equatable, Hashable {
    let rowIndex: Int
    let columnIndex: Int

    var linearIndex: Int {
        return rowIndex * 3 + columnIndex  // Max grid size is 3x3
    }

    static func coordinatesForGrid(dimension: Int) -> [FragmentCoordinate] {
        var coordinates: [FragmentCoordinate] = []
        for row in 0..<dimension {
            for col in 0..<dimension {
                coordinates.append(FragmentCoordinate(rowIndex: row, columnIndex: col))
            }
        }
        return coordinates
    }
}

// MARK: - Puzzle Mosaic Model
/// Represents a complete puzzle with its fragments
class PuzzleMosaicModel {
    let sourceTessera: MahjongTessera
    let gridDimension: Int
    private(set) var fragmentArrangement: [FragmentCoordinate]
    private(set) var revealedPositions: Set<FragmentCoordinate> = []

    init(tessera: MahjongTessera, dimension: Int) {
        self.sourceTessera = tessera
        self.gridDimension = dimension
        self.fragmentArrangement = FragmentCoordinate.coordinatesForGrid(dimension: dimension).shuffled()
    }

    /// Reveals the correct fragment at specific positions based on mistake count
    func revealFragmentsForMistake(count: Int) {
        // Reveal fragments row by row, left to right
        let totalFragments = gridDimension * gridDimension
        let fragmentsToReveal = min(count, totalFragments)

        for i in 0..<fragmentsToReveal {
            let row = i / gridDimension
            let col = i % gridDimension
            revealedPositions.insert(FragmentCoordinate(rowIndex: row, columnIndex: col))
        }

        // Regenerate arrangement with revealed positions fixed
        regenerateArrangement()
    }

    private func regenerateArrangement() {
        let allCoordinates = FragmentCoordinate.coordinatesForGrid(dimension: gridDimension)
        var newArrangement: [FragmentCoordinate] = Array(repeating: FragmentCoordinate(rowIndex: 0, columnIndex: 0), count: allCoordinates.count)

        // Place revealed fragments in their correct positions
        var remainingCoordinates = allCoordinates.filter { !revealedPositions.contains($0) }

        for (index, coord) in allCoordinates.enumerated() {
            if revealedPositions.contains(coord) {
                // Place the correct fragment
                newArrangement[index] = coord
            }
        }

        // Shuffle remaining positions for unrevealed fragments
        remainingCoordinates.shuffle()
        var shuffledIndex = 0

        for (index, coord) in allCoordinates.enumerated() {
            if !revealedPositions.contains(coord) {
                // Use a random fragment from remaining
                if shuffledIndex < remainingCoordinates.count {
                    newArrangement[index] = remainingCoordinates[shuffledIndex]
                    shuffledIndex += 1
                }
            }
        }

        fragmentArrangement = newArrangement
    }

    /// Reset the puzzle state
    func resetMosaic() {
        revealedPositions.removeAll()
        fragmentArrangement = FragmentCoordinate.coordinatesForGrid(dimension: gridDimension).shuffled()
    }
}

// MARK: - Game Session Chronicle
/// Tracks the state of a game session
class GameSessionChronicle {
    let difficultyLevel: DifficultyEchelon
    private(set) var puzzleMosaics: [PuzzleMosaicModel] = []
    private(set) var selectionOptions: [MahjongTessera] = []
    private(set) var currentPuzzleIndex: Int = 0
    private(set) var mistakeCount: Int = 0
    private(set) var correctGuesses: Int = 0
    private(set) var accumulatedScore: Int = 0

    var isSessionComplete: Bool {
        return correctGuesses >= puzzleMosaics.count
    }

    var currentActivePuzzle: PuzzleMosaicModel? {
        guard currentPuzzleIndex < puzzleMosaics.count else { return nil }
        return puzzleMosaics[currentPuzzleIndex]
    }

    init(difficulty: DifficultyEchelon) {
        self.difficultyLevel = difficulty
        initializeSession()
    }

    private func initializeSession() {
        // Generate unique random tiles for puzzles
        var selectedTiles: [MahjongTessera] = []
        var availableTiles = generateAllTiles()
        availableTiles.shuffle()

        for _ in 0..<difficultyLevel.puzzleCount {
            if let tile = availableTiles.popLast() {
                selectedTiles.append(tile)
            }
        }

        // Create puzzle mosaics
        puzzleMosaics = selectedTiles.map { PuzzleMosaicModel(tessera: $0, dimension: difficultyLevel.gridDimension) }

        // Generate selection options (correct tiles + distractors)
        generateSelectionOptions(correctTiles: selectedTiles, allTiles: availableTiles)
    }

    private func generateAllTiles() -> [MahjongTessera] {
        var tiles: [MahjongTessera] = []

        for taxonomy in MahjongTileTaxonomy.allCases {
            for value in taxonomy.valueRange {
                tiles.append(MahjongTessera(taxonomyType: taxonomy, numeralValue: value))
            }
        }

        return tiles
    }

    private func generateSelectionOptions(correctTiles: [MahjongTessera], allTiles: [MahjongTessera]) {
        var options = correctTiles
        var distractors = allTiles.filter { !correctTiles.contains($0) }
        distractors.shuffle()

        // Add distractors to reach choiceCount
        let distractorCount = difficultyLevel.choiceCount - correctTiles.count
        options.append(contentsOf: distractors.prefix(distractorCount))
        options.shuffle()

        selectionOptions = options
    }

    /// Process a guess for the current puzzle
    func processGuess(tile: MahjongTessera) -> Bool {
        guard let currentPuzzle = currentActivePuzzle else { return false }

        if tile == currentPuzzle.sourceTessera {
            // Correct guess
            let scoreForThisPuzzle = NebulaConfigNexus.LudicParameters.calculateScore(
                mistakes: mistakeCount,
                isAdvanced: difficultyLevel == .virtuoso
            )
            accumulatedScore += scoreForThisPuzzle
            correctGuesses += 1
            currentPuzzleIndex += 1
            mistakeCount = 0  // Reset for next puzzle
            return true
        } else {
            // Incorrect guess
            mistakeCount += 1
            // Reveal more fragments for all puzzles
            for mosaic in puzzleMosaics {
                mosaic.revealFragmentsForMistake(count: mistakeCount)
            }
            return false
        }
    }

    /// Reset the entire session
    func resetSession() {
        currentPuzzleIndex = 0
        mistakeCount = 0
        correctGuesses = 0
        accumulatedScore = 0
        puzzleMosaics.forEach { $0.resetMosaic() }
        initializeSession()
    }
}

// MARK: - Leaderboard Entry
struct LeaderboardCitation: Codable, Comparable {
    let playerMoniker: String
    let achievedScore: Int
    let difficultyTier: String
    let timestampEpoch: TimeInterval

    var formattedDate: String {
        let date = Date(timeIntervalSince1970: timestampEpoch)
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }

    static func < (lhs: LeaderboardCitation, rhs: LeaderboardCitation) -> Bool {
        return lhs.achievedScore > rhs.achievedScore  // Higher score = better rank
    }
}

// MARK: - Leaderboard Repository
class LeaderboardRepository {
    static let sharedVault = LeaderboardRepository()

    private let storageKey = NebulaConfigNexus.PersistenceKeys.leaderboardData
    private let maximumEntries = 50

    private init() {}

    func fetchAllCitations() -> [LeaderboardCitation] {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let citations = try? JSONDecoder().decode([LeaderboardCitation].self, from: data) else {
            return []
        }
        return citations.sorted()
    }

    func fetchCitations(forDifficulty difficulty: DifficultyEchelon) -> [LeaderboardCitation] {
        return fetchAllCitations().filter { $0.difficultyTier == difficulty.rawValue }
    }

    func inscribeCitation(_ citation: LeaderboardCitation) {
        var citations = fetchAllCitations()
        citations.append(citation)
        citations.sort()

        // Keep only top entries
        if citations.count > maximumEntries {
            citations = Array(citations.prefix(maximumEntries))
        }

        if let data = try? JSONEncoder().encode(citations) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    func obliterateCitations() {
        UserDefaults.standard.removeObject(forKey: storageKey)
    }
}

// MARK: - Player Preferences Repository
class PlayerPreferencesRepository {
    static let sharedVault = PlayerPreferencesRepository()

    private let defaultsRegistered = "VelvetDefaultsRegistered"

    private init() {
        registerDefaults()
    }

    private func registerDefaults() {
        // Register default values on first launch
        if !UserDefaults.standard.bool(forKey: defaultsRegistered) {
            UserDefaults.standard.set(true, forKey: NebulaConfigNexus.PersistenceKeys.soundEnabled)
            UserDefaults.standard.set(true, forKey: NebulaConfigNexus.PersistenceKeys.hapticEnabled)
            UserDefaults.standard.set(true, forKey: defaultsRegistered)
        }
    }

    var playerMoniker: String {
        get {
            return UserDefaults.standard.string(forKey: NebulaConfigNexus.PersistenceKeys.playerName) ?? "Player"
        }
        set {
            UserDefaults.standard.set(newValue, forKey: NebulaConfigNexus.PersistenceKeys.playerName)
        }
    }

    var isAuralEnabled: Bool {
        get {
            return UserDefaults.standard.bool(forKey: NebulaConfigNexus.PersistenceKeys.soundEnabled)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: NebulaConfigNexus.PersistenceKeys.soundEnabled)
        }
    }

    var isTactileEnabled: Bool {
        get {
            return UserDefaults.standard.bool(forKey: NebulaConfigNexus.PersistenceKeys.hapticEnabled)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: NebulaConfigNexus.PersistenceKeys.hapticEnabled)
        }
    }
}
