import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland

ShellRoot {
    WallPalette { id: pal }
    MagicPodsBridge { id: bridge }

    PanelWindow {
        id: win

        anchors { top: true; bottom: true; left: true; right: true }
        color: "transparent"
        visible: true
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "magicpods-settings"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        readonly property var ancModes: {
            const capabilities = (bridge.info && bridge.info.capabilities) || {}
            const anc = capabilities.anc || {}
            const options = Number(anc.options || 0)
            return [
                { value: 1, label: "Off" },
                { value: 2, label: "Transparency" },
                { value: 4, label: "Adaptive" },
                { value: 8, label: "Wind cancellation" },
                { value: 16, label: "Noise cancellation" }
            ].filter(mode => (options & mode.value) !== 0)
        }
        readonly property var capabilityNames: Object.keys(
            (bridge.info && bridge.info.capabilities) || {})
            .filter(name => !["battery", "anc", "stemControl"].includes(name)).sort()
        readonly property var settingEntries: {
            const entries = []
            for (const container of Object.keys(bridge.settings ?? {})) {
                for (const setting of Object.keys(bridge.settings[container] ?? {})) {
                    entries.push({
                        container: container,
                        name: setting,
                        value: bridge.settings[container][setting]
                    })
                }
            }
            return entries
        }

        function prettyName(name) {
            return name.replace(/([a-z])([A-Z])/g, "$1 $2")
                .replace(/_/g, " ")
                .replace(/^./, first => first.toUpperCase())
        }

        function optionValue(option) {
            return Array.isArray(option) ? option[0] : option
        }

        function optionLabel(option) {
            return Array.isArray(option) ? String(option[1]) : String(option)
        }

        function numericOptions(name) {
            const options = {
                pressSpeed: [0, 1, 2],
                pressAndHoldDuration: [0, 1, 2],
                volumeSwipeLength: [0, 1, 2],
                digitalCrown: [-1, 1, 2],
                ancOffMode: [-1, 1, 2],
                endCall: [2, 3]
            }
            return options[name] ?? []
        }

        function numericLabel(name, value) {
            const labels = {
                pressSpeed: ["Default", "Slower", "Slowest"],
                pressAndHoldDuration: ["Default", "Shorter", "Shortest"],
                volumeSwipeLength: ["Default", "Longer", "Longest"],
                digitalCrown: ["Do not apply", "Back to front", "Front to back"],
                ancOffMode: ["Do not apply", "Enable", "Disable"],
                endCall: ["Double press", "Single press"]
            }
            const options = numericOptions(name)
            return options.length ? labels[name][options.indexOf(value)] ?? String(value) : String(value)
        }

        function numericRange(name) {
            if (name === "toneVolume") return [15, 125]
            if (name === "adaptiveAudioNoise") return [0, 100]
            return [0, 100]
        }

        function stemActionIndex(value) {
            return bridge.stemActionOptions.findIndex(option => option.value === value)
        }

        function isBitmask(name) {
            return name === "stemControl" || name === "pressAndHoldAirPodModeAnc"
        }

        function updateNested(capabilityName, capability, fieldName, value) {
            const selected = Object.assign({}, capability.selected)
            selected[fieldName] = value
            bridge.setCapability(bridge.info.address, capabilityName, selected)
        }

        function batteryText() {
            const info = bridge.info || {}
            const capabilities = info.capabilities || {}
            const animation = bridge.animation || {}
            const animationBattery = animation.address === info.address ? animation.battery : null
            const battery = capabilities.battery || animationBattery
            if (!battery) return "No battery information reported"
            const parts = []
            for (const [label, key] of [["Left", "left"], ["Right", "right"], ["Case", "case"], ["Single", "single"]]) {
                const item = battery[key]
                if (item && item.status !== 0 && item.battery >= 0)
                    parts.push(label + " " + item.battery + "%" + (item.charging ? " (charging)" : ""))
            }
            return parts.length ? parts.join("  |  ") : "Battery information unavailable"
        }

        Shortcut {
            sequence: "Escape"
            onActivated: Qt.quit()
        }

        Rectangle {
            anchors.fill: parent
            color: "#d9000000"
            MouseArea { anchors.fill: parent; onClicked: Qt.quit() }
        }

        Rectangle {
            id: surface
            anchors.centerIn: parent
            width: Math.min(parent.width - 36, 820)
            height: Math.min(parent.height - 36, 900)
            radius: 20
            color: "#ed101218"
            border.color: Qt.alpha(pal.accent, 0.45)
            border.width: 1
            clip: true
            MouseArea { anchors.fill: parent }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 22
                spacing: 14

                RowLayout {
                    Layout.fillWidth: true
                    ColumnLayout {
                        Layout.fillWidth: true
                        Text {
                            text: "MAGICPODS"
                            color: pal.fg
                            font.family: "Orbitron"
                            font.pixelSize: 20
                            font.bold: true
                            font.letterSpacing: 1.5
                        }
                        Text {
                            text: bridge.connected
                                ? ((bridge.info && bridge.info.name) || "Select a paired headphone")
                                : (bridge.errorMessage || "Connecting to MagicPodsCore...")
                            color: bridge.connected ? pal.accent : Qt.alpha(pal.fg, 0.6)
                            font.pixelSize: 12
                            elide: Text.ElideRight
                        }
                    }
                    Button {
                        text: "Close"
                        onClicked: Qt.quit()
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 52
                    radius: 12
                    color: Qt.alpha(pal.fg, 0.06)
                    border.color: Qt.alpha(pal.fg, 0.12)
                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 12
                        Text {
                            text: String.fromCodePoint(0xf008e)
                            color: pal.accent
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 20
                        }
                        Text {
                            Layout.fillWidth: true
                            text: win.batteryText()
                            color: pal.fg
                            font.pixelSize: 13
                            elide: Text.ElideRight
                        }
                    }
                }

                ScrollView {
                    id: scroll
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    ScrollBar.vertical.policy: ScrollBar.AsNeeded

                    ColumnLayout {
                        width: scroll.availableWidth
                        spacing: 10

                        Text {
                            visible: bridge.headphones.length > 0
                            text: "PAIRED HEADPHONES"
                            color: pal.accent
                            font.family: "Orbitron"
                            font.pixelSize: 12
                            font.letterSpacing: 1
                        }

                        Repeater {
                            model: bridge.headphones
                            delegate: Rectangle {
                                required property var modelData
                                Layout.fillWidth: true
                                implicitHeight: 52
                                radius: 12
                                color: Qt.alpha(pal.fg, 0.055)
                                border.color: Qt.alpha(pal.fg, 0.12)
                                RowLayout {
                                    anchors.fill: parent
                                    anchors.margins: 10
                                    Text {
                                        Layout.fillWidth: true
                                        text: modelData.name + (modelData.connected ? "  |  Connected" : "")
                                        color: pal.fg
                                        font.pixelSize: 13
                                        elide: Text.ElideRight
                                    }
                                    Button {
                                        text: modelData.connected ? "Disconnect" : "Connect"
                                        onClicked: modelData.connected
                                            ? bridge.disconnectDevice(modelData.address)
                                            : bridge.connectDevice(modelData.address)
                                    }
                                }
                            }
                        }

                        Text {
                            visible: win.ancModes.length > 0
                            text: "NOISE CONTROL"
                            color: pal.accent
                            font.family: "Orbitron"
                            font.pixelSize: 12
                            font.letterSpacing: 1
                        }

                        Flow {
                            Layout.fillWidth: true
                            spacing: 8
                            Repeater {
                                model: win.ancModes
                                delegate: Button {
                                    required property var modelData
                                    text: modelData.label
                                    highlighted: Number(bridge.info && bridge.info.capabilities
                                        && bridge.info.capabilities.anc && bridge.info.capabilities.anc.selected)
                                        === modelData.value
                                    onClicked: bridge.setCapability(bridge.info.address, "anc", modelData.value)
                                }
                            }
                        }

                        Text {
                            visible: !!(bridge.info && bridge.info.capabilities
                                && bridge.info.capabilities.stemControl)
                            text: "STEM PRESS ACTIONS"
                            color: pal.accent
                            font.family: "Orbitron"
                            font.pixelSize: 12
                            font.letterSpacing: 1
                        }

                        Rectangle {
                            id: stemActionCard
                            visible: !!(bridge.info && bridge.info.capabilities
                                && bridge.info.capabilities.stemControl)
                            Layout.fillWidth: true
                            implicitHeight: stemActionContent.implicitHeight + 20
                            radius: 12
                            color: Qt.alpha(pal.fg, 0.055)
                            border.color: Qt.alpha(pal.fg, 0.12)

                            ColumnLayout {
                                id: stemActionContent
                                anchors.fill: parent
                                anchors.margins: 12
                                spacing: 12

                                Repeater {
                                    model: bridge.stemBuds
                                    delegate: ColumnLayout {
                                        id: budSection
                                        required property var modelData
                                        Layout.fillWidth: true
                                        spacing: 6

                                        Text {
                                            text: budSection.modelData.label
                                            color: pal.fg
                                            font.pixelSize: 14
                                            font.bold: true
                                        }

                                        Repeater {
                                            model: bridge.stemGestures
                                            delegate: RowLayout {
                                                id: mappingRow
                                                required property var modelData
                                                Layout.fillWidth: true

                                                Text {
                                                    Layout.fillWidth: true
                                                    text: mappingRow.modelData.label
                                                    color: Qt.alpha(pal.fg, 0.8)
                                                    font.pixelSize: 13
                                                }

                                                ComboBox {
                                                    id: actionChoice
                                                    Layout.preferredWidth: 210
                                                    Accessible.name: budSection.modelData.label
                                                        + " " + mappingRow.modelData.label + " action"
                                                    model: bridge.stemActionOptions
                                                    textRole: "label"
                                                    valueRole: "value"
                                                    Binding {
                                                        target: actionChoice
                                                        property: "currentIndex"
                                                        value: win.stemActionIndex(
                                                            bridge.stemActions[budSection.modelData.key]
                                                                [mappingRow.modelData.key])
                                                    }
                                                    onActivated: index => bridge.setStemAction(
                                                        budSection.modelData.key,
                                                        mappingRow.modelData.key,
                                                        bridge.stemActionOptions[index].value)
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        Text {
                            visible: win.capabilityNames.length > 0
                            text: "DEVICE FEATURES"
                            color: pal.accent
                            font.family: "Orbitron"
                            font.pixelSize: 12
                            font.letterSpacing: 1
                        }

                        Repeater {
                            model: win.capabilityNames
                            delegate: CapabilityCard {
                                required property string modelData
                                Layout.fillWidth: true
                                capabilityName: modelData
                                capability: bridge.info.capabilities[modelData]
                            }
                        }

                        Text {
                            visible: win.settingEntries.length > 0
                            text: "MAGICPODS SETTINGS"
                            color: pal.accent
                            font.family: "Orbitron"
                            font.pixelSize: 12
                            font.letterSpacing: 1
                        }

                        Repeater {
                            model: win.settingEntries
                            delegate: SettingCard {
                                required property var modelData
                                Layout.fillWidth: true
                                entry: modelData
                            }
                        }

                        Text {
                            visible: bridge.connected && !(bridge.info && bridge.info.address)
                                && bridge.headphones.length === 0
                            Layout.fillWidth: true
                            text: "No paired headphones found. Pair your headphones in Bluetooth settings, then reconnect."
                            wrapMode: Text.Wrap
                            color: Qt.alpha(pal.fg, 0.65)
                            font.pixelSize: 13
                        }
                    }
                }
            }
        }

        component CapabilityCard: Rectangle {
            id: capCard
            required property string capabilityName
            required property var capability

            radius: 12
            color: Qt.alpha(pal.fg, 0.055)
            border.color: Qt.alpha(pal.fg, 0.12)
            implicitHeight: capLayout.implicitHeight + 20

            ColumnLayout {
                id: capLayout
                anchors.fill: parent
                anchors.margins: 10
                spacing: 7

                Text {
                    text: win.prettyName(capCard.capabilityName)
                    color: pal.fg
                    font.pixelSize: 13
                    font.bold: true
                }

                Text {
                    visible: capCard.capability.readonly === true || capCard.capability.selected === undefined
                    Layout.fillWidth: true
                    text: JSON.stringify(capCard.capability)
                    color: Qt.alpha(pal.fg, 0.65)
                    font.pixelSize: 11
                    wrapMode: Text.Wrap
                }

                Switch {
                    visible: capCard.capability.readonly !== true && typeof capCard.capability.selected === "boolean"
                    text: checked ? "Enabled" : "Disabled"
                    checked: capCard.capability.selected === true
                    onToggled: bridge.setCapability(bridge.info.address, capCard.capabilityName, checked)
                }

                ComboBox {
                    visible: capCard.capability.readonly !== true
                        && Array.isArray(capCard.capability.options)
                        && typeof capCard.capability.selected !== "object"
                    Layout.fillWidth: true
                    model: Array.isArray(capCard.capability.options)
                        ? capCard.capability.options.map(option => win.optionLabel(option)) : []
                    currentIndex: Array.isArray(capCard.capability.options)
                        ? capCard.capability.options.findIndex(option => win.optionValue(option) === capCard.capability.selected) : -1
                    onActivated: index => bridge.setCapability(
                        bridge.info.address,
                        capCard.capabilityName,
                        win.optionValue(capCard.capability.options[index]))
                }

                ComboBox {
                    visible: capCard.capability.readonly !== true
                        && !Array.isArray(capCard.capability.options)
                        && win.numericOptions(capCard.capabilityName).length > 0
                    Layout.fillWidth: true
                    model: win.numericOptions(capCard.capabilityName)
                        .map(value => win.numericLabel(capCard.capabilityName, value))
                    currentIndex: win.numericOptions(capCard.capabilityName)
                        .indexOf(capCard.capability.selected)
                    onActivated: index => bridge.setCapability(
                        bridge.info.address,
                        capCard.capabilityName,
                        win.numericOptions(capCard.capabilityName)[index])
                }

                Slider {
                    visible: capCard.capability.readonly !== true
                        && typeof capCard.capability.selected === "number"
                        && !Array.isArray(capCard.capability.options)
                        && !win.isBitmask(capCard.capabilityName)
                        && win.numericOptions(capCard.capabilityName).length === 0
                    Layout.fillWidth: true
                    from: win.numericRange(capCard.capabilityName)[0]
                    to: win.numericRange(capCard.capabilityName)[1]
                    value: typeof capCard.capability.selected === "number" ? capCard.capability.selected : from
                    onPressedChanged: if (!pressed) bridge.setCapability(
                        bridge.info.address, capCard.capabilityName, Math.round(value))
                }

                TextField {
                    visible: capCard.capability.readonly !== true
                        && typeof capCard.capability.selected === "string"
                        && !Array.isArray(capCard.capability.options)
                    Layout.fillWidth: true
                    text: typeof capCard.capability.selected === "string" ? capCard.capability.selected : ""
                    onEditingFinished: bridge.setCapability(bridge.info.address, capCard.capabilityName, text)
                }

                Repeater {
                    model: capCard.capability.readonly !== true
                        && capCard.capability.selected !== null
                        && typeof capCard.capability.selected === "object"
                        && !Array.isArray(capCard.capability.selected)
                        ? Object.keys(capCard.capability.selected) : []

                    delegate: RowLayout {
                        id: nested
                        required property string modelData
                        property var fieldValue: capCard.capability.selected[modelData]
                        Layout.fillWidth: true

                        Text {
                            Layout.fillWidth: true
                            text: win.prettyName(nested.modelData)
                            color: pal.fg
                            font.pixelSize: 12
                        }
                        Switch {
                            visible: typeof nested.fieldValue === "boolean"
                            checked: nested.fieldValue === true
                            onToggled: win.updateNested(
                                capCard.capabilityName, capCard.capability, nested.modelData, checked)
                        }
                        ComboBox {
                            visible: Array.isArray(capCard.capability.options)
                                && typeof nested.fieldValue !== "boolean"
                            Layout.preferredWidth: 210
                            model: Array.isArray(capCard.capability.options)
                                ? capCard.capability.options.map(option => win.optionLabel(option)) : []
                            currentIndex: Array.isArray(capCard.capability.options)
                                ? capCard.capability.options.findIndex(option => win.optionValue(option) === nested.fieldValue) : -1
                            onActivated: index => win.updateNested(
                                capCard.capabilityName, capCard.capability, nested.modelData,
                                win.optionValue(capCard.capability.options[index]))
                        }
                        Slider {
                            visible: typeof nested.fieldValue === "number"
                                && !Array.isArray(capCard.capability.options)
                            Layout.preferredWidth: 220
                            from: 0
                            to: 100
                            value: typeof nested.fieldValue === "number" ? nested.fieldValue : 0
                            onPressedChanged: if (!pressed) win.updateNested(
                                capCard.capabilityName, capCard.capability, nested.modelData, Math.round(value))
                        }
                        TextField {
                            visible: typeof nested.fieldValue === "string"
                            Layout.preferredWidth: 220
                            text: typeof nested.fieldValue === "string" ? nested.fieldValue : ""
                            onEditingFinished: win.updateNested(
                                capCard.capabilityName, capCard.capability, nested.modelData, text)
                        }
                    }
                }

                Repeater {
                    model: capCard.capability.readonly !== true
                        && ["stemControl", "pressAndHoldAirPodModeAnc"].includes(capCard.capabilityName)
                        ? (capCard.capabilityName === "stemControl"
                            ? [
                                { bit: 1, label: "Single press" },
                                { bit: 2, label: "Double press" },
                                { bit: 4, label: "Triple press" },
                                { bit: 8, label: "Long press" }
                            ]
                            : [
                                { bit: 1, label: "Off" },
                                { bit: 2, label: "Noise control" },
                                { bit: 4, label: "Transparency" },
                                { bit: 8, label: "Adaptive" }
                            ])
                        : []
                    delegate: CheckBox {
                        required property var modelData
                        text: modelData.label
                        checked: (Number(capCard.capability.selected) & modelData.bit) !== 0
                        onToggled: {
                            const selected = Number(capCard.capability.selected)
                            const next = checked ? selected | modelData.bit : selected & ~modelData.bit
                            bridge.setCapability(bridge.info.address, capCard.capabilityName, next)
                        }
                    }
                }
            }
        }

        component SettingCard: Rectangle {
            id: settingCard
            required property var entry

            radius: 12
            color: Qt.alpha(pal.fg, 0.055)
            border.color: Qt.alpha(pal.fg, 0.12)
            implicitHeight: 58

            RowLayout {
                anchors.fill: parent
                anchors.margins: 10
                Text {
                    Layout.fillWidth: true
                    text: win.prettyName(settingCard.entry.container) + " / "
                        + win.prettyName(settingCard.entry.name)
                    color: pal.fg
                    font.pixelSize: 12
                    elide: Text.ElideRight
                }
                Switch {
                    visible: typeof settingCard.entry.value === "boolean"
                    checked: settingCard.entry.value === true
                    onToggled: bridge.setSetting(
                        settingCard.entry.container, settingCard.entry.name, checked)
                }
                SpinBox {
                    visible: typeof settingCard.entry.value === "number"
                        && Number.isInteger(settingCard.entry.value)
                    from: -100000
                    to: 100000
                    value: typeof settingCard.entry.value === "number" ? settingCard.entry.value : 0
                    onValueModified: bridge.setSetting(
                        settingCard.entry.container, settingCard.entry.name, value)
                }
                TextField {
                    visible: typeof settingCard.entry.value === "string"
                    Layout.preferredWidth: 220
                    text: typeof settingCard.entry.value === "string" ? settingCard.entry.value : ""
                    onEditingFinished: bridge.setSetting(
                        settingCard.entry.container, settingCard.entry.name, text)
                }
                TextField {
                    visible: typeof settingCard.entry.value === "number"
                        && !Number.isInteger(settingCard.entry.value)
                    Layout.preferredWidth: 220
                    text: typeof settingCard.entry.value === "number" ? String(settingCard.entry.value) : ""
                    inputMethodHints: Qt.ImhFormattedNumbersOnly
                    onEditingFinished: {
                        const value = Number(text)
                        if (Number.isFinite(value))
                            bridge.setSetting(settingCard.entry.container, settingCard.entry.name, value)
                    }
                }
                Text {
                    visible: typeof settingCard.entry.value === "object"
                    text: JSON.stringify(settingCard.entry.value)
                    color: Qt.alpha(pal.fg, 0.6)
                    font.pixelSize: 10
                    elide: Text.ElideRight
                }
            }
        }
    }
}
