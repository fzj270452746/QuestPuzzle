//
//  VortexHomeScene.swift
//  QuestPuzzle
//
//  Mahjong Puzzle Quest - Home Scene
//

import SpriteKit

// MARK: - Vortex Home Scene
/// The main menu scene with beautiful UI and navigation
class VortexHomeScene: SKScene {

    // MARK: - Celestial Properties
    private var stellarBackgroundLayer: SKNode!
    private var nebulaTitleNode: SKLabelNode!
    private var subtitleNebula: SKLabelNode!
    private var primaryActionButtons: [RadiantButtonNode] = []
    private var decorativeTileNodes: [SKSpriteNode] = []
    private var particleEmitter: SKEmitterNode?

    // Navigation callback
    var onNavigateToGame: ((DifficultyEchelon) -> Void)?
    var onNavigateToLeaderboard: (() -> Void)?
    var onNavigateToSettings: (() -> Void)?

    // MARK: - Lifecycle Overrides

    override func didMove(to view: SKView) {
        super.didMove(to: view)
        configureSceneDimensions()
        constructBackgroundAmbiance()
        constructTitleSection()
        constructNavigationButtons()
        constructDecorativeTiles()
        initiateEntranceAnimation()
    }

    override func willMove(from view: SKView) {
        super.willMove(from: view)
        removeAllActions()
        removeAllChildren()
    }

    // MARK: - Scene Configuration

    private func configureSceneDimensions() {
        NebulaConfigNexus.DimensionalMetrics.recalibrate(forSize: size)
        backgroundColor = NebulaConfigNexus.PrismaticPalette.velvetDusk
    }

    // MARK: - Background Construction

    private func constructBackgroundAmbiance() {
        stellarBackgroundLayer = SKNode()
        stellarBackgroundLayer.zPosition = -100
        addChild(stellarBackgroundLayer)

        // Create gradient background using multiple layers
        createGradientBackground()

        // Add animated particles
        createFloatingParticles()

        // Add subtle grid pattern
        createDecorationPattern()
    }

    private func createGradientBackground() {
        // Bottom layer - deep purple
        let bottomGradient = SKShapeNode(rectOf: CGSize(width: size.width * 1.5, height: size.height * 0.6))
        bottomGradient.position = CGPoint(x: size.width / 2, y: size.height * 0.3)
        bottomGradient.fillColor = NebulaConfigNexus.PrismaticPalette.velvetDusk
        bottomGradient.strokeColor = .clear
        bottomGradient.zPosition = -99
        stellarBackgroundLayer.addChild(bottomGradient)

        // Middle layer - cosmic indigo
        let middleGradient = SKShapeNode(rectOf: CGSize(width: size.width * 1.5, height: size.height * 0.5))
        middleGradient.position = CGPoint(x: size.width / 2, y: size.height * 0.6)
        middleGradient.fillColor = NebulaConfigNexus.PrismaticPalette.cosmicIndigo.withAlphaComponent(0.6)
        middleGradient.strokeColor = .clear
        middleGradient.zPosition = -98
        stellarBackgroundLayer.addChild(middleGradient)

        // Top accent
        let topAccent = SKShapeNode(rectOf: CGSize(width: size.width * 1.5, height: size.height * 0.3))
        topAccent.position = CGPoint(x: size.width / 2, y: size.height * 0.85)
        topAccent.fillColor = NebulaConfigNexus.PrismaticPalette.auroraViolet.withAlphaComponent(0.3)
        topAccent.strokeColor = .clear
        topAccent.zPosition = -97
        stellarBackgroundLayer.addChild(topAccent)

        // Add subtle circular gradients for depth
        createAmbientOrbs()
    }

