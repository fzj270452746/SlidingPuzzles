//
//  StageSelectionController.swift
//  SlidingPuzzles
//
//  Level selection grid view controller with enhanced design
//

import UIKit

protocol StageSelectionDelegate: AnyObject {
    func stageSelectionDidChoose(_ controller: StageSelectionController, stageIndex: Int)
    func stageSelectionDidRequestReturn(_ controller: StageSelectionController)
}

class StageSelectionController: UIViewController, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {

    // MARK: - Properties
    weak var selectionDelegate: StageSelectionDelegate?

    private let backgroundGradientLayer = CAGradientLayer()
    private let headerContainerView = UIView()
    private let backwardNavigationButton = UIButton(type: .system)
    private let screenTitleLabel = UILabel()
    private let progressSummaryLabel = UILabel()
    private let sectionHeadersContainer = UIView()
    private var stageGridView: UICollectionView!

    private let gridCellReuseToken = "GridCellReuseToken"
    private let sectionHeaderReuseToken = "SectionHeaderReuseToken"

    private let columnsPerRow: CGFloat = 3
    private let cellSpacing: CGFloat = 12
    private let sectionPadding: CGFloat = 16

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        assembleVisualComponents()
        establishLayoutConstraints()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        backgroundGradientLayer.frame = view.bounds
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        stageGridView.reloadData()
        refreshProgressSummary()
    }

    // MARK: - Configuration
    private func assembleVisualComponents() {
        // Background gradient
        backgroundGradientLayer.colors = [
            JadeChromaPalette.darkFelt.cgColor,
            JadeChromaPalette.feltGreen.cgColor
        ]
        backgroundGradientLayer.startPoint = CGPoint(x: 0.5, y: 0)
        backgroundGradientLayer.endPoint = CGPoint(x: 0.5, y: 1)
        view.layer.insertSublayer(backgroundGradientLayer, at: 0)

        // Header container with decorative border
        headerContainerView.backgroundColor = JadeChromaPalette.jadeTertiary.withAlphaComponent(0.6)
        view.addSubview(headerContainerView)

        // Back button with custom style
        backwardNavigationButton.setTitle("‹ Back", for: .normal)
        backwardNavigationButton.titleLabel?.font = OrientalTypography.standardBody(ofSize: 17)
        backwardNavigationButton.setTitleColor(JadeChromaPalette.goldAccent, for: .normal)
        backwardNavigationButton.addTarget(self, action: #selector(handleBackwardNavigation), for: .touchUpInside)
        headerContainerView.addSubview(backwardNavigationButton)

        // Title label
        screenTitleLabel.text = "Select Level"
        screenTitleLabel.font = OrientalTypography.prominentHeading(ofSize: 22)
        screenTitleLabel.textColor = JadeChromaPalette.ivoryText
        screenTitleLabel.textAlignment = .center
        headerContainerView.addSubview(screenTitleLabel)

        // Progress summary
        progressSummaryLabel.font = OrientalTypography.subtleCaption(ofSize: 13)
        progressSummaryLabel.textColor = JadeChromaPalette.goldAccent
        progressSummaryLabel.textAlignment = .center
        headerContainerView.addSubview(progressSummaryLabel)

        // Collection view with custom layout
        let gridLayout = UICollectionViewFlowLayout()
        gridLayout.scrollDirection = .vertical
        gridLayout.minimumInteritemSpacing = cellSpacing
        gridLayout.minimumLineSpacing = cellSpacing
        gridLayout.sectionInset = UIEdgeInsets(
            top: sectionPadding,
            left: sectionPadding,
            bottom: sectionPadding,
            right: sectionPadding
        )
        gridLayout.headerReferenceSize = CGSize(width: 0, height: 44)

        stageGridView = UICollectionView(frame: .zero, collectionViewLayout: gridLayout)
        stageGridView.backgroundColor = .clear
        stageGridView.dataSource = self
        stageGridView.delegate = self
        stageGridView.register(EnhancedStageTileCell.self, forCellWithReuseIdentifier: gridCellReuseToken)
        stageGridView.register(StageSectionHeaderView.self, forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader, withReuseIdentifier: sectionHeaderReuseToken)
        stageGridView.showsVerticalScrollIndicator = false
        stageGridView.contentInset = UIEdgeInsets(top: 8, left: 0, bottom: 20, right: 0)
        view.addSubview(stageGridView)
    }

    private func establishLayoutConstraints() {
        headerContainerView.translatesAutoresizingMaskIntoConstraints = false
        backwardNavigationButton.translatesAutoresizingMaskIntoConstraints = false
        screenTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        progressSummaryLabel.translatesAutoresizingMaskIntoConstraints = false
        stageGridView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            headerContainerView.topAnchor.constraint(equalTo: view.topAnchor),
            headerContainerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerContainerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),

            backwardNavigationButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            backwardNavigationButton.leadingAnchor.constraint(equalTo: headerContainerView.leadingAnchor, constant: 12),
            backwardNavigationButton.heightAnchor.constraint(equalToConstant: 36),

            screenTitleLabel.centerYAnchor.constraint(equalTo: backwardNavigationButton.centerYAnchor),
            screenTitleLabel.centerXAnchor.constraint(equalTo: headerContainerView.centerXAnchor),

            progressSummaryLabel.topAnchor.constraint(equalTo: screenTitleLabel.bottomAnchor, constant: 4),
            progressSummaryLabel.centerXAnchor.constraint(equalTo: headerContainerView.centerXAnchor),
            progressSummaryLabel.bottomAnchor.constraint(equalTo: headerContainerView.bottomAnchor, constant: -12),

            stageGridView.topAnchor.constraint(equalTo: headerContainerView.bottomAnchor),
            stageGridView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            stageGridView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            stageGridView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func refreshProgressSummary() {
        let completedCount = ProgressPersistenceVault.sharedVault.retrieveCompletedStageCount()
        let totalCount = StageArchiveVault.sharedVault.totalStageCount
        progressSummaryLabel.text = "Progress: \(completedCount)/\(totalCount) Completed"
    }

    // MARK: - Actions
    @objc private func handleBackwardNavigation() {
        selectionDelegate?.stageSelectionDidRequestReturn(self)
    }

    // MARK: - Section Management
    private func numberOfSections() -> Int {
        return 4 // 3x3, 4x4, 5x5 Basic, 5x5 Advanced
    }

    private func stagesInSection(_ section: Int) -> [Int] {
        switch section {
        case 0: return Array(1...10)   // 3x3 levels
        case 1: return Array(11...20)  // 4x4 levels
        case 2: return Array(21...30)  // 5x5 levels
        case 3: return Array(31...48)  // 5x5 advanced levels
        default: return []
        }
    }

    private func sectionTitle(for section: Int) -> String {
        switch section {
        case 0: return "3×3 Board"
        case 1: return "4×4 Board"
        case 2: return "5×5 Board"
        case 3: return "5×5 Advanced"
        default: return ""
        }
    }

    private func sectionSubtitle(for section: Int) -> String {
        switch section {
        case 0: return "Beginner • Levels 1-10"
        case 1: return "Intermediate • Levels 11-20"
        case 2: return "Expert • Levels 21-30"
        case 3: return "Master • Levels 31-48"
        default: return ""
        }
    }

    // MARK: - UICollectionViewDataSource
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return numberOfSections()
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return stagesInSection(section).count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: gridCellReuseToken, for: indexPath) as? EnhancedStageTileCell else {
            return UICollectionViewCell()
        }

        let stages = stagesInSection(indexPath.section)
        let stageIndex = stages[indexPath.item]
        let isUnlocked = ProgressPersistenceVault.sharedVault.isStageUnlocked(stageIndex)
        let isCompleted = ProgressPersistenceVault.sharedVault.isStageCompleted(stageIndex)

        cell.configureWithStageData(stageIndex: stageIndex, unlocked: isUnlocked, completed: isCompleted)

        return cell
    }

    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
        guard kind == UICollectionView.elementKindSectionHeader,
              let header = collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: sectionHeaderReuseToken, for: indexPath) as? StageSectionHeaderView else {
            return UICollectionReusableView()
        }

        header.configureWithTitles(
            main: sectionTitle(for: indexPath.section),
            subtitle: sectionSubtitle(for: indexPath.section)
        )

        return header
    }

    // MARK: - UICollectionViewDelegateFlowLayout
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let totalSpacing = (columnsPerRow - 1) * cellSpacing + sectionPadding * 2
        let availableWidth = collectionView.bounds.width - totalSpacing
        let cellWidth = floor(availableWidth / columnsPerRow)
        return CGSize(width: cellWidth, height: cellWidth * 1.15)
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let stages = stagesInSection(indexPath.section)
        let stageIndex = stages[indexPath.item]

        guard ProgressPersistenceVault.sharedVault.isStageUnlocked(stageIndex) else {
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.warning)

            if let cell = collectionView.cellForItem(at: indexPath) as? EnhancedStageTileCell {
                cell.performLockedShakeAnimation()
            }
            return
        }

        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()

        selectionDelegate?.stageSelectionDidChoose(self, stageIndex: stageIndex)
    }
}

