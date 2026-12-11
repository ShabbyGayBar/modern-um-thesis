#import "@preview/hallon:0.1.3" as hallon
#import "@preview/i-figured:0.2.4"
#import "@preview/numbly:0.1.0": numbly
#import "@preview/theorion:0.4.1": *
#import "../utils/numbering.typ": *
#import "../utils/page.typ": *

/// Set up main matter environment
///
/// -> content
#let mainmatter(
  /// Type of thesis
  ///
  /// -> "doctor" | "master" | "bachelor"
  doctype: "doctor",
  /// Language of the thesis
  ///
  /// -> "en" | "zh" | "pt"
  lang: "en",
  /// Enable double-sided printing; master's main matter starts on a right-hand page.
  ///
  /// -> bool
  double-sided: true,
  /// Add margins to the binding side for printing.
  ///
  /// -> bool
  print: true,
  /// -> content
  body,
) = {
  if doctype == "master" and double-sided {
    // Keep any inserted blank page free of front-matter folios.
    set page(header: none, footer: none, numbering: none)
    pagebreak(weak: true, to: "odd")
  }
  set page(numbering: "1")
  counter(page).update(1)
  counter(heading).update(0)
  // Page number at center top, omitted at chapter/bib/appendix pages
  set page(
    margin: if not print {
      (top: 1.5in, bottom: 1in, left: 1in, right: 1in)
    } else if double-sided {
      (top: 1.5in, bottom: 1in, inside: 1.5in, outside: 1in)
    } else {
      (top: 1.5in, bottom: 1in, left: 1.5in, right: 1in)
    },
    header: context {
      if is-chapter-page() { none } else { h(1fr) + counter(page).display() + h(1fr) }
    },
    header-ascent: 36pt - 1em,
    footer: none,
    numbering: none,
  ) if doctype == "master"
  // Set chapter prefix
  set heading(numbering: numbly(
    pattern-heading-first-level(lang: lang, supplement: [Chapter]) + if doctype == "master" { ":" },
  ))
  // Set chapter supplement for identification in doc.typ
  show heading.where(level: 1): set heading(supplement: [Chapter])

  // Apply subfigure styles.
  show: hallon.style-figures.with(
    heading-levels: 1,
    heading-numbering: "1",
  )

  // i-figured settings
  show heading: i-figured.reset-counters
  show math.equation: i-figured.show-equation

  // Theorem environment setup
  show: show-theorion
  set-inherited-levels(1)
  set-theorion-numbering("1.1")

  body
}
