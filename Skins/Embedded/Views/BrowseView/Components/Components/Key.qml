import QtQuick 2.0

Text {
    text: row.modelData.key || root.scPreview(row.modelData.providerName)[2] || ""
    font.weight: Font.Bold

    function rkKeyColor(kStr) {
        if (!kStr) return rowColor
        var k = String(kStr).trim().toUpperCase()
        var map = {
            "1A": "#00E5FF", "1B": "#00E5FF", "6M": "#00E5FF", "6D": "#00E5FF", "ABM": "#00E5FF", "G#M": "#00E5FF", "B": "#00E5FF",
            "2A": "#00E676", "2B": "#00E676", "7M": "#00E676", "7D": "#00E676", "EBM": "#00E676", "D#M": "#00E676", "F#": "#00E676", "GB": "#00E676",
            "3A": "#76FF03", "3B": "#76FF03", "8M": "#76FF03", "8D": "#76FF03", "BBM": "#76FF03", "A#M": "#76FF03", "DB": "#76FF03", "C#": "#76FF03",
            "4A": "#C6FF00", "4B": "#C6FF00", "9M": "#C6FF00", "9D": "#C6FF00", "FM": "#C6FF00", "AB": "#C6FF00", "G#": "#C6FF00",
            "5A": "#FFD600", "5B": "#FFD600", "10M": "#FFD600", "10D": "#FFD600", "CM": "#FFD600", "EB": "#FFD600", "D#": "#FFD600",
            "6A": "#FF9100", "6B": "#FF9100", "11M": "#FF9100", "11D": "#FF9100", "GM": "#FF9100", "BB": "#FF9100", "A#": "#FF9100",
            "7A": "#FF5252", "7B": "#FF5252", "12M": "#FF5252", "12D": "#FF5252", "DM": "#FF5252", "F": "#FF5252",
            "8A": "#FF1744", "8B": "#FF1744", "1M": "#FF1744", "1D": "#FF1744", "AM": "#FF1744", "C": "#FF1744",
            "9A": "#F50057", "9B": "#F50057", "2M": "#F50057", "2D": "#F50057", "EM": "#F50057", "G": "#F50057",
            "10A": "#D500F9", "10B": "#D500F9", "3M": "#D500F9", "3D": "#D500F9", "BM": "#D500F9", "D": "#D500F9",
            "11A": "#7C4DFF", "11B": "#7C4DFF", "4M": "#7C4DFF", "4D": "#7C4DFF", "F#M": "#7C4DFF", "GBM": "#7C4DFF", "A": "#7C4DFF",
            "12A": "#2979FF", "12B": "#2979FF", "5M": "#2979FF", "5D": "#2979FF", "C#M": "#2979FF", "DBM": "#2979FF", "E": "#2979FF"
        }
        return map[k] || root.getColorForKey(kStr, rowColor)
    }

    color: isCurrentRow
        ? "#FFFFFF"
        : (trackLoadPossible && trackLoadPermitted ? rkKeyColor(text) : rowColor)
    visible: !trackList.isFileSystemList
    textFormat: Text.PlainText
}
