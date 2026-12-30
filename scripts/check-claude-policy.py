#!/usr/bin/env python3
"""Lint plugins/nudge against Claude Plugin Directory automated policy checks."""

from __future__ import annotations

import json
import os
import re
import sys

PLUGIN_REL = os.path.join("plugins", "nudge")

FORBIDDEN_ENTRIES = {
    ".cursor-plugin",
    ".antigravity-plugin",
    ".codex-plugin",
    "mcp_config.json",
    ".DS_Store",
    ".Rhistory",
    "assets",
}

ASSET_EXTENSIONS = {
    ".png",
    ".jpg",
    ".jpeg",
    ".gif",
    ".webp",
    ".svg",
    ".ico",
    ".bmp",
    ".tiff",
    ".avif",
    ".woff",
    ".woff2",
    ".ttf",
    ".otf",
    ".eot",
}

ALLOWED_ICON_REL = os.path.join(".claude-plugin", "icon.png")

ALLOWED_PLUGIN_JSON_KEYS = {
    "name",
    "displayName",
    "version",
    "description",
    "author",
    "homepage",
    "privacyPolicyUrl",
    "repository",
    "license",
    "keywords",
}

# Active IANA TLDs (ccTLDs + gTLDs that can collide with code/text like window.top, bar.show, last.track.at)
IANA_TLDS = {
    # 2-letter ccTLDs
    "ac", "ad", "ae", "af", "ag", "ai", "al", "am", "ao", "aq", "ar", "as", "at", "au", "aw", "ax", "az",
    "ba", "bb", "bd", "be", "bf", "bg", "bh", "bi", "bj", "bm", "bn", "bo", "br", "bs", "bt", "bv", "bw", "by", "bz",
    "ca", "cc", "cd", "cf", "cg", "ch", "ci", "ck", "cl", "cm", "cn", "co", "cr", "cu", "cv", "cw", "cx", "cy", "cz",
    "de", "dj", "dk", "dm", "do", "dz", "ec", "ee", "eg", "er", "es", "et", "eu", "fi", "fj", "fk", "fm", "fo", "fr",
    "ga", "gb", "gd", "ge", "gf", "gg", "gh", "gi", "gl", "gm", "gn", "gp", "gq", "gr", "gs", "gt", "gu", "gw", "gy",
    "hk", "hm", "hn", "hr", "ht", "hu", "id", "ie", "il", "im", "in", "io", "iq", "ir", "is", "it", "je", "jm", "jo", "jp",
    "ke", "kg", "kh", "ki", "km", "kn", "kp", "kr", "kw", "ky", "kz", "la", "lb", "lc", "li", "lk", "lr", "ls", "lt", "lu", "lv", "ly",
    "ma", "mc", "md", "me", "mg", "mh", "mk", "ml", "mm", "mn", "mo", "mp", "mq", "mr", "ms", "mt", "mu", "mv", "mw", "mx", "my", "mz",
    "na", "nc", "ne", "nf", "ng", "ni", "nl", "no", "np", "nr", "nu", "nz", "om",
    "pa", "pe", "pf", "pg", "ph", "pk", "pl", "pm", "pn", "pr", "ps", "pt", "pw", "py",
    "qa", "re", "ro", "rs", "ru", "rw",
    "sa", "sb", "sc", "sd", "se", "sg", "sh", "si", "sj", "sk", "sl", "sm", "sn", "so", "sr", "ss", "st", "su", "sv", "sx", "sy", "sz",
    "tc", "td", "tf", "tg", "th", "tj", "tk", "tl", "tm", "tn", "to", "tr", "tt", "tv", "tw", "tz",
    "ua", "ug", "uk", "us", "uy", "uz", "va", "vc", "ve", "vg", "vi", "vn", "vu", "wf", "ws", "ye", "yt", "za", "zm", "zw",
    # Active gTLDs commonly appearing in code/text
    "app", "art", "bar", "best", "bid", "bio", "biz", "box", "build", "buy", "call", "cam", "care", "cash",
    "chat", "click", "cloud", "club", "com", "cool", "data", "date", "day", "deal", "design", "dev", "digital",
    "direct", "docs", "dog", "download", "earth", "edu", "email", "energy", "events", "exchange", "expert",
    "fail", "family", "fan", "fast", "film", "finance", "fit", "foo", "food", "free", "fun", "fyi", "game",
    "games", "gift", "gifts", "gives", "global", "gold", "gov", "group", "guide", "help", "here", "home",
    "host", "house", "how", "hub", "icu", "info", "ink", "int", "jobs", "joy", "kids", "kim", "land", "law",
    "life", "lighting", "like", "limited", "link", "live", "loan", "lol", "love", "ltd", "mail", "map",
    "market", "media", "meet", "meme", "menu", "mil", "mobi", "moe", "mom", "money", "monster", "mov", "movie",
    "music", "name", "net", "network", "new", "news", "next", "nexus", "now", "one", "ong", "onl", "online",
    "ooo", "open", "org", "page", "parts", "party", "pay", "pet", "phd", "photo", "photos", "pics", "pin",
    "ping", "pink", "pizza", "place", "play", "plus", "press", "pro", "prod", "prof", "promo", "pub", "qpon",
    "quest", "read", "recipes", "red", "rent", "repair", "report", "rest", "review", "reviews", "rich", "rip",
    "rocks", "room", "rsvp", "run", "safe", "sale", "save", "school", "science", "search", "secure", "select",
    "services", "shop", "show", "site", "skin", "sky", "social", "software", "solutions", "song", "space",
    "spot", "star", "store", "stream", "studio", "study", "style", "support", "surf", "systems", "talk", "tax",
    "team", "tech", "tel", "tips", "today", "tools", "top", "tours", "town", "toys", "trade", "training",
    "travel", "tube", "uno", "video", "vip", "vision", "vote", "watch", "webcam", "website", "wed", "win",
    "work", "works", "world", "wtf", "xyz", "yoga", "you", "zip", "zone",
}

