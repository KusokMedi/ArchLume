import QtQuick 2.0;
import calamares.slideshow 1.0;

Presentation {
    id: presentation

    Slide {
        Rectangle {
            anchors.fill: parent
            color: "#1e1e2e"
            Text {
                anchors.centerIn: parent
                text: "Installing ArchLume OS..."
                color: "#cdd6f4"
                font.pixelSize: 24
            }
        }
    }
}
