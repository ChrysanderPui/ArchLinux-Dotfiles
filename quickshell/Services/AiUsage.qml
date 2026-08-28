pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.Config

// Runs ~/.local/bin/ai-usage.sh and exposes Claude + Codex rate-limit usage.
// Same shape as PackageUpdates.qml: a Process kicked off by refresh(),
// parsed on stdout finish, polled on a Timer.
Singleton {
    id: au

    property bool loading: true
    // Each is either null (not fetched yet) or:
    // { ok: true, five_hour, five_hour_reset, seven_day, seven_day_reset, plan }
    // { ok: false, error }
    property var claude: null
    property var codex: null

    readonly property int worstPct: {
        let vals = []
        if (claude && claude.ok) vals.push(claude.five_hour)
        if (codex && codex.ok) vals.push(codex.five_hour)
        return vals.length ? Math.max(...vals) : -1
    }

    function statusColor(pct) {
        if (pct < 0) return Theme.fgDim
        if (pct >= 90) return Theme.red
        if (pct >= 70) return Theme.yellow
        return Theme.green
    }

    function refresh(force) {
        loading = true
        proc.command = force
            ? ["bash", Quickshell.env("HOME") + "/.local/bin/ai-usage.sh", "--force"]
            : ["bash", Quickshell.env("HOME") + "/.local/bin/ai-usage.sh"]
        proc.running = true
    }

    Process {
        id: proc
        stdout: StdioCollector {
            onStreamFinished: {
                au.loading = false
                try {
                    const data = JSON.parse(this.text)
                    au.claude = data.claude
                    au.codex = data.codex
                } catch (e) {
                    au.claude = { ok: false, error: "bad response from ai-usage.sh" }
                    au.codex = { ok: false, error: "bad response from ai-usage.sh" }
                }
            }
        }
    }

    Timer {
        interval: 60 * 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: au.refresh(false)
    }
}
