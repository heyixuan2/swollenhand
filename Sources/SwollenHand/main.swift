// Slap the desk to start talking to your AI app; slap again to stop.
//
// Reads only the built-in motion sensor. Raw motion can give away what is typed, so it is never saved:
// a calibrated place keeps the hardest keystroke, the five slaps and the chosen force, and the statistics
// keep slaps and calories per day, nothing else.
import AppKit

let app = NSApplication.shared
let delegate = SwollenHandApp()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
