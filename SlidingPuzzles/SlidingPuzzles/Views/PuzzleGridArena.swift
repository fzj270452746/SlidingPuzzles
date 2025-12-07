//
//  PuzzleGridArena.swift
//  SlidingPuzzles
//
//  The main game board view with tiles and directional controls
//

import UIKit

protocol PuzzleGridArenaDelegate: AnyObject {
    func arenaDidCompleteTileSlide(_ arena: PuzzleGridArena, movements: Int)
    func arenaDidAchieveVictory(_ arena: PuzzleGridArena)
}

class PuzzleGridArena: UIView, DirectionalArrowDelegate {

    // MARK: - Properties
    weak var arenaDelegate: PuzzleGridArenaDelegate?

    private var currentBlueprint: PuzzleStageBlueprint?
    private var gridSnapshot: PuzzleGridSnapshot?

    private var tileRenderers: [[CeramicTileRenderer]] = []
    private var leftArrows: [DirectionalArrowControl] = []
    private var rightArrows: [DirectionalArrowControl] = []
    private var topArrows: [DirectionalArrowControl] = []
    private var bottomArrows: [DirectionalArrowControl] = []

    private let gridContainerView = UIView()
    private let leftArrowColumn = UIStackView()
    private let rightArrowColumn = UIStackView()
    private let topArrowRow = UIStackView()
    private let bottomArrowRow = UIStackView()

    private var cellDimension: CGFloat = 60
    private var arrowDimension: CGFloat = 36
    private var isAnimatingSlide = false
    private var activeConstraints: [NSLayoutConstraint] = []

    // MARK: - Initialization
    override init(frame: CGRect) {
        super.init(frame: frame)
        configureBaseAppearance()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configureBaseAppearance()
    }

    // MARK: - Configuration
    private func configureBaseAppearance() {
        backgroundColor = .clear

        // Grid container
        gridContainerView.backgroundColor = JadeChromaPalette.feltGreen
        gridContainerView.layer.cornerRadius = LayoutMetrics.cornerRadiusMedium
        gridContainerView.layer.borderWidth = 3
        gridContainerView.layer.borderColor = JadeChromaPalette.jadeTertiary.cgColor
        gridContainerView.clipsToBounds = false  // Allow tile animations to extend outside
        addSubview(gridContainerView)

        // Arrow stacks
        configureArrowStack(leftArrowColumn, axis: .vertical)
        configureArrowStack(rightArrowColumn, axis: .vertical)
        configureArrowStack(topArrowRow, axis: .horizontal)
        configureArrowStack(bottomArrowRow, axis: .horizontal)

        addSubview(leftArrowColumn)
        addSubview(rightArrowColumn)
        addSubview(topArrowRow)
        addSubview(bottomArrowRow)
    }

    private func configureArrowStack(_ stack: UIStackView, axis: NSLayoutConstraint.Axis) {
        stack.axis = axis
        stack.distribution = .equalSpacing
        stack.alignment = .center
        stack.spacing = 4
    }

    // MARK: - Public Methods
    func initializeWithBlueprint(_ blueprint: PuzzleStageBlueprint) {
        currentBlueprint = blueprint
        gridSnapshot = PuzzleGridSnapshot(fromBlueprint: blueprint)

        clearExistingComponents()
        computeCellDimensions()
        constructTileGrid()
        constructDirectionalArrows()
        arrangeLayoutConstraints()
        synchronizeTileDisplay()
    }

    func resetToInitialArrangement() {
        guard let blueprint = currentBlueprint else { return }
        gridSnapshot = PuzzleGridSnapshot(fromBlueprint: blueprint)
        synchronizeTileDisplay()

        for row in tileRenderers {
            for tile in row where tile.tileVariant.isOccupied {
                tile.performArrivalAnimation()
            }
        }
    }