    private func createAmbientOrbs() {
        // Top-right orb
        let orb1 = SKShapeNode(circleOfRadius: size.width * 0.4)
        orb1.position = CGPoint(x: size.width * 0.9, y: size.height * 0.8)
        orb1.fillColor = NebulaConfigNexus.PrismaticPalette.celestialPurple.withAlphaComponent(0.15)
        orb1.strokeColor = .clear
        orb1.zPosition = -96

        let fadeOrb1 = SKAction.sequence([
            SKAction.fadeAlpha(to: 0.1, duration: 3),
            SKAction.fadeAlpha(to: 0.2, duration: 3)
        ])
        orb1.run(SKAction.repeatForever(fadeOrb1))
        stellarBackgroundLayer.addChild(orb1)

        // Bottom-left orb
        let orb2 = SKShapeNode(circleOfRadius: size.width * 0.35)
        orb2.position = CGPoint(x: size.width * 0.1, y: size.height * 0.2)
        orb2.fillColor = NebulaConfigNexus.PrismaticPalette.neonCyan.withAlphaComponent(0.08)
        orb2.strokeColor = .clear
        orb2.zPosition = -96

        let fadeOrb2 = SKAction.sequence([
            SKAction.fadeAlpha(to: 0.05, duration: 4),
            SKAction.fadeAlpha(to: 0.12, duration: 4)
        ])
        orb2.run(SKAction.repeatForever(fadeOrb2))
        stellarBackgroundLayer.addChild(orb2)
    }

    private func createFloatingParticles() {
        // Create subtle floating dots
        for _ in 0..<30 {
            let particle = SKShapeNode(circleOfRadius: CGFloat.random(in: 1...3))
            particle.position = CGPoint(
                x: CGFloat.random(in: 0...size.width),
                y: CGFloat.random(in: 0...size.height)
            )
            particle.fillColor = NebulaConfigNexus.PrismaticPalette.pearlWhite.withAlphaComponent(CGFloat.random(in: 0.1...0.4))
            particle.strokeColor = .clear
            particle.zPosition = -50

            // Floating animation
            let floatUp = SKAction.moveBy(x: CGFloat.random(in: -20...20), y: CGFloat.random(in: 20...50), duration: Double.random(in: 4...8))
            let fadeOut = SKAction.fadeOut(withDuration: Double.random(in: 2...4))
            let reset = SKAction.run { [weak particle] in
                particle?.position = CGPoint(
                    x: CGFloat.random(in: 0...self.size.width),
                    y: -10
                )
                particle?.alpha = CGFloat.random(in: 0.1...0.4)
            }
            let sequence = SKAction.sequence([
                SKAction.group([floatUp, fadeOut]),
                reset
            ])
            particle.run(SKAction.repeatForever(sequence))

            stellarBackgroundLayer.addChild(particle)
        }
    }

    private func createDecorationPattern() {
        // Subtle diagonal lines
        for i in stride(from: -Int(size.width), to: Int(size.width + size.height), by: 80) {
            let line = SKShapeNode()
            let path = CGMutablePath()
            path.move(to: CGPoint(x: CGFloat(i), y: 0))
            path.addLine(to: CGPoint(x: CGFloat(i) + size.height, y: size.height))
            line.path = path
            line.strokeColor = NebulaConfigNexus.PrismaticPalette.pearlWhite.withAlphaComponent(0.03)
            line.lineWidth = 1
            line.zPosition = -80
            stellarBackgroundLayer.addChild(line)
        }
    }

    // MARK: - Title Section

