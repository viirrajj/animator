# Animator

A browser based drawing animator built with Gleam. Write a `draw` function and watch its paths animate on the canvas.

## Features

- Animated lines with play, pause, reverse, reset, speed, and shape controls
- Quadratic curves, circles, expanding spirals, and a stylized JOHN DENERO wordmark
- Six selectable colors for the extended shapes
- Built-in examples including `nebula_spiral`, `koch_iceflake`, and `john_denero`
- Browser saved drawings and canvas-only WebM recording

## Run locally

```sh
gleam deps download
gleam dev
```

## Publish with GitHub Pages

The workflow in `.github/workflows/pages.yml` builds the JavaScript app and deploys it to Pages after pushes to `main` or `master`. In repository settings, select **Settings → Pages → Build and deployment → GitHub Actions**.

The published app URL is <https://viirrajj.github.io/animator/>.
