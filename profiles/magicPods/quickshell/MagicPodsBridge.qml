import QtQuick
import QtWebSockets
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris

Item {
    id: root

    property var info: ({})
    property var animation: ({})
    property var battery: ({})
    property string batteryAddress: ""
    property string batterySource: ""
    property var headphones: []
    property var bluetooth: ({})
    property var settings: ({})
    property bool handleStemPresses: false
    property bool stemActionsReady: false
    property var stemActions: ({
        left: { single: "playPause", double: "previous", triple: "none", long: "cycleAnc" },
        right: { single: "playPause", double: "next", triple: "none", long: "cycleAnc" }
    })
    property string errorMessage: ""
    readonly property bool connected: socket.status === WebSocket.Open
    readonly property var stemBuds: [
        { key: "left", label: "Left earbud" },
        { key: "right", label: "Right earbud" }
    ]
    readonly property var stemGestures: [
        { key: "single", label: "Single press", bit: 1 },
        { key: "double", label: "Double press", bit: 2 },
        { key: "triple", label: "Triple press", bit: 4 },
        { key: "long", label: "Long press", bit: 8 }
    ]
    readonly property var stemActionOptions: [
        { value: "none", label: "Do nothing" },
        { value: "playPause", label: "Play / pause" },
        { value: "previous", label: "Previous track" },
        { value: "next", label: "Next track" },
        { value: "cycleAnc", label: "Cycle ANC modes" }
    ]

    function request(method, argumentsObject) {
        if (socket.status !== WebSocket.Open) {
            errorMessage = "MagicPodsCore is not connected."
            return false
        }

        const requestObject = { method: method }
        if (argumentsObject !== undefined)
            requestObject.arguments = argumentsObject
        socket.sendTextMessage(JSON.stringify(requestObject))
        return true
    }

    function refresh() {
        request("GetAll")
        request("GetSettingsAll")
    }

    function updateBattery(address, value, source) {
        if (!address || !value || typeof value !== "object")
            return

        if (batteryAddress !== address) {
            battery = ({})
            batteryAddress = address
            batterySource = ""
        }
        if (batterySource === "animation" && source === "info")
            return

        const updated = Object.assign({}, battery)
        for (const key of ["single", "left", "right", "case"]) {
            const item = value[key]
            if (!item)
                continue
            const status = Number(item.status)
            if (status === 0 || status === 1)
                continue
            if (status === 3 && Number(item.battery) === 0)
                continue
            updated[key] = item
        }
        if (value.readonly !== undefined)
            updated.readonly = value.readonly

        battery = updated
        if (source === "animation" || batterySource !== "animation")
            batterySource = source
    }

    function setCapability(address, name, selected) {
        const target = address || info.address
        if (!target) {
            errorMessage = "No connected headphone is available."
            return false
        }
        const capabilities = {}
        capabilities[name] = { selected: selected }
        request("SetCapabilities", {
            address: target,
            capabilities: capabilities
        })
    }

    function setSetting(container, setting, value) {
        request("SetSetting", {
            container: container,
            setting: setting,
            value: value
        })
    }

    function connectDevice(address) {
        request("ConnectDevice", { address: address })
    }

    function disconnectDevice(address) {
        request("DisconnectDevice", { address: address })
    }

    function normalizeStemActions(candidate) {
        const defaults = {
            left: { single: "playPause", double: "previous", triple: "none", long: "cycleAnc" },
            right: { single: "playPause", double: "next", triple: "none", long: "cycleAnc" }
        }

        for (const bud of stemBuds) {
            const saved = candidate?.[bud.key]
            if (!saved || typeof saved !== "object")
                continue
            for (const gesture of stemGestures) {
                if (saved[gesture.key] === undefined)
                    continue
                if (stemActionOptions.some(option => option.value === saved[gesture.key]))
                    defaults[bud.key][gesture.key] = saved[gesture.key]
                else
                    console.warn("Ignoring invalid saved stem action:", bud.key, gesture.key)
            }
        }
        return defaults
    }

    function applyStemActions(actions) {
        stemActions = normalizeStemActions(actions)
        stemActionsReady = true
        updateStemControl()
    }

    function setStemAction(bud, gesture, action) {
        if (!stemBuds.some(entry => entry.key === bud)
                || !stemGestures.some(entry => entry.key === gesture)
                || !stemActionOptions.some(entry => entry.value === action)) {
            console.warn("Ignoring invalid stem action configuration.")
            return false
        }

        const updated = JSON.parse(JSON.stringify(stemActions))
        updated[bud][gesture] = action
        stemActions = updated
        stemActionData.actions = updated
        stemActionFile.writeAdapter()
        updateStemControl()
        return true
    }

    function updateStemControl() {
        if (!handleStemPresses || !stemActionsReady || !info.address)
            return

        const capability = info.capabilities?.stemControl
        if (!capability || capability.readonly === true)
            return

        let mask = 0
        for (const gesture of stemGestures) {
            if (stemActions.left[gesture.key] !== "none"
                    || stemActions.right[gesture.key] !== "none")
                mask |= gesture.bit
        }
        if (Number(capability.selected ?? 0) !== mask)
            setCapability(info.address, "stemControl", mask)
    }

    function sameInfoExceptStemState(first, second) {
        const firstCopy = Object.assign({}, first)
        const secondCopy = Object.assign({}, second)
        firstCopy.capabilities = Object.assign({}, first.capabilities || {})
        secondCopy.capabilities = Object.assign({}, second.capabilities || {})
        delete firstCopy.capabilities.stemControlState
        delete secondCopy.capabilities.stemControlState
        return JSON.stringify(firstCopy) === JSON.stringify(secondCopy)
    }

    function handleStemState(previous, incoming) {
        const state = incoming.capabilities?.stemControlState
        if (!previous.address || incoming.address !== previous.address || !state)
            return

        const oldState = previous.capabilities?.stemControlState
        const changed = !oldState
            || Number(oldState.bud) !== Number(state.bud)
            || Number(oldState.press) !== Number(state.press)
        if (!changed && !sameInfoExceptStemState(previous, incoming))
            return

        const bud = Number(state.bud) === 1 ? "left"
            : Number(state.bud) === 2 ? "right" : ""
        const gesture = ({
            5: "single",
            6: "double",
            7: "triple",
            8: "long"
        })[Number(state.press)]
        if (!bud || !gesture)
            return

        runStemAction(stemActions[bud][gesture], bud, gesture)
    }

    function runStemAction(action, bud, gesture) {
        if (!action || action === "none")
            return

        if (action === "cycleAnc") {
            const anc = info.capabilities?.anc
            const options = Number(anc?.options ?? 0)
            const modes = [1, 2, 4, 8, 16].filter(mode => (options & mode) !== 0)
            if (!info.address || !modes.length) {
                console.warn("Stem press could not cycle ANC: no supported ANC modes.")
                return
            }
            const selected = Number(anc.selected ?? 0)
            const index = modes.indexOf(selected)
            const next = modes[(index + 1 + modes.length) % modes.length]
            setCapability(info.address, "anc", next)
            return
        }

        const player = Mpris.players.values.find(candidate => candidate.isPlaying)
            ?? Mpris.players.values[0] ?? null
        if (!player) {
            console.warn("Stem press has no active media player:", action, bud, gesture)
            return
        }

        if (action === "playPause" && player.canTogglePlaying)
            player.togglePlaying()
        else if (action === "next" && player.canGoNext)
            player.next()
        else if (action === "previous" && player.canGoPrevious)
            player.previous()
        else
            console.warn("Active media player does not support stem action:", action)
    }

    FileView {
        id: stemActionFile
        path: Quickshell.env("HOME") + "/.config/yolo/magicpods-stem-actions.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.applyStemActions(stemActionData.actions)
        onLoadFailed: error => {
            if (error !== FileViewError.FileNotFound)
                console.warn("Could not load stem action settings:", FileViewError.toString(error))
            root.applyStemActions(stemActionData.actions)
        }
        onSaveFailed: error => console.error("Could not save stem action settings:", error)

        JsonAdapter {
            id: stemActionData
            property var actions: root.stemActions
        }
    }

    function processMessage(message) {
        if (!message)
            return
        try {
            const data = JSON.parse(message)
            if (data.info !== undefined) {
                if (handleStemPresses && data.headphones === undefined
                        && data.defaultbluetooth === undefined)
                    handleStemState(info, data.info)
                info = data.info
                if (data.info.capabilities?.battery !== undefined)
                    updateBattery(data.info.address, data.info.capabilities.battery, "info")
                updateStemControl()
            }
            if (data.animation !== undefined) {
                animation = data.animation
                if (data.animation.battery !== undefined)
                    updateBattery(data.animation.address, data.animation.battery, "animation")
            }
            if (data.headphones !== undefined)
                headphones = data.headphones
            if (data.defaultbluetooth !== undefined)
                bluetooth = data.defaultbluetooth
            if (data.settings !== undefined) {
                const updatedSettings = Object.assign({}, settings)
                for (const container of Object.keys(data.settings)) {
                    updatedSettings[container] = Object.assign(
                        {}, updatedSettings[container] || {}, data.settings[container])
                }
                settings = updatedSettings
            }
            if (data.init !== undefined)
                errorMessage = ""
        } catch (error) {
            console.warn("MagicPodsCore returned invalid JSON:", error)
        }
    }

    WebSocket {
        id: socket
        url: "ws://127.0.0.1:2020/"
        active: true

        onStatusChanged: {
            if (socket.status === WebSocket.Open) {
                root.errorMessage = ""
                root.refresh()
            } else if (socket.status === WebSocket.Error) {
                root.errorMessage = socket.errorString
            }
        }
        onTextMessageReceived: message => root.processMessage(message)
    }

    onHandleStemPressesChanged: updateStemControl()

    Timer {
        interval: 3000
        repeat: true
        running: socket.status === WebSocket.Closed || socket.status === WebSocket.Error
        onTriggered: {
            socket.active = false
            socket.active = true
        }
    }
}
