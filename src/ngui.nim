import std/[os, strutils]

import confutils
import beacon_chain/networking/network_metadata

import NimQml
import mainmodel

const cflags = gorge("pkg-config --cflags --static Qt6Core")

static:
  # `rcc` is not always on PATH (Qt installs it in libexec/); resolve it
  # via qtpaths6, falling back to common install locations.
  var rcc = ""
  for candidate in ["rcc", "/usr/lib64/qt6/libexec/rcc", "/usr/lib/qt6/libexec/rcc"]:
    if gorgeEx(candidate & " --version").exitCode == 0:
      rcc = candidate
      break
  if rcc == "":
    let prefix = gorgeEx("qtpaths6 --qt-installation-prefix")
    if prefix.exitCode == 0:
      let candidate = prefix.output.strip() & "/libexec/rcc"
      if gorgeEx(candidate & " --version").exitCode == 0:
        rcc = candidate
  doAssert rcc != "", "rcc (Qt resource compiler) not found"
  doAssert gorgeEx(
    rcc & " " & currentSourcePath.parentDir & "/resources.qrc -o " &
      currentSourcePath.parentDir & "/resources.cpp"
  ).exitCode == 0

{.compile(currentSourcePath.parentDir & "/resources.cpp", cflags).}

proc mainProc(url, network: string) =
  let app = newQApplication()
  let cfg = getMetadataForNetwork(network).cfg
  let main =
    try:
      newMainModel(app, url, cfg)
    except CatchableError as exc:
      echo "Failed to initialize: " & exc.msg
      return
  defer:
    main.delete
  # Note: `app.delete` is intentionally not called - nimqml-seaqt's
  # QApplication delete crashes in seaqt's `delete(move(qapp))`.

  let engine = newQQmlApplicationEngine()
  defer:
    engine.delete

  let mainVariant = newQVariant(main)
  defer:
    mainVariant.delete

  engine.setRootContextProperty("main", mainVariant)

  engine.addImportPath("qrc:/")
  engine.load(newQUrl("qrc:/ui/main.qml"))
  app.exec()

when isMainModule:
  cli do(url = "http://localhost:5052", network = "mainnet"):
    mainProc(url, network)
