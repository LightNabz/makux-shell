import Quickshell
import qs.maki

// everything visible about Maki-chan hangs off this one line in shell.qml.
// Her windows only exist while they're on screen.
Scope {
    LazyLoader {
        active: Maki.current !== null
        MakiPopup {}
    }
    LazyLoader {
        active: Maki.editing
        MakiEditor {}
    }
}
