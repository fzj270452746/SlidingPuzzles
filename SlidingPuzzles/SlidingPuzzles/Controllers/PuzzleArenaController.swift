//
//  PuzzleArenaController.swift
//  SlidingPuzzles
//
//  Main game view controller handling puzzle gameplay
//

import UIKit

protocol PuzzleArenaControllerDelegate: AnyObject {
    func puzzleArenaDidRequestLevelSelection(_ controller: PuzzleArenaController)
    func puzzleArenaDidComplete(_ controller: PuzzleArenaController, stageIndex: Int)
}

class PuzzleArenaController: UIViewController, PuzzleGridArenaDelegate {

    // MARK: - Properties
    weak var controllerDelegate: PuzzleArenaControllerDelegate?

    private var currentBlueprint: PuzzleStageBlueprint?
    private var movesTaken: Int = 0

    // UI Components
    private let backgroundGradientLayer = CAGradientLayer()
    private let headerContainerView = UIView()
    private let levelIndicatorLabel = UILabel()
    private let movesCounterLabel = UILabel()
    private let optimalMovesLabel = UILabel()
    private let puzzleArena = PuzzleGridArena()
    private let targetPreviewContainer = UIView()
    private let targetPreviewLabel = UILabel()
    private let targetPreviewGrid = UIView()
    private let controlButtonStack = UIStackView()
    private let resetActionButton = UIButton(type: .system)
    private let returnActionButton = UIButton(type: .system)

    // MARK: - Lifecycle
    private var hasInitializedArena = false

    override func viewDidLoad() {
        super.viewDidLoad()
        configureVisualHierarchy()
        configureLayoutConstraints()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        backgroundGradientLayer.frame = view.bounds

        // Only initialize once when the view first lays out
        if !hasInitializedArena, let blueprint = currentBlueprint {
            hasInitializedArena = true
            puzzleArena.initializeWithBlueprint(blueprint)
            renderTargetPreview()
        }
    }

