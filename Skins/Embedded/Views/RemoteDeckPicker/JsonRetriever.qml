import QtQuick 2.0
import StateMap 1.0
import airQuick 1.0
import Planck 1.0

Item {
    property string path
    property string type
    property string remoteUuid
    property var result
    property var jsonResult

    property QObjProperty pRemoteStateAdapterRegister: Planck.getProperty("/RemoteState/%1/Register".arg(remoteUuid))
    property QObjProperty pRemoteProperty
    property string value: pRemoteProperty && pRemoteProperty.translator ? pRemoteProperty.translator.string : ""

    function updateResult() {
        if (pRemoteProperty && type) {
            try {
                var jState = JSON.parse(pRemoteProperty.translator.string)
                result = jState[type]
                jsonResult = jState
                return
            } catch (err) {
                console.log(
                    "Couldn't parse:",
                    pRemoteProperty && pRemoteProperty.translator ? pRemoteProperty.translator.string : "",
                    "type:",
                    type
                )
            }
        }
        result = undefined
        jsonResult = undefined
    }

    function getNecessaryProperty() {
        if (pRemoteProperty) {
            return
        }

        if (pRemoteStateAdapterRegister && pRemoteStateAdapterRegister.translator && remoteUuid && path) {
            pRemoteStateAdapterRegister.translator.string = path
            pRemoteProperty = Planck.getProperty("/RemoteState/%1/RemoteProperties%2".arg(remoteUuid).arg(path))
        }
    }

    onTypeChanged: updateResult()
    onValueChanged: updateResult()

    onRemoteUuidChanged: if (typeof getNecessaryProperty === "function") getNecessaryProperty()
    onPathChanged: if (typeof getNecessaryProperty === "function") getNecessaryProperty()

    Timer {
        interval: 250
        triggeredOnStart: true
        running: !pRemoteProperty
        repeat: true
        onTriggered: if (typeof getNecessaryProperty === "function") getNecessaryProperty()
    }

    property int scRefills: 0
    function scRefill() {
        const u = remoteUuid ? Planck.getProperty("/RemoteState/%1/Unregister".arg(remoteUuid)) : null
        if (!pRemoteProperty || value !== "" || !path || !u || !u.translator
            || !pRemoteStateAdapterRegister || !pRemoteStateAdapterRegister.translator) return
        u.translator.string = ""
        u.translator.string = path
        pRemoteStateAdapterRegister.translator.string = ""
        pRemoteStateAdapterRegister.translator.string = path
        scRefills = scRefills + 1
    }
    Timer {
        interval: Math.min(30000, 1000 << Math.min(scRefills, 5))
        running: !!pRemoteProperty && value === ""
        repeat: true
        onTriggered: scRefill()
        onRunningChanged: if (!running) scRefills = 0
    }
}
