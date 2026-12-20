#import "../utility.typ": get-arrow

#let reaction-arrow(
  kind: 0,
  top: none,
  bottom: none,
  size: auto,
) = (
  kind: "arrow",
  arrow-kind: kind,
  top: top,
  bottom: bottom,
  size: size,
)

#let draw-arrow(it, cfg, render-fn) = {
  let a-cfg = cfg.arrow
  let size = if it.size == auto { a-cfg.size } else { it.size }
  let ak = it.arrow-kind

  let base = if ak == 8 or ak == 9 {
    let sz = 2em
    //
    // there sadly is no symbol for unequal length harpoon arrows
    // so we have to make it ourselves...
    let is-right = ak == 8
    math.class("relation", box(
      place(
        bottom + center,
        math.stretch(
          sym.harpoon.lb,
          size: if is-right { sz * 0.5 } else { sz },
        ),
        dy: 0.1em,
      )
        + place(
          bottom + center,
          math.stretch(
            sym.harpoon.rt,
            size: if is-right { sz } else { sz * 0.5 },
          ),
          dy: -0.1em,
        ),
      width: sz,
      height: 0.75em,
    ))
  } else {
    math.stretch(
      get-arrow(ak),
      size: size,
    )
  }

  let top-val = if it.top != none { it.top } else { a-cfg.top }
  let bot-val = if it.bottom != none { it.bottom } else { a-cfg.bottom }

  math.attach(
    base,
    t: if top-val == [] or top-val == none { none } else {
      show math.equation: set text(size: 0.7em)
      render-fn(top-val, cfg)
    },
    b: if bot-val == [] or bot-val == none { none } else {
      show math.equation: set text(size: 0.7em)
      render-fn(bot-val, cfg)
    },
  )
}
