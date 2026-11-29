//// The drawings that a browser with no saved library starts with: each one's
//// name and source.

pub const all = [
  #(
    "fan",
    "fn draw(shape_slider: Int) -> List(Path) {
  fan(30, Point(-200, -200))
}

fn fan(n: Int, start: Point) -> List(Path) {
  case n > 0 {
    True -> [Path(Line(start, Point(n * 10, 200)), 0, 30, 3), ..fan(n - 1, start)]
    False -> []
  }
}
",
  ),
  #(
    "square_spiral",
    "fn draw(shape_slider: Int) -> List(Path) {
  let turns = 20 + shape_slider / 4
  spiral(Point(0, 0), Point(1, 0), 0, turns)
}

fn spiral(p: Point, d: Point, i: Int, n: Int) -> List(Path) {
  case i == n {
    True -> []
    False -> {
      let len = { i / 2 + 1 } * 24
      let q = Point(p.x + d.x * len, p.y + d.y * len)
      [
        Path(Line(p, q), i * 3, i * 3 + 3, 3),
        ..spiral(q, Point(0 - d.y, d.x), i + 1, n)
      ]
    }
  }
}
",
  ),
  #(
    "string_art",
    "fn draw(shape_slider: Int) -> List(Path) {
  let n = 8 + shape_slider / 10
  list.flatten([
    quadrant(1, 1, n, 0),
    quadrant(-1, 1, n, n + 1),
    quadrant(-1, -1, n, { n + 1 } * 2),
    quadrant(1, -1, n, { n + 1 } * 3),
  ])
}

fn quadrant(sx: Int, sy: Int, n: Int, base: Int) -> List(Path) {
  strings(0, sx, sy, n, base)
}

fn strings(i: Int, sx: Int, sy: Int, n: Int, base: Int) -> List(Path) {
  case i > n {
    True -> []
    False -> {
      let a = Point(sx * 420 * i / n, 0)
      let b = Point(0, sy * 420 * { n - i } / n)
      let t = { base + i } * 2
      [Path(Line(a, b), t, t + 8, 2), ..strings(i + 1, sx, sy, n, base)]
    }
  }
}
",
  ),
  #(
    "tree",
    "fn draw(shape_slider: Int) -> List(Path) {
  let depth = 4 + shape_slider / 20
  branch(Point(0, 420), Point(0, -220), 0, depth)
}

fn branch(p: Point, d: Point, level: Int, depth: Int) -> List(Path) {
  case level == depth {
    True -> []
    False -> {
      let q = Point(p.x + d.x, p.y + d.y)
      let left = Point({ d.x - d.y } / 2, { d.y + d.x } / 2)
      let right = Point({ d.x + d.y } / 2, { d.y - d.x } / 2)
      [
        Path(Line(p, q), level * 4, level * 4 + 4, depth - level),
        ..list.append(
          branch(q, left, level + 1, depth),
          branch(q, right, level + 1, depth),
        )
      ]
    }
  }
}
",
  ),
  #(
    "curve_orbit",
    "fn draw(shape_slider: Int) -> List(Path) {
  let bend = shape_slider * 4 - 200
  [
    Path(Circle(Point(0, 0), 120, 0), 0, 14, 4),
    Path(Circle(Point(0, 0), 230, 3), 8, 22, 3),
    Path(Curve(Point(-300, 0), Point(0, bend), Point(300, 0), 1), 0, 16, 5),
    Path(Curve(Point(300, 0), Point(0, 0 - bend), Point(-300, 0), 4), 12, 28, 5),
  ]
}
",
  ),
  #(
    "nebula_spiral",
    "fn draw(shape_slider: Int) -> List(Path) {
  let radius = 170 + shape_slider * 2
  let turns = 3 + shape_slider / 20
  let offset = 55 + shape_slider / 5
  [
    Path(Spiral(Point(0, 0), radius, turns, 0), 0, 42, 6),
    Path(Spiral(Point(0, 0), radius - 42, 0 - turns, 2), 5, 47, 4),
    Path(Spiral(Point(0 - offset, 0 - offset / 2), radius / 2, turns + 1, 4), 10, 52, 3),
    Path(Spiral(Point(offset, offset / 2), radius / 2, 0 - turns - 1, 1), 15, 57, 3),
    Path(Circle(Point(0, 0), 34 + shape_slider / 6, 3), 0, 12, 5),
    Path(Circle(Point(0, 0), 118 + shape_slider / 3, 5), 8, 24, 2),
    Path(Curve(Point(-430, 120), Point(0, -330), Point(430, 120), 5), 31, 51, 2),
    Path(Curve(Point(-430, -120), Point(0, 330), Point(430, -120), 1), 35, 55, 2),
    Path(Circle(Point(-300, -220), 9 + shape_slider / 8, 1), 42, 52, 3),
    Path(Circle(Point(300, 220), 9 + shape_slider / 8, 4), 46, 56, 3),
  ]
}
",
  ),
  #(
    "john_denero",
    "fn draw(shape_slider: Int) -> List(Path) {
  let scale = 1 + shape_slider / 250
  let palette = shape_slider / 17
  [
    Path(JohnDeNero(Point(0, -12), scale, palette), 0, 48, 6),
    Path(Curve(Point(-340, -132), Point(-300, -205), Point(-235, -132), palette + 1), 18, 34, 3),
    Path(Curve(Point(235, -132), Point(300, -205), Point(340, -132), palette + 4), 23, 39, 3),
    Path(Spiral(Point(-365, 155), 48 + shape_slider / 8, 2, palette + 2), 35, 53, 2),
    Path(Spiral(Point(365, 155), 48 + shape_slider / 8, 0 - 2, palette + 3), 40, 58, 2),
    Path(Circle(Point(-390, -160), 8 + shape_slider / 10, palette + 2), 27, 37, 3),
    Path(Circle(Point(390, -160), 8 + shape_slider / 10, palette + 5), 31, 41, 3),
  ]
}
",
  ),
  #(
    "phyllotaxis_bloom",
    "fn draw(shape_slider: Int) -> List(Path) {
  let count = 45 + shape_slider / 5
  seeds(0, count, 1000000, 0, shape_slider)
}

