#!/usr/bin/env python3
"""Dunst rule script: show a Discord notification again with its markdown rendered."""
import html
import os
import re
import subprocess
import xml.etree.ElementTree as ElementTree

SHOWN_AS = "Discord (formatted)"
STYLES = [
    (r"\*\*\*(.+?)\*\*\*", r"<b><i>\1</i></b>"),
    (r"\*\*(.+?)\*\*", r"<b>\1</b>"),
    (r"__(.+?)__", r"<u>\1</u>"),
    (r"~~(.+?)~~", r"<s>\1</s>"),
    (r"(?<![\w*])\*(?!\s)([^*\n]+?)\*(?![\w*])", r"<i>\1</i>"),
    (r"(?<![\w_])_(?!\s)([^_\n]+?)_(?![\w_])", r"<i>\1</i>"),
    (r"(?m)^#{1,3} (.+)$", r"<b>\1</b>"),
    (r"(?m)^-# (.+)$", r"<small>\1</small>"),
    (r"(?m)^&gt; (.+)$", r"▎<i>\1</i>"),
]


def plain(text):
    text = html.unescape(text)
    text = re.sub("[\u2066-\u2069]", "", text)
    text = re.sub(r"<a?(:\w+:)\d+>", r"\1", text)
    text = re.sub(r"\|\|.+?\|\|", "[spoiler]", text, flags=re.DOTALL)
    return re.sub(r"\[([^\]\n]+)\]\(<?https?://[^)\s]+\)", r"\1", text)


def is_valid(markup):
    try:
        ElementTree.fromstring(f"<x>{markup}</x>")
        return True
    except ElementTree.ParseError:
        return False


def style(text):
    markup = html.escape(text, quote=False)
    for pattern, replacement in STYLES:
        markup = re.sub(pattern, replacement, markup)
    return markup if is_valid(markup) else html.escape(text, quote=False)


def render(text):
    parts = re.split(r"```(?:\w+\n)?(.+?)```|`([^`\n]+)`", plain(text), flags=re.DOTALL)
    rendered = [style(parts[0])]
    for block, inline, after in zip(parts[1::3], parts[2::3], parts[3::3]):
        code = html.escape((block or inline).strip("\n"), quote=False)
        rendered += [f"<tt>{code}</tt>", style(after)]
    return "".join(rendered)


def main():
    env = os.environ
    icon = env.get("DUNST_ICON_PATH") or "discord"
    urgency = env.get("DUNST_URGENCY", "NORMAL").lower()
    clicked = subprocess.run(
        ["dunstify", "-a", SHOWN_AS, "-i", icon, "-u", urgency, "-A", "default,Open", "--",
         html.escape(plain(env.get("DUNST_SUMMARY", "")), quote=False),
         render(env.get("DUNST_BODY", ""))],
        capture_output=True, text=True, check=False).stdout.strip()
    if clicked == "default":
        subprocess.run(["i3-msg", '[class="^discord$"] focus'], check=False,
                       stdout=subprocess.DEVNULL)


if __name__ == "__main__":
    main()
