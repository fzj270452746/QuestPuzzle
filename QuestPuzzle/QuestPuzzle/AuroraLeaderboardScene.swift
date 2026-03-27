//
//  AuroraLeaderboardScene.swift
//  QuestPuzzle
//
//  Mahjong Puzzle Quest - Leaderboard Scene
//

import SpriteKit

// MARK: - Aurora Leaderboard Scene
/// Displays the high scores leaderboard with beautiful styling
class AuroraLeaderboardScene: SKScene {

    // MARK: - Ethereal Properties
    private var backgroundLayer: SKNode!
    private var contentLayer: SKNode!
    private var headerLayer: SKNode!

    private var segmentedControl: LeaderboardSegmentControl!
    private var scrollableContainer: SKNode!
    private var entryNodes: [SKNode] = []

    private var currentFilter: DifficultyEchelon? = nil
    private var scrollOffset: CGFloat = 0
    private var minScrollOffset: CGFloat = 0

    // Navigation
    var onReturnToHome: (() -> Void)?

    // MARK: - Scene Lifecycle

    override func didMove(to view: SKView) {
        super.didMove(to: view)
        configureSceneDimensions()
        constructBackgroundLayer()
        constructHeaderLayer()
        constructContentLayer()
        loadLeaderboardData()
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

    // MARK: - Background Construction

    private func constructBackgroundLayer() {
        backgroundLayer = SKNode()
        backgroundLayer.zPosition = -100
        addChild(backgroundLayer)

        // Base gradient
        let baseLayer = SKShapeNode(rectOf: CGSize(width: size.width * 2, height: size.height))
        baseLayer.position = CGPoint(x: size.width / 2, y: size.height / 2)
        baseLayer.fillColor = NebulaConfigNexus.PrismaticPalette.velvetDusk
        baseLayer.strokeColor = .clear
        backgroundLayer.addChild(baseLayer)

        // Decorative orbs
        let orb1 = SKShapeNode(circleOfRadius: size.width * 0.5)
        orb1.position = CGPoint(x: size.width * 0.1, y: size.height * 0.8)
        orb1.fillColor = NebulaConfigNexus.PrismaticPalette.cosmicIndigo.withAlphaComponent(0.2)
        orb1.strokeColor = .clear
        backgroundLayer.addChild(orb1)

        let orb2 = SKShapeNode(circleOfRadius: size.width * 0.4)
        orb2.position = CGPoint(x: size.width * 0.9, y: size.height * 0.2)
        orb2.fillColor = NebulaConfigNexus.PrismaticPalette.auroraViolet.withAlphaComponent(0.15)
        orb2.strokeColor = .clear
        backgroundLayer.addChild(orb2)

        // Animated particles
        for _ in 0..<15 {
            let particle = SKShapeNode(circleOfRadius: CGFloat.random(in: 1...2))
            particle.position = CGPoint(
                x: CGFloat.random(in: 0...size.width),
                y: CGFloat.random(in: 0...size.height)
            )
            particle.fillColor = NebulaConfigNexus.PrismaticPalette.emberGold.withAlphaComponent(0.3)
            particle.strokeColor = .clear

            let float = SKAction.sequence([
                SKAction.moveBy(x: CGFloat.random(in: -10...10), y: CGFloat.random(in: 20...40), duration: Double.random(in: 3...6)),
                SKAction.fadeOut(withDuration: 1),
                SKAction.run { [weak particle, weak self] in
                    particle?.position = CGPoint(
                        x: CGFloat.random(in: 0...(self?.size.width ?? 375)),
                        y: -10
                    )
                    particle?.alpha = 0.3
                }
            ])
            particle.run(SKAction.repeatForever(float))
            backgroundLayer.addChild(particle)
        }
    }

    // MARK: - Header Construction

    private func constructHeaderLayer() {
        headerLayer = SKNode()
        headerLayer.zPosition = 100
        addChild(headerLayer)

        // Account for safe area (notch)
        let safeTop = size.height - 80
        let metrics = NebulaConfigNexus.DimensionalMetrics.self

        // Back button
        let backButton = RadiantButtonNode(
            title: "←",
            width: metrics.smallButtonSize,
            height: metrics.smallButtonSize,
            style: .ghost
        )
        backButton.position = CGPoint(x: 40, y: safeTop)
        backButton.onTapAction = { [weak self] in
            self?.onReturnToHome?()
        }
        headerLayer.addChild(backButton)

        // Title
        let titleLabel = SKLabelNode(fontNamed: NebulaConfigNexus.TypographicStyles.accentFontFamily)
        titleLabel.text = "LEADERBOARD"
        titleLabel.fontSize = metrics.headingFontSize
        titleLabel.fontColor = NebulaConfigNexus.PrismaticPalette.emberGold
        titleLabel.position = CGPoint(x: size.width / 2, y: safeTop)
        titleLabel.verticalAlignmentMode = .center
        headerLayer.addChild(titleLabel)

        // Trophy icon (emoji as placeholder)
        let trophyLabel = SKLabelNode(text: "🏆")
        trophyLabel.fontSize = metrics.headingFontSize
        trophyLabel.position = CGPoint(x: size.width / 2, y: safeTop - 40)
        trophyLabel.verticalAlignmentMode = .center
        headerLayer.addChild(trophyLabel)

        // Segmented control for filtering
        segmentedControl = LeaderboardSegmentControl(
            segments: ["All", "Beginner", "Advanced"],
            width: size.width - 60
        )
        segmentedControl.position = CGPoint(x: size.width / 2, y: safeTop - 90)
        segmentedControl.onSegmentSelected = { [weak self] index in
            self?.filterBySegment(index: index)
        }
        headerLayer.addChild(segmentedControl)

        // Divider
        let divider = SKShapeNode(rectOf: CGSize(width: size.width - 40, height: 1))
        divider.fillColor = NebulaConfigNexus.PrismaticPalette.emberGold.withAlphaComponent(0.3)
        divider.strokeColor = .clear
        divider.position = CGPoint(x: size.width / 2, y: safeTop - 120)
        headerLayer.addChild(divider)
    }

    // MARK: - Content Construction

    private func constructContentLayer() {
        contentLayer = SKNode()
        contentLayer.zPosition = 10
        addChild(contentLayer)

        scrollableContainer = SKNode()
        scrollableContainer.position = CGPoint(x: 0, y: 0)
        contentLayer.addChild(scrollableContainer)

        // Clip mask area (visual indicator)
        let clipHeight = size.height - 200
        let maskShape = SKShapeNode(rectOf: CGSize(width: size.width, height: clipHeight))
        maskShape.position = CGPoint(x: size.width / 2, y: size.height / 2 - 50)
        maskShape.fillColor = .clear
        maskShape.strokeColor = .clear
    }

    // MARK: - Data Loading

    private func loadLeaderboardData() {
        let citations: [LeaderboardCitation]

        if let filter = currentFilter {
            citations = LeaderboardRepository.sharedVault.fetchCitations(forDifficulty: filter)
        } else {
            citations = LeaderboardRepository.sharedVault.fetchAllCitations()
        }

        displayLeaderboardEntries(citations)
    }

    private func displayLeaderboardEntries(_ citations: [LeaderboardCitation]) {
        // Clear existing entries
        for node in entryNodes {
            node.removeFromParent()
        }
        entryNodes.removeAll()
        scrollOffset = 0
        scrollableContainer.position.y = 0

        let startY = size.height - 250  // Adjusted for new header position
        let entryHeight: CGFloat = 70
        let metrics = NebulaConfigNexus.DimensionalMetrics.self

        if citations.isEmpty {
            // Empty state
            let emptyLabel = SKLabelNode(fontNamed: NebulaConfigNexus.TypographicStyles.secondaryFontFamily)
            emptyLabel.text = "No scores yet!"
            emptyLabel.fontSize = metrics.bodyFontSize
            emptyLabel.fontColor = NebulaConfigNexus.PrismaticPalette.mistGray
            emptyLabel.position = CGPoint(x: size.width / 2, y: size.height / 2)
            emptyLabel.verticalAlignmentMode = .center
            scrollableContainer.addChild(emptyLabel)
            entryNodes.append(emptyLabel)

            let hintLabel = SKLabelNode(fontNamed: NebulaConfigNexus.TypographicStyles.lightFontFamily)
            hintLabel.text = "Play a game to get on the board!"
            hintLabel.fontSize = metrics.captionFontSize
            hintLabel.fontColor = NebulaConfigNexus.PrismaticPalette.mistGray.withAlphaComponent(0.7)
            hintLabel.position = CGPoint(x: size.width / 2, y: size.height / 2 - 30)
            hintLabel.verticalAlignmentMode = .center
            scrollableContainer.addChild(hintLabel)
            entryNodes.append(hintLabel)

            minScrollOffset = 0
            return
        }

        for (index, citation) in citations.enumerated() {
            let entryNode = createEntryNode(
                rank: index + 1,
                citation: citation,
                width: size.width - 40,
                height: entryHeight - 10
            )
            entryNode.position = CGPoint(x: size.width / 2, y: startY - CGFloat(index) * entryHeight)
            scrollableContainer.addChild(entryNode)
            entryNodes.append(entryNode)
        }

        // Calculate scroll limits
        let contentHeight = CGFloat(citations.count) * entryHeight
        let visibleHeight = size.height - 250  // Match startY offset
        minScrollOffset = max(0, contentHeight - visibleHeight + 50)
    }

    private func createEntryNode(rank: Int, citation: LeaderboardCitation, width: CGFloat, height: CGFloat) -> SKNode {
        let container = SKNode()

        // Background card
        let background = SKShapeNode(rectOf: CGSize(width: width, height: height), cornerRadius: 12)
        background.zPosition = 0

        // Highlight top 3
        if rank == 1 {
            background.fillColor = NebulaConfigNexus.PrismaticPalette.emberGold.withAlphaComponent(0.2)
            background.strokeColor = NebulaConfigNexus.PrismaticPalette.emberGold.withAlphaComponent(0.6)
        } else if rank == 2 {
            background.fillColor = NebulaConfigNexus.PrismaticPalette.mistGray.withAlphaComponent(0.15)
            background.strokeColor = NebulaConfigNexus.PrismaticPalette.mistGray.withAlphaComponent(0.5)
        } else if rank == 3 {
            background.fillColor = NebulaConfigNexus.PrismaticPalette.radiantAmber.withAlphaComponent(0.15)
            background.strokeColor = NebulaConfigNexus.PrismaticPalette.radiantAmber.withAlphaComponent(0.5)
        } else {
            background.fillColor = NebulaConfigNexus.PrismaticPalette.shadowOnyx.withAlphaComponent(0.4)
            background.strokeColor = NebulaConfigNexus.PrismaticPalette.auroraViolet.withAlphaComponent(0.3)
        }
        background.lineWidth = 2
        container.addChild(background)

        let leftX = -width / 2 + 25
        let metrics = NebulaConfigNexus.DimensionalMetrics.self

        // Rank badge
        let rankBadge = SKShapeNode(circleOfRadius: 18)
        rankBadge.position = CGPoint(x: leftX, y: 0)

        if rank <= 3 {
            rankBadge.fillColor = rank == 1 ? NebulaConfigNexus.PrismaticPalette.emberGold :
                                  rank == 2 ? NebulaConfigNexus.PrismaticPalette.mistGray :
                                  NebulaConfigNexus.PrismaticPalette.radiantAmber
            rankBadge.strokeColor = .clear
        } else {
            rankBadge.fillColor = NebulaConfigNexus.PrismaticPalette.cosmicIndigo
            rankBadge.strokeColor = NebulaConfigNexus.PrismaticPalette.auroraViolet.withAlphaComponent(0.5)
            rankBadge.lineWidth = 1
        }
        container.addChild(rankBadge)

        let rankLabel = SKLabelNode(fontNamed: NebulaConfigNexus.TypographicStyles.accentFontFamily)
        rankLabel.text = "\(rank)"
        rankLabel.fontSize = metrics.bodyFontSize
        rankLabel.fontColor = rank <= 3 ? NebulaConfigNexus.PrismaticPalette.shadowOnyx : NebulaConfigNexus.PrismaticPalette.pearlWhite
        rankLabel.position = CGPoint(x: leftX, y: -6)
        rankLabel.verticalAlignmentMode = .center
        rankLabel.horizontalAlignmentMode = .center
        container.addChild(rankLabel)

        // Player name
        let nameLabel = SKLabelNode(fontNamed: NebulaConfigNexus.TypographicStyles.secondaryFontFamily)
        nameLabel.text = citation.playerMoniker
        nameLabel.fontSize = metrics.bodyFontSize
        nameLabel.fontColor = NebulaConfigNexus.PrismaticPalette.pearlWhite
        nameLabel.position = CGPoint(x: leftX + 50, y: 8)
        nameLabel.horizontalAlignmentMode = .left
        nameLabel.verticalAlignmentMode = .center
        container.addChild(nameLabel)

        // Difficulty badge
        let difficultyBadge = SKShapeNode(rectOf: CGSize(width: 70, height: 20), cornerRadius: 10)
        difficultyBadge.fillColor = citation.difficultyTier == "Beginner" ?
            NebulaConfigNexus.PrismaticPalette.verdantSuccess.withAlphaComponent(0.3) :
            NebulaConfigNexus.PrismaticPalette.neonCyan.withAlphaComponent(0.3)
        difficultyBadge.strokeColor = .clear
        difficultyBadge.position = CGPoint(x: leftX + 85, y: -12)
        container.addChild(difficultyBadge)

        let difficultyLabel = SKLabelNode(fontNamed: NebulaConfigNexus.TypographicStyles.lightFontFamily)
        difficultyLabel.text = citation.difficultyTier
        difficultyLabel.fontSize = metrics.captionFontSize * 0.9
        difficultyLabel.fontColor = NebulaConfigNexus.PrismaticPalette.pearlWhite
        difficultyLabel.position = CGPoint(x: leftX + 85, y: -15)
        difficultyLabel.horizontalAlignmentMode = .center
        difficultyLabel.verticalAlignmentMode = .center
        container.addChild(difficultyLabel)

        // Score
        let scoreLabel = SKLabelNode(fontNamed: NebulaConfigNexus.TypographicStyles.accentFontFamily)
        scoreLabel.text = "\(citation.achievedScore)"
        scoreLabel.fontSize = metrics.headingFontSize * 0.9
        scoreLabel.fontColor = NebulaConfigNexus.PrismaticPalette.emberGold
        scoreLabel.position = CGPoint(x: width / 2 - 40, y: 0)
        scoreLabel.horizontalAlignmentMode = .right
        scoreLabel.verticalAlignmentMode = .center
        container.addChild(scoreLabel)

        // Points label
        let ptsLabel = SKLabelNode(fontNamed: NebulaConfigNexus.TypographicStyles.lightFontFamily)
        ptsLabel.text = "pts"
        ptsLabel.fontSize = metrics.captionFontSize
        ptsLabel.fontColor = NebulaConfigNexus.PrismaticPalette.mistGray
        ptsLabel.position = CGPoint(x: width / 2 - 35, y: -2)
        ptsLabel.horizontalAlignmentMode = .left
        ptsLabel.verticalAlignmentMode = .center
        container.addChild(ptsLabel)

        return container
    }

    // MARK: - Filtering

    private func filterBySegment(index: Int) {
        switch index {
        case 0:
            currentFilter = nil
        case 1:
            currentFilter = .neophyte
        case 2:
            currentFilter = .virtuoso
        default:
            currentFilter = nil
        }
        loadLeaderboardData()
    }

    // MARK: - Touch Handling for Scroll

    private var touchStartY: CGFloat = 0
    private var lastScrollY: CGFloat = 0
    private var isScrolling: Bool = false

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)

