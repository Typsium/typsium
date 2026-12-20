#import "../utility.typ": is-default

#let reaction(
  children,
  plus-spacing: auto,
  arrow-spacing: auto,
  molecule-spacing: auto,
  group-spacing-correction: auto,
) = (
  kind: "reaction",
  children: children,
  plus-spacing: plus-spacing,
  arrow-spacing: arrow-spacing,
  molecule-spacing: molecule-spacing,
  group-spacing-correction: group-spacing-correction,
)

#let draw-reaction(it, cfg, render-fn) = {
  let r-cfg = cfg.reaction
  let plus-spacing = if it.plus-spacing == auto { r-cfg.plus-spacing } else { it.plus-spacing }
  let arrow-spacing = if it.arrow-spacing == auto { r-cfg.arrow-spacing } else { it.arrow-spacing }
  let molecule-spacing = if it.molecule-spacing == auto { r-cfg.molecule-spacing } else { it.molecule-spacing }
  let group-spacing-correction = if it.group-spacing-correction == auto {
    r-cfg.group-spacing-correction
  } else {
    it.group-spacing-correction
  }

  let last-kind = none
  for child in it.children {
    let child-kind = if type(child) == dictionary { child.at("kind", default: none) } else { none }
    if child == [+] {
      plus-spacing
      math.plus
      plus-spacing
    } else if child-kind == "arrow" {
      arrow-spacing
      render-fn(child, cfg)
      arrow-spacing
    } else if child-kind == "molecule" {
      if last-kind == "molecule" or last-kind == "particle" {
        molecule-spacing
      }
      render-fn(child, cfg)
      if child.children.len() > 0 {
        let last-child = child.children.last()
        if type(last-child) == dictionary and last-child.at("kind", default: none) == "group" {
          let charge = last-child.at("charge", default: none)
          let count = last-child.at("count", default: none)
          if (not is-default(charge) and charge != 0) or (not is-default(count) and count != 1) {
            group-spacing-correction
          }
        }
      }
    } else if child-kind == "particle" {
      if last-kind == "molecule" or last-kind == "particle" {
        molecule-spacing
      }
      render-fn(child, cfg)
    } else {
      render-fn(child, cfg)
    }
    last-kind = child-kind
  }
}
