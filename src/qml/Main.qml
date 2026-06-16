import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: root

    readonly property var backend: logos.module("forum")
    property bool ready: false

    readonly property var posts:            backend ? backend.posts            : []
    readonly property var subscribedTopics: backend ? backend.subscribedTopics : []
    readonly property string forumName:     backend ? backend.forumName        : "Logos Forum"
    readonly property string identity:      backend ? backend.identity         : ""
    readonly property string status:        backend ? backend.status           : ""

    Connections {
        target: logos
        function onViewModuleReadyChanged(moduleName, isReady) {
            if (moduleName === "forum")
                root.ready = isReady && root.backend !== null;
        }
    }
    Component.onCompleted: {
        root.ready = root.backend !== null && logos.isViewModuleReady("forum");
    }

    // ── Palette ──────────────────────────────────────────────────────────────
    readonly property color bg:      "#0d1117"
    readonly property color surface: "#161b22"
    readonly property color border:  "#30363d"
    readonly property color accent:  "#58a6ff"
    readonly property color textPri: "#e6edf3"
    readonly property color textSec: "#8b949e"
    readonly property color success: "#56d364"
    readonly property color warning: "#f0883e"

    Rectangle {
        anchors.fill: parent
        color: root.bg

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 16
            spacing: 12

            // ── Header ───────────────────────────────────────────────────────
            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Text {
                    text: root.forumName
                    font.pixelSize: 18
                    font.bold: true
                    color: root.textPri
                }

                Item { Layout.fillWidth: true }

                Rectangle {
                    width: 8; height: 8
                    radius: 4
                    color: root.ready ? root.success : root.warning
                }
                Text {
                    text: root.ready ? root.status : "Connecting..."
                    font.pixelSize: 11
                    color: root.textSec
                }
            }

            Rectangle { color: root.border; height: 1; Layout.fillWidth: true }

            // ── Body: post list (left) + composer/topics (right) ─────────────
            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 12

                // Post list
                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    color: root.surface
                    radius: 6
                    clip: true

                    ListView {
                        id: postList
                        anchors.fill: parent
                        anchors.margins: 8
                        model: root.posts
                        spacing: 8
                        onCountChanged: positionViewAtBeginning()

                        delegate: Rectangle {
                            width: postList.width
                            height: postContent.implicitHeight + 16
                            color: "#1c2128"
                            radius: 4

                            ColumnLayout {
                                id: postContent
                                anchors { left: parent.left; right: parent.right; top: parent.top }
                                anchors.margins: 8
                                spacing: 4

                                RowLayout {
                                    spacing: 6
                                    Text {
                                        text: modelData["topic"] ?? ""
                                        font.pixelSize: 11
                                        font.bold: true
                                        color: root.accent
                                    }
                                    Text {
                                        text: "·"
                                        font.pixelSize: 11
                                        color: root.textSec
                                    }
                                    Text {
                                        text: modelData["sender"] ?? "anonymous"
                                        font.pixelSize: 11
                                        color: root.textSec
                                        elide: Text.ElideRight
                                        Layout.fillWidth: true
                                    }
                                }

                                Text {
                                    text: modelData["content"] ?? ""
                                    font.pixelSize: 13
                                    color: root.textPri
                                    wrapMode: Text.WordWrap
                                    Layout.fillWidth: true
                                }
                            }
                        }

                        Text {
                            anchors.centerIn: parent
                            visible: root.posts.length === 0
                            text: root.ready
                                  ? "No posts yet.\nSubscribe to a topic and wait for activity."
                                  : "Waiting for backend..."
                            color: root.textSec
                            font.pixelSize: 13
                            horizontalAlignment: Text.AlignHCenter
                        }
                    }
                }

                // Right panel: composer + subscriptions
                ColumnLayout {
                    Layout.preferredWidth: 220
                    Layout.fillHeight: true
                    spacing: 10

                    // Composer
                    Rectangle {
                        Layout.fillWidth: true
                        color: root.surface
                        radius: 6
                        implicitHeight: composerLayout.implicitHeight + 16

                        ColumnLayout {
                            id: composerLayout
                            anchors { left: parent.left; right: parent.right; top: parent.top }
                            anchors.margins: 10
                            spacing: 8

                            Text {
                                text: "New Post"
                                font.pixelSize: 13
                                font.bold: true
                                color: root.textPri
                            }

                            TextField {
                                id: topicField
                                Layout.fillWidth: true
                                placeholderText: "Topic"
                                font.pixelSize: 12
                                color: root.textPri
                                placeholderTextColor: root.textSec
                                background: Rectangle {
                                    color: "#0d1117"
                                    radius: 4
                                    border.color: topicField.activeFocus ? root.accent : root.border
                                    border.width: 1
                                }
                                leftPadding: 8; rightPadding: 8
                                enabled: root.ready
                            }

                            ScrollView {
                                Layout.fillWidth: true
                                implicitHeight: 80
                                clip: true

                                TextArea {
                                    id: contentArea
                                    placeholderText: "What's on your mind?"
                                    font.pixelSize: 12
                                    color: root.textPri
                                    placeholderTextColor: root.textSec
                                    wrapMode: TextArea.Wrap
                                    background: Rectangle {
                                        color: "#0d1117"
                                        radius: 4
                                        border.color: contentArea.activeFocus ? root.accent : root.border
                                        border.width: 1
                                    }
                                    leftPadding: 8; rightPadding: 8
                                    topPadding: 6; bottomPadding: 6
                                    enabled: root.ready
                                }
                            }

                            Button {
                                Layout.fillWidth: true
                                text: "Publish"
                                enabled: root.ready
                                        && topicField.text.trim() !== ""
                                        && contentArea.text.trim() !== ""
                                onClicked: {
                                    logos.watch(
                                        backend.publishPost(topicField.text.trim(), contentArea.text.trim()),
                                        function() { contentArea.text = "" },
                                        function(err) { console.warn("publish error:", err) }
                                    )
                                }
                                contentItem: Text {
                                    text: parent.text
                                    color: "#ffffff"
                                    font.pixelSize: 12
                                    horizontalAlignment: Text.AlignHCenter
                                }
                                background: Rectangle {
                                    radius: 4
                                    color: parent.enabled ? root.accent : root.border
                                }
                            }
                        }
                    }

                    // Topic subscriptions
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        color: root.surface
                        radius: 6
                        clip: true

                        ColumnLayout {
                            anchors { left: parent.left; right: parent.right; top: parent.top; bottom: parent.bottom }
                            anchors.margins: 10
                            spacing: 8

                            Text {
                                text: "Topics"
                                font.pixelSize: 13
                                font.bold: true
                                color: root.textPri
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 6

                                TextField {
                                    id: subField
                                    Layout.fillWidth: true
                                    placeholderText: "general"
                                    font.pixelSize: 12
                                    color: root.textPri
                                    placeholderTextColor: root.textSec
                                    background: Rectangle {
                                        color: "#0d1117"
                                        radius: 4
                                        border.color: subField.activeFocus ? root.accent : root.border
                                        border.width: 1
                                    }
                                    leftPadding: 8; rightPadding: 8
                                    enabled: root.ready
                                    onAccepted: subscribeBtn.clicked()
                                }

                                Button {
                                    id: subscribeBtn
                                    text: "+"
                                    enabled: root.ready && subField.text.trim() !== ""
                                    onClicked: {
                                        logos.watch(
                                            backend.subscribeTopic(subField.text.trim()),
                                            function() { subField.text = "" },
                                            function(err) { console.warn("subscribe error:", err) }
                                        )
                                    }
                                    contentItem: Text {
                                        text: parent.text
                                        color: "#ffffff"
                                        font.pixelSize: 14
                                        horizontalAlignment: Text.AlignHCenter
                                    }
                                    background: Rectangle {
                                        radius: 4
                                        color: parent.enabled ? root.success : root.border
                                    }
                                    implicitWidth: 32
                                }
                            }

                            ListView {
                                id: topicList
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                model: root.subscribedTopics
                                spacing: 4
                                clip: true

                                delegate: Rectangle {
                                    width: topicList.width
                                    height: 30
                                    color: "#1c2128"
                                    radius: 4

                                    RowLayout {
                                        anchors { fill: parent; leftMargin: 8; rightMargin: 4 }
                                        spacing: 4

                                        Text {
                                            text: modelData
                                            font.pixelSize: 12
                                            color: root.accent
                                            Layout.fillWidth: true
                                            elide: Text.ElideRight
                                        }

                                        Button {
                                            text: "×"
                                            implicitWidth: 22
                                            implicitHeight: 22
                                            onClicked: {
                                                logos.watch(
                                                    backend.unsubscribeTopic(modelData),
                                                    function() {},
                                                    function(err) { console.warn("unsub error:", err) }
                                                )
                                            }
                                            contentItem: Text {
                                                text: parent.text
                                                color: root.textSec
                                                font.pixelSize: 12
                                                horizontalAlignment: Text.AlignHCenter
                                            }
                                            background: Rectangle { color: "transparent" }
                                        }
                                    }
                                }

                                Text {
                                    anchors.centerIn: parent
                                    visible: root.subscribedTopics.length === 0
                                    text: "No topics.\nAdd one above."
                                    color: root.textSec
                                    font.pixelSize: 11
                                    horizontalAlignment: Text.AlignHCenter
                                }
                            }
                        }
                    }
                }
            }

            // ── Identity footer ───────────────────────────────────────────────
            Rectangle { color: root.border; height: 1; Layout.fillWidth: true }

            Text {
                text: root.identity !== ""
                      ? "Identity: " + root.identity
                      : "Identity: not yet assigned"
                font.pixelSize: 11
                color: root.textSec
            }
        }
    }
}
