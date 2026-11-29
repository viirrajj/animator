//// The library of saved drawings. A drawing is a name and the source of its draw
//// function.

import gleam/dynamic/decode
import gleam/json
import gleam/result

// ── localStorage (data_ffi.mjs) ───────────────────────────────────────────────

/// The string stored in localStorage under key, or an Error if there isn't one.
@external(javascript, "./data_ffi.mjs", "storageGet")
pub fn storage_get(key: String) -> Result(String, Nil)

/// Store value in localStorage under key, replacing anything already there. If that
/// isn't possible, this logs the reason to the browser console.
@external(javascript, "./data_ffi.mjs", "storageSet")
pub fn storage_set(key: String, value: String) -> Nil

// ── The new-drawing prompt (data_ffi.mjs) ─────────────────────────────────────

/// Prompt the user to name a new drawing; "" (empty string) means they
/// cancelled or left it blank.
@external(javascript, "./data_ffi.mjs", "promptDrawingName")
pub fn prompt_drawing_name() -> String

pub type Drawing {
  Drawing(name: String, source: String)
}

const library_key = "animator-library-v1"
const open_key = "animator-open-v1"

pub fn load_library() -> Result(List(Drawing), Nil) {
  use raw <- result.try(storage_get(library_key))
  case json.parse(raw, decode.list(of: drawing_decoder())) {
    Ok(drawings) -> Ok(drawings)
    Error(_) -> Error(Nil)
  }
}

pub fn save_library(drawings: List(Drawing)) -> Nil {
  let encoded = json.array(drawings, fn(drawing) {
    json.object([
      #("name", json.string(drawing.name)),
      #("source", json.string(drawing.source)),
    ])
  })
  storage_set(library_key, json.to_string(encoded))
}

fn drawing_decoder() -> decode.Decoder(Drawing) {
  use name <- decode.field("name", decode.string)
  use source <- decode.field("source", decode.string)
  decode.success(Drawing(name, source))
}

pub fn load_open() -> Result(String, Nil) {
  storage_get(open_key)
}

pub fn save_open(name: String) -> Nil {
  storage_set(open_key, name)
}
