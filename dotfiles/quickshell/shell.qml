//@ pragma UseQApplication

import Quickshell

ShellRoot {
    // Services are reloadable singletons; each screen only owns its bar UI.
    Variants {
        model: Quickshell.screens

        delegate: Bar {}
    }

    NotificationPopups {}

    NotificationHistory {}
}