    // MARK: - Private Methods
    private func clearExistingComponents() {
        tileRenderers.forEach { row in row.forEach { $0.removeFromSuperview() } }
        tileRenderers.removeAll()

        leftArrows.forEach { $0.removeFromSuperview() }
        rightArrows.forEach { $0.removeFromSuperview() }
        topArrows.forEach { $0.removeFromSuperview() }
        bottomArrows.forEach { $0.removeFromSuperview() }

        leftArrows.removeAll()
        rightArrows.removeAll()
        topArrows.removeAll()
        bottomArrows.removeAll()

        leftArrowColumn.arrangedSubviews.forEach { $0.removeFromSuperview() }
        rightArrowColumn.arrangedSubviews.forEach { $0.removeFromSuperview() }
        topArrowRow.arrangedSubviews.forEach { $0.removeFromSuperview() }
        bottomArrowRow.arrangedSubviews.forEach { $0.removeFromSuperview() }
    }

    private func computeCellDimensions() {
        guard let blueprint = currentBlueprint else { return }

        let availableWidth = bounds.width - arrowDimension * 2 - LayoutMetrics.paddingStandard * 4
        let availableHeight = bounds.height - arrowDimension * 2 - LayoutMetrics.paddingStandard * 4

        let maxCellByWidth = availableWidth / CGFloat(blueprint.gridColumnCount)
        let maxCellByHeight = availableHeight / CGFloat(blueprint.gridRowCount)

        cellDimension = min(maxCellByWidth, maxCellByHeight, 80)
        arrowDimension = min(cellDimension * 0.5, 36)
    }

    private func constructTileGrid() {
        guard let blueprint = currentBlueprint else { return }

        for row in 0..<blueprint.gridRowCount {
            var rowTiles: [CeramicTileRenderer] = []
            for col in 0..<blueprint.gridColumnCount {
                let tileRenderer = CeramicTileRenderer()
                tileRenderer.gridPosition = (row, col)
                gridContainerView.addSubview(tileRenderer)
                rowTiles.append(tileRenderer)
            }
            tileRenderers.append(rowTiles)
        }
    }

    private func constructDirectionalArrows() {
        guard let blueprint = currentBlueprint else { return }

        // Left arrows (pointing right, slide row right)
        for row in 0..<blueprint.gridRowCount {
            let arrow = DirectionalArrowControl(vector: .starboard, lineIndex: row)
            arrow.arrowDelegate = self
            leftArrows.append(arrow)
            leftArrowColumn.addArrangedSubview(arrow)
        }

        // Right arrows (pointing left, slide row left)
        for row in 0..<blueprint.gridRowCount {
            let arrow = DirectionalArrowControl(vector: .portside, lineIndex: row)
            arrow.arrowDelegate = self
            rightArrows.append(arrow)
            rightArrowColumn.addArrangedSubview(arrow)
        }

        // Top arrows (pointing down, slide column down)
        for col in 0..<blueprint.gridColumnCount {
            let arrow = DirectionalArrowControl(vector: .descend, lineIndex: col)
            arrow.arrowDelegate = self
            topArrows.append(arrow)
            topArrowRow.addArrangedSubview(arrow)
        }

        // Bottom arrows (pointing up, slide column up)
        for col in 0..<blueprint.gridColumnCount {
            let arrow = DirectionalArrowControl(vector: .ascend, lineIndex: col)
            arrow.arrowDelegate = self
            bottomArrows.append(arrow)
            bottomArrowRow.addArrangedSubview(arrow)
        }
    }