fn seeds(i: Int, count: Int, dx: Int, dy: Int, shape_slider: Int) -> List(Path) {
  case i == count {
    True -> [
      Path(Circle(Point(0, 0), 22 + shape_slider / 5, 2), 48, 60, 5),
      Path(Circle(Point(0, 0), 42 + shape_slider / 4, 4), 52, 64, 2),
    ]
    False -> {
      let radius = i * 6
      let center = Point(dx * radius / 1000000, dy * radius / 1000000)
      let size = 4 + i / 8 + shape_slider / 25
      let next_x = { 0 - dx * 737368 - dy * 675590 } / 1000000
      let next_y = { dx * 675590 - dy * 737368 } / 1000000
      [
        Path(Circle(center, size, i / 8), i, i + 7, 2),
        ..seeds(i + 1, count, next_x, next_y, shape_slider)
      ]
    }
  }
}
",
  ),
  #(
    "koch_iceflake",
    "fn draw(shape_slider: Int) -> List(Path) {
  let depth = 2 + shape_slider / 100
  list.append(
    list.append(
      koch(Point(-240, 140), Point(240, 140), depth, 0),
      koch(Point(240, 140), Point(0, -276), depth, 2),
    ),
    koch(Point(0, -276), Point(-240, 140), depth, 4),
  )
}

fn koch(a: Point, b: Point, depth: Int, palette: Int) -> List(Path) {
  case depth == 0 {
    True -> [Path(Line(a, b), 0, 54, 2)]
    False -> {
      let dx = b.x - a.x
      let dy = b.y - a.y
      let third_x = dx / 3
      let third_y = dy / 3
      let one = Point(a.x + third_x, a.y + third_y)
      let two = Point(a.x + dx * 2 / 3, a.y + dy * 2 / 3)
      let peak = Point(
        one.x + { third_x - third_y * 866 / 1000 } / 2,
        one.y + { third_x * 866 / 1000 + third_y } / 2,
      )
      list.append(
        list.append(
          list.append(
            koch(a, one, depth - 1, palette),
            koch(one, peak, depth - 1, palette + 1),
          ),
          koch(peak, two, depth - 1, palette + 2),
        ),
        koch(two, b, depth - 1, palette + 3),
      )
    }
  }
}
",
  ),
  #(
    "lissajous_loom",
    "fn draw(shape_slider: Int) -> List(Path) {
  let width = 210 + shape_slider
  let height = 150 + shape_slider / 2
  list.append(
    lissajous(width, height, 0, 0),
    lissajous(width - 35, height - 28, 3, 8),
  )
}