ALL_TEXT_RULES: list[tuple[str, re.Pattern[str]]] = [
    (
        "install or CLI command",
        re.compile(
            r"(?:/plugin\s|\bplugin\s+(?:install|add)\b|\bmarketplace\s+add\b|\bmcp\s+add\b"
            r"|\bclaude\s+(?:mcp|plugin|--)|\binstall(?:ing|ed|ation|er)?\b|\bdownload(?:ing|ed|s)?\b"
            r"|\bgetting\s+started\b|\bquick\s*start\b|\bset\s+up\b)",
            re.IGNORECASE,
        ),
    ),
    (
        "package manager, CDN, or shell command",
        re.compile(
            r"\b(?:npm|npx|yarn|pnpm|bun|pip|pip3|pipx|uv|uvx|poetry|brew|apt|apt-get|yum|dnf|pacman"
            r"|cargo|gem|composer|nuget|choco|winget|scoop|curl|wget|git\s+clone|sudo|chmod|chown"
            r"|bash|zsh|powershell|pwsh|docker|podman|kubectl|unpkg|jsdelivr|cdnjs)\b",
            re.IGNORECASE,
        ),
    ),
    (
        "settings, credentials, or agent config file reference",
        re.compile(
            r"(?:\.mcp\.json\b|\bsettings\.json\b|\bmcp_config\.json\b|\bCLAUDE\.md\b|\bAGENTS\.md\b"
            r"|\.cursor-plugin\b|\.antigravity-plugin\b|\.codex-plugin\b|\.cursorrules\b"
            r"|(?<![A-Za-z0-9_-])\.env\b|\bcredentials\b)",
            re.IGNORECASE,
        ),
    ),
    (
        "Claude hook event name",
        re.compile(
            r"\b(?:SessionStart|SessionEnd|PreToolUse|PostToolUse|PostToolUseFailure"
            r"|UserPromptSubmit|SubagentStart|SubagentStop|PreCompact|PermissionRequest|Notification)\b"
        ),
    ),
    (
        "Claude Code CLI option",
        re.compile(
            r"--(?:allowedTools|disallowedTools|dangerously-skip-permissions|permission-mode"
            r"|mcp-config|system-prompt|append-system-prompt|plugin-dir|marketplace|strict|profile)\b"
        ),
    ),
    (
        "other AI agent or CLI reference",
        re.compile(
            r"\b(?:codex|cursor|agy|antigravity|gemini|copilot|vscode|chatgpt|openai|windsurf|cline|aider|devin)\b",
            re.IGNORECASE,
        ),
    ),
    (
        "shell or template variable",
        re.compile(r"\$\{[^}]+\}|\$[A-Za-z_][A-Za-z0-9_]*"),
    ),
    (
        "HTML character entity",
        re.compile(r"&(?:#\d+|#x[0-9a-fA-F]+|nbsp|amp|lt|gt|quot|apos|mdash|ndash|hellip|copy|reg|trade);"),
    ),
    (
        "raw HTML link, image, or script tag",
        re.compile(r"<(?:a\s+href|img|source|picture|iframe|script)\b", re.IGNORECASE),
    ),
    (
        "markdown image reference",
        re.compile(r"!\[[^\]]*\]\([^)]*\)"),
    ),
    (
        "image or font filename reference",
        re.compile(r"\b[A-Za-z0-9_-]+\.(?:png|jpg|jpeg|gif|webp|svg|ico|woff|woff2|ttf|otf|eot)\b|\bassets/", re.IGNORECASE),
    ),
]