        // Only scroll in the content area (below header)
        if location.y < size.height - 180 {
            touchStartY = location.y
            lastScrollY = scrollableContainer.position.y
            isScrolling = true
        }
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard isScrolling, let touch = touches.first else { return }
        let currentY = touch.location(in: self).y
        let deltaY = currentY - touchStartY

        var newY = lastScrollY + deltaY

        // Clamp scroll position
        newY = min(minScrollOffset, max(0, newY))

        scrollableContainer.position.y = newY
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        isScrolling = false
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        isScrolling = false
    }

    // MARK: - Entrance Animation

    private func initiateEntranceAnimation() {
        headerLayer.alpha = 0
        contentLayer.alpha = 0

        headerLayer.run(SKAction.fadeIn(withDuration: 0.3))

        contentLayer.run(SKAction.sequence([
            SKAction.wait(forDuration: 0.2),
            SKAction.fadeIn(withDuration: 0.4)
        ]))

        // Stagger entry animations
        for (index, node) in entryNodes.enumerated() {
            node.alpha = 0
            node.position.x += 50

            node.run(SKAction.sequence([
                SKAction.wait(forDuration: 0.3 + Double(index) * 0.05),
                SKAction.group([
                    SKAction.fadeIn(withDuration: 0.3),
                    SKAction.moveBy(x: -50, y: 0, duration: 0.3)
                ])
            ]))
        }
    }
}

