//
//  NexusGamePlayScene.swift
//  QuestPuzzle
//
//  Mahjong Puzzle Quest - Game Play Scene (Both Modes)
//

import SpriteKit

// MARK: - Nexus Game Play Scene
/// The main gameplay scene handling both beginner and advanced modes
class NexusGamePlayScene: SKScene {

    // MARK: - Stellar Properties
    private var difficultyEchelon: DifficultyEchelon = .neophyte
    private var gameChronicle: GameSessionChronicle!
    private var fragmentOrchestrator = TesseraFragmentOrchestrator.sharedMaestro

    // UI Layers
    private var backgroundLayer: SKNode!
    private var puzzleDisplayLayer: SKNode!
    private var selectionGridLayer: SKNode!
    private var hudLayer: SKNode!

    // UI Components
    private var scoreDisplay: LuminescentScoreDisplay!
    private var progressIndicator: CascadeProgressIndicator!
    private var mistakeCountLabel: SKLabelNode!
    private var backButton: RadiantButtonNode!

    // Puzzle nodes
    private var puzzleNodes: [SKNode] = []
    private var selectionNodes: [SKNode] = []
    private var guessedTiles: Set<String> = []

    // Dialog state
    private var isDialogVisible: Bool = false

    // Layout calculations
    private var puzzleAreaTopY: CGFloat = 0
    private var selectionAreaTopY: CGFloat = 0

    // Navigation callbacks
    var onReturnToHome: (() -> Void)?
    var onGameComplete: ((Int, DifficultyEchelon) -> Void)?

    // MARK: - Initialization

    convenience init(size: CGSize, difficulty: DifficultyEchelon) {
        self.init(size: size)
        self.difficultyEchelon = difficulty
    }

    // MARK: - Scene Lifecycle

    override func didMove(to view: SKView) {
        super.didMove(to: view)
        configureSceneDimensions()
        initializeGameSession()
        constructSceneLayers()
        constructHUD()
        constructPuzzleDisplay()
        constructSelectionGrid()
        initiateEntranceAnimation()
    }

    override func willMove(from view: SKView) {
        super.willMove(from: view)
        removeAllActions()
        removeAllChildren()
    }

    // MARK: - Configuration

    private func configureSceneDimensions() {
        NebulaConfigNexus.DimensionalMetrics.recalibrate(forSize: size)
        backgroundColor = NebulaConfigNexus.PrismaticPalette.velvetDusk
    }

    private func initializeGameSession() {
        gameChronicle = GameSessionChronicle(difficulty: difficultyEchelon)
    }

    // MARK: - Layer Construction

    private func constructSceneLayers() {
        // Background layer
        backgroundLayer = SKNode()
        backgroundLayer.zPosition = -100
        addChild(backgroundLayer)
        constructBackground()

        // HUD layer
        hudLayer = SKNode()
        hudLayer.zPosition = 100
        addChild(hudLayer)

        // Puzzle display layer
        puzzleDisplayLayer = SKNode()
        puzzleDisplayLayer.zPosition = 10
        addChild(puzzleDisplayLayer)

        // Selection grid layer
        selectionGridLayer = SKNode()
        selectionGridLayer.zPosition = 20
        addChild(selectionGridLayer)
    }

    private func constructBackground() {
        // Create gradient layers
        let bottomLayer = SKShapeNode(rectOf: CGSize(width: size.width * 2, height: size.height))
        bottomLayer.position = CGPoint(x: size.width / 2, y: size.height / 2)
        bottomLayer.fillColor = NebulaConfigNexus.PrismaticPalette.velvetDusk
        bottomLayer.strokeColor = .clear
        backgroundLayer.addChild(bottomLayer)

        // Accent orbs
        let orb1 = SKShapeNode(circleOfRadius: size.width * 0.5)
        orb1.position = CGPoint(x: size.width * 0.8, y: size.height * 0.7)
        orb1.fillColor = NebulaConfigNexus.PrismaticPalette.cosmicIndigo.withAlphaComponent(0.2)
        orb1.strokeColor = .clear
        backgroundLayer.addChild(orb1)

        let orb2 = SKShapeNode(circleOfRadius: size.width * 0.4)
        orb2.position = CGPoint(x: size.width * 0.2, y: size.height * 0.3)
        orb2.fillColor = NebulaConfigNexus.PrismaticPalette.auroraViolet.withAlphaComponent(0.15)
        orb2.strokeColor = .clear
        backgroundLayer.addChild(orb2)
    }

