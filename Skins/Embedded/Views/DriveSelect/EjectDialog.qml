import QtQuick 2.15
import Planck 1.0
import StateMap 1.0

Item {
    readonly property QObjProperty pNameOfDeviceBeingEjected: Planck.getProperty(
        "/Client/Librarian/DevicesController/NameOfDeviceBeingEjected"
    )
    readonly property string nameOfDeviceBeingEjected: pNameOfDeviceBeingEjected && pNameOfDeviceBeingEjected.translator
        ? pNameOfDeviceBeingEjected.translator.string
        : ""

    readonly property QObjProperty pCancelEjection: Planck.getProperty(
        "/Client/Librarian/DevicesController/CancelEjection"
    )

    readonly property QObjProperty pEjectionFailed: Planck.getProperty(
        "/Client/Librarian/DevicesController/EjectionFailed"
    )
    readonly property bool ejectionFailed: pEjectionFailed && pEjectionFailed.translator
        ? pEjectionFailed.translator.state
        : false

    readonly property QObjProperty pForceEjection: Planck.getProperty(
        "/Client/Librarian/DevicesController/ForceEjection"
    )
    readonly property bool isForcingEjection: pForceEjection && pForceEjection.translator
        ? pForceEjection.translator.state
        : false

    readonly property QObjProperty pEjectionBlocker: Planck.getProperty(
        "/Client/Librarian/DevicesController/EjectionBlocker"
    )
    readonly property int ejectionBlocker: pEjectionBlocker && pEjectionBlocker.translator
        ? pEjectionBlocker.translator.unnormalized
        : 0

    readonly property var ejectionConsequences: {
        let result = []
        if (ejectionBlocker & DevicesController.BLOCKED_BY_LOADED) {
            result.push("Unload tracks")
        }
        if (ejectionBlocker & DevicesController.BLOCKED_BY_RUNNING_JOBS) {
            result.push("Interrupt jobs")
        }
        if (ejectionBlocker & DevicesController.BLOCKED_BY_ANALYZATION) {
            result.push("Interrupt analysis")
        }
        if (ejectionBlocker & DevicesController.BLOCKED_BY_RECORDING) {
            result.push("Terminate recording")
        }
        if (ejectionBlocker & DevicesController.BLOCKED_BY_DROPBOX) {
            result.push("Make Dropbox unavailable")
        }
        return result
    }

    readonly property QObjProperty pEjectionInProgress: Planck.getProperty(
        "/Client/Librarian/DevicesController/EjectionInProgress"
    )
    readonly property bool isEjectionInProgress: pEjectionInProgress && pEjectionInProgress.translator
        ? pEjectionInProgress.translator.state
        : false
    visible: !PlanckGUI.views.outOfBoxUpdateScreenShowing
    property bool scEjectPromptUp: false
    onEjectionFailedChanged: scEjectFailedChanged()
    onIsEjectionInProgressChanged: scEjectProgressChanged()
    function scEjectFailedChanged() {
        if (ejectionFailed && !scEjectPromptUp && !PlanckGUI.views.outOfBoxUpdateScreenShowing) {
            scPostEjectPrompt()
        } else if (!ejectionFailed && !isEjectionInProgress && scEjectPromptUp) {
            PlanckGUI.views.prompts.drop("EjectDialog")
            scEjectPromptUp = false
        }
    }
    function scEjectProgressChanged() {
        if (PlanckGUI.views.outOfBoxUpdateScreenShowing) {
            return
        }
        if (isEjectionInProgress) {
            scPostEjectPrompt()
        } else {
            PlanckGUI.views.prompts.drop("EjectDialog")
            scEjectPromptUp = false
        }
    }
    function scPostEjectPrompt() {
        {
            let messageObject = {
                id: "EjectDialog",
                type: Prompt.Warning,
                options: Prompt.NoButton,
            }
            let prompt = PlanckGUI.views.prompts.post(messageObject)
            prompt.title = Qt.binding(() =>
                ejectionFailed ? "Failed to eject" : ejectionBlocker === 0 ? `Ejecting ${nameOfDeviceBeingEjected}` : ""
            )
            prompt.message = Qt.binding(() => {
                let end =
                    ejectionConsequences.length === 1
                        ? ` ${ejectionConsequences[0][0].toLowerCase() + ejectionConsequences[0].substring(1)}.`
                        : ":"
                let consequences = (() => {
                    if (ejectionConsequences.length <= 1) {
                        return ""
                    }
                    let result = ""
                    ejectionConsequences.forEach(function (consequence) {
                        result += "<li>" + consequence + "</li>"
                    })
                    return "<ul>" + result + "</ul>"
                })()
                return ejectionFailed
                    ? `${nameOfDeviceBeingEjected} could not be ejected.`
                    : ejectionBlocker === 0
                      ? consequences
                      : `${nameOfDeviceBeingEjected}<br/> is currently in use. Ejecting it will${end}${consequences === "" ? "" : "<br>"}${consequences}`
            })
            prompt.busy = Qt.binding(() => (ejectionBlocker !== 0 && isForcingEjection) || ejectionBlocker === 0)
            Qt.callLater(() => {
                prompt.options = Qt.binding(() => {
                    let options = (() => {
                        if (ejectionFailed) {
                            return [{ text: "Ok", role: Prompt.AcceptRole }]
                        } else if (ejectionBlocker !== 0 && !isForcingEjection && !ejectionFailed) {
                            return [
                                { text: "Cancel", role: Prompt.RejectRole },
                                { text: "Eject anyway", role: Prompt.AcceptRole },
                            ]
                        } else if (!ejectionFailed) {
                            return []
                        }
                    })()
                    return prompt.convertOptions(options)
                })
            })

            prompt.finished.connect(role => {
                scEjectPromptUp = false
                if (ejectionFailed) {
                    if (role === Prompt.AcceptRole) {
                        pCancelEjection.translator.state = true
                    }
                } else {
                    switch (role) {
                        case Prompt.AcceptRole:
                            pForceEjection.translator.state = true
                            break
                        case Prompt.RejectRole:
                            pCancelEjection.translator.state = true
                            break
                    }
                }
            })
            Planck.raise()
            scEjectPromptUp = true
        }
    }
}
