pragma Singleton
import QtQuick
import Quickshell

// Datos de uso de IA para Bar.qml. Lee el JSON del VPS y lo cachea.
Singleton {
    id: root

    readonly property string url: "https://inversionesjorrod.store/k/14f29f90665dd58b788d76ee/ai-usage.json"
    property var providers: []
    property bool failed: false

    function refresh() {
        const xhr = new XMLHttpRequest();
        xhr.onreadystatechange = function () {
            if (xhr.readyState !== XMLHttpRequest.DONE) return;
            if (xhr.status === 200) {
                try {
                    const data = JSON.parse(xhr.responseText);
                    root.providers = (data.aiUsage && data.aiUsage.providers) || [];
                    root.failed = false;
                } catch (e) { root.failed = true; }
            } else root.failed = true;
        };
        xhr.open("GET", root.url);
        xhr.send();
    }

    Component.onCompleted: refresh()
    Timer { interval: 120000; running: true; repeat: true; onTriggered: root.refresh() }

    readonly property var allProviders: providers
    readonly property var primary: providers.length ? providers[0] : null
    readonly property string providerName: primary ? primary.name : (failed ? "Sin conexión" : "Cargando")
    readonly property var windows: primary ? primary.windows : []

    function labelOf(w) {
        const l = (w.label || "").toLowerCase();
        if (l === "5 hours") return "Ventana 5h";
        if (l === "weekly") return "Semana";
        if (l === "monthly") return "Mes";
        return w.label || "?";
    }

    function leftOf(w) {
        return typeof w.usedPercent === "number" ? Math.round(100 - w.usedPercent) : "--";
    }

    function tightestOf(provider) {
        if (!provider) return null;
        let best = null;
        for (const w of provider.windows || []) {
            if (typeof w.usedPercent !== "number") continue;
            const l = Math.max(0, Math.min(100, 100 - w.usedPercent));
            if (best === null || l < best) best = l;
        }
        return best;
    }

    function tightest() {
        let best = null;
        for (const w of windows) {
            if (typeof w.usedPercent !== "number") continue;
            const l = Math.max(0, Math.min(100, 100 - w.usedPercent));
            if (best === null || l < best) best = l;
        }
        return best;
    }
}
