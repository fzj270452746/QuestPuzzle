//
//  TesseraFragmentOrchestrator.swift
//  QuestPuzzle
//
//  Mahjong Puzzle Quest - Tile Fragment Management
//

import SpriteKit

// MARK: - Tessera Fragment Orchestrator
/// Manages the creation and manipulation of tile puzzle fragments
class TesseraFragmentOrchestrator {

    static let sharedMaestro = TesseraFragmentOrchestrator()

    private var textureCache: [String: SKTexture] = [:]

    private init() {}

    // MARK: - Texture Procurement

    /// Retrieves the full texture for a tile
    func procureTexture(forTessera tessera: MahjongTessera) -> SKTexture? {
        let identifier = tessera.assetIdentifier

        if let cached = textureCache[identifier] {
            return cached
        }

        guard let image = UIImage(named: identifier) else {
            print("Failed to load image: \(identifier)")
            return nil
        }

        let texture = SKTexture(image: image)
        textureCache[identifier] = texture
        return texture
    }

    // MARK: - Fragment Extraction

    /// Extracts a specific fragment from a tile texture based on grid position
    func extractFragment(
        fromTessera tessera: MahjongTessera,
        atCoordinate coordinate: FragmentCoordinate,
        gridDimension: Int
    ) -> SKTexture? {
        guard let fullTexture = procureTexture(forTessera: tessera) else { return nil }

        // Calculate the fragment rect in normalized texture coordinates (0-1)
        let fragmentWidth = 1.0 / CGFloat(gridDimension)
        let fragmentHeight = 1.0 / CGFloat(gridDimension)

        // SKTexture uses bottom-left origin, so we need to invert Y
        let invertedRow = gridDimension - 1 - coordinate.rowIndex

        let originX = CGFloat(coordinate.columnIndex) * fragmentWidth
        let originY = CGFloat(invertedRow) * fragmentHeight

        let fragmentRect = CGRect(x: originX, y: originY, width: fragmentWidth, height: fragmentHeight)

        return SKTexture(rect: fragmentRect, in: fullTexture)
    }

    // MARK: - Puzzle Node Assembly

    /// Creates a puzzle display node with scrambled fragments
    func assemblePuzzleNode(
        forMosaic mosaic: PuzzleMosaicModel,
        fragmentSize: CGFloat,
        showHighlight: Bool = false
    ) -> SKNode {
        let containerNode = SKNode()
        let gridDimension = mosaic.gridDimension
        let totalSize = fragmentSize * CGFloat(gridDimension)
        let spacing: CGFloat = 2

        // Background for puzzle area
        let background = SKShapeNode(rectOf: CGSize(width: totalSize + spacing * 2, height: totalSize + spacing * 2), cornerRadius: 8)
        background.fillColor = NebulaConfigNexus.PrismaticPalette.shadowOnyx.withAlphaComponent(0.5)
        background.strokeColor = showHighlight ? NebulaConfigNexus.PrismaticPalette.neonCyan : NebulaConfigNexus.PrismaticPalette.emberGold.withAlphaComponent(0.6)
        background.lineWidth = showHighlight ? 3 : 2
        background.zPosition = -1
        containerNode.addChild(background)

        // Add glow effect if highlighted
        if showHighlight {
            let glowNode = background.copy() as! SKShapeNode
            glowNode.fillColor = .clear
            glowNode.strokeColor = NebulaConfigNexus.PrismaticPalette.neonCyan.withAlphaComponent(0.4)
            glowNode.lineWidth = 8
            glowNode.glowWidth = 10
            glowNode.zPosition = -2
            containerNode.addChild(glowNode)
        }

        // Calculate starting position (top-left)
        let startX = -totalSize / 2 + fragmentSize / 2
        let startY = totalSize / 2 - fragmentSize / 2

        // Place fragments according to current arrangement
        for displayIndex in 0..<mosaic.fragmentArrangement.count {
            let displayRow = displayIndex / gridDimension
            let displayCol = displayIndex % gridDimension

            // Get the source coordinate for this display position
            let sourceCoord = mosaic.fragmentArrangement[displayIndex]

            // Extract the fragment texture
            if let fragmentTexture = extractFragment(
                fromTessera: mosaic.sourceTessera,
                atCoordinate: sourceCoord,
                gridDimension: gridDimension
            ) {
                let fragmentSprite = SKSpriteNode(texture: fragmentTexture)
                fragmentSprite.size = CGSize(width: fragmentSize - 1, height: fragmentSize - 1)

                let posX = startX + CGFloat(displayCol) * fragmentSize
                let posY = startY - CGFloat(displayRow) * fragmentSize

                fragmentSprite.position = CGPoint(x: posX, y: posY)
                fragmentSprite.zPosition = 1

                // Add subtle border to fragments
                let border = SKShapeNode(rectOf: fragmentSprite.size)
                border.strokeColor = NebulaConfigNexus.PrismaticPalette.shadowOnyx.withAlphaComponent(0.3)
                border.lineWidth = 0.5
                border.fillColor = .clear
                fragmentSprite.addChild(border)

                containerNode.addChild(fragmentSprite)
            }
        }

        return containerNode
    }

