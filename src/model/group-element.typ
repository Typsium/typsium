#import "../utility.typ": charge-to-content, count-to-content, customizable-attach, get-bracket, is-default

#let group(
  children: (),
  kind: 0,
  count: 1,
  charge: 0,
  grow-brackets: auto,
  affect-layout: auto,
) = (
  kind: "group",
  children: children,
  bracket: kind,
  count: if count == none { 1 } else { count },
  charge: if charge == none { 0 } else { charge },
  grow-brackets: grow-brackets,
  affect-layout: affect-layout,
)

#let draw-group(it, cfg, render-fn) = {
  let g-cfg = cfg.group
  let grow-brackets = if it.grow-brackets == auto { g-cfg.grow-brackets } else { it.grow-brackets }
  let affect-layout = if it.affect-layout == auto { g-cfg.affect-layout } else { it.affect-layout }

  let inner = it.children.map(child => render-fn(child, cfg)).join()
  let result = if grow-brackets {
    math.lr({
      get-bracket(it.bracket, open: true)
      inner
      get-bracket(it.bracket, open: false)
    })
  } else {
    get-bracket(it.bracket, open: true)
    inner
    get-bracket(it.bracket, open: false)
  }

  if (not is-default(it.charge) and it.charge != 0) or (not is-default(it.count) and it.count != 1) {
    result = customizable-attach(
      result,
      tr: charge-to-content(it.charge),
      br: count-to-content(it.count),
      affect-layout: affect-layout,
    )
  }

  return result
}
