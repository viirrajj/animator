//// Animator -- an application for program-generated drawings.

import builtins
import data.{type Drawing, Drawing}
import drawing
import editor
import examples
import errors
import gleam/int
import gleam/list
import gleam/result
import gleam/string
import lustre
import lustre/attribute as attr
import lustre/effect.{type Effect}
import lustre/element.{type Element}
import lustre/element/html
import lustre/event
import parser
import render
import shape.{type Path}

/// Your app's public address, once you've deployed it in Problem 13, such as
/// "https://your-username.github.io/animator/".
pub const public_url = "https://viirrajj.github.io/animator/"

/// Set to True if you would like your app's URL included in the course gallery.
pub const include_app_in_gallery = False

/// A link to your video from Problem 14, which anyone with the link can watch.
pub const video_url = ""

/// Set to True if you would like your video included in the course gallery.
pub const include_video_in_gallery = False

const default_code = "fn draw(shape_slider: Int) -> List(Path) {\n  [Path(Line(Point(0, 0), Point(100, 100)), 0, 10, 2)]\n}\n"


// ── Model ──────────────────────────────────────────────────────────────────────

pub type Model {
  Model(
    // The code in the editor.
    source: String,
    // Whether the code editor is shown.
    code_open: Bool,
    output: String,
    drawings: List(Drawing),
    current_name: String,
    shape_slider: Int,
    speed_slider: Int,
  )
}

pub type Msg {
  SetCode(String)
  SetShapeSlider(String)
  SetSpeedSlider(String)
  ChangeDrawing(String)
  AddDrawing
  ResetAnimation
  PlayAnimation
  PauseAnimation
  RecordDemo

  // Layout controls
  ToggleCode
}

// ── Init ───────────────────────────────────────────────────────────────────────

pub fn init(_flags: Nil) -> #(Model, Effect(Msg)) {
  let drawings = case data.load_library() {
    Ok(saved) if saved != [] -> saved
    _ -> list.map(examples.all, fn(example) {
      let #(name, source) = example
      Drawing(name, source)
    })
  }
  let current_name = case data.load_open() {
    Ok(name) -> case contains_drawing(drawings, name) {
      True -> name
      False -> first_drawing_name(drawings)
    }
    Error(_) -> first_drawing_name(drawings)
  }
  let source = source_for(drawings, current_name)
  let model = Model(
    source: source,
    code_open: True,
    output: "",
    drawings: drawings,
    current_name: current_name,
    shape_slider: 10,
    speed_slider: 10,
  )
  #(
    model,
    effect.batch([
      editor.mount(source, SetCode),
      effect.from(fn(dispatch) { dispatch(SetCode(source)) }),
      effect.from(fn(_) { render.set_speed(1.0) }),
    ]),
  )
}

// Parse and evaluate a draw function at the given shape-slider value, returning
// the rendered paths on success, or a human-readable message on failure.
fn run_source(shape_slider: Int, source: String) -> Result(List(Path), String) {
  case parser.parse_program(source, builtins.global_frame()) {
    Error(msg) -> Error(msg)
    Ok(program) ->
      drawing.try_draw(shape_slider, program)
      // Convert Error(EvalError) to Error(String) with a useful error message.
      |> result.map_error(errors.error_message)
  }
}

// ── Update ─────────────────────────────────────────────────────────────────────

pub fn update(model: Model, msg: Msg) -> #(Model, Effect(Msg)) {
  case msg {
    ToggleCode -> #(Model(..model, code_open: !model.code_open), effect.none())

    SetShapeSlider(value) -> {
      let slider = result.unwrap(int.parse(value), model.shape_slider)
      update(Model(..model, shape_slider: slider), SetCode(model.source))
    }

    SetSpeedSlider(value) -> {
      let slider = result.unwrap(int.parse(value), model.speed_slider)
      #(
        Model(..model, speed_slider: slider),
        effect.from(fn(_) { render.set_speed(int.to_float(slider) /. 10.0) }),
      )
    }

    ResetAnimation -> #(
      model,
      effect.from(fn(_) { render.reset_clock() }),
    )

    PlayAnimation -> #(
      Model(..model, speed_slider: 10),
      effect.from(fn(_) { render.set_speed(1.0) }),
    )

    PauseAnimation -> #(
      Model(..model, speed_slider: 0),
      effect.from(fn(_) { render.set_speed(0.0) }),
    )

    RecordDemo -> #(
      Model(..model, speed_slider: 10),
      effect.from(fn(_) {
        render.reset_clock()
        render.set_speed(1.0)
        render.record_canvas(8)
      }),
    )

    ChangeDrawing("__new_drawing__") -> add_drawing(model)

    ChangeDrawing(name) -> {
      let source = source_for(model.drawings, name)
      let _ = data.save_open(name)
      #(
        Model(..model, current_name: name, source: source, output: ""),
        effect.batch([
          editor.mount(source, SetCode),
          effect.from(fn(dispatch) { dispatch(SetCode(source)) }),
        ]),
      )
    }

    AddDrawing -> add_drawing(model)

    // After each keystroke in the editor, evaluate user code and report errors.
    SetCode(text) -> {
      let drawings = list.map(model.drawings, fn(d) {
        case d.name == model.current_name {
          True -> Drawing(d.name, text)
          False -> d
        }
      })
      let _ = data.save_library(drawings)
      case run_source(model.shape_slider, text) {
        // Parsed and evaluated: show the result.
        Ok(paths) -> #(
          Model(..model, output: int.to_string(list.length(paths)) <> " paths", source: text, drawings: drawings),
          effect.from(fn(_) {
            render.reset_clock()
            render.set_drawing(render_paths(paths, 0, []))
          }),
        )
        // Broken (parse or evaluation): show the error.
        Error(msg) -> #(
          Model(..model, output: msg, source: text, drawings: drawings),
          effect.from(fn(_) { render.set_drawing([]) }),
        )
      }
    }
  }
}

