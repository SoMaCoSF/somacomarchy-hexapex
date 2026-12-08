#!/usr/bin/env python3
# Ghost Catalog: SOM-DOC-11163 | somacomarchy.hexapex | SoMaCoSF
# The QML load gate for somacomarchy.hexapex — the fleet
# pattern from somacomarchy.main (SOM-DOC-11116): load the
# tree's loadable QML surfaces (Panel.qml, Service.qml,
# HexTile.qml) under a real Qt6 runtime and fail on the
# warning class that kills instantiation ("Invalid property
# assignment"). BarWidget.qml is NOT a gate surface (the rig
# stubs no qs.Ui module); it follows somacomarchy.main's
# shipped BarWidget.qml import-for-import and is graded
# UNVERIFIED until the box renders it.
#
# Run under the fleet qml-rig's venv python:
#   <rig>/venv/bin/python tests/qml_load_gate.py
# HEXAPEX_QML_RIG names the rig dir; default: the dev sibling
# ../qml-rig relative to this tree. HOME is the caller's —
# point it at a fixture dir so the surfaces' probe processes
# run against fixture state.

import json
import os
import sys
import time

os.environ.setdefault("QT_QPA_PLATFORM", "offscreen")
os.environ.setdefault("QT_QUICK_BACKEND", "software")
os.environ.setdefault("QSG_RHI_BACKEND", "software")

HERE = os.path.dirname(os.path.abspath(__file__))
PLUGIN = os.path.dirname(HERE)

SURFACES = ("Panel.qml", "Service.qml", "HexTile.qml")
INVALID_ASSIGNMENT = "Invalid property assignment"


def find_rig():
    env = os.environ.get("HEXAPEX_QML_RIG")
    candidates = []
    if env:
        candidates.append(env)
    candidates.append(os.path.join(os.path.dirname(PLUGIN), "qml-rig"))
    for path in candidates:
        if os.path.isfile(os.path.join(path, "render.py")):
            return path
    return None


def main(argv):
    rig = find_rig()
    if rig is None:
        print(json.dumps({
            "gate": "qml-load", "ok": False,
            "error": "no qml-rig reachable (HEXAPEX_QML_RIG unset "
                     "and no ../qml-rig sibling)"}))
        return 2
    sys.path.insert(0, rig)

    from PySide6.QtCore import (QUrl, qInstallMessageHandler,
                                QtMsgType)
    from PySide6.QtGui import QGuiApplication
    from PySide6.QtQml import QQmlEngine, QQmlComponent
    try:
        import PySide6.QtQuickControls2  # noqa: F401
    except Exception:
        pass
    import rig_types

    messages = []

    def handler(mode, _ctx, text):
        if mode in (QtMsgType.QtWarningMsg, QtMsgType.QtCriticalMsg,
                    QtMsgType.QtFatalMsg):
            messages.append(text)

    files = argv[1:] or [os.path.join(PLUGIN, name) for name in SURFACES]

    qInstallMessageHandler(handler)
    app = QGuiApplication([argv[0]])
    rig_types.register_types()

    engine = QQmlEngine()
    engine.addImportPath(os.path.join(rig, "stubs"))

    ok = True
    for path in files:
        before = len(messages)
        component = QQmlComponent(
            engine, QUrl.fromLocalFile(os.path.abspath(path)))
        errors = [e.toString() for e in component.errors()]
        created = False
        if not component.isError():
            root = component.create()
            created = root is not None
            if not created:
                errors += [e.toString() for e in component.errors()]
            else:
                end = time.time() + 0.6
                while time.time() < end:
                    app.processEvents()
                    time.sleep(0.02)
        warnings = messages[before:]
        invalid = [w for w in warnings + errors
                   if INVALID_ASSIGNMENT in w]
        passed = created and not errors and not invalid
        ok = ok and passed
        print(json.dumps({
            "file": os.path.basename(path),
            "created": created,
            "errors": errors,
            "invalidAssignments": invalid,
            "warnings": warnings,
            "ok": passed,
        }))
        sys.stdout.flush()
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv))