    // MARK: - HUD Construction

    private func constructHUD() {
        let safeTop = size.height - 50
        let metrics = NebulaConfigNexus.DimensionalMetrics.self

        // Back button
        backButton = RadiantButtonNode(
            title: "←",
            width: metrics.smallButtonSize,
            height: metrics.smallButtonSize,
            style: .ghost
        )
        backButton.position = CGPoint(x: 40, y: safeTop)
        backButton.onTapAction = { [weak self] in
            self?.showExitConfirmation()
        }
        hudLayer.addChild(backButton)

        // Mode label
        let modeLabel = SKLabelNode(fontNamed: NebulaConfigNexus.TypographicStyles.secondaryFontFamily)
        modeLabel.text = difficultyEchelon.rawValue.uppercased()
        modeLabel.fontSize = metrics.captionFontSize
        modeLabel.fontColor = NebulaConfigNexus.PrismaticPalette.neonCyan
        modeLabel.position = CGPoint(x: size.width / 2, y: safeTop + 5)
        modeLabel.verticalAlignmentMode = .center
        hudLayer.addChild(modeLabel)

        // Score display
        scoreDisplay = LuminescentScoreDisplay(title: "SCORE", width: 100)
        scoreDisplay.position = CGPoint(x: size.width - 70, y: safeTop - 5)
        hudLayer.addChild(scoreDisplay)

        // Progress indicator
        progressIndicator = CascadeProgressIndicator(
            steps: difficultyEchelon.puzzleCount,
            dotSize: 14 * metrics.scaleFactor
        )
        progressIndicator.position = CGPoint(x: size.width / 2, y: safeTop - 45)
        hudLayer.addChild(progressIndicator)

        // Mistakes indicator
        let mistakesContainer = SKShapeNode(rectOf: CGSize(width: 120, height: 30), cornerRadius: 15)
        mistakesContainer.fillColor = NebulaConfigNexus.PrismaticPalette.shadowOnyx.withAlphaComponent(0.5)
        mistakesContainer.strokeColor = NebulaConfigNexus.PrismaticPalette.crimsonAlert.withAlphaComponent(0.5)
        mistakesContainer.lineWidth = 1
        mistakesContainer.position = CGPoint(x: 80, y: safeTop - 45)
        hudLayer.addChild(mistakesContainer)

        mistakeCountLabel = SKLabelNode(fontNamed: NebulaConfigNexus.TypographicStyles.secondaryFontFamily)
        mistakeCountLabel.text = "Mistakes: 0"
        mistakeCountLabel.fontSize = metrics.captionFontSize
        mistakeCountLabel.fontColor = NebulaConfigNexus.PrismaticPalette.pearlWhite
        mistakeCountLabel.position = CGPoint(x: 80, y: safeTop - 50)
        mistakeCountLabel.verticalAlignmentMode = .center
        hudLayer.addChild(mistakeCountLabel)

        // Divider line
        let divider = SKShapeNode(rectOf: CGSize(width: size.width - 40, height: 1))
        divider.fillColor = NebulaConfigNexus.PrismaticPalette.emberGold.withAlphaComponent(0.3)
        divider.strokeColor = .clear
        divider.position = CGPoint(x: size.width / 2, y: safeTop - 70)
        hudLayer.addChild(divider)

        puzzleAreaTopY = safeTop - 90
    }

