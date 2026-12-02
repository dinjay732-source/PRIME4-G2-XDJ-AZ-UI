import QtQuick 2.12
import QtQml.Models 2.12
import "Base"

SectionWithModel {
    label: (Math.scI18n ? Math.scI18n.t("Sweep Effects") : "Sweep Effects")

    model: ObjectModel {
        FilterResonance {}
        FilterExtremeType {}
    }
}
