pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.Config

// Forces specific apps to always launch on the dedicated GPU instead of
// relying on Optimus/the driver to pick correctly (which is what fails
// intermittently). Mechanism: for each enabled app, write a user-level
// .desktop override in ~/.local/share/applications/ that wraps the app's
// original Exec= with NVIDIA PRIME render-offload env vars. Disabling
// deletes the override, so the system .desktop takes over again.
Singleton {
    id: gpu

    // [{ id, name, icon, enabled }]
    readonly property var apps: Settings.gpuOffloadApps

    function isTracked(id) {
        return gpu.apps.some(a => a.id === id)
    }

    function addApp(entry) {
        if (!entry || !entry.id || gpu.isTracked(entry.id)) return
        const list = gpu.apps.slice()
        list.push({ id: entry.id, name: entry.name ?? entry.id, icon: entry.icon ?? "", enabled: false })
        Settings.gpuOffloadApps = list
    }

    function removeApp(id) {
        Settings.gpuOffloadApps = gpu.apps.filter(a => a.id !== id)
        applyProc.command = ["sh", "-c", "rm -f \"$HOME/.local/share/applications/$1.desktop\"", "_", id]
        applyProc.running = true
    }

    function setEnabled(id, on) {
        const list = gpu.apps.slice()
        const i = list.findIndex(a => a.id === id)
        if (i === -1) return
        list[i] = Object.assign({}, list[i], { enabled: on })
        Settings.gpuOffloadApps = list

        applyProc.command = on
            ? ["sh", "-c", gpu._enableScript(), "_", id]
            : ["sh", "-c", "rm -f \"$HOME/.local/share/applications/$1.desktop\"", "_", id]
        applyProc.running = true
    }

    // NVIDIA PRIME render offload (Optimus, Wayland). If your machine is
    // AMD/Intel muxless instead, replace this whole line with "DRI_PRIME=1".
    readonly property string _envVars:
        "__NV_PRIME_RENDER_OFFLOAD=1 __NV_PRIME_RENDER_OFFLOAD_PROVIDER=NVIDIA-G0 " +
        "__GLX_VENDOR_LIBRARY_NAME=nvidia __VK_LAYER_NV_optimus=NVIDIA_only"

    // Finds the system .desktop for $1, strips field codes (%f/%F/%u/%U/%i/
    // %c/%k) from its Exec= line, prefixes the offload vars, and saves the
    // result as a user override.
    function _enableScript() {
        return [
            "set -e",
            "id=\"$1\"",
            "src=$(find /usr/share/applications /var/lib/flatpak/exports/share/applications " +
                "\"$HOME/.local/share/flatpak/exports/share/applications\" " +
                "-maxdepth 3 -iname \"$id.desktop\" 2>/dev/null | head -n1)",
            "[ -z \"$src\" ] && exit 1",
            "mkdir -p \"$HOME/.local/share/applications\"",
            "dst=\"$HOME/.local/share/applications/$id.desktop\"",
            "awk -v vars='" + gpu._envVars + "' '" +
                "/^Exec=/ { sub(/^Exec=/, \"\"); gsub(/%[fFuUick]/, \"\"); print \"Exec=env \" vars \" \" $0; next } " +
                "{ print }' \"$src\" > \"$dst\"",
            "update-desktop-database \"$HOME/.local/share/applications\" 2>/dev/null || true"
        ].join("\n")
    }

    Process { id: applyProc }
}
