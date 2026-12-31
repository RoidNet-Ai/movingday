# -*- coding: utf-8 -*-
"""The set manifest: every frame beside the head it was shot from.

A frame is a photograph produced by the app's capture harness. The harness
leaves existing captures alone, so render.py reruns it and compares the actual
PNG bytes before building any frame. This detects stale output without using
checkout mtimes, which can be reset on a fresh clone.

This module does two things about that:

  check(root)      refuse to build when the config's captures_commit is not an
                   ancestor of the head, or when the current capture harness
                   produces different PNG bytes. Called before the first frame.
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
import shutil
import subprocess
import tempfile
from pathlib import Path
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


def git_ok(root, *args):
    """True/False for a git question answered by its exit code (False on error)."""
    p = subprocess.run(["git", "-C", root] + list(args),
                       capture_output=True, text=True)
    return p.returncode == 0


def captures_dir(root):
    d = cfg.APP.get("captures_dir") or os.path.join("test", "goldens")
    return os.path.join(root, d)


def verify_capture_content(root):
    """Re-run the app capture harness and compare its PNG bytes with the set.

    The harness writes into captures_dir, so move the existing PNGs aside first
    and restore them after comparison. This keeps a failed check from replacing
    the committed art with an unreviewed capture.
    """
    d = captures_dir(root)
    os.makedirs(d, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="movingday-capture-check-") as td:
        saved = os.path.join(td, "saved")
        os.makedirs(saved)
        originals = {}
        for fn in sorted(os.listdir(d)):
            path = os.path.join(d, fn)
            if fn.endswith(".png") and os.path.isfile(path):
                shutil.move(path, os.path.join(saved, fn))
                originals[fn] = os.path.join(saved, fn)
        try:
            try:
                result = subprocess.run(
                    ["flutter", "test", "--dart-define=CAPTURE_MODE=true",
                     "test/store_shots_test.dart"],
                    cwd=root, capture_output=True, text=True, timeout=180)
            except FileNotFoundError:
                raise SystemExit(
                    "cannot verify capture freshness by content: flutter was not found "
                    "in PATH; run the capture harness before rendering")
            except subprocess.TimeoutExpired:
                raise SystemExit(
                    "cannot verify capture freshness by content: the capture harness "
                    "timed out after 180 seconds")
            if result.returncode != 0:
                raise SystemExit(
                    "cannot verify capture freshness by content: the capture harness "
                    "failed (exit %d).\n%s" %
                    (result.returncode, (result.stdout + result.stderr)[-1200:]))
            generated = {fn: os.path.join(d, fn) for fn in os.listdir(d)
                         if fn.endswith(".png") and os.path.isfile(os.path.join(d, fn))}
            missing = sorted(set(originals) - set(generated))
            extra = sorted(set(generated) - set(originals))
            changed = sorted(fn for fn in set(originals) & set(generated)
                             if Path(originals[fn]).read_bytes() != Path(generated[fn]).read_bytes())
            if missing or extra or changed:
                details = []
                if missing:
                    details.append("missing from harness output: " + ", ".join(missing))
                if extra:
                    details.append("new harness output: " + ", ".join(extra))
                if changed:
                    details.append("content changed: " + ", ".join(changed))
                raise SystemExit(
                    "capture content differs from the current app source: %s. "
                    "Re-shoot the captures, inspect them, and update the set."
                    % "; ".join(details))
        finally:
            for fn in os.listdir(d):
                path = os.path.join(d, fn)
                if fn.endswith(".png") and os.path.isfile(path):
                    os.remove(path)
            for fn, source in originals.items():
                shutil.move(source, os.path.join(d, fn))


def check(root):
    """Refuse a set whose current-source capture content differs.

    The stamp must be an ancestor of HEAD. Freshness itself is checked by
    running the app's capture harness and comparing the resulting PNG bytes to
    the stored captures. This uses the rendered content, not checkout mtimes,
    which only say when files were written locally.

    Returns the head sha when it could be read, None when the checkout cannot
    be identified (the kit carries no set of its own, so it warns instead of
    stopping).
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
    # An object that is absent from the clone is not evidence about the
    # captures. A depth-1 clone has no history at all, and this used to print
    # "captures_commit is not an ancestor of the head" - a verdict - when what it
    # meant was "I cannot see the history". Same rule as a witness that cannot
    # run: deepen the clone and look again, and if it is still absent say
    # UNVERIFIED rather than judging the frames.
    if not git_ok(root, "cat-file", "-e", stamped + "^{commit}"):
        for fetch in (["fetch", "--deepen=200", "--quiet"],
                      ["fetch", "--unshallow", "--quiet"]):
            print("note: %s is not in this clone; trying git %s"
                  % (stamped[:7], " ".join(fetch)), file=sys.stderr)
            subprocess.run(["git", "-C", root] + fetch, capture_output=True)
            if git_ok(root, "cat-file", "-e", stamped + "^{commit}"):
                break
        if not git_ok(root, "cat-file", "-e", stamped + "^{commit}"):
            raise SystemExit(
                "UNVERIFIED: the stamped commit %s is not in this clone, so the "
                "captures cannot be dated. That is not a finding about the frames - "
                "the history is absent, not the stamp wrong. Deepen the clone "
                "(git fetch --unshallow) or re-shoot at the head %s."
                % (stamped[:7], head[:7]))
    if git_ok(root, "merge-base", "--is-ancestor", stamped, head) is False:
        raise SystemExit(
            "captures_commit %s is not an ancestor of the head %s. Delete %s, "
            "re-shoot the captures at this head, and update the stamp - a frame "
            "whose stamp is not the current app is not a frame."
            % (stamped, head[:7], cfg.APP.get("captures_dir")))
    verify_capture_content(root)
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
    # Every directory the set ships from, not just the two store lists: the
    # tablet frames and the two canvases were missing from this manifest, so an
    # uploader driven by it published 42 of 66 files and silently skipped every
    # iPad frame, the header and the search banner.
    for store_dir, store in (("app-store", "apple"), ("app-store-ipad", "ipad"),
                             ("google-play", "play"), ("graphics", "graphics"),
                             ("app-store-header", "header"),
                             ("search-ads", "search")):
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
    repo_head = git(root, "rev-parse", "HEAD")
    # The head a frame is shot from is the app head the captures came from, not
    # the store branch's own tip: the store commit cannot contain its own hash,
    # so naming it here would always be one commit behind the truth.
    head = cfg.APP.get("captures_commit") or repo_head
    doc = {
        "app": cfg.APP.get("name_en"),
        "built_at": datetime.datetime.now().astimezone().isoformat(timespec="seconds"),
        "head": head,
        "head_short": head[:7],
        "repo_head": repo_head,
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
