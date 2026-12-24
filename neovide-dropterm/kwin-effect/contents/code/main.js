"use strict";

// Same motion as Jeremy Chone's macOS setup (jc-hammer, moved by Hammerspoon):
// a solid window sliding between "just below the editor" and "over its bottom
// edge" in 0.2s, on Hammerspoon's quadratic ease-out: 1 - (1 - t)^2.
const DURATION = 200; // ms, before the system-wide animation speed is applied
const CURVE = QEasingCurve.OutQuad;
const MARGIN = 4; // same as MARGIN in the KWin script

function isPopup(w) { return w.windowClass.split(" ").some(c => c.startsWith("neovide-term")); }

// How far below its resting place the popup is right now (0 = fully shown).
function offsetNow(w) {
    const s = w.popupSlide;
    if (!s) return null;
    const left = 1 - Math.min(1, (Date.now() - s.start) / s.duration);
    return s.from + (s.to - s.from) * (1 - left * left);
}

function slide(w, showing) {
    if (effects.hasActiveFullScreenEffect) return;
    const below = w.geometry.height + 2 * MARGIN;
    const to = showing ? 0 : below;
    // Pressed again mid-slide: carry on from the current position with a fresh
    // ease-out, as Hammerspoon does, so it never jumps or stops abruptly.
    let from = offsetNow(w);
    if (from === null) from = showing ? below : 0;
    if (w.popupSlide) cancel(w.popupSlide.id);
    const duration = animationTime(DURATION);
    const id = animate({
        window: w,
        curve: CURVE,
        duration: duration,
        keepAlive: false,
        animations: [
            { type: Effect.Translation, from: { value1: 0, value2: from }, to: { value1: 0, value2: to } }
        ]
    });
    w.popupSlide = { id: id, from: from, to: to, start: Date.now(), duration: Math.max(1, duration) };
}

function watch(w) {
    if (!isPopup(w)) return;
    w.minimizedChanged.connect(() => slide(w, !w.minimized));
}

// A new popup opens at Alacritty's default size and is resized a moment later.
// Keep it off screen until then, so the first slide starts from the right place.
function endHold(w) {
    if (!w.popupHold) return;
    const hold = w.popupHold;
    w.popupHold = null;
    if (!w.minimized) slide(w, true);
    cancel(hold);
}

effects.windowAdded.connect(w => {
    if (!isPopup(w)) return;
    effect.grab(w, Effect.WindowAddedGrabRole); // replaces KWin's open animation
    watch(w);
    const away = { value1: 0, value2: 20000 };
    w.popupHold = animate({
        window: w,
        duration: 250, // fallback, if no resize arrives
        keepAlive: false,
        animations: [{ type: Effect.Translation, from: away, to: away }]
    });
    w.windowFrameGeometryChanged.connect(() => endHold(w));
});
effect.animationEnded.connect(w => { if (isPopup(w)) endHold(w); });
effects.stackingOrder.forEach(watch);
