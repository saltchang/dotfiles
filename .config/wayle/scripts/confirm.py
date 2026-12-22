#!/usr/bin/python3
"""Ask before running a command, in a dialog styled like the wayle bar.

Usage: confirm.py <icon name> <action label> <command> [args...]
Runs the command only when the user clicks the action. Escape, a click outside, or any failure runs nothing.
"""

import os
import sys
from ctypes import CDLL

# gtk4-layer-shell must be loaded before GTK loads libwayland.
CDLL("libgtk4-layer-shell.so.0")

import gi

gi.require_version("Gdk", "4.0")
gi.require_version("Gtk", "4.0")
gi.require_version("Gtk4LayerShell", "1.0")
from gi.repository import Gdk, Gio, Gtk, Gtk4LayerShell as LayerShell

# Colors, font and spacing follow ../config.toml.
CSS = """
window { background: rgba(0, 0, 0, 0.45); }
.dialog {
    background: #00070b; border: 1px solid #0a2433; border-radius: 16px; padding: 32px;
    font-family: "JetBrainsMono Nerd Font Mono"; font-size: 16px; font-weight: 600; color: #99c1f1;
}
.dialog .icon { background: rgba(235, 160, 172, 0.12); border-radius: 999px; padding: 20px; color: #eba0ac; }
.dialog .title { font-size: 22px; font-weight: 700; }
.dialog .hint { font-size: 14px; color: alpha(#99c1f1, 0.7); }
.dialog button {
    background: #011420; border: none; border-radius: 8px; box-shadow: none; outline: none;
    padding: 12px 20px; min-height: 0; font-weight: 600; color: #99c1f1;
}
.dialog button.danger { color: #eba0ac; }
.dialog button:hover, .dialog button:focus { background: #0a2433; }
.dialog button:focus { box-shadow: inset 0 -3px #f5c2e7; }
"""


def main() -> None:
    icon, label, command = sys.argv[1], sys.argv[2], sys.argv[3:]
    confirmed = False

    def activate(app: Gtk.Application) -> None:
        provider = Gtk.CssProvider()
        provider.load_from_string(CSS)
        Gtk.StyleContext.add_provider_for_display(
            Gdk.Display.get_default(), provider, Gtk.STYLE_PROVIDER_PRIORITY_USER
        )

        window = Gtk.ApplicationWindow(application=app)
        LayerShell.init_for_window(window)
        LayerShell.set_namespace(window, "wayle-confirm")
        LayerShell.set_layer(window, LayerShell.Layer.OVERLAY)
        LayerShell.set_keyboard_mode(window, LayerShell.KeyboardMode.EXCLUSIVE)
        LayerShell.set_exclusive_zone(window, -1)
        for edge in (LayerShell.Edge.TOP, LayerShell.Edge.BOTTOM, LayerShell.Edge.LEFT, LayerShell.Edge.RIGHT):
            LayerShell.set_anchor(window, edge, True)

        def confirm(_button: Gtk.Button) -> None:
            nonlocal confirmed
            confirmed = True
            window.close()

        cancel_button = Gtk.Button(label="取消")
        cancel_button.connect("clicked", lambda _: window.close())
        confirm_button = Gtk.Button(label=label, css_classes=["danger"])
        confirm_button.connect("clicked", confirm)

        buttons = Gtk.Box(spacing=12, homogeneous=True, margin_top=20)
        for button in (cancel_button, confirm_button):
            button.set_hexpand(True)
            buttons.append(button)

        dialog = Gtk.Box(
            orientation=Gtk.Orientation.VERTICAL,
            spacing=12,
            width_request=400,
            halign=Gtk.Align.CENTER,
            valign=Gtk.Align.CENTER,
            css_classes=["dialog"],
        )
        dialog.append(
            Gtk.Image(icon_name=icon, pixel_size=40, halign=Gtk.Align.CENTER, margin_bottom=8, css_classes=["icon"])
        )
        dialog.append(Gtk.Label(label=f"確定要{label}嗎？", css_classes=["title"]))
        dialog.append(Gtk.Label(label="尚未儲存的內容會遺失", css_classes=["hint"]))
        dialog.append(buttons)
        window.set_child(dialog)

        def on_click(_gesture: Gtk.GestureClick, _presses: int, x: float, y: float) -> None:
            if window.pick(x, y, Gtk.PickFlags.DEFAULT) in (window, None):
                window.close()

        click = Gtk.GestureClick()
        click.connect("released", on_click)
        window.add_controller(click)

        keys = Gtk.EventControllerKey()
        keys.connect("key-pressed", lambda _c, key, *_: key == Gdk.KEY_Escape and (window.close() or True))
        window.add_controller(keys)

        window.present()
        cancel_button.grab_focus()

    # NON_UNIQUE: a second dialog must ask about its own command, not reopen the first one.
    app = Gtk.Application(flags=Gio.ApplicationFlags.NON_UNIQUE)
    app.connect("activate", activate)
    app.run(None)

    if confirmed:
        os.execvp(command[0], command)


if __name__ == "__main__":
    main()
