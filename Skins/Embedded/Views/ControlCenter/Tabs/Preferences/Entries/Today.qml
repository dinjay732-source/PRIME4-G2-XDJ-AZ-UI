import QtQuick 2.12
import "Base"

PrefsConditionalEntry {
    active: true
    sourceComponent: TimeEntry {
        text: (Math.scI18n ? Math.scI18n.t("Date") : "Date")
        onTimeChanged: value = new Date().toLocaleDateString(locale, Locale.LongFormat)
    }
}
