//
//  TutorialScrollController.swift
//  SlidingPuzzles
//
//  How to play / tutorial view controller
//

import UIKit

protocol TutorialScrollDelegate: AnyObject {
    func tutorialDidRequestDismissal(_ controller: TutorialScrollController)
}

class TutorialScrollController: UIViewController {

    // MARK: - Properties
    weak var tutorialDelegate: TutorialScrollDelegate?

    private let backgroundGradientLayer = CAGradientLayer()
    private let headerView = UIView()
    private let titleLabel = UILabel()
    private let dismissButton = UIButton(type: .system)
    private let scrollView = UIScrollView()
    private let contentStackView = UIStackView()

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        configureVisualHierarchy()
        configureLayoutConstraints()
        populateTutorialContent()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        backgroundGradientLayer.frame = view.bounds
    }

    // MARK: - Configuration
    private func configureVisualHierarchy() {
        // Background
        backgroundGradientLayer.colors = JadeChromaPalette.backgroundGradientColors
        backgroundGradientLayer.startPoint = CGPoint(x: 0.5, y: 0)
        backgroundGradientLayer.endPoint = CGPoint(x: 0.5, y: 1)
        view.layer.insertSublayer(backgroundGradientLayer, at: 0)

        // Header
        headerView.backgroundColor = JadeChromaPalette.jadeTertiary.withAlphaComponent(0.5)
        view.addSubview(headerView)

        // Title
        titleLabel.text = "How to Play"
        titleLabel.font = OrientalTypography.prominentHeading(ofSize: 24)
        titleLabel.textColor = JadeChromaPalette.goldAccent
        titleLabel.textAlignment = .center
        headerView.addSubview(titleLabel)

        // Dismiss button
        dismissButton.setTitle("✕", for: .normal)
        dismissButton.titleLabel?.font = OrientalTypography.prominentHeading(ofSize: 20)
        dismissButton.setTitleColor(JadeChromaPalette.ivoryText, for: .normal)
        dismissButton.addTarget(self, action: #selector(handleDismissAction), for: .touchUpInside)
        headerView.addSubview(dismissButton)

        // Scroll view
        scrollView.showsVerticalScrollIndicator = false
        view.addSubview(scrollView)

        // Content stack
        contentStackView.axis = .vertical
        contentStackView.spacing = LayoutMetrics.paddingGenerous
        contentStackView.alignment = .fill
        scrollView.addSubview(contentStackView)
    }

    private func configureLayoutConstraints() {
        headerView.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        dismissButton.translatesAutoresizingMaskIntoConstraints = false
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentStackView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            headerView.topAnchor.constraint(equalTo: view.topAnchor),
            headerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),

            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: LayoutMetrics.paddingStandard),
            titleLabel.centerXAnchor.constraint(equalTo: headerView.centerXAnchor),
            titleLabel.bottomAnchor.constraint(equalTo: headerView.bottomAnchor, constant: -LayoutMetrics.paddingStandard),

            dismissButton.centerYAnchor.constraint(equalTo: titleLabel.centerYAnchor),
            dismissButton.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -LayoutMetrics.paddingStandard),
            dismissButton.widthAnchor.constraint(equalToConstant: 44),
            dismissButton.heightAnchor.constraint(equalToConstant: 44),

            scrollView.topAnchor.constraint(equalTo: headerView.bottomAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentStackView.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: LayoutMetrics.paddingGenerous),
            contentStackView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: LayoutMetrics.paddingGenerous),
            contentStackView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -LayoutMetrics.paddingGenerous),
            contentStackView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -LayoutMetrics.paddingGenerous),
            contentStackView.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -LayoutMetrics.paddingGenerous * 2)
        ])
    }

    private func populateTutorialContent() {
        // Section 1: Objective
        let objectiveSection = createTutorialSection(
            title: "Objective",
            content: "Arrange the mahjong tiles to match the target layout shown on screen. Use the arrow buttons to slide tiles in rows or columns."
        )
        contentStackView.addArrangedSubview(objectiveSection)

        // Section 2: Tiles
        let tilesSection = createTilesSection()
        contentStackView.addArrangedSubview(tilesSection)

        // Section 3: Controls
        let controlsSection = createTutorialSection(
            title: "Controls",
            content: "• Tap arrows on the LEFT to slide a row RIGHT\n• Tap arrows on the RIGHT to slide a row LEFT\n• Tap arrows on TOP to slide a column DOWN\n• Tap arrows on BOTTOM to slide a column UP\n\nTiles will slide until they hit the board edge or another tile."
        )
        contentStackView.addArrangedSubview(controlsSection)

        // Section 4: Winning
        let winningSection = createTutorialSection(
            title: "Winning",
            content: "Match the current board layout to the target layout. Try to complete each level in as few moves as possible to earn more stars!\n\n★★★ Optimal moves\n★★☆ Within 2 extra moves\n★☆☆ Completed"
        )
        contentStackView.addArrangedSubview(winningSection)

        // Section 5: Progression
        let progressionSection = createTutorialSection(
            title: "Level Progression",
            content: "• Levels 1-10: 3×3 board with 中 and 發 tiles\n• Levels 11-20: 4×4 board, introducing 白 tile\n• Levels 21-30: 5×5 board for expert puzzlers\n\nComplete a level to unlock the next one!"
        )
        contentStackView.addArrangedSubview(progressionSection)
    }

    private func createTutorialSection(title: String, content: String) -> UIView {
        let container = UIView()
        container.backgroundColor = JadeChromaPalette.jadeTertiary.withAlphaComponent(0.3)
        container.layer.cornerRadius = LayoutMetrics.cornerRadiusMedium

        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = OrientalTypography.prominentHeading(ofSize: 18)
        titleLabel.textColor = JadeChromaPalette.goldAccent
        container.addSubview(titleLabel)

        let contentLabel = UILabel()
        contentLabel.text = content
        contentLabel.font = OrientalTypography.standardBody(ofSize: 15)
        contentLabel.textColor = JadeChromaPalette.ivoryText
        contentLabel.numberOfLines = 0
        container.addSubview(contentLabel)

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        contentLabel.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: container.topAnchor, constant: LayoutMetrics.paddingStandard),
            titleLabel.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: LayoutMetrics.paddingStandard),
            titleLabel.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -LayoutMetrics.paddingStandard),

            contentLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: LayoutMetrics.paddingCompact),
            contentLabel.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: LayoutMetrics.paddingStandard),
            contentLabel.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -LayoutMetrics.paddingStandard),
            contentLabel.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -LayoutMetrics.paddingStandard)
        ])

        return container
    }

    private func createTilesSection() -> UIView {
        let container = UIView()
        container.backgroundColor = JadeChromaPalette.jadeTertiary.withAlphaComponent(0.3)
        container.layer.cornerRadius = LayoutMetrics.cornerRadiusMedium

        let titleLabel = UILabel()
        titleLabel.text = "Mahjong Tiles"
        titleLabel.font = OrientalTypography.prominentHeading(ofSize: 18)
        titleLabel.textColor = JadeChromaPalette.goldAccent
        container.addSubview(titleLabel)

        let tilesStack = UIStackView()
        tilesStack.axis = .horizontal
        tilesStack.distribution = .equalSpacing
        tilesStack.alignment = .center
        container.addSubview(tilesStack)

        let tileInfo: [(name: String, asset: String)] = [
            ("Zhong (中)", "zhong"),
            ("Faci (發)", "faci"),
            ("Baiban (白)", "baiban")
        ]

        for info in tileInfo {
            let tileView = createTileInfoView(name: info.name, assetName: info.asset)
            tilesStack.addArrangedSubview(tileView)
        }

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        tilesStack.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: container.topAnchor, constant: LayoutMetrics.paddingStandard),
            titleLabel.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: LayoutMetrics.paddingStandard),
            titleLabel.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -LayoutMetrics.paddingStandard),

            tilesStack.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: LayoutMetrics.paddingStandard),
            tilesStack.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: LayoutMetrics.paddingGenerous),
            tilesStack.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -LayoutMetrics.paddingGenerous),
            tilesStack.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -LayoutMetrics.paddingStandard)
        ])

        return container
    }

    private func createTileInfoView(name: String, assetName: String) -> UIView {
        let container = UIView()

        let imageView = UIImageView(image: UIImage(named: assetName))
        imageView.contentMode = .scaleAspectFit
        imageView.backgroundColor = JadeChromaPalette.ivoryWhite
        imageView.layer.cornerRadius = 6
        imageView.clipsToBounds = true
        container.addSubview(imageView)

        let label = UILabel()
        label.text = name
        label.font = OrientalTypography.subtleCaption(ofSize: 12)
        label.textColor = JadeChromaPalette.ivoryText
        label.textAlignment = .center
        container.addSubview(label)

        imageView.translatesAutoresizingMaskIntoConstraints = false
        label.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            imageView.topAnchor.constraint(equalTo: container.topAnchor),
            imageView.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            imageView.widthAnchor.constraint(equalToConstant: 50),
            imageView.heightAnchor.constraint(equalToConstant: 65),

            label.topAnchor.constraint(equalTo: imageView.bottomAnchor, constant: 4),
            label.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            label.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            label.bottomAnchor.constraint(equalTo: container.bottomAnchor),

            container.widthAnchor.constraint(equalToConstant: 80)
        ])

        return container
    }

    // MARK: - Actions
    @objc private func handleDismissAction() {
        tutorialDelegate?.tutorialDidRequestDismissal(self)
    }
}
