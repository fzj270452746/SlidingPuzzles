

import UIKit

class GameFlowOrchestrator: PortalGatewayDelegate, StageSelectionDelegate, PuzzleArenaControllerDelegate, TutorialScrollDelegate, FeedbackComposeDelegate {

    // MARK: - Properties
    private let navigationController: UINavigationController
    private var portalController: PortalGatewayController?
    private var stageSelectionController: StageSelectionController?
    private var puzzleArenaController: PuzzleArenaController?
    private var tutorialController: TutorialScrollController?
    private var feedbackController: FeedbackComposeController?

    // MARK: - Initialization
    init(window: UIWindow) {
        let initialController = PortalGatewayController()
        navigationController = UINavigationController(rootViewController: initialController)
        navigationController.setNavigationBarHidden(true, animated: false)

        portalController = initialController
        initialController.gatewayDelegate = self

        window.rootViewController = navigationController
        window.makeKeyAndVisible()
    }

    // MARK: - PortalGatewayDelegate
    func portalDidRequestGameStart(_ controller: PortalGatewayController) {
        let selectionController = StageSelectionController()
        selectionController.selectionDelegate = self
        stageSelectionController = selectionController

        navigationController.pushViewController(selectionController, animated: true)
    }

    func portalDidRequestHowToPlay(_ controller: PortalGatewayController) {
        let tutorial = TutorialScrollController()
        tutorial.tutorialDelegate = self
        tutorial.modalPresentationStyle = .fullScreen
        tutorialController = tutorial

        navigationController.present(tutorial, animated: true)
    }

    func portalDidRequestFeedback(_ controller: PortalGatewayController) {
        let feedback = FeedbackComposeController()
        feedback.composeDelegate = self
        feedback.modalPresentationStyle = .fullScreen
        feedbackController = feedback

        navigationController.present(feedback, animated: true)
    }

    // MARK: - StageSelectionDelegate
    func stageSelectionDidChoose(_ controller: StageSelectionController, stageIndex: Int) {
        guard let blueprint = StageArchiveVault.sharedVault.retrieveStageAt(index: stageIndex) else { return }

        let arenaController = PuzzleArenaController()
        arenaController.controllerDelegate = self
        arenaController.loadStageBlueprint(blueprint)
        puzzleArenaController = arenaController

        navigationController.pushViewController(arenaController, animated: true)
    }

    func stageSelectionDidRequestReturn(_ controller: StageSelectionController) {
        navigationController.popViewController(animated: true)
    }

    // MARK: - PuzzleArenaControllerDelegate
    func puzzleArenaDidRequestLevelSelection(_ controller: PuzzleArenaController) {
        navigationController.popViewController(animated: true)
    }

    func puzzleArenaDidComplete(_ controller: PuzzleArenaController, stageIndex: Int) {
        // Progress is already saved in the controller
        // Could add additional handling here if needed
    }

    // MARK: - TutorialScrollDelegate
    func tutorialDidRequestDismissal(_ controller: TutorialScrollController) {
        controller.dismiss(animated: true) {
            self.tutorialController = nil
        }
    }

    // MARK: - FeedbackComposeDelegate
    func feedbackDidRequestDismissal(_ controller: FeedbackComposeController) {
        controller.dismiss(animated: true) {
            self.feedbackController = nil
        }
    }
}