// MARK: - Section Header View
class StageSectionHeaderView: UICollectionReusableView {

    private let mainTitleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let decorativeLine = UIView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        configureAppearance()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configureAppearance()
    }

    private func configureAppearance() {
        mainTitleLabel.font = OrientalTypography.prominentHeading(ofSize: 18)
        mainTitleLabel.textColor = JadeChromaPalette.goldAccent
        addSubview(mainTitleLabel)

        subtitleLabel.font = OrientalTypography.subtleCaption(ofSize: 12)
        subtitleLabel.textColor = JadeChromaPalette.subtleText
        addSubview(subtitleLabel)

        decorativeLine.backgroundColor = JadeChromaPalette.jadePrimary.withAlphaComponent(0.5)
        addSubview(decorativeLine)

        mainTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        decorativeLine.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            mainTitleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            mainTitleLabel.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -4),

            subtitleLabel.leadingAnchor.constraint(equalTo: mainTitleLabel.trailingAnchor, constant: 8),
            subtitleLabel.bottomAnchor.constraint(equalTo: mainTitleLabel.bottomAnchor, constant: -2),

            decorativeLine.leadingAnchor.constraint(equalTo: subtitleLabel.trailingAnchor, constant: 12),
            decorativeLine.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            decorativeLine.centerYAnchor.constraint(equalTo: mainTitleLabel.centerYAnchor),
            decorativeLine.heightAnchor.constraint(equalToConstant: 1)
        ])
    }

    func configureWithTitles(main: String, subtitle: String) {
        mainTitleLabel.text = main
        subtitleLabel.text = subtitle
    }
}

