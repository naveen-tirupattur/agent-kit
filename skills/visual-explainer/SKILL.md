---
name: visual-explainer
description: Generate a self-contained HTML page that explains a concept, code path, architecture or code change visually, with an SVG diagram and an optional step-through. Use when asked for a visual explanation, a diagram, an explainer page, or to show how something works.
---

# Visual explainer

The output is one HTML file that opens straight from disk and makes no
network requests: inline SVG, CSS and JavaScript only.

## Where to write

The path the user names; otherwise `./explainers/<slug>.html` in the current
repo. Do not commit it unless asked.

## Steps

1. **One question.** Write down the single question the page answers and who
   reads it (default: a developer new to this code). For code, read it first
   and collect the `path:line` references you will cite.
2. **Pick the form** that fits the question:
   - steps across components → numbered boxes and labelled arrows;
   - what contains what → nested boxes;
   - state changing over time → a step-through showing each state;
   - data being transformed → a pipeline with a real sample value at each stage;
   - two options → side by side.
3. **Start from the template.** Copy `assets/base.html` (in this skill's
   folder) to the output path. Fill in the title, the one-sentence answer,
   the SVG diagram with its caption, the steps, and "Where this lives".
4. **Step-through (optional).** Each step is a
   `<section class="step" data-step="N">`. SVG elements with
   `data-step="N"` (or a space-separated list, `"2 3"`) are highlighted while
   step N shows. Prev/Next buttons and arrow keys are built in. If one
   picture is enough, delete the steps block.
5. **Check.**
   - `grep -nE '(https?:)?//' <file>` and look at every hit. Only `<a href>`
     links (they load nothing until clicked) and plain text are allowed: no
     remote `src`, `href` on `<link>`, CSS `url()` or `@import`, whatever the
     quoting.
   - The real test is a browser, if one is available: load the page and step
     through every step with the network panel open. The only request is the
     page itself, and the console shows no errors.

## Rules

- One idea per page. At most about 7 boxes per diagram; label every arrow
  with what flows along it.
- Use real names and values from the code, not placeholders.
- The picture shows and the text explains: every diagram gets a one-sentence
  caption.
- Colors come from the template's CSS variables, so the page works in light
  and dark. Never rely on color alone: label or shape as well.
- Give each SVG a `<title>` for screen readers.
- Lay out for a desktop-width window.
