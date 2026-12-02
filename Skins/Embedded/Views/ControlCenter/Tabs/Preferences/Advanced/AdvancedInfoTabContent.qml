import QtQuick 2.12
import QtQml.Models 2.12
import Planck 1.0
import StateMap 1.0
import "../Entries/Base"
import "../Base"
import "Entries"

FlickableTabContent {
    content: [
        StartProductionTestApplication {},
        ProductCode {},
        SystemDate {},
        UuidAnalytics {},
        UuidSession {},
        ReportTags {},
        DeviceSerialNumber {},
        STMSerialNumber {},
        PlanckStartupTime {},
        SectionWithModel {
            label: (Math.scI18n ? Math.scI18n.t("Statistics") : "Statistics")
            model: ObjectModel {
                ShowSystemMonitor {}
                SuppressSystemMonitor {}
                ShowPageCacheStatistics {}
                ShowFrameTimer {}
                ShowScratchDetection {}
            }
        },
        SectionWithModel {
            label: "Debugging"
            model: ObjectModel {
                LogHTTPRequests {}
            }
        }
    ]
}
