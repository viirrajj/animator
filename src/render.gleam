//// Convert each shape into a list of points called a RenderPath.

import gleam/int
import gleam/list
import shape.{type Path, type Point, Circle, Curve, JohnDeNero, Line, Point, Spiral}

/// One path as canvas.mjs setDrawing consumes it (field by field): the
/// polyline, stroke colour/width, and the start and end times (in tenths of a second)
/// between which the reveal runs — so the renderer's clock needs no shape
/// knowledge.
pub type RenderPath {
  RenderPath(
    points: List(Point),
    thickness: Float,
    color: String,
    start: Float,
    end: Float,
  )
}

// ── The canvas (canvas.mjs) ───────────────────────────────────────────────────

/// Replace the drawing being animated in the page's
/// `<canvas id="animation-canvas">` element. If that element doesn't appear within
/// about 10 seconds, this logs an error to the browser console. This keeps the
/// current time, so a drawing that replaces a finished one appears complete. To
/// animate it from the start, also call reset_clock.
@external(javascript, "./canvas.mjs", "setDrawing")
pub fn set_drawing(paths: List(RenderPath)) -> Nil

/// Set the animation's speed, as a multiple of its normal speed: 1.0 is normal and
/// is where it starts, 0.0 pauses, and a negative rate plays it backward.
/// Time stops at the start of the drawing and when its last path finishes, so
/// playing a finished drawing again takes a call to reset_clock.
@external(javascript, "./canvas.mjs", "setSpeed")
pub fn set_speed(rate: Float) -> Nil

/// Jump the animation back to its start, where the canvas is empty.
@external(javascript, "./canvas.mjs", "resetClock")
pub fn reset_clock() -> Nil

/// Record the visible canvas for the requested number of seconds and download it.
@external(javascript, "./canvas.mjs", "recordCanvas")
pub fn record_canvas(seconds: Int) -> Nil

pub fn render_path(path: Path, color: String) -> RenderPath {
  case path.shape {
    Line(a, b) ->
      RenderPath([a, b], path.thickness, color, path.start, path.end)
    Curve(a, c, b, palette) ->
      RenderPath(
        curve_points(a, c, b),
        path.thickness,
        palette_color(palette),
        path.start,
        path.end,
      )
    Circle(center, radius, palette) ->
      RenderPath(
        circle_points(center, radius),
        path.thickness,
        palette_color(palette),
        path.start,
        path.end,
      )
    Spiral(center, radius, turns, palette) ->
      RenderPath(
        spiral_points(center, radius, turns),
        path.thickness,
        palette_color(palette),
        path.start,
        path.end,
      )
    JohnDeNero(_, _, palette) ->
      RenderPath([], path.thickness, palette_color(palette), path.start, path.end)
  }
}

/// Expand the fixed wordmark into independently animated pen strokes.
pub fn render_paths(path: Path, color: String) -> List(RenderPath) {
  case path.shape {
    JohnDeNero(center, scale, palette) -> {
      let strokes = wordmark_strokes(center, scale)
      wordmark_render_paths(strokes, 0, list.length(strokes), path, palette_color(palette), [])
      |> list.reverse
    }
    _ -> [render_path(path, color)]
  }
}

fn wordmark_render_paths(
  strokes: List(List(Point)),
  index: Int,
  total: Int,
  path: Path,
  color: String,
  reversed: List(RenderPath),
) -> List(RenderPath) {
  case strokes {
    [] -> reversed
    [points, ..rest] -> {
      let duration = case path.end >. path.start {
        True -> path.end -. path.start
        False -> 0.0
      }
      let start = path.start +. duration *. int.to_float(index) /. int.to_float(total)
      let end = path.start +. duration *. int.to_float(index + 1) /. int.to_float(total)
      wordmark_render_paths(
        rest,
        index + 1,
        total,
        path,
        color,
        [RenderPath(points, path.thickness, color, start, end), ..reversed],
      )
    }
  }
}

fn wordmark_strokes(center: Point, scale: Float) -> List(List(Point)) {
  wordmark_glyphs(0, center, scale, [])
}

fn wordmark_glyphs(
  index: Int,
  center: Point,
  scale: Float,
  reversed: List(List(Point)),
) -> List(List(Point)) {
  case index == 11 {
    True -> {
      let decoration = [
        [Point(center.x -. 260.0 *. scale, center.y +. 52.0 *. scale), Point(center.x +. 260.0 *. scale, center.y +. 52.0 *. scale)],
        [Point(center.x -. 260.0 *. scale, center.y +. 52.0 *. scale), Point(center.x -. 236.0 *. scale, center.y +. 38.0 *. scale)],
        [Point(center.x +. 260.0 *. scale, center.y +. 52.0 *. scale), Point(center.x +. 236.0 *. scale, center.y +. 38.0 *. scale)],
      ]
      list.append(list.reverse(reversed), decoration)
    }
    False -> {
      let offset = int.to_float(index * 52 - 280) *. scale
      let glyph = list.map(glyph_segments(index), fn(stroke) {
        list.map(stroke, fn(pair) {
          let #(x, y) = pair
          Point(center.x +. offset +. x *. scale, center.y +. y *. scale)
        })
      })
      wordmark_glyphs(index + 1, center, scale, list.append(list.reverse(glyph), reversed))
    }
  }
}

