#import "../utility.typ": (
  charge-to-content, count-to-content, customizable-attach, is-default, oxidation-to-content,
)

#let element(
  symbol: none,
  count: 1,
  charge: 0,
  oxidation: none,
  a: none,
  z: none,
  rest: none,
  radical: false,
  affect-layout: auto,
  roman-oxidation: auto,
  spaced-charge: auto,
  roman-charge: auto,
  radical-symbol: auto,
  negative-symbol: auto,
  positive-symbol: auto,
) = (
  kind: "element",
  symbol: symbol,
  count: if count == none { 1 } else { count },
  charge: if charge == none { 0 } else { charge },
  oxidation: oxidation,
  a: a,
  z: z,
  rest: rest,
  radical: radical,
  affect-layout: affect-layout,
  roman-oxidation: roman-oxidation,
  spaced-charge: spaced-charge,
  roman-charge: roman-charge,
  radical-symbol: radical-symbol,
  negative-symbol: negative-symbol,
  positive-symbol: positive-symbol,
)

#let draw-element(it, cfg) = {
  let el-cfg = cfg.element
  let affect-layout = if it.affect-layout == auto { el-cfg.affect-layout } else { it.affect-layout }
  let roman-oxidation = if it.roman-oxidation == auto { el-cfg.roman-oxidation } else { it.roman-oxidation }
  let spaced-charge = if it.spaced-charge == auto { el-cfg.spaced-charge } else { it.spaced-charge }
  let roman-charge = if it.roman-charge == auto { el-cfg.roman-charge } else { it.roman-charge }
  let radical-symbol = if it.radical-symbol == auto { el-cfg.radical-symbol } else { it.radical-symbol }
  let negative-symbol = if it.negative-symbol == auto { el-cfg.negative-symbol } else { it.negative-symbol }
  let positive-symbol = if it.positive-symbol == auto { el-cfg.positive-symbol } else { it.positive-symbol }

  let base = it.symbol
  if it.rest != none {
    if type(it.rest) == content {
      base += it.rest
    } else if type(it.rest) == int {
      base += box['] * it.rest
    }
  }

  let mass-number = it.a
  if type(it.a) in (int, str) {
    mass-number = [#it.a]
  }
  let atomic-number = it.z
  if type(it.z) in (int, str) {
    atomic-number = [#it.z]
  }

  if spaced-charge and ((not is-default(it.charge) and it.charge != 0) or it.radical) and not is-default(it.count) and it.count != 1 {
    customizable-attach(
      base,
      t: oxidation-to-content(
        it.oxidation,
        roman: roman-oxidation,
        negative-symbol: negative-symbol,
        positive-symbol: positive-symbol,
      ),
      br: count-to-content(it.count),
      tl: mass-number,
      bl: atomic-number,
      affect-layout: affect-layout,
    )
    math.attach(none, tr: charge-to-content(
      it.charge,
      radical: it.radical,
      roman: roman-charge,
      radical-symbol: radical-symbol,
      negative-symbol: negative-symbol,
      positive-symbol: positive-symbol,
    ))
  } else {
    customizable-attach(
      base,
      t: oxidation-to-content(
        it.oxidation,
        roman: roman-oxidation,
        negative-symbol: negative-symbol,
        positive-symbol: positive-symbol,
      ),
      tr: charge-to-content(
        it.charge,
        radical: it.radical,
        roman: roman-charge,
        radical-symbol: radical-symbol,
        negative-symbol: negative-symbol,
        positive-symbol: positive-symbol,
      ),
      br: count-to-content(it.count),
      tl: mass-number,
      bl: atomic-number,
      affect-layout: affect-layout,
    )
  }
}
