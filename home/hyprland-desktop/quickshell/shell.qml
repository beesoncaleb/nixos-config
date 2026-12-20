//@ pragma IconTheme Papirus-Dark

import Quickshell
import Quickshell.Hyprland
import QtQuick

ShellRoot {
	id: root

	Connections {
		target: Hyprland
		function onRawEvent(event) {
			const name = event.name
			if (name === "openwindow" || name === "closewindow" || name === "movewindow"
				|| name === "movewindowv2" || name === "changefloatingmode" || name === "workspace"
				|| name === "focusedmon" || name === "activewindow")
				Hyprland.refreshToplevels()
		}
	}

	Variants {
		model: Quickshell.screens

		Bar {}
	}
}