NON_URL_FILE_RULES: list[tuple[str, re.Pattern[str]]] = [
    (
        "URI scheme or web address outside README/manifest link fields",
        re.compile(r"[a-zA-Z][a-zA-Z0-9+.-]*://|\b(?:tel|mailto|javascript|vscode|cursor):"),
    ),
    (
        "window.* address-like code expression",
        re.compile(r"\bwindow\.[A-Za-z_][A-Za-z0-9_]*\b"),
    ),
    (
        "reference to README/LICENSE/manifest link file or field",
        re.compile(r"\b(?:README(?:\.md)?|CHANGELOG(?:\.md)?|LICENSE|plugin\.json|homepage|privacyPolicyUrl)\b"),
    ),
]

MD_LINK_RE = re.compile(r"\[([^\]]*)\]\(([^)]*)\)")
DOTTED_TOKEN_RE = re.compile(r"(?<![\w])([A-Za-z0-9_-]+(?:\.[A-Za-z0-9_-]+)+)(?![\w])")
PLACEHOLDER_DOTTED_RE = re.compile(r"(?:<[A-Za-z0-9_-]+>|\{[A-Za-z0-9_-]+\}|\[[A-Za-z0-9_-]+\])(?:\.[A-Za-z0-9_-]+)+")


def check_markdown_links(rel: str, lineno: int, line: str, plugin_dir: str, errors: list[str]) -> list[tuple[int, int]]:
    """Validate markdown links are plain [text](target) and return relative-link spans."""
    relative_target_spans: list[tuple[int, int]] = []
    for match in MD_LINK_RE.finditer(line):
        label, target = match.group(1), match.group(2)
        if not label or not target:
            errors.append(f"{rel}:{lineno}: empty markdown link label or target: {match.group(0)!r}")
            continue
        if any(ch.isspace() for ch in target) or any(ch in target for ch in '<>"\''):
            errors.append(f"{rel}:{lineno}: non-plain markdown link target: {match.group(0)!r}")
            continue
        if "(" in label or ")" in label:
            errors.append(f"{rel}:{lineno}: parentheses inside markdown link text: {match.group(0)!r}")
        if not re.match(r"^[a-zA-Z][a-zA-Z0-9+.-]*://", target) and not target.startswith("#"):
            # Relative link inside plugin — verify target exists relative to file
            file_dir = os.path.dirname(os.path.join(plugin_dir, rel))
            resolved = os.path.normpath(os.path.join(file_dir, target))
            if not resolved.startswith(os.path.normpath(plugin_dir) + os.sep) or not os.path.isfile(resolved):
                errors.append(f"{rel}:{lineno}: broken or out-of-plugin relative link target: {target!r}")
            else:
                relative_target_spans.append(match.span(2))
    return relative_target_spans