    // MARK: - Configuration
    private func configureVisualHierarchy() {
        // Background gradient
        backgroundGradientLayer.colors = JadeChromaPalette.backgroundGradientColors
        backgroundGradientLayer.startPoint = CGPoint(x: 0.5, y: 0)
        backgroundGradientLayer.endPoint = CGPoint(x: 0.5, y: 1)
        view.layer.insertSublayer(backgroundGradientLayer, at: 0)

        // Header container
        headerContainerView.backgroundColor = JadeChromaPalette.jadeTertiary.withAlphaComponent(0.5)
        headerContainerView.layer.cornerRadius = LayoutMetrics.cornerRadiusMedium
        view.addSubview(headerContainerView)

        // Level indicator
        levelIndicatorLabel.font = OrientalTypography.prominentHeading(ofSize: 24)
        levelIndicatorLabel.textColor = JadeChromaPalette.goldAccent
        levelIndicatorLabel.textAlignment = .center
        headerContainerView.addSubview(levelIndicatorLabel)

        // Moves counter
        movesCounterLabel.font = OrientalTypography.standardBody(ofSize: 18)
        movesCounterLabel.textColor = JadeChromaPalette.ivoryText
        movesCounterLabel.textAlignment = .center
        headerContainerView.addSubview(movesCounterLabel)

        // Optimal moves hint
        optimalMovesLabel.font = OrientalTypography.subtleCaption(ofSize: 14)
        optimalMovesLabel.textColor = JadeChromaPalette.subtleText
        optimalMovesLabel.textAlignment = .center
        headerContainerView.addSubview(optimalMovesLabel)

        // Puzzle arena
        puzzleArena.arenaDelegate = self
        view.addSubview(puzzleArena)

        // Target preview container
        targetPreviewContainer.backgroundColor = JadeChromaPalette.jadeTertiary.withAlphaComponent(0.3)
        targetPreviewContainer.layer.cornerRadius = LayoutMetrics.cornerRadiusMedium
        view.addSubview(targetPreviewContainer)

        targetPreviewLabel.text = "Target"
        targetPreviewLabel.font = OrientalTypography.standardBody(ofSize: 14)
        targetPreviewLabel.textColor = JadeChromaPalette.ivoryText
        targetPreviewLabel.textAlignment = .center
        targetPreviewContainer.addSubview(targetPreviewLabel)

        targetPreviewContainer.addSubview(targetPreviewGrid)

        // Control buttons
        controlButtonStack.axis = .horizontal
        controlButtonStack.distribution = .fillEqually
        controlButtonStack.spacing = LayoutMetrics.paddingStandard
        view.addSubview(controlButtonStack)

        configureActionButton(resetActionButton, title: "Reset", isPrimary: false)
        resetActionButton.addTarget(self, action: #selector(handleResetAction), for: .touchUpInside)
        controlButtonStack.addArrangedSubview(resetActionButton)

        configureActionButton(returnActionButton, title: "Levels", isPrimary: true)
        returnActionButton.addTarget(self, action: #selector(handleReturnAction), for: .touchUpInside)
        controlButtonStack.addArrangedSubview(returnActionButton)
    }

    private func configureActionButton(_ button: UIButton, title: String, isPrimary: Bool) {
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = OrientalTypography.prominentHeading(ofSize: 16)
        button.layer.cornerRadius = LayoutMetrics.cornerRadiusMedium

        if isPrimary {
            button.backgroundColor = JadeChromaPalette.goldAccent
            button.setTitleColor(JadeChromaPalette.darkText, for: .normal)
        } else {
            button.backgroundColor = JadeChromaPalette.jadePrimary
            button.setTitleColor(JadeChromaPalette.ivoryText, for: .normal)
        }

        button.layer.shadowColor = UIColor.black.cgColor
        button.layer.shadowOffset = CGSize(width: 0, height: 2)
        button.layer.shadowRadius = 4
        button.layer.shadowOpacity = 0.2
    }

    private func configureLayoutConstraints() {
        headerContainerView.translatesAutoresizingMaskIntoConstraints = false
        levelIndicatorLabel.translatesAutoresizingMaskIntoConstraints = false
        movesCounterLabel.translatesAutoresizingMaskIntoConstraints = false
        optimalMovesLabel.translatesAutoresizingMaskIntoConstraints = false
        puzzleArena.translatesAutoresizingMaskIntoConstraints = false
        targetPreviewContainer.translatesAutoresizingMaskIntoConstraints = false
        targetPreviewLabel.translatesAutoresizingMaskIntoConstraints = false
        targetPreviewGrid.translatesAutoresizingMaskIntoConstraints = false
        controlButtonStack.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            headerContainerView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: LayoutMetrics.paddingStandard),
            headerContainerView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: LayoutMetrics.paddingStandard),
            headerContainerView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -LayoutMetrics.paddingStandard),

            levelIndicatorLabel.topAnchor.constraint(equalTo: headerContainerView.topAnchor, constant: LayoutMetrics.paddingCompact),
            levelIndicatorLabel.leadingAnchor.constraint(equalTo: headerContainerView.leadingAnchor, constant: LayoutMetrics.paddingStandard),
            levelIndicatorLabel.trailingAnchor.constraint(equalTo: headerContainerView.trailingAnchor, constant: -LayoutMetrics.paddingStandard),

            movesCounterLabel.topAnchor.constraint(equalTo: levelIndicatorLabel.bottomAnchor, constant: 4),
            movesCounterLabel.leadingAnchor.constraint(equalTo: headerContainerView.leadingAnchor, constant: LayoutMetrics.paddingStandard),
            movesCounterLabel.trailingAnchor.constraint(equalTo: headerContainerView.trailingAnchor, constant: -LayoutMetrics.paddingStandard),

            optimalMovesLabel.topAnchor.constraint(equalTo: movesCounterLabel.bottomAnchor, constant: 2),
            optimalMovesLabel.leadingAnchor.constraint(equalTo: headerContainerView.leadingAnchor, constant: LayoutMetrics.paddingStandard),
            optimalMovesLabel.trailingAnchor.constraint(equalTo: headerContainerView.trailingAnchor, constant: -LayoutMetrics.paddingStandard),
            optimalMovesLabel.bottomAnchor.constraint(equalTo: headerContainerView.bottomAnchor, constant: -LayoutMetrics.paddingCompact),

