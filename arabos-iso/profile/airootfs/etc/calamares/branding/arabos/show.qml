import QtQuick
import calamares.slideshow 1.0

Presentation {
    id: presentation

    Timer {
        interval: 7000
        running: presentation.activatedInCalamares
        repeat: true
        onTriggered: presentation.goToNextSlide()
    }

    Slide {
        Rectangle {
            anchors.fill: parent
            color: "#1a1b23"
            Image {
                anchors.fill: parent
                anchors.margins: 12
                source: "slide1.png"
                fillMode: Image.PreserveAspectFit
                smooth: true
                mipmap: true
            }
        }
    }

    Slide {
        Rectangle {
            anchors.fill: parent
            color: "#1a1b23"
            Image {
                anchors.fill: parent
                anchors.margins: 12
                source: "slide2.png"
                fillMode: Image.PreserveAspectFit
                smooth: true
                mipmap: true
            }
        }
    }

    Slide {
        Rectangle {
            anchors.fill: parent
            color: "#1a1b23"
            Image {
                anchors.fill: parent
                anchors.margins: 12
                source: "slide3.png"
                fillMode: Image.PreserveAspectFit
                smooth: true
                mipmap: true
            }
        }
    }

    Slide {
        Rectangle {
            anchors.fill: parent
            color: "#1a1b23"
            Image {
                anchors.fill: parent
                anchors.margins: 12
                source: "slide4.png"
                fillMode: Image.PreserveAspectFit
                smooth: true
                mipmap: true
            }
        }
    }

    Slide {
        Rectangle {
            anchors.fill: parent
            color: "#1a1b23"
            Image {
                anchors.fill: parent
                anchors.margins: 12
                source: "slide5.png"
                fillMode: Image.PreserveAspectFit
                smooth: true
                mipmap: true
            }
        }
    }

    function onActivate() { }
    function onLeave() { }
}
