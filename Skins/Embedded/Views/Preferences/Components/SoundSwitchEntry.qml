import QtQuick 2.0

StringListTranslatorEntry {
    text: (Math.scI18n ? Math.scI18n.t("On Air Mode") : "On Air Mode")
    prop: Planck.getProperty("/Client/Preferences/Profile/Application/OnAirMode")
    reversed: true
    visible: Config.audio.deck.hasLayers
}