    private func constructTitleSection() {
        let titleY = size.height * 0.78

        // Main title with glow effect
        let glowTitle = SKLabelNode(fontNamed: NebulaConfigNexus.TypographicStyles.accentFontFamily)
        glowTitle.text = "MAHJONG"
        glowTitle.fontSize = NebulaConfigNexus.DimensionalMetrics.titleFontSize
        glowTitle.fontColor = NebulaConfigNexus.PrismaticPalette.emberGold.withAlphaComponent(0.5)
        glowTitle.position = CGPoint(x: size.width / 2, y: titleY)
        glowTitle.zPosition = 9

        // Blur effect simulation
        let glowTitle2 = glowTitle.copy() as! SKLabelNode
        glowTitle2.position = CGPoint(x: size.width / 2 + 2, y: titleY - 2)
        glowTitle2.fontColor = NebulaConfigNexus.PrismaticPalette.radiantAmber.withAlphaComponent(0.3)
        glowTitle2.zPosition = 8
        addChild(glowTitle2)

        addChild(glowTitle)

        // Main title
        nebulaTitleNode = SKLabelNode(fontNamed: NebulaConfigNexus.TypographicStyles.accentFontFamily)
        nebulaTitleNode.text = "MAHJONG"
        nebulaTitleNode.fontSize = NebulaConfigNexus.DimensionalMetrics.titleFontSize
        nebulaTitleNode.fontColor = NebulaConfigNexus.PrismaticPalette.emberGold
        nebulaTitleNode.position = CGPoint(x: size.width / 2, y: titleY)
        nebulaTitleNode.zPosition = 10
        addChild(nebulaTitleNode)

        // Subtitle
        subtitleNebula = SKLabelNode(fontNamed: NebulaConfigNexus.TypographicStyles.secondaryFontFamily)
        subtitleNebula.text = "PUZZLE QUEST"
        subtitleNebula.fontSize = NebulaConfigNexus.DimensionalMetrics.headingFontSize * 0.85
        subtitleNebula.fontColor = NebulaConfigNexus.PrismaticPalette.neonCyan
        subtitleNebula.position = CGPoint(x: size.width / 2, y: titleY - 45)
        subtitleNebula.zPosition = 10
        addChild(subtitleNebula)

        // Decorative line under title
        let decorLine = SKShapeNode(rectOf: CGSize(width: 200, height: 2), cornerRadius: 1)
        decorLine.fillColor = NebulaConfigNexus.PrismaticPalette.emberGold.withAlphaComponent(0.6)
        decorLine.strokeColor = .clear
        decorLine.position = CGPoint(x: size.width / 2, y: titleY - 75)
        decorLine.zPosition = 10
        addChild(decorLine)

        // Add shimmer animation to title
        let shimmer = SKAction.sequence([
            SKAction.fadeAlpha(to: 0.8, duration: 1.5),
            SKAction.fadeAlpha(to: 1.0, duration: 1.5)
        ])
        nebulaTitleNode.run(SKAction.repeatForever(shimmer))
    }

    // MARK: - Navigation Buttons

    private func constructNavigationButtons() {
        let buttonWidth = NebulaConfigNexus.DimensionalMetrics.buttonWidth
        let buttonHeight = NebulaConfigNexus.DimensionalMetrics.buttonHeight
        let centerX = size.width / 2
        let startY = size.height * 0.48
        let metrics = NebulaConfigNexus.DimensionalMetrics.self

        // Settings button (top right corner)
        let settingsButton = RadiantButtonNode(
            title: "⚙",
            width: metrics.smallButtonSize,
            height: metrics.smallButtonSize,
            style: .ghost
        )
        settingsButton.position = CGPoint(x: size.width - 40, y: size.height - 50)
        settingsButton.zPosition = 20
        settingsButton.onTapAction = { [weak self] in
            self?.showSettingsOverlay()
        }
        addChild(settingsButton)

        // Beginner Mode Button
        let beginnerButton = RadiantButtonNode(
            title: "BEGINNER MODE",
            width: buttonWidth,
            height: buttonHeight,
            style: .primary
        )
        beginnerButton.position = CGPoint(x: centerX, y: startY)
        beginnerButton.zPosition = 20
        beginnerButton.onTapAction = { [weak self] in
            self?.onNavigateToGame?(.neophyte)
        }
        addChild(beginnerButton)
        primaryActionButtons.append(beginnerButton)

        // Advanced Mode Button
        let advancedButton = RadiantButtonNode(
            title: "ADVANCED MODE",
            width: buttonWidth,
            height: buttonHeight,
            style: .accent
        )
        advancedButton.position = CGPoint(x: centerX, y: startY - 75)
        advancedButton.zPosition = 20
        advancedButton.onTapAction = { [weak self] in
            self?.onNavigateToGame?(.virtuoso)
        }
        addChild(advancedButton)
        primaryActionButtons.append(advancedButton)

        // Leaderboard Button
        let leaderboardButton = RadiantButtonNode(
            title: "LEADERBOARD",
            width: buttonWidth,
            height: buttonHeight,
            style: .secondary
        )
        leaderboardButton.position = CGPoint(x: centerX, y: startY - 150)
        leaderboardButton.zPosition = 20
        leaderboardButton.onTapAction = { [weak self] in
            self?.onNavigateToLeaderboard?()
        }
        addChild(leaderboardButton)
        primaryActionButtons.append(leaderboardButton)

        // How to Play Button
        let howToPlayButton = RadiantButtonNode(
            title: "HOW TO PLAY",
            width: buttonWidth * 0.7,
            height: buttonHeight * 0.8,
            style: .ghost
        )
        howToPlayButton.position = CGPoint(x: centerX, y: startY - 220)
        howToPlayButton.zPosition = 20
        howToPlayButton.onTapAction = { [weak self] in
            self?.showHowToPlayDialog()
        }
        addChild(howToPlayButton)
        primaryActionButtons.append(howToPlayButton)
    }

