//
//  SlidingVector.swift
//  SlidingPuzzles
//
//  Direction enumeration for tile movement
//

import Foundation

enum SlidingVector {
    case ascend    // up
    case descend   // down
    case portside  // left
    case starboard // right

    var rowDelta: Int {
        switch self {
        case .ascend: return -1
        case .descend: return 1
        case .portside, .starboard: return 0
        }
    }

    var columnDelta: Int {
        switch self {
        case .portside: return -1
        case .starboard: return 1
        case .ascend, .descend: return 0
        }
    }
}