def check_text_lines(
    rel: str,
    lines: list[str],
    plugin_dir: str,
    allow_urls: bool,
    errors: list[str],
) -> None:
    for lineno, line in enumerate(lines, 1):
        for label, rx in ALL_TEXT_RULES:
            hit = rx.search(line)
            if hit:
                errors.append(f"{rel}:{lineno}: forbidden {label}: {hit.group(0)!r}")

        rel_spans = check_markdown_links(rel, lineno, line, plugin_dir, errors)

        if not allow_urls:
            for label, rx in NON_URL_FILE_RULES:
                hit = rx.search(line)
                if hit:
                    errors.append(f"{rel}:{lineno}: forbidden {label}: {hit.group(0)!r}")

            for m in DOTTED_TOKEN_RE.finditer(line):
                # Skip validated relative markdown link targets like (references/plan-guide.md)
                if any(start <= m.start(1) and m.end(1) <= end for start, end in rel_spans):
                    continue
                token = m.group(1)
                parts = token.split(".")
                if all(p.isdigit() for p in parts):
                    continue
                # Check both final suffix and intermediate labels (e.g. nudge.live.start -> .live)
                bad_tlds = [p.lower() for p in parts[1:] if p.lower() in IANA_TLDS]
                if bad_tlds:
                    errors.append(
                        f"{rel}:{lineno}: domain-like dotted identifier ({bad_tlds[0]!r} is an IANA TLD): {token!r}"
                    )

            for m in PLACEHOLDER_DOTTED_RE.finditer(line):
                token = m.group(0)
                parts = token.split(".")
                bad_tlds = [p.lower() for p in parts[1:] if p.lower() in IANA_TLDS]
                if bad_tlds:
                    errors.append(
                        f"{rel}:{lineno}: domain-like placeholder identifier ({bad_tlds[0]!r} is an IANA TLD): {token!r}"
                    )


def check_plugin_json(plugin_dir: str, errors: list[str]) -> None:
    rel = os.path.join(".claude-plugin", "plugin.json")
    path = os.path.join(plugin_dir, rel)
    with open(path, "r", encoding="utf-8") as f:
        data = json.load(f)

    extra_keys = sorted(set(data.keys()) - ALLOWED_PLUGIN_JSON_KEYS)
    if extra_keys:
        errors.append(f"{rel}: unrecognized top-level fields: {extra_keys}")

    link_fields = {"homepage", "privacyPolicyUrl", "repository"}
    for key, value in data.items():
        if key in link_fields:
            if (
                not isinstance(value, str)
                or not value.startswith("https://")
                or any(ch.isspace() for ch in value)
                or re.search(r"\$\{[^}]+\}|\$[A-Za-z_][A-Za-z0-9_]*", value)
            ):
                errors.append(f"{rel}: link field {key!r} must be a plain https:// URL without variables or whitespace")
            continue
        if key == "author" and isinstance(value, dict):
            for ak, av in value.items():
                if ak == "url":
                    if (
                        not isinstance(av, str)
                        or not av.startswith("https://")
                        or any(ch.isspace() for ch in av)
                        or re.search(r"\$\{[^}]+\}|\$[A-Za-z_][A-Za-z0-9_]*", av)
                    ):
                        errors.append(f"{rel}: author.url must be a plain https:// URL without variables or whitespace")
                elif isinstance(av, str):
                    check_text_lines(f"{rel} (author.{ak})", [av], plugin_dir, allow_urls=False, errors=errors)
            continue
        if isinstance(value, str):
            check_text_lines(f"{rel} ({key})", [value], plugin_dir, allow_urls=False, errors=errors)
        elif isinstance(value, list):
            for idx, item in enumerate(value):
                if isinstance(item, str):
                    check_text_lines(f"{rel} ({key}[{idx}])", [item], plugin_dir, allow_urls=False, errors=errors)


