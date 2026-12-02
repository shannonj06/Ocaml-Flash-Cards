# Flip Side

Flip Side is a flashcard study app that runs entirely in the browser. You load a deck from a
CSV file, flip through the cards one at a time, and move each card to a "finished" pile as you
learn it. There is no server: the OCaml code is compiled to JavaScript with
[Js_of_ocaml](https://ocsigen.org/js_of_ocaml/), and the whole app is one static page.

Author: Shannon Aileen Jackman ([saj95](AUTHORS.md)).

## Features

- Load any flashcard deck from a local CSV file. Nothing is uploaded anywhere.
- **Flip** shows the other side of the current card (question or answer).
- **Next** moves the current card to the finished pile and shows the next question.
- **Restart** returns every card to the deck, reshuffles them, and clears the finished pile.
  It works at any time.
- A status line shows how many cards remain and how many are finished.
- When every card is finished, the card reads "You finished all the cards!" and Flip and
  Next are disabled.

## Getting started

### Prerequisites

Install OCaml and opam, then install the project's dependencies:

    opam install dune js_of_ocaml js_of_ocaml-ppx js_of_ocaml-lwt lwt lwt_ppx batteries csv

### Build

    dune build public/index.html

This produces a self-contained page at `_build/default/public/index.html`, with the compiled
JavaScript in `main.js` and the styles in `style.css` in the same folder.

### Run

Open `_build/default/public/index.html` in any modern browser. On Windows Subsystem for Linux
you can open it with:

    explorer.exe "$(wslpath -w _build/default/public/index.html)"

After each rebuild, reload the page to see the change.

## Using the app

1. Click **Choose a CSV deck** and select a deck file. The study buttons stay disabled until a
   deck loads.
2. Click **Flip** to see the other side of the current card.
3. Click **Next** when you are done with the card.
4. Click **Restart** at any time to reshuffle the whole deck and start over.

## Deck file format

A deck is a CSV file with no header row. Each row is one card: the question goes in the first
column and the answer goes in the second.

- Wrap a field in double quotes if it contains a comma or a line break.
- Double any quotation mark inside a quoted field, as in standard CSV.
- Answers may span several lines. Line breaks are shown as written.
- Every row must have exactly two columns. The deck must contain at least one card.

Example:

```csv
"What is the type of true?","bool"
"What does ""hello, world"" contain?","A comma, a space, and letters."
"What are the two sides of a flashcard?","Question
Answer"
```

Two sample decks are in [`decks/`](decks/):

- [`decks/basic.csv`](decks/basic.csv): three cards, including quoted commas and a multiline answer.
- [`decks/special.csv`](decks/special.csv): three cards with commas, quotation marks, and a multiline answer.

## Project layout

| Path | Contents |
| --- | --- |
| `lib/study.ml` | Core logic: parses a deck and tracks remaining, finished, and current-side state. Pure functions, no browser code. |
| `bin/main.ml` | Browser front end: connects the buttons and file picker to the study logic and updates the page. |
| `public/index.template.html` | Page layout. Dune copies it to `index.html` in the build output. |
| `public/style.css` | Styles for the page. |
| `public/dune` | Build rules that assemble the static page. |
| `bin/dune`, `lib/dune` | Build configuration for the browser executable and the study library. |
| `decks/` | Sample CSV decks. |
| `test/` | Test directory (see below). |

## Testing

The test directory exists, but `test/test_A4.ml` is currently empty, so `dune test` builds and
runs without checking anything. Tests for `lib/study.ml` (parsing, flipping, advancing,
restarting) are the main thing missing.

## Known gaps

- No license file yet. Until one is added, the code is all rights reserved by its author.
- `A4.opam` and `dune-project` still contain placeholder author, maintainer, and repository
  values.
