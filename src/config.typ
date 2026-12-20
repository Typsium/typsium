// config.typ
// Lightweight single-context style-chain carrier replacing elembic's per-node overhead.

#let typsium-cfg-lbl = label("__typsium_cfg")

#let default-cfg = (
  element: (
    affect-layout: true,
    roman-oxidation: true,
    roman-charge: false,
    spaced-charge: false,
    radical-symbol: sym.bullet,
    negative-symbol: math.minus,
    positive-symbol: math.plus,
  ),
  group: (
    grow-brackets: false,
    affect-layout: false,
  ),
  arrow: (
    top: none,
    bottom: none,
    size: 100% + 2em,
  ),
  bond: (
    length: 0.5em,
    spacing: 0.15em,
    stroke: (thickness: 0.5pt),
    non-covalent-stroke: (thickness: 0.5pt, dash: ("dot",)),
  ),
  reaction: (
    plus-spacing: h(0.4em, weak: true),
    arrow-spacing: h(0.4em, weak: true),
    molecule-spacing: sym.space.nobreak,
    group-spacing-correction: h(-0.3em),
  ),
  molecule: (
    count-spacing: sym.space.nobreak,
    bond-spacing: h(0.1em),
  ),
  particle: (
    negative-symbol: math.minus,
    positive-symbol: math.plus,
    count-spacing: sym.space.nobreak,
  ),
)

#let read-cfg(title) = {
  if (
    type(title) == content
      and title.func() == metadata
      and type(title.value) == dictionary
      and title.value.at("__typsium_cfg", default: false)
  ) {
    title.value.data
  } else {
    default-cfg
  }
}

#let apply-cfg(section, overrides) = body => context {
  let outer-bib = bibliography.title
  [#context {
    let prev = read-cfg(bibliography.title)
    set bibliography(title: outer-bib)
    let next = prev
    next.insert(section, prev.at(section) + overrides)
    show typsium-cfg-lbl: set bibliography(title: metadata((__typsium_cfg: true, data: next)))
    body
  }#typsium-cfg-lbl]
}
