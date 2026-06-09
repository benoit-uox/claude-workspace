/// A coordinate on the battle grid (column/row).
class GridPos {
  final int x;
  final int y;

  const GridPos(this.x, this.y);

  int distanceTo(GridPos other) => (x - other.x).abs() + (y - other.y).abs();

  @override
  bool operator ==(Object other) =>
      other is GridPos && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(x, y);

  @override
  String toString() => '($x, $y)';
}
