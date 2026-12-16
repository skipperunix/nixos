pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Networking

// Estado de Wi-Fi (NetworkManager vía Quickshell.Networking).
// Sin sondeo: Quickshell escucha las señales de NetworkManager por D-Bus.
Singleton {
    id: root

    // Primer dispositivo Wi-Fi. Con una sola interfaz suele ser el único.
    readonly property var wifiDevice: {
        const devices = Networking.devices.values
        for (let i = 0; i < devices.length; i++)
            if (devices[i].type === DeviceType.Wifi) return devices[i]
        return null
    }

    // Red conectada actualmente (para mostrar el SSID).
    readonly property var activeNetwork: {
        if (!wifiDevice) return null
        const networks = wifiDevice.networks.values
        for (let i = 0; i < networks.length; i++)
            if (networks[i].connected) return networks[i]
        return null
    }

    readonly property bool wifiOn: Networking.wifiEnabled
    readonly property bool connected: activeNetwork !== null
    readonly property string ssid: activeNetwork ? activeNetwork.name : ""

    function init() {}   // llamar una vez desde shell.qml: los singletons se crean al primer uso

    function toggleWifi() {
        // Propiedad nativa de Quickshell (rfkill/software block de NetworkManager).
        Networking.wifiEnabled = !Networking.wifiEnabled
    }
}
