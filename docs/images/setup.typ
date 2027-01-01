// The README diagram.  After a change, build both versions from this folder:
//   typst compile setup.typ setup-light.svg
//   typst compile --input mode=dark setup.typ setup-dark.svg
// Needs Adwaita Sans and JetBrainsMono Nerd Font; the pictures themselves need neither.
#import "@preview/cetz:0.5.3"

#let groups = (
  ("Desktop", ("i3", "dunst")),
  ("Terminal", ("ghostty", "tmux", "zsh")),
  ("Editors", ("Neovim", "Emacs")),
)

// Colours match GitHub's light and dark pages.  Keep text at a contrast of 4.5 or more against
// the page, and lines at 3 or more, so everything stays easy to read.
#let dark = sys.inputs.at("mode", default: "light") == "dark"
#let pick(light-hex, dark-hex) = rgb(if dark { dark-hex } else { light-hex })
#let ink = pick("#1f2328", "#f0f6fc")
#let grey = pick("#59636e", "#b1bac4")
#let border = pick("#818b98", "#6e7681")

#let text-size = 12pt // 16 px on the page, the same as the README around it
#let small-size = 11pt

#let card-height = 34
#let card-radius = 1.5 // points, which is 2 px on the page
#let row-gap = 40
#let repo-card = (x: 0, width: 96)
#let home-card = (x: 152, width: 124)
#let group-card = (x: 322, width: 204)
#let card-padding = 12
#let name-width = 64

#let card-stroke = 0.9pt + border
#let strong-stroke = 1.3pt + ink // marks where everything starts
#let right-edge(card) = card.x + card.width
#let middle(card) = card.x + card.width / 2
#let path-text(..style, body) = text(font: "JetBrainsMono NF", size: small-size, ..style, body)
#let small-text(body) = text(size: small-size, fill: grey, body)

#let outline(card, y, stroke) = cetz.draw.rect(
  (card.x, y - card-height / 2),
  (right-edge(card), y + card-height / 2),
  stroke: stroke,
  radius: card-radius,
)

// A curve that leaves and arrives level, with a dot at each end.
#let link(from, to, stroke, dot-color) = {
  let bend = (from.at(0) + to.at(0)) / 2
  cetz.draw.bezier(from, to, (bend, from.at(1)), (bend, to.at(1)), stroke: stroke)
  for end in (from, to) { cetz.draw.circle(end, radius: 2.2, fill: dot-color, stroke: none) }
}

#set page(width: auto, height: auto, margin: 6pt, fill: none)
#set text(font: "Adwaita Sans", size: text-size, fill: ink)

#cetz.canvas(length: 1pt, {
  import cetz.draw: content

  outline(repo-card, 0, strong-stroke)
  content((middle(repo-card), 0), path-text(weight: "bold")[\~/Dotfiles])
  outline(home-card, 0, card-stroke)
  content((middle(home-card), 0), path-text[\~ and \~/.config])

  link((right-edge(repo-card), 0), (home-card.x, 0), strong-stroke, ink)
  content(((right-edge(repo-card) + home-card.x) / 2, 10), small-text[stow])

  for (index, (name, apps)) in groups.enumerate() {
    let y = row-gap * ((groups.len() - 1) / 2 - index)
    outline(group-card, y, card-stroke)
    let text-start = group-card.x + card-padding
    content((text-start, y), anchor: "west", small-text(name))
    content(
      (text-start + name-width, y),
      anchor: "west",
      text(weight: "medium", apps.join(", ")),
    )
    link((right-edge(home-card), 0), (group-card.x, y), 1.3pt + border, grey)
  }
})