    // MARK: - Decorative Tiles

    private func constructDecorativeTiles() {
        let tileSize: CGFloat = 50 * NebulaConfigNexus.DimensionalMetrics.scaleFactor

        // Sample tiles for decoration
        let decorTiles = ["viqos1", "teyavv5", "koainu3", "vmoaie2"]

        // Left side tiles
        for (index, tileName) in decorTiles.prefix(2).enumerated() {
            let tile = SKSpriteNode(imageNamed: tileName)
            tile.size = CGSize(width: tileSize, height: tileSize)
            tile.position = CGPoint(
                x: 40,
                y: size.height * 0.35 - CGFloat(index) * 70
            )
            tile.alpha = 0.4
            tile.zPosition = 5
            tile.zRotation = CGFloat.random(in: -0.2...0.2)

            // Subtle floating animation
            let float = SKAction.sequence([
                SKAction.moveBy(x: 0, y: 10, duration: 2),
                SKAction.moveBy(x: 0, y: -10, duration: 2)
            ])
            tile.run(SKAction.repeatForever(float))

            addChild(tile)
            decorativeTileNodes.append(tile)
        }

        // Right side tiles
        for (index, tileName) in decorTiles.suffix(2).enumerated() {
            let tile = SKSpriteNode(imageNamed: tileName)
            tile.size = CGSize(width: tileSize, height: tileSize)
            tile.position = CGPoint(
                x: size.width - 40,
                y: size.height * 0.35 - CGFloat(index) * 70
            )
            tile.alpha = 0.4
            tile.zPosition = 5
            tile.zRotation = CGFloat.random(in: -0.2...0.2)

            let float = SKAction.sequence([
                SKAction.moveBy(x: 0, y: -10, duration: 2.5),
                SKAction.moveBy(x: 0, y: 10, duration: 2.5)
            ])
            tile.run(SKAction.repeatForever(float))

            addChild(tile)
            decorativeTileNodes.append(tile)
        }

        // Bottom decorative tiles
        let bottomY = size.height * 0.08
        let spacing = size.width / 5

        for i in 0..<4 {
            let randomTile = ["viqos\(Int.random(in: 1...9))", "teyavv\(Int.random(in: 1...9))", "koainu\(Int.random(in: 1...9))"].randomElement()!
            let tile = SKSpriteNode(imageNamed: randomTile)
            tile.size = CGSize(width: tileSize * 0.8, height: tileSize * 0.8)
            tile.position = CGPoint(x: spacing + CGFloat(i) * spacing, y: bottomY)
            tile.alpha = 0.25
            tile.zPosition = 5

            addChild(tile)
            decorativeTileNodes.append(tile)
        }
    }

    // MARK: - Entrance Animation

