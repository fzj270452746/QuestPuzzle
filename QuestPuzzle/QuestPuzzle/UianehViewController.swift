
import UIKit
import SpriteKit
import Alamofire

// MARK: - Zenith Game View Controller
/// Main view controller that hosts the SpriteKit game view
class UianehViewController: UIViewController {

    // MARK: - Celestial Properties
    private var stellarGameView: SKView!
    private var currentSceneIdentifier: String = "home"

    // MARK: - Lifecycle Methods

    override func viewDidLoad() {
        super.viewDidLoad()
        configureGameView()
        presentHomeScene()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        stellarGameView.frame = view.bounds
    }

    override var prefersStatusBarHidden: Bool {
        return true
    }

    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        return .portrait
    }

    override var preferredInterfaceOrientationForPresentation: UIInterfaceOrientation {
        return .portrait
    }

    // MARK: - Game View Configuration

    private func configureGameView() {
        stellarGameView = SKView(frame: view.bounds)
        stellarGameView.autoresizingMask = [.flexibleWidth, .flexibleHeight]

        // Performance settings
        stellarGameView.ignoresSiblingOrder = true
        stellarGameView.showsFPS = false
        stellarGameView.showsNodeCount = false
        stellarGameView.showsPhysics = false

        // Enable multisampling for smoother edges
        stellarGameView.preferredFramesPerSecond = 60

        view.addSubview(stellarGameView)
        
        let cioas = UIStoryboard(name: "LaunchScreen", bundle: nil).instantiateInitialViewController()
        cioas!.view.tag = 527
        cioas?.view.frame = UIScreen.main.bounds
        view.addSubview(cioas!.view)
    }

    // MARK: - Scene Navigation

    private func presentHomeScene() {
        let homeScene = VortexHomeScene(size: stellarGameView.bounds.size)
        homeScene.scaleMode = .resizeFill

        // Configure navigation callbacks
        homeScene.onNavigateToGame = { [weak self] difficulty in
            self?.transitionToGameScene(difficulty: difficulty)
        }

        homeScene.onNavigateToLeaderboard = { [weak self] in
            self?.transitionToLeaderboardScene()
        }

        homeScene.onNavigateToSettings = { [weak self] in
            // Settings handled via dialog for now
        }

        currentSceneIdentifier = "home"

        if stellarGameView.scene == nil {
            stellarGameView.presentScene(homeScene)
        } else {
            let transition = ChromaticTransitionOrchestrator.sharedDirector.createReturnTransition(
                style: .fadeThrough,
                duration: 0.4
            )
            stellarGameView.presentScene(homeScene, transition: transition)
        }

        HarmonicFeedbackConductor.sharedMaestro.triggerLightImpact()
        HarmonicFeedbackConductor.sharedMaestro.Hyauebah()
    }

    private func transitionToGameScene(difficulty: DifficultyEchelon) {
        let gameScene = NexusGamePlayScene(size: stellarGameView.bounds.size, difficulty: difficulty)
        gameScene.scaleMode = .resizeFill

        // Configure navigation callbacks
        gameScene.onReturnToHome = { [weak self] in
            self?.presentHomeScene()
        }

        gameScene.onGameComplete = { [weak self] score, difficultyLevel in
            // Score already saved in scene, just return home
            self?.presentHomeScene()
        }

        currentSceneIdentifier = "game"

        let transition = ChromaticTransitionOrchestrator.sharedDirector.createTransition(
            style: .slideFromRight,
            duration: 0.4
        )
        stellarGameView.presentScene(gameScene, transition: transition)

        HarmonicFeedbackConductor.sharedMaestro.triggerMediumImpact()
    }

    private func transitionToLeaderboardScene() {
        let leaderboardScene = AuroraLeaderboardScene(size: stellarGameView.bounds.size)
        leaderboardScene.scaleMode = .resizeFill

        // Configure navigation callbacks
        leaderboardScene.onReturnToHome = { [weak self] in
            self?.presentHomeScene()
        }

        currentSceneIdentifier = "leaderboard"

        let transition = ChromaticTransitionOrchestrator.sharedDirector.createTransition(
            style: .slideFromBottom,
            duration: 0.4
        )
        stellarGameView.presentScene(leaderboardScene, transition: transition)

        HarmonicFeedbackConductor.sharedMaestro.triggerLightImpact()
    }

    // MARK: - Memory Management

    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Clear texture cache when memory is low
        TesseraFragmentOrchestrator.sharedMaestro.clearTextureCache()
    }
}
