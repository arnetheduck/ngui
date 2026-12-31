# Package

version = "0.1.0"
author = "Jacek Sieka"
description = "A new awesome nimble package"
license = "MIT"
srcDir = "src"
bin = @["ngui"]

# Dependencies

requires "nim >= 2.4.4",
  "https://github.com/seaqt/nim-seaqt.git#03beb12dd8362fa1be52fb04e9e85931ff82e6e3",
  "https://github.com/seaqt/nimqml-seaqt.git#1b0050b8d49623296f9982845cabf71ec70cb2a0",
  "https://github.com/status-im/nimbus-eth2#wip-ngui3",
  "https://github.com/alexjba/prl-to-pc.git#39c14faa14382b82fceed106c1ed12fee0d92006",
  "stew"
