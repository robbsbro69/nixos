// Managed by nixos-dotfiles (config/zen/user.js).
// Trust the system certificate store (includes the Pi's Caddy root CA).
user_pref("security.enterprise_roots.enabled", true);
// Follow the desktop light/dark preference for web content instead of forcing dark.
// 0 = dark, 1 = light, 2 = system (auto).
user_pref("layout.css.prefers-color-scheme.content-override", 2);