fn lissajous(w: Int, h: Int, palette: Int, delay: Int) -> List(Path) {
  [
    Path(Curve(Point(0, 0), Point(w / 2, h / 8), Point(w * 7 / 10, h), palette), delay, delay + 22, 4),
    Path(Curve(Point(w * 7 / 10, h), Point(w, h), Point(0 - w, 0), palette + 1), delay + 2, delay + 24, 4),
    Path(Curve(Point(0 - w, 0), Point(0 - w, 0 - h), Point(w * 7 / 10, 0 - h), palette + 2), delay + 4, delay + 26, 4),
    Path(Curve(Point(w * 7 / 10, 0 - h), Point(w / 2, 0 - h / 8), Point(0, 0), palette + 3), delay + 6, delay + 28, 4),
    Path(Curve(Point(0, 0), Point(0 - w / 2, h / 8), Point(0 - w * 7 / 10, h), palette + 4), delay + 8, delay + 30, 4),
    Path(Curve(Point(0 - w * 7 / 10, h), Point(0 - w, h), Point(w, 0), palette + 5), delay + 10, delay + 32, 4),
    Path(Curve(Point(w, 0), Point(w, 0 - h), Point(0 - w * 7 / 10, 0 - h), palette + 6), delay + 12, delay + 34, 4),
    Path(Curve(Point(0 - w * 7 / 10, 0 - h), Point(0 - w / 2, 0 - h / 8), Point(0, 0), palette + 7), delay + 14, delay + 36, 4),
  ]
}
",
  ),
  #(
    "orchid_mandala",
    "fn draw(shape_slider: Int) -> List(Path) {
  let radius = 260 + shape_slider * 2
  let base = 16 + shape_slider / 30
  list.flatten([
    petal(Point(0 - base, 0), Point(base, 0), Point(0, 0 - radius), 0, 0),
    petal(Point(0, 0 - base), Point(0, base), Point(radius, 0), 1, 5),
    petal(Point(0 - base, 0), Point(base, 0), Point(0, radius), 2, 10),
    petal(Point(0, 0 - base), Point(0, base), Point(0 - radius, 0), 3, 15),
    petal(Point(0 - base, base), Point(base, 0 - base), Point(0 - radius / 2, 0 - radius / 2), 4, 20),
    petal(Point(0 - base, 0 - base), Point(base, base), Point(radius / 2, 0 - radius / 2), 5, 25),
    petal(Point(0 - base, base), Point(base, 0 - base), Point(radius / 2, radius / 2), 0, 30),
    petal(Point(0 - base, 0 - base), Point(base, base), Point(0 - radius / 2, radius / 2), 2, 35),
    [
      Path(Circle(Point(0, 0), radius / 2, 1), 32, 48, 2),
      Path(Circle(Point(0, 0), radius / 4, 4), 38, 52, 3),
      Path(Spiral(Point(0, 0), radius / 6, 3, 5), 44, 58, 2),
    ],
  ])
}

fn petal(start: Point, end: Point, tip: Point, palette: Int, delay: Int) -> List(Path) {
  let inner = Point(tip.x / 2, tip.y / 2)
  [
    Path(Curve(start, tip, end, palette), delay, delay + 22, 3),
    Path(Curve(end, inner, start, palette + 1), delay + 3, delay + 25, 2),
  ]
}
",
  ),
  #(
    "coral_reef",
    "fn draw(shape_slider: Int) -> List(Path) {
  let depth = 4 + shape_slider / 100
  list.append(
    list.append(
      coral(Point(-210, 430), Point(0, -92), 0, depth, 1),
      coral(Point(210, 430), Point(0, -88), 0, depth, 4),
    ),
    [
      Path(Curve(Point(-420, 300), Point(0, 390), Point(420, 300), 2), 0, 18, 2),
      Path(Circle(Point(-340, 80), 9 + shape_slider / 12, 3), 30, 42, 3),
      Path(Circle(Point(330, -110), 7 + shape_slider / 14, 0), 34, 46, 3),
    ],
  )
}

fn coral(p: Point, d: Point, level: Int, depth: Int, palette: Int) -> List(Path) {
  let q = Point(p.x + d.x, p.y + d.y)
  case level == depth {
    True -> [Path(Circle(p, 5 + level, palette + level), level * 4, level * 4 + 10, 2)]
    False -> {
      let left = Point({ d.x * 2 - d.y } / 3, { d.y * 2 + d.x } / 3)
      let middle = Point(d.x * 2 / 3, d.y * 2 / 3)
      let right = Point({ d.x * 2 + d.y } / 3, { d.y * 2 - d.x } / 3)
      let control = Point(p.x + d.x / 2 - d.y / 5, p.y + d.y / 2 + d.x / 5)
      [
        Path(Curve(p, control, q, palette + level), level * 4, level * 4 + 9, 2),
        ..list.append(
          list.append(
            coral(q, left, level + 1, depth, palette + 1),
            coral(q, middle, level + 1, depth, palette + 2),
          ),
          coral(q, right, level + 1, depth, palette + 3),
        )
      ]
    }
  }
}
",
  ),
]