// ── View ──────────────────────────────────────────────────────────────────
//
// Two side-by-side panes: the code editor on the left and its rendered output on
// the right. The code column can be hidden to expand the right pane.

pub fn view(model: Model) -> Element(Msg) {
  let app_class = case model.code_open {
    True -> "app"
    False -> "app code-hidden"
  }
  // The code column still exists even when hidden (CSS collapses it) so the
  // mounted CodeMirror editor keeps its state across show/hide.
  html.div([attr.class(app_class)], [
    html.div([attr.class("code-col")], [
      editor.view_panel(ToggleCode),
    ]),
    view_anim(model),
  ])
}

fn view_anim(model: Model) -> Element(Msg) {
  html.div([attr.class("canvas-area")], [
    view_reveal_code(model),
    view_library(model),
    html.canvas([attr.id("animation-canvas"), attr.class("canvas")]),
    html.div([attr.class("control-panel")], [
      html.label([], [html.text("Shapes"), html.input([
        attr.type_("range"), attr.min("0"), attr.max("100"), attr.step("1"),
        attr.value(int.to_string(model.shape_slider)),
        attr.attribute("data-test-id", "shape-slider"),
        event.on_input(SetShapeSlider),
      ])]),
      html.label([], [html.text("Speed"), html.input([
        attr.type_("range"), attr.min("-30"), attr.max("30"), attr.step("1"),
        attr.value(int.to_string(model.speed_slider)),
        attr.attribute("data-test-id", "speed-slider"),
        event.on_input(SetSpeedSlider),
      ])]),
      html.button([attr.class("icon-btn"), event.on_click(PlayAnimation)], [html.text("▶")]),
      html.button([attr.class("icon-btn"), event.on_click(PauseAnimation)], [html.text("Ⅱ")]),
      html.button([attr.class("icon-btn"), event.on_click(ResetAnimation)], [html.text("↺")]),
      html.button([
        attr.class("icon-btn"),
        attr.attribute("title", "Record an 8 second canvas demo"),
        event.on_click(RecordDemo),
      ], [html.text("●")]),
    ]),
    html.pre([attr.class("output")], [html.text(model.output)]),
  ])
}

fn view_library(model: Model) -> Element(Msg) {
  html.div([attr.class("library-bar")], [
    html.label([], [html.text("Drawing"), html.select([
      attr.attribute("data-test-id", "drawing-select"),
      event.on_change(ChangeDrawing),
    ], list.append(list.map(model.drawings, fn(d) {
        html.option([
          attr.value(d.name),
          attr.selected(d.name == model.current_name),
        ], d.name)
      }), [html.option([attr.value("__new_drawing__")], "+ New drawing…")]))]),
    html.button([attr.class("icon-btn"), event.on_click(AddDrawing)], [html.text("＋")]),
  ])
}

fn add_drawing(model: Model) -> #(Model, Effect(Msg)) {
  let name = data.prompt_drawing_name()
  case string.trim(name) {
    "" -> #(model, effect.none())
    clean_name -> {
      let drawings = [Drawing(clean_name, default_code), ..model.drawings]
      let _ = data.save_library(drawings)
      let _ = data.save_open(clean_name)
      #(
        Model(..model, drawings: drawings, current_name: clean_name, source: default_code, output: ""),
        effect.batch([
          editor.mount(default_code, SetCode),
          effect.from(fn(dispatch) { dispatch(SetCode(default_code)) }),
        ]),
      )
    }
  }
}

fn render_paths(paths: List(Path), index: Int, acc: List(render.RenderPath)) -> List(render.RenderPath) {
  case paths {
    [] -> list.reverse(acc)
    [path, ..rest] -> {
      let color = default_color(index)
      let rendered = render.render_paths(path, color)
      render_paths(rest, index + 1, list.append(list.reverse(rendered), acc))
    }
  }
}

fn default_color(index: Int) -> String {
  case index % 6 {
    0 -> "#7dd3fc"
    1 -> "#f9a8d4"
    2 -> "#86efac"
    3 -> "#fcd34d"
    4 -> "#c4b5fd"
    _ -> "#fdba74"
  }
}

fn contains_drawing(drawings: List(Drawing), name: String) -> Bool {
  list.any(drawings, fn(d) { d.name == name })
}

fn first_drawing_name(drawings: List(Drawing)) -> String {
  case drawings {
    [Drawing(name, _), ..] -> name
    [] -> ""
  }
}

fn source_for(drawings: List(Drawing), name: String) -> String {
  case drawings {
    [] -> default_code
    [Drawing(drawing_name, source), ..rest] ->
      case drawing_name == name {
        True -> source
        False -> source_for(rest, name)
      }
  }
}

// The button that brings the code column back, overlaid on the top-left of the
// right pane. Nothing is rendered while the column is already showing (its own
// header holds the button that hides it).
fn view_reveal_code(model: Model) -> Element(Msg) {
  case model.code_open {
    True -> element.none()
    False ->
      html.button(
        [
          attr.class("icon-btn reveal-code"),
          attr.attribute("title", "Show code"),
          event.on_click(ToggleCode),
        ],
        [html.text("⟩")],
      )
  }
}

// ── Main ───────────────────────────────────────────────────────────────────────

pub fn main() -> Nil {
  let app = lustre.application(init, update, view)
  let assert Ok(_) = lustre.start(app, "#app", Nil)
  Nil
}
