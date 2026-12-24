// Popup size relative to the Neovide window, and gap to its bottom edge (px).
const WIDTH = 0.8;
const HEIGHT = 0.45;
const MARGIN = 4;

let popup = null;
let editor = null; // most recently focused Neovide window

function isPopup(w) { return w.resourceClass == "neovide-dropterm"; }
function isEditor(w) { return w.resourceClass == "neovide"; }

function place() {
    if (!editor) return;
    const e = editor.frameGeometry;
    const width = Math.round(e.width * WIDTH);
    const height = Math.round(e.height * HEIGHT);
    popup.desktops = editor.desktops;
    popup.frameGeometry = {
        x: Math.round(e.x + (e.width - width) / 2),
        y: Math.round(e.y + e.height - MARGIN - height),
        width: width,
        height: height
    };
}

function toggle() {
    if (!popup) return;
    if (!popup.minimized && popup.active) {
        popup.minimized = true;
        // Minimizing already hands focus back to the editor. Only force it when
        // that didn't happen: activating also raises the editor, which would
        // cover the popup while it is still sliding out.
        if (editor && !editor.minimized && !editor.active) workspace.activeWindow = editor;
        return;
    }
    place();
    popup.minimized = false;
    workspace.activeWindow = popup;
}

// isNew is false for windows that were already open when the script loaded.
function added(w, isNew) {
    if (isEditor(w)) {
        if (!editor || w.active) editor = w;
    } else if (isPopup(w)) {
        popup = w;
        w.noBorder = true;
        if (isNew) {
            place();
            workspace.activeWindow = w;
        }
    }
}

workspace.windowAdded.connect(w => added(w, true));
workspace.windowActivated.connect(w => { if (w && isEditor(w)) editor = w; });
workspace.windowRemoved.connect(w => {
    if (w === popup) {
        popup = null;
        if (editor && !editor.minimized) workspace.activeWindow = editor;
    } else if (w === editor) {
        editor = workspace.stackingOrder.filter(o => o !== w && isEditor(o)).pop() || null;
    }
});
workspace.stackingOrder.forEach(w => added(w, false));

registerShortcut("Toggle Neovide Terminal", "Toggle Neovide Terminal", "", toggle);