// MARK: - Leaderboard Segment Control
/// Custom segmented control for leaderboard filtering
class LeaderboardSegmentControl: SKNode {

    private var segments: [String]
    private var segmentNodes: [SKNode] = []
    private var selectedIndex: Int = 0
    private var selectorNode: SKShapeNode!
    private var segmentWidth: CGFloat

    var onSegmentSelected: ((Int) -> Void)?

    init(segments: [String], width: CGFloat) {
        self.segments = segments
        self.segmentWidth = width / CGFloat(segments.count)

        super.init()

        isUserInteractionEnabled = true
        setupSegments(totalWidth: width)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupSegments(totalWidth: CGFloat) {
        let height: CGFloat = 36
        let metrics = NebulaConfigNexus.DimensionalMetrics.self

        // Background
        let background = SKShapeNode(rectOf: CGSize(width: totalWidth, height: height), cornerRadius: height / 2)
        background.fillColor = NebulaConfigNexus.PrismaticPalette.shadowOnyx.withAlphaComponent(0.6)
        background.strokeColor = NebulaConfigNexus.PrismaticPalette.auroraViolet.withAlphaComponent(0.4)
        background.lineWidth = 1
        addChild(background)

        // Selector
        selectorNode = SKShapeNode(rectOf: CGSize(width: segmentWidth - 4, height: height - 4), cornerRadius: (height - 4) / 2)
        selectorNode.fillColor = NebulaConfigNexus.PrismaticPalette.emberGold
        selectorNode.strokeColor = .clear
        selectorNode.position = CGPoint(x: -totalWidth / 2 + segmentWidth / 2, y: 0)
        selectorNode.zPosition = 1
        addChild(selectorNode)

        // Segment labels
        let startX = -totalWidth / 2 + segmentWidth / 2

        for (index, title) in segments.enumerated() {
            let label = SKLabelNode(fontNamed: NebulaConfigNexus.TypographicStyles.secondaryFontFamily)
            label.text = title
            label.fontSize = metrics.captionFontSize
            label.fontColor = index == 0 ? NebulaConfigNexus.PrismaticPalette.shadowOnyx : NebulaConfigNexus.PrismaticPalette.pearlWhite
            label.position = CGPoint(x: startX + CGFloat(index) * segmentWidth, y: -5)
            label.verticalAlignmentMode = .center
            label.horizontalAlignmentMode = .center
            label.zPosition = 2
            label.name = "segment_\(index)"
            addChild(label)
            segmentNodes.append(label)
        }
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)

        // Determine which segment was tapped
        let totalWidth = segmentWidth * CGFloat(segments.count)
        let startX = -totalWidth / 2

        for i in 0..<segments.count {
            let segmentStartX = startX + CGFloat(i) * segmentWidth
            let segmentEndX = segmentStartX + segmentWidth

            if location.x >= segmentStartX && location.x < segmentEndX {
                selectSegment(at: i)
                break
            }
        }
    }

    private func selectSegment(at index: Int) {
        guard index != selectedIndex else { return }

        let totalWidth = segmentWidth * CGFloat(segments.count)
        let startX = -totalWidth / 2 + segmentWidth / 2

        // Animate selector
        let newX = startX + CGFloat(index) * segmentWidth
        let moveAction = SKAction.moveTo(x: newX, duration: 0.2)
        moveAction.timingMode = .easeInEaseOut
        selectorNode.run(moveAction)

        // Update label colors
        for (i, node) in segmentNodes.enumerated() {
            if let label = node as? SKLabelNode {
                label.fontColor = i == index ?
                    NebulaConfigNexus.PrismaticPalette.shadowOnyx :
                    NebulaConfigNexus.PrismaticPalette.pearlWhite
            }
        }

        selectedIndex = index
        onSegmentSelected?(index)
    }
}
