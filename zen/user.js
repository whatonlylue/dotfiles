// Zen prefs for the Gruvbox E-ink theme (see userChrome.css next to this file).
// Symlinked into the Zen profile. Zen reapplies these on every start.

// Load chrome/userChrome.css (off by default in Zen)
user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);

// Follow macOS light/dark (0 = dark, 1 = light, 2 = system)
user_pref("zen.view.window.scheme", 2);

// Let the window's light/dark decide the toolbar scheme, never a workspace
// gradient's brightness (keeps the paper palette in sync)
user_pref("zen.theme.use-system-colors", true);

// Flatter shape: small corners, thin gap around the page
user_pref("zen.theme.border-radius", 4);
user_pref("zen.theme.content-element-separation", 4);

// Keep the paper color when the window loses focus
user_pref("zen.view.grey-out-inactive-windows", false);

// No colored backgrounds behind essentials tiles
user_pref("zen.theme.essentials-favicon-bg", false);