/// Single-stroke block lettering for JOHN DENERO. The empty fifth slot is a word space.
fn glyph_segments(index: Int) -> List(List(#(Float, Float))) {
  case index {
    0 -> [[#(0.0, -34.0), #(40.0, -34.0), #(40.0, 18.0), #(30.0, 34.0), #(10.0, 34.0), #(0.0, 24.0)]] // J
    1 -> [[#(10.0, -34.0), #(30.0, -34.0), #(40.0, -24.0), #(40.0, 24.0), #(30.0, 34.0), #(10.0, 34.0), #(0.0, 24.0), #(0.0, -24.0), #(10.0, -34.0)]] // O
    2 -> [
      [#(0.0, -34.0), #(10.0, -34.0), #(10.0, 34.0), #(0.0, 34.0), #(0.0, -34.0)],
      [#(30.0, -34.0), #(40.0, -34.0), #(40.0, 34.0), #(30.0, 34.0), #(30.0, -34.0)],
      [#(10.0, -5.0), #(30.0, -5.0), #(30.0, 5.0), #(10.0, 5.0), #(10.0, -5.0)],
    ] // H: bold block strokes so the uprights and crossbar read clearly.
    3 -> [[#(0.0, 34.0), #(0.0, -34.0), #(40.0, 34.0), #(40.0, -34.0)]] // N
    5 -> [[#(0.0, 34.0), #(0.0, -34.0), #(20.0, -34.0), #(40.0, -20.0), #(40.0, 20.0), #(20.0, 34.0), #(0.0, 34.0)]] // D
    6 -> [[#(40.0, -34.0), #(0.0, -34.0), #(0.0, 34.0), #(40.0, 34.0)], [#(0.0, 0.0), #(30.0, 0.0)]] // E
    7 -> [[#(0.0, 34.0), #(0.0, -34.0), #(40.0, 34.0), #(40.0, -34.0)]] // N
    8 -> [[#(40.0, -34.0), #(0.0, -34.0), #(0.0, 34.0), #(40.0, 34.0)], [#(0.0, 0.0), #(30.0, 0.0)]] // E
    9 -> [[#(0.0, 34.0), #(0.0, -34.0), #(40.0, -34.0), #(40.0, -8.0), #(28.0, 0.0), #(0.0, 0.0)], [#(18.0, 0.0), #(40.0, 34.0)]] // R
    10 -> [[#(10.0, -34.0), #(30.0, -34.0), #(40.0, -24.0), #(40.0, 24.0), #(30.0, 34.0), #(10.0, 34.0), #(0.0, 24.0), #(0.0, -24.0), #(10.0, -34.0)]] // O
    _ -> []
  }
}

fn curve_points(a: Point, c: Point, b: Point) -> List(Point) {
  let samples = int.range(0, 41, [], fn(acc, i) { [i, ..acc] }) |> list.reverse
  list.map(samples, fn(i) {
    let t = int.to_float(i) /. 40.0
    let u = 1.0 -. t
    Point(
      u *. u *. a.x +. 2.0 *. u *. t *. c.x +. t *. t *. b.x,
      u *. u *. a.y +. 2.0 *. u *. t *. c.y +. t *. t *. b.y,
    )
  })
}

fn circle_points(center: Point, radius: Float) -> List(Point) {
  let unit = [
    #(1.0, 0.0), #(0.924, 0.383), #(0.707, 0.707), #(0.383, 0.924),
    #(0.0, 1.0), #(-0.383, 0.924), #(-0.707, 0.707), #(-0.924, 0.383),
    #(-1.0, 0.0), #(-0.924, -0.383), #(-0.707, -0.707), #(-0.383, -0.924),
    #(0.0, -1.0), #(0.383, -0.924), #(0.707, -0.707), #(0.924, -0.383),
    #(1.0, 0.0),
  ]
  list.map(unit, fn(pair) {
    let #(x, y) = pair
    Point(center.x +. radius *. x, center.y +. radius *. y)
  })
}

/// Sample an Archimedean spiral: it starts near the center and expands evenly
/// with each turn. Keep the sample count bounded even for unusually large input.
fn spiral_points(center: Point, radius: Float, turns: Int) -> List(Point) {
  let direction = case turns < 0 {
    True -> -1
    False -> 1
  }
  let turn_count = case int.absolute_value(turns) > 12 {
    True -> 12
    False -> int.absolute_value(turns)
  }
  let segments = case turn_count * 24 {
    0 -> 1
    n -> n
  }
  spiral_samples(0, segments, center, radius, direction, 1.0, 0.0, [])
  |> list.reverse
}

fn spiral_samples(
  i: Int,
  segments: Int,
  center: Point,
  radius: Float,
  direction: Int,
  dir_x: Float,
  dir_y: Float,
  reversed: List(Point),
) -> List(Point) {
  let progress = int.to_float(i) /. int.to_float(segments)
  let distance = radius *. progress
  let point = Point(center.x +. distance *. dir_x, center.y +. distance *. dir_y)
  let next_points = [point, ..reversed]
  case i == segments {
    True -> next_points
    False -> {
      // A 15 degree rotation yields 24 samples per revolution and avoids a
      // dependency on platform-specific trigonometric APIs.
      let sin_step = 0.258819045 *. int.to_float(direction)
      let next_x = dir_x *. 0.965925826 -. dir_y *. sin_step
      let next_y = dir_x *. sin_step +. dir_y *. 0.965925826
      spiral_samples(
        i + 1,
        segments,
        center,
        radius,
        direction,
        next_x,
        next_y,
        next_points,
      )
    }
  }
}

fn palette_color(index: Int) -> String {
  case int.absolute_value(index) % 6 {
    0 -> "#7dd3fc"
    1 -> "#f9a8d4"
    2 -> "#86efac"
    3 -> "#fcd34d"
    4 -> "#c4b5fd"
    _ -> "#fdba74"
  }
}
