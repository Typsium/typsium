// patterns.typ
#let patterns = (
  element: regex(
    "^(\^\d+[m]?)?(_\d+)?"
      + "([A-Za-zα-ωΑ-Ω][a-z]?)"
      + "(?:((?:_?\d+)|(?:_\([^()]*(?:\([^()]*\)[^()]*)*\)))|(\^\.?[+-]?\d+[+-]?|\^[+-]?[IV]+[+-]?|\^\.?[+-.]{1}|\.?[+-]{1}\d?))?"
      + "(?:(_?\d+)|(\^\.?[+-]?\d+[+-]?|\^[+-]?[IV]+[+-]?|\^\.?[+-.]{1}|\^\([^)]*\)|\.?[+-]{1}\d?))?"
      + "(\^\^[+-]?(?:[IViv]{1,3}|\d+))?",
  ),

  group: regex(
    "^((?:\([^()]*(?:\([^()]*\)[^()]*)*\))"
      + "|(?:\{[^{}]*(?:\{[^{}]*\}[^{}]*)*\})"
      + "|(?:\[[^\[\]]*(?:\[[^\[\]]*\][^\[\]]*)*\]))"
      + "(?:((?:_?\d+)|(?:_\([^()]*(?:\([^()]*\)[^()]*)*\)))"
      + "|(\^\.?[+-]?\d+[+-]?|\^[+-]?[IV]+[+-]?|\^\.?[+-.]{1}|\^\([^()]*(?:\([^()]*\)[^()]*)*\)|\.?[+-]{1}\d?))?"
      + "(?:((?:_?\d+)|(?:_\([^()]*(?:\([^()]*\)[^()]*)*\)))"
      + "|(\^\.?[+-]?\d+[+-]?|\^[+-]?[IV]+[+-]?|\^\.?[+-.]{1}|\^\([^()]*(?:\([^()]*\)[^()]*)*\)|\.?[+-]{1}\d?))?",
  ),
  reaction-plus: regex("^\s*\+\s*"),
  reaction-arrow: regex(
    "^\s*(<->|↔|<=>>|<=>|⇔|->|→|<-|←|=>|⇒|<=|⇐|-\/>|</-|<<=>)" + "(?:\[([^\[\]]*)\])?" + "(?:\[([^\[\]]*)\])?" + "\s*",
  ),
  math: regex("^\$[^$]*?\$"),
  aggregation: regex("^\((?:s|l|g|aq,oo|aq|cd|cr|fl|lc|vit|a|ads|pol|mon|sln|am)\)"),
  bond: regex("^(?:——|==|\.\.=|=\.\.|~~\.\.|\.\.~~|~\.\.~|\.\.|~~)"),
  bond-content: regex("^(?:–|==|\.\.=|=\.\.|\xA0\xA0\.\.|\.\.\xA0\xA0|\xA0\.\.\xA0|\.\.|\xA0\xA0)"),
  count: regex("^\d+"),
  precipitation: regex("^\s?(\^|v)\s?"),
  digits: regex("^[0-9]+$"),
  lowercase-ascii: regex("[a-z]"),
)

#let element-capture = (
  a: 0,
  z: 1,
  symbol: 2,
  count-a: 3,
  charge-a: 4,
  count-b: 5,
  charge-b: 6,
  oxidation: 7,
)

#let group-capture = (
  content: 0, // brackets included
  count-a: 1,
  charge-a: 2,
  count-b: 3,
  charge-b: 4,
)

#let arrow-capture = (
  symbol: 0,
  top: 1,
  bottom: 2,
)

// UTF-8 leading-byte constants and matcher sets for O(1) first-byte dispatch.
// Shared between tokenizer.typ and parse-content-intermediate-representation.typ.
#let dispatch = (
  align: bytes("&").at(0),                                        // '&'
  math: bytes("$").at(0),                                         // '$'
  hash: bytes("#").at(0),                                         // '#' (content-mode embedded placeholder)
  space: bytes(" ").at(0),                                        // ' ' (ASCII control/whitespace: b <= space)
  aggregation: bytes("(").at(0),                                  // '(s)', '(l)', '(g)', '(aq)', ...
  digit-min: bytes("0").at(0),                                    // '0'
  digit-max: bytes("9").at(0),                                    // '9'
  upper-min: bytes("A").at(0),                                    // 'A'
  upper-max: bytes("Z").at(0),                                    // 'Z'
  lower-min: bytes("a").at(0),                                    // 'a'
  lower-max: bytes("z").at(0),                                    // 'z'
  bond: (..array(bytes("=.~")), 0xE2),                            // '=', '.', '~', '—' (em-dash U+2014)
  bond-content: (..array(bytes("=.")), 0xE2, 0xC2),               // '=', '.', '–' (en-dash U+2013), NBSP (U+00A0)
  particle: array(bytes("abegmnp")),                              // initial letters of named particles
  element-prefix: (..array(bytes("^_")), 0xCE, 0xCF),             // '^', '_', Greek α-ω/Α-Ω (0xCE/0xCF)
  group: array(bytes("([{")),                                     // '(', '[', '{'
  precipitation: (..array(bytes("^v")), 0xC2, 0xE1, 0xE2, 0xE3),  // '^', 'v', Unicode whitespace lead bytes
  plus: (bytes("+").at(0), 0xC2, 0xE1, 0xE2, 0xE3),               // '+', Unicode whitespace lead bytes
  arrow: (..array(bytes("<-=")), 0xC2, 0xE1, 0xE2, 0xE3),         // '<', '-', '=', Unicode arrows (0xE2) & whitespace
  unicode-digit-min: 0xD8,                                        // non-ASCII Unicode \d lead bytes
  utf8-1b-max: 0x80,                                              // < 0x80 => 1-byte UTF-8
  utf8-2b-max: 0xE0,                                              // < 0xE0 => 2-byte UTF-8
  utf8-3b-max: 0xF0,                                              // < 0xF0 => 3-byte UTF-8, else 4-byte
)
