#!/usr/bin/env python3
"""
Smart shadows for swayfx: no shadow on a window that is alone on its workspace.

With smart_gaps on, a lone tiled window touches the screen edges, so its
shadow falls onto waybar and darkens the bar's top edge. swayfx has
smart_gaps and smart_corner_radius but no smart shadows, so this script
switches the shadow off per window whenever a workspace shows exactly one
tiled window (a tabbed/stacked container counts as its one visible tab), and
back on when it shares the workspace again. Floating windows keep theirs.

Started from sway/config with `exec`. Like inactive-opacity.py, updates are
debounced and only changed values are sent: commands that arrive while
containers are still mapping can take swayfx down.
"""

import threading

import i3ipc

DEBOUNCE_SECONDS = 0.1

_applied = {}                  # con_id -> True (shadow on) / False (off)
_timer = None
_send_lock = threading.Lock()


def is_window(con):
    return bool(con.app_id or con.window_class)


def tiled_leaves(con):
    """All tiled windows below con (floating_nodes are not descended)."""
    if not con.nodes:
        return [con] if is_window(con) else []
    return [leaf for child in con.nodes for leaf in tiled_leaves(child)]


def shown_leaves(con):
    """Tiled windows that are on screen whenever con's workspace is.

    Worked out from the layout rather than sway's `visible` flag, which is
    false on hidden workspaces: relying on it re-enabled the shadow there, and
    it flashed on every switch until the next update caught up.
    """
    if not con.nodes:
        return [con] if is_window(con) else []
    children = con.nodes
    if con.layout in ('tabbed', 'stacked'):
        # Only the active tab shows: the first child in focus order.
        by_id = {child.id: child for child in con.nodes}
        active = next((by_id[i] for i in con.focus if i in by_id), con.nodes[0])
        children = [active]
    return [leaf for child in children for leaf in shown_leaves(child)]


def apply(ipc):
    with _send_lock:
        live = set()
        for ws in ipc.get_tree().workspaces():
            leaves = tiled_leaves(ws)
            visible = shown_leaves(ws)
            alone = len(visible) == 1
            for con in leaves:
                live.add(con.id)
                want = not (alone and con.id == visible[0].id)
                if _applied.get(con.id) == want:
                    continue
                _applied[con.id] = want
                ipc.command(f'[con_id={con.id}] shadows {"enable" if want else "disable"}')
        for gone in set(_applied) - live:
            del _applied[gone]


def schedule(ipc, event=None):
    global _timer
    # A config reload re-applies the global `shadows enable`: forget what was sent.
    if event is not None and getattr(event, 'change', None) == 'reload':
        _applied.clear()
    if _timer is not None:
        _timer.cancel()
    _timer = threading.Timer(DEBOUNCE_SECONDS, apply, args=(ipc,))
    _timer.daemon = True
    _timer.start()


if __name__ == '__main__':
    ipc = i3ipc.Connection()
    apply(ipc)
    ipc.on('window', lambda conn, e: schedule(conn, e))
    ipc.on('workspace', lambda conn, e: schedule(conn, e))
    ipc.main()
