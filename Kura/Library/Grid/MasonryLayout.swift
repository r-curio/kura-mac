import CoreGraphics

/// Places cards into equal-width columns, each card going to the column that is
/// currently shortest (the leftmost one on a tie), so the columns end at similar heights.
///
/// It only decides which card goes in which column; each column is then drawn as its own
/// lazy stack, so only the cards on screen are built.
struct MasonryLayout: Equatable, Sendable {
    let columnCount: Int
    let columnWidth: CGFloat
    let spacing: CGFloat

    /// Fits as many columns of at least `minColumnWidth` as `availableWidth` allows, and at least one.
    init(availableWidth: CGFloat, minColumnWidth: CGFloat, spacing: CGFloat) {
        let width = max(0, availableWidth)
        let count = max(1, Int(((width + spacing) / (minColumnWidth + spacing)).rounded(.down)))
        self.columnCount = count
        self.spacing = spacing
        self.columnWidth = max(0, (width - spacing * CGFloat(count - 1)) / CGFloat(count))
    }

    /// The indices of the cards in each column, in order from top to bottom.
    /// `heights[i]` is card `i`'s height at `columnWidth`.
    func columns(forHeights heights: [CGFloat]) -> [[Int]] {
        var columns = Array(repeating: [Int](), count: columnCount)
        var bottoms = Array(repeating: CGFloat.zero, count: columnCount)
        for (index, height) in heights.enumerated() {
            var shortest = 0
            for column in 1..<columnCount where bottoms[column] < bottoms[shortest] {
                shortest = column
            }
            columns[shortest].append(index)
            bottoms[shortest] += (columns[shortest].count > 1 ? spacing : 0) + max(0, height)
        }
        return columns
    }

    /// The height of each column for `columns(forHeights:)`, cards and gaps included.
    func columnHeights(forHeights heights: [CGFloat]) -> [CGFloat] {
        columns(forHeights: heights).map { column in
            column.reduce(0) { $0 + max(0, heights[$1]) } + spacing * CGFloat(max(0, column.count - 1))
        }
    }
}
