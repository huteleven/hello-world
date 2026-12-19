// Browser-side helpers for the home page (ticket #1). The name is kept in this
// browser's local storage, so it is remembered on this browser only.
const savedNameKey = "helloWorld.visitorName";

// The visitor's own date from their computer's clock (not the server's), as "2026-12-19".
export function readToday() {
    const now = new Date();
    const twoDigits = (number) => String(number).padStart(2, "0");
    return `${now.getFullYear()}-${twoDigits(now.getMonth() + 1)}-${twoDigits(now.getDate())}`;
}

// Throws if the browser won't let this site read its storage.
export function readSavedName() {
    return localStorage.getItem(savedNameKey);
}

// Throws if the browser won't let this site save data (for example some private windows).
export function saveName(name) {
    localStorage.setItem(savedNameKey, name);
}

// Throws if the browser won't let this site change its storage.
export function forgetName() {
    localStorage.removeItem(savedNameKey);
}
