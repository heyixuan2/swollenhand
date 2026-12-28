# For coding agents

Swollen Hand is a macOS menu bar app: a slap on the desk starts dictation in an AI app, the next slap ends it.

## Install

You were probably asked to install it. Stop and tell the user as soon as a check fails.

1. The Mac has to have the motion sensor. This has to print `1` or more; `0` means the app cannot work on this Mac.

   ```bash
   ioreg -c AppleSPUHIDDevice -r -d1 | grep -c '"PrimaryUsage" = 3$'
   ```

2. `sw_vers -productVersion` has to be 15.6 or later, and `swift --version` 6.2 or later. If Swift is missing or older, ask
   the user to run `xcode-select --install` and finish what it opens. The whole of Xcode is not needed. If the tools are
   there but too old, that command does nothing: the newer ones are in System Settings > General > Software Update.
3. Clone and build. This takes about a minute and downloads nothing else.

   ```bash
   git clone https://github.com/heyixuan2/swollenhand && cd swollenhand
   Scripts/build.sh /Applications
   ```

   If you may not write to `/Applications`, run `Scripts/build.sh` and ask the user to drag `Swollen Hand.app` there.
4. If it is an update, quit the old one first: `pkill -x SwollenHand`. Then `open "/Applications/Swollen Hand.app"`.
5. Tell the user what only they can do:
   - Follow the guide that opens: type hard for 10 seconds, then slap the desk 5 times.
   - Allow Swollen Hand under System Settings > Privacy & Security > Accessibility, so that it can press the shortcut.
     After an update, remove the old entry there with "−" first.
   - Click the hand in the menu bar to pick which app a slap talks to. It is ChatGPT at first.

Do not use `sudo`, and do not change privacy settings yourself.

## Change the code

Read [CONTRIBUTING.md](CONTRIBUTING.md): the rules, where things are, and `Scripts/check.sh --fix`, which has to pass. The app
makes no network connections, has no dependencies and must never save raw motion.
