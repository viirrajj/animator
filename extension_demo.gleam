fn draw(shape_slider: Int) -> List(Path) {
  loom(0, 12, shape_slider)
}

fn loom(i: Int, n: Int, shape_slider: Int) -> List(Path) {
  case i == n {
    True -> []
    False -> {
      let radius = 80 + i * 18
      let bend = shape_slider * 4 - 200 + i * 10
      [
        Path(
          Spiral(Point(0, 0), radius, 2 + i / 4, i % 6),
          i * 3 + 1,
          i * 3 + 17,
          2,
        ),
        Path(Circle(Point(0, 0), radius, i % 6), i * 3, i * 3 + 12, 2),
        Path(
          Curve(Point(0 - radius, 0), Point(0, bend), Point(radius, 0), i % 6),
          i * 3 + 3,
          i * 3 + 15,
          3,
        ),
        ..loom(i + 1, n, shape_slider)
      ]
    }
  }
}
