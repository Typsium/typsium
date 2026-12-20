#let bond(
  n: 1,
  kind: 0,
  length: auto,
  spacing: auto,
  stroke: auto,
  non-covalent-stroke: auto,
) = (
  kind: "bond",
  n: n,
  bond-kind: kind,
  length: length,
  spacing: spacing,
  stroke: stroke,
  non-covalent-stroke: non-covalent-stroke,
)

#let draw-bond(it, cfg) = {
  let b-cfg = cfg.bond
  let length = if it.length == auto { b-cfg.length } else { it.length }
  let spacing = if it.spacing == auto { b-cfg.spacing } else { it.spacing }
  let stroke = if it.stroke == auto { b-cfg.stroke } else { it.stroke }
  if type(stroke) == dictionary {
    stroke = (thickness: 0.5pt) + stroke
  }
  let non-covalent-stroke = if it.non-covalent-stroke == auto {
    b-cfg.non-covalent-stroke
  } else {
    it.non-covalent-stroke
  }
  if type(non-covalent-stroke) == dictionary {
    non-covalent-stroke = (thickness: 0.5pt, dash: ("dot",)) + non-covalent-stroke
  }

  box(
    height: 0.7em,
    align(horizon, stack(
      spacing: spacing,
      ..range(it.n).map(x => line(
        length: length,
        stroke: if it.bond-kind == x + 1 {
          non-covalent-stroke
        } else {
          stroke
        },
      )),
    )),
  )
}
