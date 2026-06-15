import QtQuick
import qs.config
import qs.services

Rectangle {
    id: panel

    property string passwordFor: ""

    color: Theme.surface
    radius: Theme.innerRadius

    function signalIcon(s: int): string {
        if (s < 25) return "󰤟";
        if (s < 50) return "󰤢";
        if (s < 75) return "󰤥";
        return "󰤨";
    }

    Column {
        anchors.fill: parent
        anchors.margins: 10
        spacing: 6

        Item {
            id: header
            width: parent.width
            height: 20

            Text {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                text: Network.busy ? "Connecting..." : "Networks"
                color: Theme.fgDim
                font.family: Theme.font
                font.pixelSize: Theme.fontSizeSmall
            }

            Text {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                text: "󰑐"
                color: refreshArea.containsMouse ? Theme.fg : Theme.fgDim
                font.family: Theme.iconFont
                font.pixelSize: 13

                MouseArea {
                    id: refreshArea
                    anchors.fill: parent
                    anchors.margins: -4
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Network.refresh()
                }
            }
        }

        Text {
            visible: Network.connectError.length > 0
            width: parent.width
            text: Network.connectError
            color: Theme.fgDim
            font.family: Theme.font
            font.pixelSize: 10
            elide: Text.ElideRight
        }

        ListView {
            width: parent.width
            height: parent.height - y
            clip: true
            spacing: 2
            model: Network.networks

            delegate: Column {
                id: entry

                required property var modelData

                width: ListView.view.width

                Rectangle {
                    width: parent.width
                    height: 36
                    radius: 8
                    color: rowArea.containsMouse ? Theme.surfaceHover : "transparent"

                    Row {
                        anchors.left: parent.left
                        anchors.leftMargin: 10
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 8

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: panel.signalIcon(entry.modelData.strength)
                            color: Theme.fg
                            font.family: Theme.iconFont
                            font.pixelSize: 13
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: entry.modelData.ssid
                            color: entry.modelData.active ? Theme.fg : Theme.fgDim
                            font.family: Theme.font
                            font.pixelSize: Theme.fontSizeSmall
                            font.bold: entry.modelData.active
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: entry.modelData.secured
                            text: "󰌾"
                            color: Theme.fgMuted
                            font.family: Theme.iconFont
                            font.pixelSize: 11
                        }
                    }

                    Text {
                        anchors.right: parent.right
                        anchors.rightMargin: 10
                        anchors.verticalCenter: parent.verticalCenter
                        visible: entry.modelData.active
                        text: "󰄬"
                        color: Theme.fg
                        font.family: Theme.iconFont
                        font.pixelSize: 12
                    }

                    MouseArea {
                        id: rowArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            const net = entry.modelData;
                            if (net.active) {
                                Network.disconnect(net.ssid);
                            } else if (!net.secured || net.known) {
                                panel.passwordFor = "";
                                Network.connect(net.ssid, "");
                            } else {
                                panel.passwordFor =
                                    panel.passwordFor === net.ssid ? "" : net.ssid;
                            }
                        }
                    }
                }

                Rectangle {
                    visible: panel.passwordFor === entry.modelData.ssid
                    width: parent.width
                    height: visible ? 36 : 0
                    radius: 8
                    color: Theme.surfaceHover

                    TextInput {
                        id: pwInput
                        anchors.left: parent.left
                        anchors.leftMargin: 12
                        anchors.right: joinBtn.left
                        anchors.rightMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        echoMode: TextInput.Password
                        color: Theme.fg
                        font.family: Theme.font
                        font.pixelSize: Theme.fontSizeSmall
                        clip: true
                        onVisibleChanged: if (visible) forceActiveFocus()
                        onAccepted: joinBtn.join()

                        Text {
                            visible: pwInput.text.length === 0
                            text: "Password"
                            color: Theme.fgMuted
                            font.family: Theme.font
                            font.pixelSize: Theme.fontSizeSmall
                        }
                    }

                    Text {
                        id: joinBtn
                        anchors.right: parent.right
                        anchors.rightMargin: 12
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Join"
                        color: joinArea.containsMouse ? Theme.fg : Theme.fgDim
                        font.family: Theme.font
                        font.pixelSize: Theme.fontSizeSmall
                        font.bold: true

                        function join() {
                            Network.connect(entry.modelData.ssid, pwInput.text);
                            panel.passwordFor = "";
                        }

                        MouseArea {
                            id: joinArea
                            anchors.fill: parent
                            anchors.margins: -6
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: joinBtn.join()
                        }
                    }
                }
            }
        }
    }
}
