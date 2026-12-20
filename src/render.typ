// render.typ
#import "model/element-element.typ": draw-element
#import "model/bond-element.typ": draw-bond
#import "model/particle-element.typ": draw-particle
#import "model/group-element.typ": draw-group
#import "model/molecule-element.typ": draw-molecule
#import "model/arrow-element.typ": draw-arrow
#import "model/reaction-element.typ": draw-reaction

#let render-node(node, cfg) = {
  if type(node) == array {
    return node.map(x => render-node(x, cfg)).join()
  }
  if type(node) != dictionary {
    return node
  }
  let k = node.at("kind", default: none)
  if k == "element" {
    draw-element(node, cfg)
  } else if k == "molecule" {
    draw-molecule(node, cfg, render-node)
  } else if k == "group" {
    draw-group(node, cfg, render-node)
  } else if k == "bond" {
    draw-bond(node, cfg)
  } else if k == "particle" {
    draw-particle(node, cfg)
  } else if k == "arrow" {
    draw-arrow(node, cfg, render-node)
  } else if k == "reaction" {
    draw-reaction(node, cfg, render-node)
  } else {
    node
  }
}
