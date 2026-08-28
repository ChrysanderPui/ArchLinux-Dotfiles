import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import qs.Components
import qs.Config
import qs.Services

Popout {
    id: panel
    ns: "qs-ai-usage"
    cardWidth: 340
    cardMinWidth: 300
    scrollable: false
    shown: Globals.aiUsageOpen

    onShownChanged: if (shown) AiUsage.refresh(false)

    component UsageMeter: ColumnLayout {
        property string label: ""
        property real pct: 0
        Layout.fillWidth: true
        spacing: Theme.dp(2)

        RowLayout {
            Layout.fillWidth: true
            Text {
                text: label
                color: Theme.fgMuted
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize - 2
            }
            Item { Layout.fillWidth: true }
            Text {
                text: Math.round(pct) + "%"
                color: AiUsage.statusColor(pct)
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize - 2
                font.bold: true
            }
        }

        Rectangle {
            id: track
            Layout.fillWidth: true
            implicitHeight: Theme.dp(6)
            radius: height / 2
            color: Theme.withAlpha(Theme.overlay, 0.35)

            Rectangle {
                height: track.height
                width: track.width * Math.min(Math.max(pct, 0), 100) / 100
                radius: height / 2
                color: AiUsage.statusColor(pct)
                Behavior on width { NumberAnimation { duration: Theme.animFast } }
            }
        }
    }

    component ProviderCard: ColumnLayout {
        property string label: ""
        property var info: null
        Layout.fillWidth: true
        spacing: Theme.space4

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: inner.implicitHeight + Theme.space10 * 2
            radius: Theme.pillRadius
            color: Theme.surface
            border.width: Theme.hairline
            border.color: Theme.withAlpha(Theme.overlay, 0.28)

            ColumnLayout {
                id: inner
                anchors.fill: parent
                anchors.margins: Theme.space10
                spacing: Theme.space4

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: label
                        color: Theme.fg
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSize
                        font.bold: true
                    }
                    Item { Layout.fillWidth: true }
                    Text {
                        visible: info && info.ok
                        text: (info && info.ok) ? info.plan : ""
                        color: Theme.fgMuted
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSize - 2
                    }
                }

                Text {
                    Layout.fillWidth: true
                    visible: !info || !info.ok
                    text: (info && info.error) ? info.error : I18n.tr("loading…")
                    color: Theme.fgMuted
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize - 1
                    wrapMode: Text.WordWrap
                }

                UsageMeter {
                    visible: info && info.ok
                    label: I18n.tr("5-hour session")
                    pct: (info && info.ok) ? info.five_hour : 0
                }

                UsageMeter {
                    visible: info && info.ok
                    label: I18n.tr("Weekly")
                    pct: (info && info.ok) ? info.seven_day : 0
                }
            }
        }
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: Theme.space8

        Text {
            Layout.fillWidth: true
            text: I18n.tr("AI Usage")
            color: Theme.fg
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize + 2
            font.bold: true
        }

        Text {
            visible: AiUsage.loading
            text: "󰑮"
            color: Theme.accent
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize
            RotationAnimation on rotation {
                from: 0; to: 360
                duration: Theme.animLoop
                loops: Animation.Infinite
                running: parent.visible
            }
        }

        IconButton {
            icon: "󰑐"
            iconColor: Theme.fgMuted
            hoverIconColor: Theme.accent
            hoverColor: Theme.withAlpha(Theme.accent, 0.16)
            enabled: !AiUsage.loading
            onClicked: AiUsage.refresh(true)
        }
    }

    ProviderCard { label: "Claude"; info: AiUsage.claude }
    ProviderCard { label: "Codex"; info: AiUsage.codex }
}
