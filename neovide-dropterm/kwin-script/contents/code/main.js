// Popup size relative to the Neovide window, and gap to its bottom edge (px).
const WIDTH = 0.8;
const HEIGHT = 0.45;
const MARGIN = 4;

let editor = null; // most recently focused Neovide window

// Each project has its own popup, with window class "neovide-term-<id>".
function isPopup(w) { return String(w.resourceClass).startsWith("neovide-term"); }
function isEditor(w) { return w.resourceClass == "neovide"; }

function place(popup) {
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

function hide() {
    const popup = workspace.activeWindow;
    if (!popup || !isPopup(popup)) return;
    popup.minimized = true;
    // Minimizing already hands focus back to the editor. Only force it when
    // that didn't happen: activating also raises the editor, which would
    // cover the popup while it is still sliding out.
    if (editor && !editor.minimized && !editor.active) workspace.activeWindow = editor;
}

// isNew is false for windows that were already open when the script loaded.
function added(w, isNew) {
    if (isEditor(w)) {
        if (!editor || w.active) editor = w;
    } else if (isPopup(w)) {
        w.noBorder = true;
        w.minimizedChanged.connect(() => { if (!w.minimized) place(w); });
        if (isNew) {
            place(w);
            workspace.activeWindow = w;
        }
    }
}

workspace.windowAdded.connect(w => added(w, true));
workspace.windowActivated.connect(w => {
    if (!w) return;
    if (isEditor(w)) {
        editor = w;
    } else if (isPopup(w)) {
        // Only one project's popup is up at a time.
        workspace.stackingOrder.forEach(o => {
            if (o !== w && isPopup(o) && !o.minimized) o.minimized = true;
        });
    }
});
workspace.windowRemoved.connect(w => {
    if (isPopup(w)) {
        if (!w.minimized && editor && !editor.minimized) workspace.activeWindow = editor;
    } else if (w === editor) {
        editor = workspace.stackingOrder.filter(o => o !== w && isEditor(o)).pop() || null;
    }
});
workspace.stackingOrder.forEach(w => added(w, false));

registerShortcut("Hide Neovide Terminal", "Hide Neovide Terminal", "", hide);