    private func arrangeLayoutConstraints() {
        guard let blueprint = currentBlueprint else { return }

        // Remove all previous constraints
        NSLayoutConstraint.deactivate(activeConstraints)
        activeConstraints.removeAll()

        gridContainerView.translatesAutoresizingMaskIntoConstraints = false
        leftArrowColumn.translatesAutoresizingMaskIntoConstraints = false
        rightArrowColumn.translatesAutoresizingMaskIntoConstraints = false
        topArrowRow.translatesAutoresizingMaskIntoConstraints = false
        bottomArrowRow.translatesAutoresizingMaskIntoConstraints = false

        let gridWidth = CGFloat(blueprint.gridColumnCount) * cellDimension + LayoutMetrics.paddingCompact * 2
        let gridHeight = CGFloat(blueprint.gridRowCount) * cellDimension + LayoutMetrics.paddingCompact * 2

        let gridConstraints = [
            gridContainerView.centerXAnchor.constraint(equalTo: centerXAnchor),
            gridContainerView.centerYAnchor.constraint(equalTo: centerYAnchor),
            gridContainerView.widthAnchor.constraint(equalToConstant: gridWidth),
            gridContainerView.heightAnchor.constraint(equalToConstant: gridHeight),

            leftArrowColumn.trailingAnchor.constraint(equalTo: gridContainerView.leadingAnchor, constant: -LayoutMetrics.paddingCompact),
            leftArrowColumn.centerYAnchor.constraint(equalTo: gridContainerView.centerYAnchor),
            leftArrowColumn.heightAnchor.constraint(equalToConstant: CGFloat(blueprint.gridRowCount) * cellDimension),

            rightArrowColumn.leadingAnchor.constraint(equalTo: gridContainerView.trailingAnchor, constant: LayoutMetrics.paddingCompact),
            rightArrowColumn.centerYAnchor.constraint(equalTo: gridContainerView.centerYAnchor),
            rightArrowColumn.heightAnchor.constraint(equalToConstant: CGFloat(blueprint.gridRowCount) * cellDimension),

            topArrowRow.bottomAnchor.constraint(equalTo: gridContainerView.topAnchor, constant: -LayoutMetrics.paddingCompact),
            topArrowRow.centerXAnchor.constraint(equalTo: gridContainerView.centerXAnchor),
            topArrowRow.widthAnchor.constraint(equalToConstant: CGFloat(blueprint.gridColumnCount) * cellDimension),

            bottomArrowRow.topAnchor.constraint(equalTo: gridContainerView.bottomAnchor, constant: LayoutMetrics.paddingCompact),
            bottomArrowRow.centerXAnchor.constraint(equalTo: gridContainerView.centerXAnchor),
            bottomArrowRow.widthAnchor.constraint(equalToConstant: CGFloat(blueprint.gridColumnCount) * cellDimension)
        ]
        activeConstraints.append(contentsOf: gridConstraints)
        NSLayoutConstraint.activate(gridConstraints)

        // Set arrow sizes
        let allArrows = leftArrows + rightArrows + topArrows + bottomArrows
        for arrow in allArrows {
            arrow.translatesAutoresizingMaskIntoConstraints = false
            let arrowConstraints = [
                arrow.widthAnchor.constraint(equalToConstant: arrowDimension),
                arrow.heightAnchor.constraint(equalToConstant: arrowDimension)
            ]
            activeConstraints.append(contentsOf: arrowConstraints)
            NSLayoutConstraint.activate(arrowConstraints)
        }

        // Position tiles in grid
        for row in 0..<blueprint.gridRowCount {
            for col in 0..<blueprint.gridColumnCount {
                let tile = tileRenderers[row][col]
                tile.translatesAutoresizingMaskIntoConstraints = false

                let xOffset = LayoutMetrics.paddingCompact + CGFloat(col) * cellDimension
                let yOffset = LayoutMetrics.paddingCompact + CGFloat(row) * cellDimension

                let tileConstraints = [
                    tile.leadingAnchor.constraint(equalTo: gridContainerView.leadingAnchor, constant: xOffset),
                    tile.topAnchor.constraint(equalTo: gridContainerView.topAnchor, constant: yOffset),
                    tile.widthAnchor.constraint(equalToConstant: cellDimension),
                    tile.heightAnchor.constraint(equalToConstant: cellDimension)
                ]
                activeConstraints.append(contentsOf: tileConstraints)
                NSLayoutConstraint.activate(tileConstraints)
            }
        }
    }

