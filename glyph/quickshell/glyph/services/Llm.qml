pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// модель Ollama в VRAM: /api/ps раз в 5 с, пока открыт дом. Размеры — GiB
Singleton {
    id: root

    property bool active: false

    property bool loaded: false
    property string model: ""   // qwen-normal:latest
    property string short: ""   // qwen-normal
    property real vram: 0       // GiB в видеопамяти
    property int ctx: 0         // context_length загруженного варианта

    // ответ /api/ps: { models: [{ name, size, size_vram, context_length, … }] }. Пусто — никого нет
    function parse(s) {
        let m = null;
        try {
            const models = JSON.parse(s).models;
            m = models && models.length ? models[0] : null;
        } catch (e) {}
        root.loaded = !!m;
        root.model = m?.name ?? "";
        root.short = root.model.replace(/:latest$/, "");
        root.vram = (m?.size_vram ?? 0) / 1073741824;
        root.ctx = m?.context_length ?? 0;
    }

    Process {
        id: ps
        // нет ollama или таймаут — пустой вывод, parse его переживёт
        command: ["curl", "-fsS", "--max-time", "2", "http://127.0.0.1:11434/api/ps"]
        stdout: StdioCollector { onStreamFinished: root.parse(text) }
    }

    Timer {
        interval: 5000
        running: root.active
        repeat: true
        triggeredOnStart: true
        onTriggered: ps.running = true
    }
}
