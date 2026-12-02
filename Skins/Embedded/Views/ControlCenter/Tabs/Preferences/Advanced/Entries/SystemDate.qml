import QtQuick 2.12
import "../../Entries/Base"

TimeEntry {
    text: (Math.scI18n ? Math.scI18n.t("System Date") : "System Date")
    onTimeChanged: value = new Date().toString()
}
