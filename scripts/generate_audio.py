#!/usr/bin/env python3
"""Pre-generate Cantonese neural TTS audio for every word and scenario line.

Uses edge-tts (Microsoft free neural voices). No API key needed. Output MP3s
are named by entry id (w001.mp3, s001-l1.mp3, ...) and written into
Sources/CantoneseCore/Resources/Audio/, which SwiftPM bundles via
.process("Resources"). The app plays these files with AVPlayer; the system
voice remains a fallback for any missing file.

Usage:
    python3 scripts/generate_audio.py [--voice zh-HK-HiuGaaiNeural] [--limit N]

Requires: pip install edge-tts
"""
import argparse, asyncio, json, sys
from pathlib import Path

import edge_tts

ROOT = Path(__file__).resolve().parents[1]
RES = ROOT / "Sources/CantoneseCore/Resources"
AUDIO = RES / "Audio"
DEFAULT_VOICE = "zh-HK-HiuGaaiNeural"


async def synth(text: str, out: Path, voice: str, retries: int = 3) -> bool:
    for attempt in range(retries):
        try:
            communicate = edge_tts.Communicate(text, voice)
            await communicate.save(str(out))
            if out.exists() and out.stat().st_size > 0:
                return True
        except Exception as e:
            if attempt == retries - 1:
                print(f"  FAIL {out.name}: {type(e).__name__}", file=sys.stderr)
            await asyncio.sleep(1 + attempt)
    return False


async def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--voice", default=DEFAULT_VOICE)
    ap.add_argument("--limit", type=int, default=0, help="limit items (for quick tests)")
    args = ap.parse_args()

    AUDIO.mkdir(parents=True, exist_ok=True)
    words = json.loads((RES / "words.json").read_text(encoding="utf-8"))
    scenarios = json.loads((RES / "scenarios.json").read_text(encoding="utf-8"))

    # (id, text) pairs: words first, then scenario lines.
    items = [(w["id"], w["word"]) for w in words]
    for sc in scenarios:
        for ln in sc["lines"]:
            items.append((ln["id"], ln["text"]))
    if args.limit:
        items = items[: args.limit]

    print(f"voice={args.voice}  items={len(items)}")
    ok = 0
    # Sequential with small concurrency to avoid rate limiting.
    semaphore = asyncio.Semaphore(4)

    async def one(entry_id, text):
        nonlocal ok
        out = AUDIO / f"{entry_id}.mp3"
        if out.exists() and out.stat().st_size > 0:
            return True
        async with semaphore:
            good = await synth(text, out, args.voice)
            if good:
                ok += 1
            return good

    results = await asyncio.gather(*(one(i, t) for i, t in items))
    failed = [items[k][0] for k, r in enumerate(results) if not r]
    print(f"generated={ok}  skipped(existing)={sum(1 for r in results if r) - ok}  failed={len(failed)}")
    if failed:
        print("failed ids:", failed[:20], file=sys.stderr)


if __name__ == "__main__":
    asyncio.run(main())
