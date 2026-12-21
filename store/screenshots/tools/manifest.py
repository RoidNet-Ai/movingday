# -*- coding: utf-8 -*-
"""The set manifest: every frame beside the head it was shot from.

A frame is a photograph of the head its capture was written at. The harness
leaves an existing capture alone, so a set built on captures from an older head
looks finished and is a picture of a previous app - renewalguard shipped one,
and an Arabic plural defect that the app had already fixed was reported against
code that did not have it.

This module does two things about that:

  check(root)      refuse to build when the config's captures_commit is not the
                   head being built, or when a capture in captures_dir is older
                   than that head's commit. Called by render.py before the first
                   frame is drawn.
  write(out, root) write manifest.json beside the frames: the head, the stamp,
                   and for every frame its file, store, language, source
                   capture, that capture's sha256, the offset and bottom it was
                   cut at, and the frame's own sha256. Called at the end.

    python3 manifest.py --out /tmp/set --repo /path/to/repo   # rewrite by hand
"""
import argparse
import datetime
import hashlib
import json
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)

import set_config as cfg


def sha256(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def git(root, *args):
    p = subprocess.run(["git", "-C", root] + list(args),
                       capture_output=True, text=True)
    return p.stdout.strip() if p.returncode == 0 else ""


def newest_app_source(root):
    """The newest file under the app's own code, and its path.

    The capture clock is compared against this rather than against a commit
    time: the captures are written before the commit that ships them, so a
    commit timestamp is always later than the pictures it describes. What the
    test has to catch is the other order - the app changed, the captures were
    not re-shot - and that shows up as a source file newer than every capture,
    whether or not anything was committed yet.
    """
    newest, newest_at = 0.0, None
    for top in APP_CODE:
        for dirpath, _dirs, files in os.walk(os.path.join(root, top)):
            for fn in files:
                path = os.path.join(dirpath, fn)
                try:
                    mtime = os.path.getmtime(path)
                except OSError:
                    continue
                if mtime > newest:
                    newest, newest_at = mtime, os.path.relpath(path, root)
    return newest, newest_at


def git_ok(root, *args):
    """True/False for a git question answered by its exit code (False on error)."""
    p = subprocess.run(["git", "-C", root] + list(args),
                       capture_output=True, text=True)
    return p.returncode == 0


def captures_dir(root):
    d = cfg.APP.get("captures_dir") or os.path.join("test", "goldens")
    return os.path.join(root, d)


APP_CODE = ("lib", "assets", "test")


def check(root):
    """Refuse a set whose captures cannot be shown to come from this app.

    "The head it was shot from" is not the same as HEAD: committing the set
    itself moves HEAD without touching a line the app draws, and a gate that
    demanded equality would refuse the very commit the manifest ships in. What
    matters is the app's own code - lib, assets, test - so the stamp has to be
    an ancestor of HEAD, no commit between them may touch those paths, and every
    capture has to be newer than the last one that did.

    Returns the head sha when it could be read, None when the checkout cannot be
    dated (the kit carries no set of its own, so it warns instead of stopping).
    """
    head = git(root, "rev-parse", "HEAD")
    if not head:
        print("warning: %s is not a git checkout, captures cannot be dated" % root,
              file=sys.stderr)
        return None
    stamped = cfg.APP.get("captures_commit")
    if not stamped:
        print("warning: set_config names no captures_commit; the manifest records "
              "the head %s but cannot prove the captures match it" % head[:7],
              file=sys.stderr)
        return head
    if git_ok(root, "merge-base", "--is-ancestor", stamped, head) is False:
        raise SystemExit(
            "captures_commit %s is not an ancestor of the head %s. Delete %s, "
            "re-shoot the captures at this head, and update the stamp - a frame "
            "whose stamp is not the current app is not a frame."
            % (stamped, head[:7], cfg.APP.get("captures_dir")))
    moved = git(root, "log", "--format=%h %s", "%s..HEAD" % stamped, "--", *APP_CODE)
    if moved.strip():
        raise SystemExit(
            "app code changed after the capture stamp %s:\n  %s\nDelete %s, "
            "re-shoot the captures at this head, and update the stamp."
            % (stamped, moved.strip().replace("\n", "\n  "),
               cfg.APP.get("captures_dir")))
    newest, newest_at = newest_app_source(root)
    d = captures_dir(root)
    if newest and os.path.isdir(d):
        stale = [f for f in sorted(os.listdir(d))
                 if f.endswith(".png")
                 and os.path.getmtime(os.path.join(d, f)) < newest]
        if stale:
            raise SystemExit(
                "stale captures in %s: %s. They are older than %s, the newest file "
                "in the app's own code, so they were shot before that change. "
                "Delete the capture directory and re-shoot."
                % (os.path.relpath(d, root), ", ".join(stale[:6])
                   + (" and %d more" % (len(stale) - 6) if len(stale) > 6 else ""),
                   newest_at))
    return head


def capture_file(root, cap, lang):
    """The capture behind a frame, under either naming convention in the tool.

    The kit's own captures are suffixed (`tab_signature_ar.png`); the apps that
    came later prefix the language (`ar_home.png`). The manifest records which
    file it found rather than assuming one, because a hash of the wrong file
    proves nothing.
    """
    d = captures_dir(root)
    for name in (cap + ("_ar" if lang == "ar" else "") + ".png",
                 ("ar_" if lang == "ar" else "en_") + cap + ".png"):
        path = os.path.join(d, name)
        if os.path.exists(path):
            return path
    return None


def _pick(value, store, lang):
    """A config value that may be one number, a (en, ar) pair, or per store."""
    if isinstance(value, dict):
        value = value.get(store, value.get("apple"))
    if isinstance(value, (tuple, list)):
        return value[0] if lang == "en" else value[1]
    return value


def _frame_spec(store, index, lang):
    """The config entry behind one numbered frame, or None when unknown."""
    if hasattr(cfg, "APPLE"):
        name = "APPLE" if store == "apple" else "PLAY"
        seq = getattr(cfg, name, [])
        if index <= len(seq):
            s = seq[index - 1]
            return {"capture": s[0], "offset": _pick(s[1], store, lang), "bottom": None}
        return None
    seq = getattr(cfg, "FRAMES", [])
    if index > len(seq):
        return None
    s = seq[index - 1]
    cap = s["capture"]
    if isinstance(cap, dict):
        cap = cap.get(store, cap.get("apple"))
    return {"capture": cap, "offset": _pick(s["offset"], store, lang),
            "bottom": _pick(s.get("bottom"), store, lang)}


def _graphic_spec(name, lang):
    key = "SEARCH" if name == "search" else "FEATURE"
    block = getattr(cfg, key, None)
    if not block:
        return {}
    return {"capture": block["capture"],
            "offset": _pick(block.get("offset"), "apple", lang),
            "bottom": _pick(block.get("bottom"), "apple", lang)}


def write(out, root):
    entries = []
    for store_dir, store in (("app-store", "apple"), ("google-play", "play"),
                             ("graphics", "graphics")):
        for lang in ("en", "ar"):
            d = os.path.join(out, store_dir, lang)
            if not os.path.isdir(d):
                continue
            for fn in sorted(os.listdir(d)):
                if not fn.endswith(".png"):
                    continue
                path = os.path.join(d, fn)
                stem = fn[:-4]
                entry = {"file": os.path.relpath(path, out), "store": store,
                         "lang": lang}
                if stem.isdigit():
                    spec = _frame_spec(store, int(stem), lang)
                elif stem in ("feature", "search"):
                    spec = _graphic_spec(stem, lang)
                else:
                    spec = None
                if spec:
                    entry.update({k: v for k, v in spec.items() if v is not None})
                    cap = spec.get("capture")
                    if cap:
                        cp = capture_file(root, cap, lang)
                        if cp:
                            entry["capture_file"] = os.path.basename(cp)
                            entry["capture_sha256"] = sha256(cp)
                entry["sha256"] = sha256(path)
                entry["bytes"] = os.path.getsize(path)
                entries.append(entry)
    head = git(root, "rev-parse", "HEAD")
    doc = {
        "app": cfg.APP.get("name_en"),
        "built_at": datetime.datetime.now().astimezone().isoformat(timespec="seconds"),
        "head": head,
        "head_short": head[:7],
        "captures_commit": cfg.APP.get("captures_commit"),
        "captures_dir": cfg.APP.get("captures_dir"),
        "frame_count": len(entries),
        "frames": entries,
    }
    path = os.path.join(out, "manifest.json")
    with open(path, "w", encoding="utf-8") as f:
        json.dump(doc, f, ensure_ascii=False, indent=2)
        f.write("\n")
    return path


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", required=True)
    ap.add_argument("--repo", required=True)
    args = ap.parse_args()
    print(write(args.out, os.path.abspath(args.repo)))


if __name__ == "__main__":
    main()