    // MARK: - Puzzle Display Construction

    private func constructPuzzleDisplay() {
        puzzleNodes.removeAll()
        puzzleDisplayLayer.removeAllChildren()

        let metrics = NebulaConfigNexus.DimensionalMetrics.self
        let puzzleCount = difficultyEchelon.puzzleCount
        let gridDimension = difficultyEchelon.gridDimension

        // Calculate fragment size based on difficulty
        let fragmentSize: CGFloat
        if difficultyEchelon == .neophyte {
            fragmentSize = metrics.puzzleFragmentSize
        } else {
            fragmentSize = metrics.advancedFragmentSize
        }

        let puzzleSize = fragmentSize * CGFloat(gridDimension) + 10

        // Layout puzzles in grid
        let columns: Int
        let rows: Int

        if puzzleCount == 4 {
            columns = 2
            rows = 2
        } else {
            columns = 3
            rows = 2
        }

        let horizontalSpacing = (size.width - CGFloat(columns) * puzzleSize) / CGFloat(columns + 1)
        let verticalSpacing: CGFloat = 20

        let gridHeight = CGFloat(rows) * puzzleSize + CGFloat(rows - 1) * verticalSpacing
        let startY = puzzleAreaTopY - 30

        // Section title
        let sectionTitle = SKLabelNode(fontNamed: NebulaConfigNexus.TypographicStyles.secondaryFontFamily)
        sectionTitle.text = "Match the Puzzles"
        sectionTitle.fontSize = metrics.bodyFontSize
        sectionTitle.fontColor = NebulaConfigNexus.PrismaticPalette.emberGold
        sectionTitle.position = CGPoint(x: size.width / 2, y: startY)
        sectionTitle.verticalAlignmentMode = .center
        puzzleDisplayLayer.addChild(sectionTitle)

        for (index, mosaic) in gameChronicle.puzzleMosaics.enumerated() {
            let col = index % columns
            let row = index / columns

            let x = horizontalSpacing + puzzleSize / 2 + CGFloat(col) * (puzzleSize + horizontalSpacing)
            let y = startY - 40 - puzzleSize / 2 - CGFloat(row) * (puzzleSize + verticalSpacing)

            let isCurrentPuzzle = index == gameChronicle.currentPuzzleIndex
            let puzzleNode = fragmentOrchestrator.assemblePuzzleNode(
                forMosaic: mosaic,
                fragmentSize: fragmentSize,
                showHighlight: isCurrentPuzzle
            )
            puzzleNode.position = CGPoint(x: x, y: y)
            puzzleNode.name = "puzzle_\(index)"

            // Add index indicator
            let indexLabel = SKLabelNode(fontNamed: NebulaConfigNexus.TypographicStyles.accentFontFamily)
            indexLabel.text = "\(index + 1)"
            indexLabel.fontSize = metrics.captionFontSize
            indexLabel.fontColor = isCurrentPuzzle ?
                NebulaConfigNexus.PrismaticPalette.neonCyan :
                NebulaConfigNexus.PrismaticPalette.mistGray.withAlphaComponent(0.6)
            indexLabel.position = CGPoint(x: 0, y: -puzzleSize / 2 - 15)
            indexLabel.verticalAlignmentMode = .center
            puzzleNode.addChild(indexLabel)

            // Mark completed puzzles
            if index < gameChronicle.currentPuzzleIndex {
                let checkmark = SKLabelNode(text: "✓")
                checkmark.fontSize = puzzleSize * 0.5
                checkmark.fontColor = NebulaConfigNexus.PrismaticPalette.verdantSuccess
                checkmark.position = CGPoint(x: 0, y: 0)
                checkmark.verticalAlignmentMode = .center
                checkmark.zPosition = 50
                puzzleNode.addChild(checkmark)

                let overlay = SKShapeNode(rectOf: CGSize(width: puzzleSize, height: puzzleSize), cornerRadius: 8)
                overlay.fillColor = UIColor.black.withAlphaComponent(0.5)
                overlay.strokeColor = .clear
                overlay.zPosition = 40
                puzzleNode.addChild(overlay)
            }

            puzzleDisplayLayer.addChild(puzzleNode)
            puzzleNodes.append(puzzleNode)
        }

        // Account for index labels below puzzles (add extra 30 for the number labels)
        selectionAreaTopY = startY - gridHeight - 90
    }