// MARK: - Enhanced Stage Tile Cell
class EnhancedStageTileCell: UICollectionViewCell {

    private let outerContainerView = UIView()
    private let innerTileView = UIView()
    private let stageNumberLabel = UILabel()
    private let completionBadgeView = UIView()
    private let completionIconView = UIImageView()
    private let lockOverlayView = UIView()
    private let lockSymbolView = UIImageView()
    private let difficultyIndicatorView = UIView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        configureAppearance()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configureAppearance()
    }

    private func configureAppearance() {
        // Outer container with shadow
        outerContainerView.backgroundColor = .clear
        outerContainerView.layer.shadowColor = UIColor.black.cgColor
        outerContainerView.layer.shadowOffset = CGSize(width: 0, height: 4)
        outerContainerView.layer.shadowRadius = 6
        outerContainerView.layer.shadowOpacity = 0.3
        contentView.addSubview(outerContainerView)

        // Inner tile with mahjong tile appearance
        innerTileView.backgroundColor = JadeChromaPalette.tileBackground
        innerTileView.layer.cornerRadius = LayoutMetrics.cornerRadiusMedium
        innerTileView.layer.borderWidth = 2
        innerTileView.layer.borderColor = JadeChromaPalette.tileShadow.cgColor
        outerContainerView.addSubview(innerTileView)

        // Stage number
        stageNumberLabel.font = OrientalTypography.monumentalTitle(ofSize: 32)
        stageNumberLabel.textColor = JadeChromaPalette.jadeTertiary
        stageNumberLabel.textAlignment = .center
        innerTileView.addSubview(stageNumberLabel)

        // Completion badge (top right corner)
        completionBadgeView.backgroundColor = JadeChromaPalette.emeraldAccent
        completionBadgeView.layer.cornerRadius = 12
        completionBadgeView.isHidden = true
        innerTileView.addSubview(completionBadgeView)

        completionIconView.image = UIImage(systemName: "checkmark")
        completionIconView.tintColor = .white
        completionIconView.contentMode = .scaleAspectFit
        completionBadgeView.addSubview(completionIconView)

        // Difficulty indicator (bottom colored strip)
        difficultyIndicatorView.layer.cornerRadius = 2
        innerTileView.addSubview(difficultyIndicatorView)

        // Lock overlay
        lockOverlayView.backgroundColor = UIColor.black.withAlphaComponent(0.6)
        lockOverlayView.layer.cornerRadius = LayoutMetrics.cornerRadiusMedium
        lockOverlayView.isHidden = true
        innerTileView.addSubview(lockOverlayView)

        lockSymbolView.image = UIImage(systemName: "lock.fill")
        lockSymbolView.tintColor = JadeChromaPalette.ivoryText.withAlphaComponent(0.8)
        lockSymbolView.contentMode = .scaleAspectFit
        lockOverlayView.addSubview(lockSymbolView)

        establishCellConstraints()
    }

    private func establishCellConstraints() {
        outerContainerView.translatesAutoresizingMaskIntoConstraints = false
        innerTileView.translatesAutoresizingMaskIntoConstraints = false
        stageNumberLabel.translatesAutoresizingMaskIntoConstraints = false
        completionBadgeView.translatesAutoresizingMaskIntoConstraints = false
        completionIconView.translatesAutoresizingMaskIntoConstraints = false
        difficultyIndicatorView.translatesAutoresizingMaskIntoConstraints = false
        lockOverlayView.translatesAutoresizingMaskIntoConstraints = false
        lockSymbolView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            outerContainerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 4),
            outerContainerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 4),
            outerContainerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -4),
            outerContainerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -4),

            innerTileView.topAnchor.constraint(equalTo: outerContainerView.topAnchor),
            innerTileView.leadingAnchor.constraint(equalTo: outerContainerView.leadingAnchor),
            innerTileView.trailingAnchor.constraint(equalTo: outerContainerView.trailingAnchor),
            innerTileView.bottomAnchor.constraint(equalTo: outerContainerView.bottomAnchor),

            stageNumberLabel.centerXAnchor.constraint(equalTo: innerTileView.centerXAnchor),
            stageNumberLabel.centerYAnchor.constraint(equalTo: innerTileView.centerYAnchor, constant: -4),

            completionBadgeView.topAnchor.constraint(equalTo: innerTileView.topAnchor, constant: 6),
            completionBadgeView.trailingAnchor.constraint(equalTo: innerTileView.trailingAnchor, constant: -6),
            completionBadgeView.widthAnchor.constraint(equalToConstant: 24),
            completionBadgeView.heightAnchor.constraint(equalToConstant: 24),

            completionIconView.centerXAnchor.constraint(equalTo: completionBadgeView.centerXAnchor),
            completionIconView.centerYAnchor.constraint(equalTo: completionBadgeView.centerYAnchor),
            completionIconView.widthAnchor.constraint(equalToConstant: 14),
            completionIconView.heightAnchor.constraint(equalToConstant: 14),

            difficultyIndicatorView.leadingAnchor.constraint(equalTo: innerTileView.leadingAnchor, constant: 12),
            difficultyIndicatorView.trailingAnchor.constraint(equalTo: innerTileView.trailingAnchor, constant: -12),
            difficultyIndicatorView.bottomAnchor.constraint(equalTo: innerTileView.bottomAnchor, constant: -10),
            difficultyIndicatorView.heightAnchor.constraint(equalToConstant: 4),

            lockOverlayView.topAnchor.constraint(equalTo: innerTileView.topAnchor),
            lockOverlayView.leadingAnchor.constraint(equalTo: innerTileView.leadingAnchor),
            lockOverlayView.trailingAnchor.constraint(equalTo: innerTileView.trailingAnchor),
            lockOverlayView.bottomAnchor.constraint(equalTo: innerTileView.bottomAnchor),

            lockSymbolView.centerXAnchor.constraint(equalTo: lockOverlayView.centerXAnchor),
            lockSymbolView.centerYAnchor.constraint(equalTo: lockOverlayView.centerYAnchor),
            lockSymbolView.widthAnchor.constraint(equalToConstant: 28),
            lockSymbolView.heightAnchor.constraint(equalToConstant: 28)
        ])
    }

    func configureWithStageData(stageIndex: Int, unlocked: Bool, completed: Bool) {
        stageNumberLabel.text = "\(stageIndex)"

        // Set difficulty color based on stage range
        if stageIndex <= 10 {
            difficultyIndicatorView.backgroundColor = JadeChromaPalette.emeraldAccent
        } else if stageIndex <= 20 {
            difficultyIndicatorView.backgroundColor = JadeChromaPalette.goldAccent
        } else if stageIndex <= 30 {
            difficultyIndicatorView.backgroundColor = JadeChromaPalette.crimsonAccent
        } else {
            // Master levels 31-48: purple/magenta for highest difficulty
            difficultyIndicatorView.backgroundColor = UIColor(red: 0.6, green: 0.2, blue: 0.8, alpha: 1.0)
        }

        // Completed state
        if completed {
            innerTileView.layer.borderColor = JadeChromaPalette.emeraldAccent.cgColor
            innerTileView.layer.borderWidth = 3
            completionBadgeView.isHidden = false
            stageNumberLabel.textColor = JadeChromaPalette.jadeTertiary
        } else {
            innerTileView.layer.borderColor = JadeChromaPalette.tileShadow.cgColor
            innerTileView.layer.borderWidth = 2
            completionBadgeView.isHidden = true
            stageNumberLabel.textColor = JadeChromaPalette.jadeTertiary
        }

        // Locked state
        lockOverlayView.isHidden = unlocked
        stageNumberLabel.alpha = unlocked ? 1.0 : 0.4
        difficultyIndicatorView.alpha = unlocked ? 1.0 : 0.3
    }

    func performLockedShakeAnimation() {
        let animation = CAKeyframeAnimation(keyPath: "transform.translation.x")
        animation.timingFunction = CAMediaTimingFunction(name: .linear)
        animation.duration = 0.4
        animation.values = [-8, 8, -6, 6, -4, 4, -2, 2, 0]
        innerTileView.layer.add(animation, forKey: "shake")
    }

    override var isHighlighted: Bool {
        didSet {
            UIView.animate(withDuration: 0.1) {
                self.outerContainerView.transform = self.isHighlighted ? CGAffineTransform(scaleX: 0.95, y: 0.95) : .identity
                self.outerContainerView.layer.shadowOpacity = self.isHighlighted ? 0.15 : 0.3
            }
        }
    }
}
