#!/usr/bin/env python3
"""
Autotiling for sway: a new window opens beside the window that had focus if
that window was wide, or below it if it was tall, so windows spiral into the
free space.

The split is made after the window appears rather than prepared on every focus
change: preparing it wraps the focused window in an invisible group of one. A
group is only ever created to hold two windows:
  - if the parent holds just these two windows, its layout is switched;
  - otherwise the old window is wrapped in a new group and the new window is
    moved in beside it.

Tab stacks, floating and fullscreen windows are left alone.
Started from sway/config with `exec`. Commands wait for the tree to settle:
ones that arrive while containers are still mapping can take swayfx down.
"""

import threading

import i3ipc

SETTLE_SECONDS = 0.05
AUTOTILE_MARK = '_autotiling'
TABS = ('tabbed', 'stacked')

_last = {'id': None}   # last focused tiled window
_lock = threading.Lock()


def is_tiled_window(con):
    return bool(con.app_id or con.window_class) and con.type == 'con' and not con.fullscreen_mode


def later(fn, *args):
    timer = threading.Timer(SETTLE_SECONDS, fn, args=args)
    timer.daemon = True
    timer.start()
    return timer

def on_focus(_ipc, event):
    if is_tiled_window(event.container):
        _last['id'] = event.container.id


def on_new(ipc, event):
    if _last['id'] is not None:
        later(place, ipc, event.container.id, _last['id'])


def place(ipc, new_id, prev_id):
    with _lock:
        tree = ipc.get_tree()
        new, prev = tree.find_by_id(new_id), tree.find_by_id(prev_id)
        if new is None or prev is None or not is_tiled_window(new) or not is_tiled_window(prev):
            return
        parent = new.parent
        if parent is None or prev.parent is None or prev.parent.id != parent.id:
            return  # not opened beside the previously focused window
        if parent.layout in TABS:
            return  # opened as a new tab

        # The size the previous window had before the new one took its share:
        # sway gives the new window 1/n of the parent and scales the others by
        # (n-1)/n along the parent's axis.
        n = len(parent.nodes)
        width, height = prev.rect.width, prev.rect.height
        if parent.layout == 'splith':
            width = width * n / (n - 1)
        elif parent.layout == 'splitv':
            height = height * n / (n - 1)
        want = 'splitv' if height > width else 'splith'
        if parent.layout == want:
            return

        if n == 2:
            ipc.command(f'[con_id={prev.id}] layout {want}')
        else:
            ipc.command(
                f'[con_id={prev.id}] split {want[5:]}; '
                f'[con_id={prev.id}] mark --add {AUTOTILE_MARK}; '
                f'[con_id={new.id}] move container to mark {AUTOTILE_MARK}; '
                f'[con_id={prev.id}] unmark {AUTOTILE_MARK}; '
                f'[con_id={new.id}] focus'
            )


if __name__ == '__main__':
    ipc = i3ipc.Connection()
    ipc.on('window::focus', on_focus)
    ipc.on('window::new', on_new)
    ipc.main()
