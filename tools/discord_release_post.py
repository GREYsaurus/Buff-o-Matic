"""The #announcements post for a Buff-o-Matic release, as a Discord webhook payload (JSON on stdout).

Used by .github/workflows/discord.yml. Reads the GitHub release as JSON on stdin
(gh release view --json tagName,publishedAt,body) and writes: the version and date, the role ping,
"What's new", the CurseForge and GitHub links, and where to report problems.

    python tools/discord_release_post.py --role 123 --bugs 456 --notes notes.txt < release.json

--notes: a file with the release's own notes (the tag message after its first line). When it is empty,
the bullets of the changelog the packager put in the release are used instead.
--role: the Buff-o-Matic role id (pinged; nothing else may be pinged).
--bugs: the #bug-reports channel id (a clickable channel link; plain "#bug-reports" without it).
--curseforge: the CurseForge page, when it differs from the default.
Discord allows 2000 characters per message: long notes are cut at a whole line and point to the GitHub release.
"""
import argparse
import json
import re
import sys

LIMIT = 2000
REPO = "GREYsaurus/Buff-o-Matic"
CURSEFORGE = "https://www.curseforge.com/wow/addons/buff-o-matic"
# who the post comes from, whatever the webhook is called
POSTER = "Buff-o-Matic"
AVATAR = f"https://raw.githubusercontent.com/{REPO}/main/discord/buffomatic-webhook-icon-512.png"


def changelog_bullets(body):
    """The commit titles of the packager's changelog, minus the version bumps."""
    out = []
    for line in body.replace("\r\n", "\n").split("\n"):
        line = line.rstrip()
        if not line.startswith("- "):
            continue
        if re.fullmatch(r"- Version [\d.]+", line.strip()):
            continue
        out.append(line)
    return "\n".join(out)


def build(release, notes="", role=None, bugs=None, curseforge=None):
    tag = release["tagName"]
    version = tag[1:] if tag.startswith("v") else tag
    date = (release.get("publishedAt") or "")[:10]
    gh = f"https://github.com/{REPO}/releases/tag/{tag}"
    head = f"## Buff-o-Matic {version}" + (f" · {date}" if date else "")
    if role:
        head += f"\n<@&{role}>"
    bug = f"<#{bugs}>" if bugs else "#bug-reports"
    tail = ("\n\n**Get it:** CurseForge · GitHub (links below). Paladins only; PallyPower is optional.\n"
            f"{curseforge or CURSEFORGE}\n{gh}\n\n"
            f"Found a problem? Post it in {bug} with the Buff-o-Matic tag and a screenshot of `/bfm diag`.")
    notes = (notes or "").replace("\r\n", "\n").strip() or changelog_bullets(release.get("body") or "")
    if not notes:
        notes = f"Small fixes and improvements. Full list: {gh}"
    if not notes.startswith("**"):
        notes = "**What's new**\n" + notes
    room = LIMIT - len(head) - len(tail) - 2
    if len(notes) > room:
        more = f"\n… more in the release notes: {gh}"
        kept = []
        for line in notes.split("\n"):
            if len("\n".join(kept + [line])) + len(more) > room:
                break
            kept.append(line)
        notes = "\n".join(kept) + more
    return {
        "username": POSTER,
        "avatar_url": AVATAR,
        "content": head + "\n\n" + notes + tail,
        "allowed_mentions": {"parse": [], "roles": [str(role)] if role else []},
        "flags": 4,  # no link previews: two download links would make two big cards
    }


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--role")
    ap.add_argument("--bugs")
    ap.add_argument("--notes")
    ap.add_argument("--curseforge")
    a = ap.parse_args()
    notes = ""
    if a.notes:
        with open(a.notes, encoding="utf-8") as f:
            notes = f.read()
    release = json.load(sys.stdin)
    json.dump(build(release, notes, a.role or None, a.bugs or None, a.curseforge or None), sys.stdout, ensure_ascii=False)


if __name__ == "__main__":
    main()
