#import "../utility.typ": charge-to-content, count-to-content, customizable-attach, is-default

#let symbols = (
  e: [e],
  p: [p],
  ap: math.accent([p], sym.macron),
  an: math.accent([n], sym.macron),
  n: [n],
  m: sym.mu,
  a: sym.alpha,
  b: sym.beta,
  g: sym.gamma,
  ne: math.attach(sym.nu, br: [e]),
  ane: math.attach(math.accent(sym.nu, sym.macron), br: [e]),
)

#let particle(
  symbol,
  count: 1,
  charge: 0,
  negative-symbol: auto,
  positive-symbol: auto,
  count-spacing: auto,
) = (
  kind: "particle",
  symbol: symbol,
  count: if count == none { 1 } else { count },
  charge: if charge == none { 0 } else { charge },
  negative-symbol: negative-symbol,
  positive-symbol: positive-symbol,
  count-spacing: count-spacing,
)

#let draw-particle(it, cfg) = {
  let p-cfg = cfg.particle
  let count-spacing = if it.count-spacing == auto { p-cfg.count-spacing } else { it.count-spacing }
  let negative-symbol = if it.negative-symbol == auto { p-cfg.negative-symbol } else { it.negative-symbol }
  let positive-symbol = if it.positive-symbol == auto { p-cfg.positive-symbol } else { it.positive-symbol }

  let result = count-to-content(it.count)
  if not is-default(result) {
    result += count-spacing
  }

  let base = if type(it.symbol) == str {
    symbols.at(it.symbol, default: it.symbol)
  } else {
    it.symbol
  }

  result += customizable-attach(
    base,
    tr: charge-to-content(
      it.charge,
      radical: false,
      roman: false,
      negative-symbol: negative-symbol,
      positive-symbol: positive-symbol,
    ),
  )

  return result
}