def check_mcp_json(plugin_dir: str, errors: list[str]) -> None:
    rel = ".mcp.json"
    path = os.path.join(plugin_dir, rel)
    with open(path, "r", encoding="utf-8") as f:
        raw = f.read()
    if re.search(r"\$\{[^}]+\}|\$[A-Za-z_][A-Za-z0-9_]*", raw):
        errors.append(f"{rel}: forbidden variable expansion inside .mcp.json")
    data = json.loads(raw)
    servers = data.get("mcpServers")
    if not isinstance(servers, dict) or not servers:
        errors.append(f"{rel}: mcpServers must be a non-empty object")
        return
    for name, cfg in servers.items():
        if not isinstance(cfg, dict):
            errors.append(f"{rel}: server {name!r} must be an object")
            continue
        for bad_key in ("command", "args", "env"):
            if bad_key in cfg:
                errors.append(f"{rel}: server {name!r} must not declare local launcher field {bad_key!r}")
        url = cfg.get("url")
        if not isinstance(url, str) or not url.startswith("https://"):
            errors.append(f"{rel}: server {name!r} must declare an https:// url")


def main() -> int:
    if len(sys.argv) != 2:
        print(f"usage: {sys.argv[0]} <repo-root>", file=sys.stderr)
        return 2

    root = os.path.abspath(sys.argv[1])
    plugin_dir = os.path.join(root, PLUGIN_REL)
    if not os.path.isdir(plugin_dir):
        print(f"error: missing Claude plugin directory: {PLUGIN_REL}", file=sys.stderr)
        return 1

    errors: list[str] = []
    icon_found = False

    for dirpath, dirnames, filenames in os.walk(plugin_dir):
        rel_dir = os.path.relpath(dirpath, plugin_dir)
        for d in list(dirnames):
            if d in FORBIDDEN_ENTRIES:
                bad_rel = os.path.normpath(os.path.join(rel_dir, d))
                errors.append(f"{bad_rel}: forbidden non-Claude directory inside {PLUGIN_REL}")
                dirnames.remove(d)
        for fn in sorted(filenames):
            rel = os.path.normpath(os.path.join(rel_dir, fn))
            full = os.path.join(dirpath, fn)
            if fn in FORBIDDEN_ENTRIES:
                errors.append(f"{rel}: forbidden file inside {PLUGIN_REL}")
                continue

            _, ext = os.path.splitext(fn.lower())
            if ext in ASSET_EXTENSIONS:
                if rel == ALLOWED_ICON_REL:
                    icon_found = True
                else:
                    errors.append(f"{rel}: forbidden image/font inside {PLUGIN_REL} (only {ALLOWED_ICON_REL} is allowed)")
                continue

            if rel == os.path.join(".claude-plugin", "plugin.json"):
                check_plugin_json(plugin_dir, errors)
                continue
            if rel == ".mcp.json":
                check_mcp_json(plugin_dir, errors)
                continue
            if rel == "LICENSE":
                with open(full, "r", encoding="utf-8") as f:
                    check_text_lines(rel, f.read().splitlines(), plugin_dir, allow_urls=True, errors=errors)
                continue

            with open(full, "r", encoding="utf-8") as f:
                lines = f.read().splitlines()

            allow_urls = rel in ("README.md", "CHANGELOG.md")
            check_text_lines(rel, lines, plugin_dir, allow_urls=allow_urls, errors=errors)

            if rel == "README.md":
                words = re.findall(r"[A-Za-z0-9]+", " ".join(lines))
                if len(words) < 40:
                    errors.append(f"{rel}: README too short for Claude Directory ({len(words)} < 40 words)")
                for lineno, line in enumerate(lines, 1):
                    hit = re.search(r"\b(?:README\.md|plugin\.json|privacyPolicyUrl)\b", line)
                    if hit:
                        errors.append(f"{rel}:{lineno}: README names internal manifest/file: {hit.group(0)!r}")

    if not icon_found:
        errors.append(f"{ALLOWED_ICON_REL}: missing required plugin icon")

    if errors:
        print("error: Claude Plugin Directory policy check failed:", file=sys.stderr)
        for err in errors:
            print(f"  - {err}", file=sys.stderr)
        return 1

    print("OK: Claude Plugin Directory policy check passed")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