    // MARK: - Selection Grid Construction

    private func constructSelectionGrid() {
        selectionNodes.removeAll()
        selectionGridLayer.removeAllChildren()

        let metrics = NebulaConfigNexus.DimensionalMetrics.self
        let tileSize: CGFloat = 60 * metrics.scaleFactor
        let spacing: CGFloat = 12 * metrics.scaleFactor
        let columns = 5
        let rows = 2

        let gridWidth = CGFloat(columns) * tileSize + CGFloat(columns - 1) * spacing
        let startX = (size.width - gridWidth) / 2 + tileSize / 2

        // Section title
        let sectionTitle = SKLabelNode(fontNamed: NebulaConfigNexus.TypographicStyles.secondaryFontFamily)
        sectionTitle.text = "Select the Matching Tile"
        sectionTitle.fontSize = metrics.bodyFontSize
        sectionTitle.fontColor = NebulaConfigNexus.PrismaticPalette.emberGold
        sectionTitle.position = CGPoint(x: size.width / 2, y: selectionAreaTopY)
        sectionTitle.verticalAlignmentMode = .center
        selectionGridLayer.addChild(sectionTitle)

        for (index, tessera) in gameChronicle.selectionOptions.enumerated() {
            let col = index % columns
            let row = index / columns

            let x = startX + CGFloat(col) * (tileSize + spacing)
            let y = selectionAreaTopY - 50 - CGFloat(row) * (tileSize + spacing)

            let isGuessed = guessedTiles.contains(tessera.assetIdentifier)
            let tileNode = fragmentOrchestrator.createSelectionTileNode(
                forTessera: tessera,
                size: tileSize,
                isEnabled: !isGuessed
            )
            tileNode.position = CGPoint(x: x, y: y)
            tileNode.name = tessera.assetIdentifier

            if !isGuessed {
                // Make interactive
                let touchArea = SKShapeNode(rectOf: CGSize(width: tileSize, height: tileSize))
                touchArea.fillColor = .clear
                touchArea.strokeColor = .clear
                touchArea.name = tessera.assetIdentifier
                tileNode.addChild(touchArea)
            }

            selectionGridLayer.addChild(tileNode)
            selectionNodes.append(tileNode)
        }
    }

    // MARK: - Touch Handling

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        // Don't handle touches when dialog is visible
        guard !isDialogVisible else {
            return
        }

        guard let touch = touches.first else { return }
        let location = touch.location(in: selectionGridLayer)

