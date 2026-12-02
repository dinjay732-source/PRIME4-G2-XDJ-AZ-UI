import QtQuick 2.12
import QtQml.Models 2.12
import "Base"

SectionWithModel {
    label: (Math.scI18n ? Math.scI18n.t("Sync") : "Sync")
    model: ObjectModel {
        AbletonLink {}
        AbletonLinkDelayCompensation {}
    }
}
