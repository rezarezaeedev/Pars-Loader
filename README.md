# Pars-Loader

![Oracle APEX](https://img.shields.io/badge/Oracle%20APEX-24.2%2B-red?style=flat-square&logo=oracle)
![Plug-in Type](https://img.shields.io/badge/Type-Dynamic%20Action-blue?style=flat-square)
![License](https://img.shields.io/github/license/rezarezaeedev/Pars-Loader?style=flat-square)
![Release](https://img.shields.io/github/v/release/rezarezaeedev/Pars-Loader?style=flat-square)
[![Live Demo](https://img.shields.io/badge/Live%20Demo-Try%20on%20APEX-brightgreen?style=flat-square&logo=oracle)](https://oracleapex.com/ords/r/rezarezaee/demos/pars-loader-demo)

**Pars-Loader** (`COM.PARTAK.PARS_LOADER`) is a lightweight, zero-dependency **Dynamic Action** loading plug-in for **Oracle APEX 24.2+**. It supports both zero-config global activation (Page 0 & Login Page) and granular per-page, per-region, or JavaScript API control—built to work reliably in offline and air-gapped enterprise environments.

---

## Preview

> **Live Interactive Demo:** [Try Pars Loader on Oracle APEX](https://oracleapex.com/ords/r/rezarezaee/demos/pars-loader-demo)

<img width="1923" height="879" alt="Pars-Loader Main Preview" src="https://github.com/user-attachments/assets/bc8c537e-b634-468e-aba9-9a43528335f4" />

<details>
<summary><b>View more screenshots</b></summary>
<br>

<img width="1923" height="876" alt="Pars-Loader Screenshot 2" src="https://github.com/user-attachments/assets/eeb95ca1-3ca7-4228-b837-06c58fe9ddc5" />
<img width="1923" height="880" alt="Pars-Loader Screenshot 4" src="https://github.com/user-attachments/assets/4ce5dda7-9b21-436d-a66c-a355cea47b69" />
<img width="1096" height="670" alt="Pars-Loader Screenshot 5" src="https://github.com/user-attachments/assets/d1536f53-b097-4da0-b9d0-cc4e9b8c2dec" />

</details>

---

## Key Features

- **Zero External Dependencies:** All CSS (`pars-loader.css`) and JavaScript (`pars-loader.js`) assets are bundled inside the plug-in—no external CDNs required.
- **5 Built-in Visual Styles:** `Orbit Ring & Graphic`, `Pulse & Progress Bar`, `Minimal Ring Spinner`, `Wave Dots`, and `Slim Top Progress Bar (Non-Blocking)`.
- **Smart Theme Detection:** Automatically adapts to light/dark pages and reads Universal Theme / Theme Roller accent colors, or accepts a custom brand palette.
- **Automatic Brand Graphic:** Automatically resolves your Application Icon (`#APP_FILES#icons/app-icon-*.png`), Application Logo, or a custom URL.
- **Modal & Drawer Aware:** Choose to disable in modals, show compact inside the dialog, or delegate fullscreen to the parent page.
- **Flicker-Free & Fail-Safe:** Configurable show delay (default `150ms`), automatic timeout (default `25s`) with `Esc` key dismissal, and built-in opt-out for downloads/reports (`PRINT`, `PDF`, `EXPORT`, etc.).
- **Local Region Overlays:** Scope the loader to specific Interactive Reports, Grids, or Cards via Dynamic Actions, CSS classes, or JS.
- **RTL & LTR Native:** Full support for Persian/Arabic (RTL) and English (LTR) applications, including translatable default messages and staged progress messages.

---

## Installation

1. Download `Pars Loader.sql` from the [Releases](https://github.com/rezarezaeedev/Pars-Loader/releases) page.
2. In your Oracle APEX application, go to **Shared Components** → **Plug-ins**.
3. Click **Import**, select `Pars Loader.sql`, and complete the wizard.
4. *(Optional)* Configure global defaults under **Shared Components** → **Component Settings** → **Pars Loader**.

---

## Quick Start

### 1. Global Setup — Page 0 (Recommended)
1. Open **Page 0 (Global Page)** in **Page Designer**.
2. Create a **Dynamic Action** on the **Page Load** event.
3. Add a **True Action** → **Pars Loader [Plug-in]**.
4. Leave **Action** set to `Initialize / Configure Page`.

### 2. Login Page Setup
Since **Page 0** does not run on public Login Pages:
1. Open your **Login Page** (usually Page `9999`).
2. Create a **Page Load** Dynamic Action → **Pars Loader [Plug-in]** (`Initialize / Configure Page`).
3. Set **Page Trigger Override** to `Page Submit Only` and **Show Delay Override (ms)** to `0` for instant feedback on sign-in.

---

## Configuration Reference

### Application-Level Settings (Component Settings)

| Attribute | Default | Description |
| :--- | :--- | :--- |
| **Configuration Mode** | `Simple` | `Simple` uses balanced defaults. Switch to `Advanced` to expose triggers, modal behavior, delays, and backdrop options. |
| **Loader Style** | `orbit` | Visual preset: `orbit`, `pulse`, `spinner`, `dots`, or `topbar` (non-blocking). |
| **Color Theme** | `auto` | `auto` (matches APEX Theme), `light`, `dark`, or `custom`. |
| **Custom Primary Color** | `#2563eb` | Primary accent color when Theme is `custom`. |
| **Custom Surface & Palette** | `auto` | `auto`, `light`, `dark`, or comma-separated `Secondary, CardStart, CardEnd, Text`. |
| **Brand Graphic** | `icon` | `icon` (App Icon), `logo` (App Logo), `custom` (URL), or `none`. |
| **Default Title / Subtitle** | Translatable | Default status heading and secondary text. |
| **Auto Activation Scope** *(Adv)* | `submit_nav` | `submit_nav`, `submit_only`, `all` (includes AJAX), `submit_ajax`, or `manual`. |
| **Modal & Drawer Behavior** *(Adv)* | `disable` | `disable`, `parent` (fullscreen on parent page), or `inside` (compact). |
| **Show Delay (ms)** *(Adv)* | `150` | Delay before showing on automatic triggers to prevent flicker. |
| **Fail-Safe Timeout (s)** *(Adv)* | `25` | Auto-dismisses hung operations and enables `Esc` dismissal (`0` to disable). |
| **Ignored Requests** *(Adv)* | `PRINT,DOWNLOAD,...` | Comma-separated request names/URL keywords that skip auto-activation. |
| **Spinner & Backdrop** *(Adv)* | `hide_spinner_blur` | Controls APEX `.u-Processing` suppression and backdrop blur style. |

### Component-Level Actions (Dynamic Action)

| Action | Purpose |
| :--- | :--- |
| **Initialize / Configure Page** (`INIT`) | Registers the plug-in on Page 0 / Login Page or applies per-page overrides (trigger, style, modal mode, delay, graphic, target regions). |
| **Show Loader** (`SHOW`) | Manually displays the fullscreen or region loader with optional custom title, subtitle, staged messages, and interval. |
| **Update Text** (`UPDATE`) | Dynamically updates the title and subtitle of an active loader. |
| **Hide Loader** (`HIDE`) | Dismisses the fullscreen loader (and any specified target region overlays). |
| **Attach to Region(s)** (`ATTACH_REGION`) | Automatically shows a local or fullscreen loader on `apexbeforerefresh` / `apexafterrefresh` for comma-separated Region Static IDs. |

---

## CSS Utility Classes

Add these classes directly to APEX buttons, links, or regions (under **Appearance** → **CSS Classes**):

- `js-no-loader` (or `data-no-loader` attribute): Prevents automatic loader activation on specific buttons, links, or containers.
- `js-pars-loader`: Automatically shows a **local overlay** inside the region during refresh events.
- `js-pars-loader-global`: Triggers the **fullscreen loader** when the marked region refreshes.

---

## Practical Examples

### 1. Dynamic Action with Server-Side PL/SQL Process
1. Create a **Dynamic Action** on a button's **Click** event.
2. **True Action 1:** `Pars Loader [Plug-in]` → **Action:** `Show Loader`, **Custom Title:** `Processing order...`, **Staged Messages:**
   ```text
   Validating input...
   Updating database...
   Finalizing...
   ```
3. **True Action 2:** `Execute Server-side Code` (ensure **Wait for Result** is enabled):
   ```sql
   BEGIN
     my_package.process_order(p_order_id => :P10_ORDER_ID);
   END;
   ```
4. **True Action 3:** `Pars Loader [Plug-in]` → **Action:** `Hide Loader`.

### 2. JavaScript API (`window.ParsLoader`)

```javascript
// Show fullscreen loader with staged messages
ParsLoader.show({
  title: 'Saving records...',
  subtitle: 'Please wait',
  messages: ['Validating input...', 'Updating database...', 'Finalizing...'],
  interval: 1400
});

// Update text dynamically
ParsLoader.update('Almost done...', 'Preparing output');

// Hide loader
ParsLoader.hide();

// Wrap an apex.server.process call or any Promise (auto-hides on success or error)
ParsLoader.wrap(
  apex.server.process('PROCESS_ORDER', {
    x01: apex.item('P10_ID').getValue()
  }),
  { title: 'Processing order...', subtitle: 'Do not close this tab' }
).then(function (data) {
  console.log(data);
});

// Local region overlay control
ParsLoader.showRegion('ORDERS_IR', { title: 'Refreshing orders...' });
ParsLoader.hideRegion('ORDERS_IR');

// Attach automatic refresh overlay to regions via JS
ParsLoader.attachRegion('ORDERS_IR, SUMMARY_CARDS', { mode: 'region' });
```

---

## Compatibility

- Tested on **Oracle APEX 24.2** (`24.2.20`) and **Oracle APEX 26.2** (`26.2.2`)

## Author

**Reza Rezaee**  
GitHub: [@rezarezaeedev](https://github.com/rezarezaeedev)

## License

This project is licensed under the [MIT License](LICENSE).