        // Find tapped tile
        for node in selectionGridLayer.children {
            if let name = node.name,
               name.contains("viqos") || name.contains("teyavv") ||
               name.contains("koainu") || name.contains("vmoaie") {

                if node.contains(location) && !guessedTiles.contains(name) {
                    handleTileSelection(tileName: name)
                    break
                }
            }
        }
    }

    private func handleTileSelection(tileName: String) {
        // Find the corresponding tessera
        guard let selectedTessera = gameChronicle.selectionOptions.first(where: { $0.assetIdentifier == tileName }) else {
            return
        }

        let isCorrect = gameChronicle.processGuess(tile: selectedTessera)

        if isCorrect {
            handleCorrectGuess(tileName: tileName)
        } else {
            handleIncorrectGuess(tileName: tileName)
        }
    }

    private func handleCorrectGuess(tileName: String) {
        guessedTiles.insert(tileName)

        // Update UI
        scoreDisplay.updateScore(to: gameChronicle.accumulatedScore, animated: true)
        progressIndicator.updateProgress(currentStep: gameChronicle.currentPuzzleIndex)
        mistakeCountLabel.text = "Mistakes: 0"

        // Animate correct tile
        if let tileNode = selectionGridLayer.childNode(withName: tileName) {
            let celebration = fragmentOrchestrator.createCelebrationAnimation()
            tileNode.run(celebration)
        }

        // Flash green on current puzzle
        if gameChronicle.currentPuzzleIndex > 0,
           let previousPuzzle = puzzleNodes[safe: gameChronicle.currentPuzzleIndex - 1] {
            let flash = SKAction.sequence([
                SKAction.colorize(with: NebulaConfigNexus.PrismaticPalette.verdantSuccess, colorBlendFactor: 0.5, duration: 0.2),
                SKAction.colorize(withColorBlendFactor: 0, duration: 0.2)
            ])
            previousPuzzle.run(flash)
        }

        // Check for game completion
        if gameChronicle.isSessionComplete {
            showVictoryDialog()
        } else {
            // Refresh puzzle display
            refreshPuzzleDisplay()
        }
    }

    private func handleIncorrectGuess(tileName: String) {
        // Update mistake counter
        mistakeCountLabel.text = "Mistakes: \(gameChronicle.mistakeCount)"

        // Shake the current puzzle
        if let currentPuzzle = puzzleNodes[safe: gameChronicle.currentPuzzleIndex] {
            let shake = fragmentOrchestrator.createShakeAnimation()
            currentPuzzle.run(shake)
        }

        // Flash red on selected tile
        if let tileNode = selectionGridLayer.childNode(withName: tileName) {
            let originalColor = NebulaConfigNexus.PrismaticPalette.ivoryMist
            let flash = SKAction.sequence([
                SKAction.run {
                    if let shape = tileNode.children.first as? SKShapeNode {
                        shape.fillColor = NebulaConfigNexus.PrismaticPalette.crimsonAlert.withAlphaComponent(0.5)
                    }
                },
                SKAction.wait(forDuration: 0.3),
                SKAction.run {
                    if let shape = tileNode.children.first as? SKShapeNode {
                        shape.fillColor = originalColor
                    }
                }
            ])
            tileNode.run(flash)
        }

        // Refresh puzzle display with revealed fragments
        refreshPuzzleDisplay()
    }

    private func refreshPuzzleDisplay() {
        // Animate puzzle shuffle
        for (index, puzzleNode) in puzzleNodes.enumerated() {
            if index >= gameChronicle.currentPuzzleIndex {
                let shuffle = fragmentOrchestrator.createShuffleAnimation(duration: 0.4)
                puzzleNode.run(shuffle) { [weak self] in
                    self?.constructPuzzleDisplay()
                }
            }
        }
    }

    // MARK: - Dialogs

    private func showExitConfirmation() {
        isDialogVisible = true

        let dialogWidth: CGFloat = size.width * 0.8
        let dialogHeight: CGFloat = 220

        let dialog = EtherealDialogNode(
            title: "Leave Game?",
            message: "Your progress will be saved to the leaderboard.",
            dialogWidth: dialogWidth,
            dialogHeight: dialogHeight
        )
        dialog.position = CGPoint(x: size.width / 2, y: size.height / 2)
        dialog.zPosition = 1000

        dialog.addActionButton(title: "STAY", style: .primary) { [weak self] in
            self?.isDialogVisible = false
        }

        dialog.addActionButton(title: "LEAVE", style: .danger) { [weak self] in
            guard let self = self else { return }
            self.isDialogVisible = false
            if self.gameChronicle.accumulatedScore > 0 {
                self.saveToLeaderboard()
            }
            self.onReturnToHome?()
        }

        addChild(dialog)
        dialog.presentWithAnimation()
    }

    private func showVictoryDialog() {
        isDialogVisible = true
        saveToLeaderboard()

        let dialogWidth: CGFloat = size.width * 0.85
        let dialogHeight: CGFloat = 280

        let dialog = EtherealDialogNode(
            title: "🎉 Victory!",
            message: """
            Congratulations!
            You completed all puzzles!

            Final Score: \(gameChronicle.accumulatedScore)
            Mode: \(difficultyEchelon.rawValue)
            """,
            dialogWidth: dialogWidth,
            dialogHeight: dialogHeight
        )
        dialog.position = CGPoint(x: size.width / 2, y: size.height / 2)
        dialog.zPosition = 1000

        dialog.addActionButton(title: "PLAY AGAIN", style: .primary) { [weak self] in
            self?.isDialogVisible = false
            self?.restartGame()
        }

        dialog.addActionButton(title: "HOME", style: .secondary) { [weak self] in
            self?.isDialogVisible = false
            self?.onReturnToHome?()
        }

        addChild(dialog)
        dialog.presentWithAnimation()

        // Celebration particles
        createCelebrationParticles()
    }

    private func createCelebrationParticles() {
        for _ in 0..<20 {
            let particle = SKShapeNode(circleOfRadius: CGFloat.random(in: 3...8))
            particle.fillColor = [
                NebulaConfigNexus.PrismaticPalette.emberGold,
                NebulaConfigNexus.PrismaticPalette.neonCyan,
                NebulaConfigNexus.PrismaticPalette.verdantSuccess
            ].randomElement()!
            particle.strokeColor = .clear
            particle.position = CGPoint(x: size.width / 2, y: size.height / 2)
            particle.zPosition = 999

            let randomX = CGFloat.random(in: -150...150)
            let randomY = CGFloat.random(in: 50...200)

            let move = SKAction.moveBy(x: randomX, y: randomY, duration: Double.random(in: 0.5...1.0))
            let fade = SKAction.fadeOut(withDuration: 0.5)
            let scale = SKAction.scale(to: 0.1, duration: 1.0)
            let remove = SKAction.removeFromParent()

            particle.run(SKAction.sequence([
                SKAction.group([move, fade, scale]),
                remove
            ]))

            addChild(particle)
        }
    }

    // MARK: - Game Management

    private func restartGame() {
        gameChronicle.resetSession()
        guessedTiles.removeAll()
        scoreDisplay.resetScore()
        progressIndicator.reset()
        mistakeCountLabel.text = "Mistakes: 0"

        constructPuzzleDisplay()
        constructSelectionGrid()
    }

    private func saveToLeaderboard() {
        let citation = LeaderboardCitation(
            playerMoniker: PlayerPreferencesRepository.sharedVault.playerMoniker,
            achievedScore: gameChronicle.accumulatedScore,
            difficultyTier: difficultyEchelon.rawValue,
            timestampEpoch: Date().timeIntervalSince1970
        )
        LeaderboardRepository.sharedVault.inscribeCitation(citation)
    }

    // MARK: - Entrance Animation

    private func initiateEntranceAnimation() {
        // Fade in puzzle area
        puzzleDisplayLayer.alpha = 0
        puzzleDisplayLayer.run(SKAction.sequence([
            SKAction.wait(forDuration: 0.2),
            SKAction.fadeIn(withDuration: 0.4)
        ]))

        // Slide in selection area
        selectionGridLayer.alpha = 0
        selectionGridLayer.position.y -= 50
        selectionGridLayer.run(SKAction.sequence([
            SKAction.wait(forDuration: 0.4),
            SKAction.group([
                SKAction.fadeIn(withDuration: 0.3),
                SKAction.moveBy(x: 0, y: 50, duration: 0.3)
            ])
        ]))

        // Fade in HUD
        hudLayer.alpha = 0
        hudLayer.run(SKAction.fadeIn(withDuration: 0.3))
    }
}

// MARK: - Array Safe Subscript Extension
extension Array {
    subscript(safe index: Int) -> Element? {
        return indices.contains(index) ? self[index] : nil
    }
}