    private func synchronizeTileDisplay(animated: Bool = false) {
        guard let snapshot = gridSnapshot else { return }

        CATransaction.begin()
        CATransaction.setDisableActions(true)

        for row in 0..<snapshot.rowCapacity {
            for col in 0..<snapshot.columnCapacity {
                let variant = snapshot.retrieveTileAt(row: row, column: col)
                let tile = tileRenderers[row][col]
                tile.transform = .identity
                tile.assignTileVariant(variant)
            }
        }

        CATransaction.commit()
    }

    // MARK: - DirectionalArrowDelegate
    func arrowControlActivated(_ control: DirectionalArrowControl) {
        guard !isAnimatingSlide, let snapshot = gridSnapshot, let blueprint = currentBlueprint else { return }

        isAnimatingSlide = true
        disableAllArrows()

        var movementCount = 0
        let animationDuration: TimeInterval = 0.25

        if control.slidingVector == .portside || control.slidingVector == .starboard {
            let movements = snapshot.performSlideInRow(control.lineIndex, vector: control.slidingVector)
            movementCount = movements.count
            animateHorizontalMovements(movements, row: control.lineIndex, duration: animationDuration) { [weak self] in
                self?.finalizeSlideAnimation(movementCount: movementCount, snapshot: snapshot, blueprint: blueprint)
            }
        } else {
            let movements = snapshot.performSlideInColumn(control.lineIndex, vector: control.slidingVector)
            movementCount = movements.count
            animateVerticalMovements(movements, column: control.lineIndex, duration: animationDuration) { [weak self] in
                self?.finalizeSlideAnimation(movementCount: movementCount, snapshot: snapshot, blueprint: blueprint)
            }
        }

        // If no movements, finalize immediately
        if movementCount == 0 {
            finalizeSlideAnimation(movementCount: 0, snapshot: snapshot, blueprint: blueprint)
        }
    }

    private func finalizeSlideAnimation(movementCount: Int, snapshot: PuzzleGridSnapshot, blueprint: PuzzleStageBlueprint) {
        synchronizeTileDisplay()

        isAnimatingSlide = false
        enableAllArrows()

        if movementCount > 0 {
            arenaDelegate?.arenaDidCompleteTileSlide(self, movements: 1)
        }

        if snapshot.matchesTargetArrangement(blueprint) {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
                self?.celebrateVictory()
            }
        }
    }

    private func animateHorizontalMovements(_ movements: [(fromCol: Int, toCol: Int, tile: CeramicTileVariant)], row: Int, duration: TimeInterval, completion: @escaping () -> Void) {
        guard !movements.isEmpty else {
            completion()
            return
        }

        // Simple approach: just sync display after a brief delay to show movement
        DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
            completion()
        }
    }

    private func animateVerticalMovements(_ movements: [(fromRow: Int, toRow: Int, tile: CeramicTileVariant)], column: Int, duration: TimeInterval, completion: @escaping () -> Void) {
        guard !movements.isEmpty else {
            completion()
            return
        }

        // Simple approach: just sync display after a brief delay to show movement
        DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
            completion()
        }
    }

    private func disableAllArrows() {
        let allArrows = leftArrows + rightArrows + topArrows + bottomArrows
        allArrows.forEach { $0.temporarilyDisable() }
    }

    private func enableAllArrows() {
        let allArrows = leftArrows + rightArrows + topArrows + bottomArrows
        allArrows.forEach { $0.reenableInteraction() }
    }

    private func celebrateVictory() {
        // Victory animation - scale bounce
        UIView.animate(withDuration: 0.15, animations: {
            self.gridContainerView.transform = CGAffineTransform(scaleX: 1.05, y: 1.05)
        }) { _ in
            UIView.animate(withDuration: 0.15) {
                self.gridContainerView.transform = .identity
            }
        }

        // Pulse all tiles
        for row in tileRenderers {
            for tile in row where tile.tileVariant.isOccupied {
                tile.performVictoryPulse()
            }
        }

        arenaDelegate?.arenaDidAchieveVictory(self)
    }
}
