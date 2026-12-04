import QtQuick 2.15
import Planck 1.0

Item {
    Component {
        id: offlineDeviceLimitQrCode

        OfflineDeviceLimitQrCode {}
    }

    Connections {
        target: Planck.librarianController.streamingInterfaceController

		function onShowLoginFailed(provider, message) {
			const pShowLogin = Planck.getProperty("/Client/Librarian/Streaming/ShowLoginPanel")
			const isLoginVisible = !!(pShowLogin && pShowLogin.translator && pShowLogin.translator.state)
			const isPlaying = [1, 2, 3, 4].some(d => {
				const p = Planck.getProperty("/Engine/Deck" + d + "/PlayState")
				return !!(p && p.translator && p.translator.state)
			})
			if (!isLoginVisible || isPlaying) {
				Planck.librarianController.streamingInterfaceController.cancelLogoutSpinner()
				return
			}
            let messageObject = {
                id: "StreamingDialogLoginFailed",
                type: Prompt.Warning,
                title: (Math.scI18n ? Math.scI18n.t("Login Failed") : "Login Failed"),
                message: root.scBrand(`${provider.displayName}: ${message}`),
                options: Prompt.Ok,
            }

            let prompt = PlanckGUI.views.prompts.post(messageObject)
            prompt.finished.connect(role => {
                if (role === Prompt.AcceptRole) {
                    Planck.librarianController.streamingInterfaceController.cancelLogoutSpinner()
                }
            })
        }

        function onShowNotActiveDevice() {
            let messageObject = {
                id: "StreamingDialogNotActiveDevice",
                type: Prompt.Warning,
                title: (Math.scI18n ? Math.scI18n.t("Device Became Inactive") : "Device Became Inactive"),
                message:
                    "Another device for this account became the active device. Do you wish to become active device?",
                options: Prompt.No | Prompt.Yes,
            }

            let prompt = PlanckGUI.views.prompts.post(messageObject)
            prompt.finished.connect(role => {
                if (role === Prompt.AcceptRole) {
                    Planck.librarianController.streamingInterfaceController.becomeActiveDevice()
                }
            })
        }

        function onShowInterrupted() {
            let messageObject = {
                id: "StreamingDialogInterrupted",
                type: Prompt.Warning,
                title: (Math.scI18n ? Math.scI18n.t("Download Interrupted") : "Download Interrupted"),
                message:
                    "Downloading of tracks was interrupted, e.g. track pause, track next, track previous, skipped position etc. Do you wish to restart downloads?",
                options: Prompt.Ok,
            }

            let prompt = PlanckGUI.views.prompts.post(messageObject)
            prompt.finished.connect(role => {
                if (role === Prompt.AcceptRole) {
                    Planck.librarianController.streamingInterfaceController.cancelLogoutSpinner()
                }
            })
        }

        function onShowTrackNotAvailable(trackname, reason) {
            let messageObject = {
                id: "StreamingDialogTrackNotAvailable",
                type: Prompt.Warning,
                title: (Math.scI18n ? Math.scI18n.t("Track Not Available") : "Track Not Available"),
                message: `${reason}<br>${trackname}`,
                options: Prompt.Ok,
            }

            let prompt = PlanckGUI.views.prompts.post(messageObject)
            prompt.finished.connect(role => {
                if (role === Prompt.AcceptRole) {
                    Planck.librarianController.streamingInterfaceController.cancelLogoutSpinner()
                }
            })
        }

        function onShowAccountInUse(reason) {
            /* STREAMING TODO: Need the actual track provider name here, selected provider is irrelevant */
            let messageObject = {
                id: "StreamingDialogAccountInUse",
                type: Prompt.Warning,
                title: (Math.scI18n ? Math.scI18n.t("Account in use") : "Account in use"),
                message: root.scBrand(`This may be another PRIME player downloading or another ${Planck.librarianController.streamingInterfaceController.selectedProviderName} client playing a track.`),
                options: Prompt.Ok,
            }

            let prompt = PlanckGUI.views.prompts.post(messageObject)
            prompt.finished.connect(role => {
                if (role === Prompt.AcceptRole) {
                    Planck.librarianController.streamingInterfaceController.cancelLogoutSpinner()
                }
            })
        }

        function onShowDownloadFailed(trackname, reason) {
            let messageObject = {
                id: "StreamingDialogDownloadFailed",
                type: Prompt.Warning,
                title: (Math.scI18n ? Math.scI18n.t("Track Download Failed") : "Track Download Failed"),
                message: `${reason}<br>${trackname}`,
                options: Prompt.Ok,
            }

            let prompt = PlanckGUI.views.prompts.post(messageObject)
            prompt.finished.connect(role => {
                if (role === Prompt.AcceptRole) {
                    Planck.librarianController.streamingInterfaceController.cancelLogoutSpinner()
                }
            })
        }

        function onShowClearDatabaseMessage(provider) {
            let messageObject = {
                id: "StreamingDialogClearDatabaseMessage",
                type: Prompt.Warning,
                title: (Math.scI18n ? Math.scI18n.t("Clear Database") : "Clear Database"),
                message: root.scBrand(`This will remove all saved waveform data, cues and loops for ${provider.displayName} tracks from the selected source drive. Continue?`),
                options: Prompt.No | Prompt.Yes,
            }

            let prompt = PlanckGUI.views.prompts.post(messageObject)
            prompt.finished.connect(role => {
                if (role === Prompt.AcceptRole) {
                    Planck.librarianController.streamingInterfaceController.clearDatabase(provider)
                }
            })
        }

        function onShowAlreadyDownloading(deck, collectionIndex, path, isPrepareList) {
            let messageObject = {
                id: "StreamingDialogAlreadyDownloading",
                type: Prompt.Warning,
                title: (Math.scI18n ? Math.scI18n.t("Download in progress") : "Download in progress"),
                message: (Math.scI18n ? Math.scI18n.t("Would you like to stop the current download to load this new track?") : "Would you like to stop the current download to load this new track?"),
                options: Prompt.No | Prompt.Yes,
            }

            let prompt = PlanckGUI.views.prompts.post(messageObject)
            prompt.finished.connect(role => {
                if (role === Prompt.AcceptRole) {
                    Planck.librarianController.streamingInterfaceController.cancelDownload(deck)
                }
            })
        }

        function onPairingError(errorMessage) {
            let messageObject = {
                id: "StreamingDialogPairingError",
                type: Prompt.Warning,
                title: (Math.scI18n ? Math.scI18n.t("Pairing Failed") : "Pairing Failed"),
                message: errorMessage,
                options: Prompt.Ok,
            }

            let prompt = PlanckGUI.views.prompts.post(messageObject)
            prompt.finished.connect(role => {
                if (role === Prompt.AcceptRole) {
                    Planck.librarianController.streamingInterfaceController.cancelLogoutSpinner()
                }
            })
        }

		function onShowNoNetwork() {
			return
            let messageObject = {
                id: "StreamingDialogShowNoNetwork",
                type: Prompt.Warning,
                title: (Math.scI18n ? Math.scI18n.t("No connection") : "No connection"),
                message: (Math.scI18n ? Math.scI18n.t("No network connection was detected.") : "No network connection was detected."),
                options: Prompt.Ok,
            }

            let prompt = PlanckGUI.views.prompts.post(messageObject)
            prompt.finished.connect(role => {
                if (role === Prompt.AcceptRole) {
                    Planck.getProperty("/GUI/ShowWifiView").translator.state = true
                }
            })
        }
        function onSessionInvalidated(provider) {
            let messageObject = {
                id: "StreamingDialogSessionInvalidated",
                type: Prompt.Warning,
                title: (Math.scI18n ? Math.scI18n.t("Logged Out") : "Logged Out"),
                message: root.scBrand(`${provider.displayName} session is no longer valid. This may be due to a recent password change. In order to continue, please pair with ${provider.displayName} again.`),
                options: Prompt.Ok,
            }

            let prompt = PlanckGUI.views.prompts.post(messageObject)
            prompt.finished.connect(role => {
                if (role === Prompt.AcceptRole) {
                    Planck.librarianController.streamingInterfaceController.cancelLogoutSpinner()
                }
            })
        }

		function onShowLostConnection() {
			return
            let messageObject = {
                id: "StreamingDialogLostConnection",
                type: Prompt.Warning,
                title: (Math.scI18n ? Math.scI18n.t("Lost Connection") : "Lost Connection"),
                message: (Math.scI18n ? Math.scI18n.t("Please check your internet connection.") : "Please check your internet connection."),
                options: Prompt.Ok,
            }

            let prompt = PlanckGUI.views.prompts.post(messageObject)
            prompt.finished.connect(role => {
                if (role === Prompt.AcceptRole) {
                    Planck.getProperty("/GUI/ShowWifiView").translator.state = true
                }
            })
        }

        function onShowLogoutMessage(provider) {
            let messageObject = {
                id: "StreamingDialogLogoutMessage",
                type: Prompt.Warning,
                message: root.scBrand(`Are you sure you want to log out from ${provider.displayName}?`),
                options: Prompt.No | Prompt.Yes,
            }

            let prompt = PlanckGUI.views.prompts.post(messageObject)
            prompt.finished.connect(role => {
                switch (role) {
                    case Prompt.AcceptRole:
                        Planck.librarianController.streamingInterfaceController.logoutOfProvider(provider)
                        break
                    case Prompt.RejectRole:
                        Planck.librarianController.streamingInterfaceController.cancelLogoutSpinner()
                        break
                }
            })
        }

        function onShowLogoutOfflineStreamingMessage(provider) {
            let messageObject = {
                id: "StreamingDialogLogoutOfflineStreamingMessage",
                type: Prompt.Warning,
                message: `Logging out will cause ${provider.displayName} offline streaming tracks to become unavailable. Are you sure you want to log out from ${provider.displayName}?`,
                options: Prompt.No | Prompt.Yes,
            }
            let prompt = PlanckGUI.views.prompts.post(messageObject)
            prompt.finished.connect(role => {
                switch (role) {
                    case Prompt.AcceptRole:
                        Planck.librarianController.streamingInterfaceController.logoutOfProvider(provider)
                        break
                    case Prompt.RejectRole:
                        Planck.librarianController.streamingInterfaceController.cancelLogoutSpinner()
                        break
                }
            })
        }

        function onShowLogoutProfileMessage(provider) {
            let messageObject = {
                id: "StreamingDialogLogoutProfileMessage",
                type: Prompt.Warning,
                message: root.scBrand(`Please log out of your Engine DJ profile to log out of ${provider.displayName}.`),
                options: Prompt.Ok,
            }

            let prompt = PlanckGUI.views.prompts.post(messageObject)
            prompt.finished.connect(role => {
                if (role === Prompt.AcceptRole) {
                    Planck.librarianController.streamingInterfaceController.cancelLogoutSpinner()
                }
            })
        }

        function onShowLogoutUnloadMessage(provider) {
            let messageObject = {
                id: "StreamingDialogLogoutUnloadMessage",
                type: Prompt.Warning,
                message: root.scBrand(`Logging out will remove all ${provider.displayName} tracks from deck. Are you sure you want to log out?`),
                options: Prompt.No | Prompt.Yes,
            }

            let prompt = PlanckGUI.views.prompts.post(messageObject)
            prompt.finished.connect(role => {
                switch (role) {
                    case Prompt.AcceptRole:
                        Planck.librarianController.streamingInterfaceController.logoutOfProvider(provider)
                        break
                    case Prompt.RejectRole:
                        Planck.librarianController.streamingInterfaceController.cancelLogoutSpinner()
                        break
                }
            })
        }

        function onShowNotEnoughSpace() {
            let messageObject = {
                id: "StreamingDialogNotEnoughSpace",
                type: Prompt.Warning,
                title: (Math.scI18n ? Math.scI18n.t("Not Enough Disk Space") : "Not Enough Disk Space"),
                message: "There is not enough disk space to download the selected track.",
                options: Prompt.Ok,
            }

            let prompt = PlanckGUI.views.prompts.post(messageObject)
            prompt.finished.connect(role => {
                if (role === Prompt.AcceptRole) {
                    Planck.librarianController.streamingInterfaceController.cancelLogoutSpinner()
                }
            })
        }

        function onShowNotEnoughOfflineStorageSpace() {
            let messageObject = {
                id: "StreamingDialogNotEnoughOfflineStorageSpace",
                type: Prompt.Warning,
                title: "Offline Storage Full",
                message: "Please remove some offline streaming tracks before downloading more content.",
                options: Prompt.Ok,
            }

            PlanckGUI.views.prompts.post(messageObject)
        }

		function onShowTrackTooLong() {
			return
            let messageObject = {
                id: "StreamingDialogTrackTooLong",
                type: Prompt.Warning,
                title: (Math.scI18n ? Math.scI18n.t("Track Too Long") : "Track Too Long"),
                message: (Math.scI18n ? Math.scI18n.t("The track length for the selected quality is too long.") : "The track length for the selected quality is too long."),
                options: Prompt.Ok,
            }

            let prompt = PlanckGUI.views.prompts.post(messageObject)
            prompt.finished.connect(role => {
                if (role === Prompt.AcceptRole) {
                    Planck.librarianController.streamingInterfaceController.cancelLogoutSpinner()
                }
            })
        }

        function onShowOfflineDeviceLimitReached(message) {
            let messageObject = {
                id: "StreamingDialogOfflineDeviceLimitReached",
                title: (Math.scI18n ? Math.scI18n.t("Offline Device Limit Reached") : "Offline Device Limit Reached"),
                message: message,
                options: Prompt.Ok,
            }

            let prompt = PlanckGUI.views.prompts.post(messageObject)
            prompt.extras = offlineDeviceLimitQrCode
            prompt.finished.connect(role => {
                if (role === Prompt.AcceptRole) {
                    Planck.librarianController.streamingInterfaceController.cancelLogoutSpinner()
                }
            })
        }

		function onShowGenericError(errorMessage, title) {
			title = root.scBrand(title)
			errorMessage = root.scBrand(errorMessage)
            let messageObject = {
                id: "StreamingDialogGenericError",
                type: Prompt.Warning,
                title: title,
                message: errorMessage,
                options: Prompt.Ok,
            }

            let prompt = PlanckGUI.views.prompts.post(messageObject)
            prompt.finished.connect(role => {
                if (role === Prompt.AcceptRole) {
                    Planck.librarianController.streamingInterfaceController.cancelLogoutSpinner()
                }
            })
        }

		function onShowGenericMessage(message, title) {
			title = root.scBrand(title)
			message = root.scBrand(message)
            if (ignoreIfUnderTest(message)) {
                return
            }

            let messageObject = {
                id: "StreamingDialogGenericMessage",
                type: Prompt.Info,
                title: title,
                message: message,
                options: Prompt.Ok,
            }

            let prompt = PlanckGUI.views.prompts.post(messageObject)
            prompt.finished.connect(role => {
                if (role === Prompt.AcceptRole) {
                    Planck.librarianController.streamingInterfaceController.cancelLogoutSpinner()
                }
            })
        }

        function onShowTrackUpsell(brief, explanation, uri) {
            let messageObject = {
                id: "StreamingDialogTrackUpsell",
                type: Prompt.Warning,
                message: `${explanation}<br>${uri}`,
                options: Prompt.Ok,
            }

            let prompt = PlanckGUI.views.prompts.post(messageObject)
            prompt.finished.connect(role => {
                if (role === Prompt.AcceptRole) {
                    Planck.librarianController.streamingInterfaceController.cancelLogoutSpinner()
                }
            })
        }

        function onShowPlaybackBlocked(provider, brief, message, deck) {
            let messageObject = {
                id: "StreamingDialogPlaybackBlocked",
                type: Prompt.Warning,
                title: root.scBrand(`${provider.displayName} - ${brief}`),
                message: message,
                options: Prompt.No | Prompt.Yes,
            }

            let prompt = PlanckGUI.views.prompts.post(messageObject)
            prompt.finished.connect(role => {
                switch (role) {
                    case Prompt.AcceptRole:
                        Planck.librarianController.streamingInterfaceController.playbackBlockedContinue(
                            true,
                            provider,
                            deck
                        )
                        break
                    case Prompt.RejectRole:
                        Planck.librarianController.streamingInterfaceController.playbackBlockedContinue(
                            false,
                            provider,
                            deck
                        )
                        break
                }
            })
        }
        function onPlaylistDeckBlocked(provider, message) {
            let messageObject = {
                id: "StreamingPlaylistDeckBlocked",
                type: Prompt.Warning,
                title: (Math.scI18n ? Math.scI18n.t("Stream Limit Reached") : "Stream Limit Reached"),
                message: message,
                options: Prompt.Ok,
            }

            let prompt = PlanckGUI.views.prompts.post(messageObject)
            prompt.finished.connect(role => {
                if (role === Prompt.AcceptRole) {
                    Planck.librarianController.streamingInterfaceController.cancelLogoutSpinner()
                }
            })
        }

		function onShowLoginMethodDialog(provider) {
			if (root.scCarries(provider) && (root.scQuiet() || root.scUnasked(provider))) return
            let messageObject = {
                id: "LoginMethodDialog",
                type: Prompt.Default,
                title: "Login Method",
                message: `How would you like to connect to ${provider.displayName}?`,
                icon: `qrc:/streaming/${provider.providerType}/Icon.png`,
                options: [
                    { text: "Profile", role: Prompt.ProfileRole },
                    { text: "Legacy Pairing", role: Prompt.LegacyRole },
                    { text: "Cancel", role: Prompt.RejectRole },
                ],
            }

            let prompt = PlanckGUI.views.prompts.post(messageObject)
            prompt.finished.connect(role => {
                switch (role) {
                    case Prompt.ProfileRole:
                        Planck.librarianController.streamingInterfaceController.connectAccountWithProfile(provider)
                        break
                    case Prompt.LegacyRole:
                        Planck.librarianController.streamingInterfaceController.startLegacyPairing(provider)
                        break
                    default:
                        Planck.librarianController.streamingInterfaceController.restorePreviouslySelectedSource()
                }
            })
        }
    }

    function ignoreIfUnderTest(message) {
        return (
            Planck.hasCommandLineArgument("runTests") &&
            message === "Your Dropbox collection is ready and is now selectable as a source."
        )
    }
}