    // MARK: - Selection Tile Creation

    /// Creates a selection tile node for the choice area
    func createSelectionTileNode(
        forTessera tessera: MahjongTessera,
        size: CGFloat,
        isEnabled: Bool = true
    ) -> SKNode {
        let containerNode = SKNode()
        containerNode.name = tessera.assetIdentifier

        // Card background
        let cardBackground = SKShapeNode(rectOf: CGSize(width: size, height: size), cornerRadius: 8)
        cardBackground.fillColor = NebulaConfigNexus.PrismaticPalette.ivoryMist
        cardBackground.strokeColor = NebulaConfigNexus.PrismaticPalette.jadeSerenity
        cardBackground.lineWidth = 2
        cardBackground.zPosition = 0
        containerNode.addChild(cardBackground)

        // Shadow effect
        let shadowNode = SKShapeNode(rectOf: CGSize(width: size, height: size), cornerRadius: 8)
        shadowNode.fillColor = NebulaConfigNexus.PrismaticPalette.shadowOnyx.withAlphaComponent(0.3)
        shadowNode.strokeColor = .clear
        shadowNode.position = CGPoint(x: 3, y: -3)
        shadowNode.zPosition = -1
        containerNode.addChild(shadowNode)

        // Tile image
        if let texture = procureTexture(forTessera: tessera) {
            let tileSprite = SKSpriteNode(texture: texture)
            let imageSize = size * 0.85
            tileSprite.size = CGSize(width: imageSize, height: imageSize)
            tileSprite.zPosition = 1
            containerNode.addChild(tileSprite)
        }

        if !isEnabled {
            // Dimmed overlay for disabled tiles
            let overlay = SKShapeNode(rectOf: CGSize(width: size, height: size), cornerRadius: 8)
            overlay.fillColor = UIColor.black.withAlphaComponent(0.5)
            overlay.strokeColor = .clear
            overlay.zPosition = 10
            containerNode.addChild(overlay)

            // Checkmark for already guessed
            let checkLabel = SKLabelNode(text: "✓")
            checkLabel.fontSize = size * 0.4
            checkLabel.fontColor = NebulaConfigNexus.PrismaticPalette.verdantSuccess
            checkLabel.verticalAlignmentMode = .center
            checkLabel.zPosition = 11
            containerNode.addChild(checkLabel)
        }

        return containerNode
    }

    // MARK: - Animation Helpers

    /// Creates a shuffle animation for puzzle fragments
    func createShuffleAnimation(duration: TimeInterval) -> SKAction {
        let scaleDown = SKAction.scale(to: 0.8, duration: duration / 4)
        let rotate = SKAction.rotate(byAngle: .pi * 2, duration: duration / 2)
        let scaleUp = SKAction.scale(to: 1.0, duration: duration / 4)
        scaleDown.timingMode = .easeIn
        scaleUp.timingMode = .easeOut
        return SKAction.sequence([scaleDown, rotate, scaleUp])
    }

    /// Creates a correct guess celebration animation
    func createCelebrationAnimation() -> SKAction {
        let scaleUp = SKAction.scale(to: 1.2, duration: 0.15)
        let scaleDown = SKAction.scale(to: 1.0, duration: 0.15)
        let pulse = SKAction.sequence([scaleUp, scaleDown])
        return SKAction.repeat(pulse, count: 2)
    }

    /// Creates a wrong guess shake animation
    func createShakeAnimation() -> SKAction {
        let moveLeft = SKAction.moveBy(x: -10, y: 0, duration: 0.05)
        let moveRight = SKAction.moveBy(x: 20, y: 0, duration: 0.1)
        let moveCenter = SKAction.moveBy(x: -10, y: 0, duration: 0.05)
        return SKAction.sequence([moveLeft, moveRight, moveCenter, moveLeft, moveRight, moveCenter])
    }

    // MARK: - Cache Management

    /// Clears the texture cache to free memory
    func clearTextureCache() {
        textureCache.removeAll()
    }

    /// Preloads textures for a set of tiles
    func preloadTextures(forTesserae tesserae: [MahjongTessera], completion: @escaping () -> Void) {
        let identifiers = tesserae.map { $0.assetIdentifier }
        var textures: [SKTexture] = []

        for identifier in identifiers {
            if let image = UIImage(named: identifier) {
                let texture = SKTexture(image: image)
                textures.append(texture)
                textureCache[identifier] = texture
            }
        }

        SKTexture.preload(textures) {
            completion()
        }
    }
}
