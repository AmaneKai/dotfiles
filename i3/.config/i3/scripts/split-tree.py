import json
import sys

FIELD_SEP = "\x1f"
SPLIT_LAYOUTS = ("splith", "splitv")
MIN_SPLIT_CHILDREN = 2
MAX_TITLE_LENGTH = 72


def is_leaf(node):
    return node.get("window") is not None


def is_split(node):
    return (
        node.get("layout") in SPLIT_LAYOUTS
        and len(node.get("nodes", [])) >= MIN_SPLIT_CHILDREN
    )


def walk_tiled(node, ancestors):
    if is_leaf(node):
        yield node, ancestors
        return
    path = ancestors + [node]
    for child in node.get("nodes", []):
        yield from walk_tiled(child, path)


def has_focused_leaf(node):
    return any(leaf.get("focused") for leaf, _ in walk_tiled(node, []))


def find_workspace(node):
    if node.get("type") == "workspace":
        return node if has_focused_leaf(node) else None
    for child in node.get("nodes", []):
        found = find_workspace(child)
        if found is not None:
            return found
    return None


def split_context(ancestors):
    split_node = next((node for node in reversed(ancestors) if is_split(node)), None)
    if split_node is None:
        return None, None, None
    split_index = ancestors.index(split_node)
    tabbed_index = next(
        (
            index
            for index in range(split_index - 1, -1, -1)
            if ancestors[index].get("layout") == "tabbed"
        ),
        None,
    )
    if tabbed_index is None:
        return split_node, None, split_node
    return split_node, ancestors[tabbed_index], ancestors[tabbed_index + 1]


def short_app(node):
    props = node.get("window_properties") or {}
    raw = props.get("class") or props.get("instance") or ""
    return raw.rsplit(".", 1)[-1].replace(FIELD_SEP, " ")


def clean_title(node):
    text = " ".join((node.get("name") or "").replace(FIELD_SEP, " ").split())
    if len(text) <= MAX_TITLE_LENGTH:
        return text
    return text[:MAX_TITLE_LENGTH] + "…"


def emit_record(*fields):
    print(FIELD_SEP.join(fields))


def main():
    workspace = find_workspace(json.load(sys.stdin))
    if workspace is None:
        return
    leaves = list(walk_tiled(workspace, []))
    anchor_pair = next(((leaf, path) for leaf, path in leaves if leaf.get("focused")), None)
    if anchor_pair is None:
        return
    anchor, anchor_path = anchor_pair
    split_node, tabbed_node, unsplit_root = split_context(anchor_path)
    split_ids = [leaf["id"] for leaf, _ in walk_tiled(unsplit_root, [])] if unsplit_root else []
    split_set = set(split_ids)
    split_members = [str(window_id) for window_id in split_ids]
    emit_record(
        "ANCHOR",
        str(anchor["id"]),
        str(split_node["id"]) if split_node else "",
        str(tabbed_node["id"]) if tabbed_node else "",
        ",".join(split_members),
    )
    for leaf, _ in leaves:
        if leaf["id"] == anchor["id"]:
            continue
        in_split = "1" if leaf["id"] in split_set else "0"
        emit_record("WINDOW", str(leaf["id"]), in_split, short_app(leaf), clean_title(leaf))


if __name__ == "__main__":
    main()
