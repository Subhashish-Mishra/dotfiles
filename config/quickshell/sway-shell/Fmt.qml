pragma Singleton
import QtQuick

// Number formatting helpers for the bar.
QtObject {
    function size(n) {            // bytes -> "795G"
        n = Number(n)
        const K = 1024
        if (n >= K * K * K * K) return (n / (K * K * K * K)).toFixed(1) + "T"
        if (n >= K * K * K)     return (n / (K * K * K)).toFixed(n >= 100 * K * K * K ? 0 : 1) + "G"
        if (n >= K * K)         return (n / (K * K)).toFixed(0) + "M"
        return (n / K).toFixed(0) + "K"
    }
    function rate(n) {            // bytes/s -> "1.2M/s"
        n = Number(n)
        if (n >= 1e9) return (n / 1e9).toFixed(1) + "G/s"
        if (n >= 1e6) return (n / 1e6).toFixed(n >= 1e7 ? 0 : 1) + "M/s"
        if (n >= 1e3) return (n / 1e3).toFixed(0) + "K/s"
        return Math.round(n) + "B/s"
    }
}