    private func initiateEntranceAnimation() {
        // Title entrance
        nebulaTitleNode.alpha = 0
        nebulaTitleNode.position.y += 30
        subtitleNebula.alpha = 0

        let titleFadeIn = SKAction.fadeIn(withDuration: 0.6)
        let titleMoveDown = SKAction.moveBy(x: 0, y: -30, duration: 0.6)
        titleMoveDown.timingMode = .easeOut

        nebulaTitleNode.run(SKAction.group([titleFadeIn, titleMoveDown]))
        subtitleNebula.run(SKAction.sequence([
            SKAction.wait(forDuration: 0.3),
            SKAction.fadeIn(withDuration: 0.5)
        ]))

        // Button entrance (staggered)
        for (index, button) in primaryActionButtons.enumerated() {
            button.alpha = 0
            button.position.x += 50

            let delay = 0.4 + Double(index) * 0.12
            let fadeIn = SKAction.fadeIn(withDuration: 0.4)
            let slideIn = SKAction.moveBy(x: -50, y: 0, duration: 0.4)
            slideIn.timingMode = .easeOut

            button.run(SKAction.sequence([
                SKAction.wait(forDuration: delay),
                SKAction.group([fadeIn, slideIn])
            ]))
        }

        // Decorative tiles entrance
        for tile in decorativeTileNodes {
            let originalAlpha = tile.alpha
            tile.alpha = 0
            tile.run(SKAction.sequence([
                SKAction.wait(forDuration: 0.8),
                SKAction.fadeAlpha(to: originalAlpha, duration: 0.5)
            ]))
        }
    }

    // MARK: - How To Play Dialog

    private func showHowToPlayDialog() {
        let dialogWidth: CGFloat = size.width * 0.90
        let dialogHeight: CGFloat = size.height * 0.72

        let dialog = EtherealDialogNode(
            title: "How To Play",
            message: """
            Match the puzzle pieces to their tiles!

            1. Study the scrambled puzzle fragments
            2. Find the matching tile from options
            3. Fewer mistakes = Higher score!

            Tips:
            • Look for unique patterns
            • Wrong guesses reveal clues
            • Practice in Beginner mode
            """,
            dialogWidth: dialogWidth,
            dialogHeight: dialogHeight
        )
        dialog.position = CGPoint(x: size.width / 2, y: size.height / 2)
        dialog.zPosition = 1000

        dialog.addSingleCenteredButton(title: "GOT IT!", style: .primary) { }

        addChild(dialog)
        dialog.presentWithAnimation()
    }

    // MARK: - Settings Overlay

    private func showSettingsOverlay() {
        let settingsOverlay = CrystallineSettingsOverlay(sceneSize: size)
        settingsOverlay.position = CGPoint(x: size.width / 2, y: size.height / 2)
        settingsOverlay.zPosition = 2000
        settingsOverlay.onDismiss = { }
        settingsOverlay.onNameChange = { [weak self, weak settingsOverlay] in
            settingsOverlay?.dismissWithAnimation()
            self?.showNameInputDialog()
        }
        addChild(settingsOverlay)
        settingsOverlay.presentWithAnimation()
    }

    private func showNameInputDialog() {
        let dialogWidth: CGFloat = size.width * 0.85
        let dialogHeight: CGFloat = 280

        let dialog = EtherealDialogNode(
            title: "Change Name",
            message: "Enter your player name:",
            dialogWidth: dialogWidth,
            dialogHeight: dialogHeight
        )
        dialog.position = CGPoint(x: size.width / 2, y: size.height / 2)
        dialog.zPosition = 1000

        // For simplicity, use a preset name change
        // In a full implementation, you'd integrate with keyboard
        let names = ["Champion", "Master", "Dragon", "Phoenix", "Tiger", "Warrior"]
        let randomName = names.randomElement() ?? "Player"

        dialog.addActionButton(title: "RANDOM", style: .accent) {
            PlayerPreferencesRepository.sharedVault.playerMoniker = randomName
            HarmonicFeedbackConductor.sharedMaestro.triggerSuccessNotification()
        }

        dialog.addActionButton(title: "CANCEL", style: .ghost) { }

        addChild(dialog)
        dialog.presentWithAnimation()
    }
}
