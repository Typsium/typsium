#import "../utility.typ": count-to-content, is-default

#let molecule(
  children,
  count: 1,
  aggregation: none,
  transition: none,
  count-spacing: auto,
  bond-spacing: auto,
) = (
  kind: "molecule",
  children: children,
  count: if count == none { 1 } else { count },
  aggregation: aggregation,
  transition: transition,
  count-spacing: count-spacing,
  bond-spacing: bond-spacing,
)

#let draw-molecule(it, cfg, render-fn) = {
  let m-cfg = cfg.molecule
  let count-spacing = if it.count-spacing == auto { m-cfg.count-spacing } else { it.count-spacing }
  let bond-spacing = if it.bond-spacing == auto { m-cfg.bond-spacing } else { it.bond-spacing }

  let result = count-to-content(it.count)
  if not is-default(result) {
    result += count-spacing
  }

  for child in it.children {
    if type(child) == dictionary and child.at("kind", default: none) == "bond" {
      result += bond-spacing
      result += render-fn(child, cfg)
      result += bond-spacing
    } else {
      result += render-fn(child, cfg)
    }
  }
  if not is-default(it.aggregation) {
    result += text(
      {
        show "oo": $oo$
        it.aggregation
      },
      size: 0.75em,
    )
  }
  return result
}