            puzzleArena.topAnchor.constraint(equalTo: headerContainerView.bottomAnchor, constant: LayoutMetrics.paddingStandard),
            puzzleArena.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: LayoutMetrics.paddingCompact),
            puzzleArena.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -LayoutMetrics.paddingCompact),

            targetPreviewContainer.topAnchor.constraint(equalTo: puzzleArena.bottomAnchor, constant: LayoutMetrics.paddingStandard),
            targetPreviewContainer.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            targetPreviewContainer.widthAnchor.constraint(lessThanOrEqualTo: view.widthAnchor, multiplier: 0.5),

            targetPreviewLabel.topAnchor.constraint(equalTo: targetPreviewContainer.topAnchor, constant: LayoutMetrics.paddingCompact),
            targetPreviewLabel.leadingAnchor.constraint(equalTo: targetPreviewContainer.leadingAnchor, constant: LayoutMetrics.paddingCompact),
            targetPreviewLabel.trailingAnchor.constraint(equalTo: targetPreviewContainer.trailingAnchor, constant: -LayoutMetrics.paddingCompact),

            targetPreviewGrid.topAnchor.constraint(equalTo: targetPreviewLabel.bottomAnchor, constant: LayoutMetrics.paddingCompact),
            targetPreviewGrid.leadingAnchor.constraint(equalTo: targetPreviewContainer.leadingAnchor, constant: LayoutMetrics.paddingCompact),
            targetPreviewGrid.trailingAnchor.constraint(equalTo: targetPreviewContainer.trailingAnchor, constant: -LayoutMetrics.paddingCompact),
            targetPreviewGrid.bottomAnchor.constraint(equalTo: targetPreviewContainer.bottomAnchor, constant: -LayoutMetrics.paddingCompact),

            controlButtonStack.topAnchor.constraint(equalTo: targetPreviewContainer.bottomAnchor, constant: LayoutMetrics.paddingGenerous),
            controlButtonStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: LayoutMetrics.paddingExpansive),
            controlButtonStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -LayoutMetrics.paddingExpansive),
            controlButtonStack.bottomAnchor.constraint(lessThanOrEqualTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -LayoutMetrics.paddingStandard),
            controlButtonStack.heightAnchor.constraint(equalToConstant: 50)
        ])

        // Make puzzle arena square-ish and sized appropriately
        let arenaHeightConstraint = puzzleArena.heightAnchor.constraint(equalTo: view.heightAnchor, multiplier: 0.45)
        arenaHeightConstraint.priority = .defaultHigh
        arenaHeightConstraint.isActive = true
    }

    // MARK: - Public Methods
    func loadStageBlueprint(_ blueprint: PuzzleStageBlueprint) {
        currentBlueprint = blueprint
        movesTaken = 0
        hasInitializedArena = false  // Reset flag for new level
        refreshDisplayLabels()

        if isViewLoaded {
            hasInitializedArena = true
            puzzleArena.initializeWithBlueprint(blueprint)
            renderTargetPreview()
        }
    }

    // MARK: - Private Methods
    private func refreshDisplayLabels() {
        guard let blueprint = currentBlueprint else { return }

        levelIndicatorLabel.text = "Level \(blueprint.stageIndex)"
        movesCounterLabel.text = "Moves: \(movesTaken)"
        optimalMovesLabel.text = "Best: \(blueprint.optimalMoves) moves"
    }

    private func renderTargetPreview() {
        guard let blueprint = currentBlueprint else { return }

        // Clear existing preview
        targetPreviewGrid.subviews.forEach { $0.removeFromSuperview() }

        let previewCellSize: CGFloat = 24
        let spacing: CGFloat = 2
        let gridSize = CGFloat(blueprint.gridColumnCount) * (previewCellSize + spacing)

        targetPreviewGrid.constraints.forEach { targetPreviewGrid.removeConstraint($0) }

        NSLayoutConstraint.activate([
            targetPreviewGrid.widthAnchor.constraint(equalToConstant: gridSize),
            targetPreviewGrid.heightAnchor.constraint(equalToConstant: CGFloat(blueprint.gridRowCount) * (previewCellSize + spacing))
        ])

        for row in 0..<blueprint.gridRowCount {
            for col in 0..<blueprint.gridColumnCount {
                let variant = blueprint.retrieveTargetTileAt(row: row, column: col)

                let cellView = UIView()
                cellView.backgroundColor = variant.isOccupied ? JadeChromaPalette.tileBackground : JadeChromaPalette.feltGreen.withAlphaComponent(0.3)
                cellView.layer.cornerRadius = 4
                targetPreviewGrid.addSubview(cellView)

                cellView.translatesAutoresizingMaskIntoConstraints = false
                NSLayoutConstraint.activate([
                    cellView.leadingAnchor.constraint(equalTo: targetPreviewGrid.leadingAnchor, constant: CGFloat(col) * (previewCellSize + spacing)),
                    cellView.topAnchor.constraint(equalTo: targetPreviewGrid.topAnchor, constant: CGFloat(row) * (previewCellSize + spacing)),
                    cellView.widthAnchor.constraint(equalToConstant: previewCellSize),
                    cellView.heightAnchor.constraint(equalToConstant: previewCellSize)
                ])

                if variant.isOccupied {
                    let imageView = UIImageView(image: UIImage(named: variant.iconAssetIdentifier))
                    imageView.contentMode = .scaleAspectFit
                    cellView.addSubview(imageView)

                    imageView.translatesAutoresizingMaskIntoConstraints = false
                    NSLayoutConstraint.activate([
                        imageView.topAnchor.constraint(equalTo: cellView.topAnchor, constant: 2),
                        imageView.leadingAnchor.constraint(equalTo: cellView.leadingAnchor, constant: 2),
                        imageView.trailingAnchor.constraint(equalTo: cellView.trailingAnchor, constant: -2),
                        imageView.bottomAnchor.constraint(equalTo: cellView.bottomAnchor, constant: -2)
                    ])
                }
            }
        }
    }

    // MARK: - Actions
    @objc private func handleResetAction() {
        movesTaken = 0
        refreshDisplayLabels()
        puzzleArena.resetToInitialArrangement()
    }

    @objc private func handleReturnAction() {
        controllerDelegate?.puzzleArenaDidRequestLevelSelection(self)
    }

    // MARK: - PuzzleGridArenaDelegate
    func arenaDidCompleteTileSlide(_ arena: PuzzleGridArena, movements: Int) {
        movesTaken += 1
        refreshDisplayLabels()
    }

    func arenaDidAchieveVictory(_ arena: PuzzleGridArena) {
        guard let blueprint = currentBlueprint else { return }

        let feedbackGenerator = UINotificationFeedbackGenerator()
        feedbackGenerator.notificationOccurred(.success)

        ProgressPersistenceVault.sharedVault.markStageCompleted(blueprint.stageIndex)

        let starsEarned = calculateStarsEarned()
        let starText = String(repeating: "★", count: starsEarned) + String(repeating: "☆", count: 3 - starsEarned)

        var message = "Completed in \(movesTaken) moves!\n\(starText)"
        if movesTaken <= blueprint.optimalMoves {
            message = "Perfect! \(starText)\nCompleted in optimal \(movesTaken) moves!"
        }

        let hasNextLevel = StageArchiveVault.sharedVault.retrieveStageAt(index: blueprint.stageIndex + 1) != nil

        if hasNextLevel {
            OrnateDialogPresenter.presentDialog(
                on: self,
                heading: "Victory!",
                description: message,
                primaryAction: "Next Level",
                primaryHandler: { [weak self] in
                    self?.proceedToNextStage()
                },
                secondaryAction: "Levels",
                secondaryHandler: { [weak self] in
                    guard let self = self else { return }
                    self.controllerDelegate?.puzzleArenaDidRequestLevelSelection(self)
                }
            )
        } else {
            OrnateDialogPresenter.presentDialog(
                on: self,
                heading: "Congratulations!",
                description: "You've completed all available levels!\n\(message)",
                primaryAction: "Back to Levels",
                primaryHandler: { [weak self] in
                    guard let self = self else { return }
                    self.controllerDelegate?.puzzleArenaDidRequestLevelSelection(self)
                }
            )
        }

        controllerDelegate?.puzzleArenaDidComplete(self, stageIndex: blueprint.stageIndex)
    }

    private func calculateStarsEarned() -> Int {
        guard let blueprint = currentBlueprint else { return 1 }

        if movesTaken <= blueprint.optimalMoves {
            return 3
        } else if movesTaken <= blueprint.optimalMoves + 2 {
            return 2
        } else {
            return 1
        }
    }

    private func proceedToNextStage() {
        guard let current = currentBlueprint,
              let nextBlueprint = StageArchiveVault.sharedVault.retrieveStageAt(index: current.stageIndex + 1) else {
            return
        }

        loadStageBlueprint(nextBlueprint)
    }
}
