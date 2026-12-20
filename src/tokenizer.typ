// tokenizer.typ
#import "lexer.typ"
#import "patterns.typ": dispatch

#let tokenize(input, parse) = {
  let tokens = ()
  let remaining = input
  let input-bytes = bytes(input)
  let pos = 0
  let total = input.len()

  while pos < total {
    let b = input-bytes.at(pos)

    if b == dispatch.align {
      tokens.push((kind: "align"))
      remaining = remaining.slice(1)
      pos += 1
      continue
    }

    if b in dispatch.bond {
      let bond-match = lexer.match-bond(remaining)
      if bond-match != none {
        tokens.push((kind: "bond", node: bond-match.node))
        remaining = remaining.slice(bond-match.end)
        pos += bond-match.end
        continue
      }
    }

    if b == dispatch.math {
      let math-match = lexer.match-math(remaining)
      if math-match != none {
        tokens.push((kind: "math", node: math-match.node))
        remaining = remaining.slice(math-match.end)
        pos += math-match.end
        continue
      }
    }

    if b in dispatch.particle {
      let particle-match = lexer.match-particle(remaining)
      if particle-match != none {
        tokens.push((kind: "particle", symbol: particle-match.symbol, charge: particle-match.charge))
        remaining = remaining.slice(particle-match.end)
        pos += particle-match.end
        continue
      }
    }

    if (
      b in dispatch.element-prefix
        or (b >= dispatch.upper-min and b <= dispatch.upper-max)
        or (b >= dispatch.lower-min and b <= dispatch.lower-max)
    ) {
      let element-match = lexer.match-element(remaining)
      if element-match != none {
        tokens.push((kind: "element", node: element-match.node))
        remaining = remaining.slice(element-match.end)
        pos += element-match.end
        continue
      }
    }

    if b <= dispatch.space or b in dispatch.precipitation {
      let precipitation-match = lexer.match-precipitation(remaining)
      if precipitation-match != none {
        tokens.push((kind: "precipitation", node: precipitation-match.node))
        remaining = remaining.slice(precipitation-match.end)
        pos += precipitation-match.end
        continue
      }
    }

    if b == dispatch.aggregation {
      let aggregation-match = lexer.match-aggregation(remaining)
      if aggregation-match != none {
        tokens.push((kind: "aggregation", phase: aggregation-match.phase))
        remaining = remaining.slice(aggregation-match.end)
        pos += aggregation-match.end
        continue
      }
    }

    if b in dispatch.group {
      let group-match = lexer.match-group(remaining)
      if group-match != none {
        tokens.push((kind: "group", node: group-match.node))
        remaining = remaining.slice(group-match.end)
        pos += group-match.end
        continue
      }
    }

    if (b >= dispatch.digit-min and b <= dispatch.digit-max) or b >= dispatch.unicode-digit-min {
      let count-match = lexer.match-count(remaining)
      if count-match != none {
        tokens.push((kind: "count", value: count-match.value))
        remaining = remaining.slice(count-match.end)
        pos += count-match.end
        continue
      }
    }

    if b <= dispatch.space or b in dispatch.plus {
      let plus-match = lexer.match-plus(remaining)
      if plus-match != none {
        tokens.push((kind: "plus"))
        remaining = remaining.slice(plus-match.end)
        pos += plus-match.end
        continue
      }
    }

    if b <= dispatch.space or b in dispatch.arrow {
      let arrow-match = lexer.match-arrow(remaining)
      if arrow-match != none {
        tokens.push((kind: "arrow", node: arrow-match.node))
        remaining = remaining.slice(arrow-match.end)
        pos += arrow-match.end
        continue
      }
    }

    let char-len = if b < dispatch.utf8-1b-max {
      1
    } else if b < dispatch.utf8-2b-max {
      2
    } else if b < dispatch.utf8-3b-max {
      3
    } else {
      4
    }
    let char = remaining.slice(0, char-len)
    tokens.push((kind: "char", text: char, is-space: b == dispatch.space))
    remaining = remaining.slice(char-len)
    pos += char-len
  }

  tokens
}
