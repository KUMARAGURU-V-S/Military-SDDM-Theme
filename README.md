# Tactical Military SDDM Theme

A high-security, authentic tactical military SDDM login theme built with pure **Qt 6 / QML**, **QtLocation**, and **QtPositioning** without heavy web engines. Featuring a central tactical command emblem, state-machine security protocols, and an interactive satellite surveillance and laser-targeting sequence.

---

## 🎨 Visual Design & Architecture

### Case 1: Central Command Authentication Terminal
- **Background:** Deep military stealth charcoal (`#080a08`) with tactical reticle crosshairs.
- **Centerpiece:** Tactical military vector SVG emblem enlarged to **250px** for commanding visual authority.
- **Login Prompts:** Tactical monospace input fields (`OPERATOR //:` and `PASSCODE //:`) positioned directly beneath the emblem, with night-vision phosphor green active focus highlights.
- **Action Button:** Grammatically precise military command: **`[ AUTHENTICATE ]`** (configurable to `[ LOG IN ]` with proper verb spacing).
- **Session & Power Controls:**
  - Tactical Desktop Session Selector: `SESSION //: [ PLASMA (WAYLAND) ▾ ]`.
  - Military Power Station: `[ ⏻ SHUTDOWN ]`, `[ ⟳ REBOOT ]`, `[ ⏾ SLEEP ]`.
- **UI Toggle:** Bottom-right corner military radio switch labeled `Turn on Fun Mode` $\rightarrow$ arms to `[ FUN MODE: ARMED ]` with crimson beacon.

---

### Case 2: Tactical Satellite Reconnaissance & Laser Sequence
When Fun Mode is armed and authentication fails (or upon direct trigger):
1. Error changes to `"Login Attempt Failed"` in glowing alert red (`#ff0033`).
2. Rapidly blinks **exactly 3 times**.
3. Seamlessly triggers **Case 2**:
   - **Interactive Base Map:** Live OpenStreetMap layer starting from a global orbital perspective.
   - **Geographical Pan & Zoom:** Animates dynamically to center on **Tactical Sector Alpha** (Target Coordinates configurable via `.env`) at zoom $5.5$.
   - **Satellite Deployment:** `ORBITAL-SURV-1 // MIL-ORBIT` (`MapQuickItem`) flies across orbital GPS coordinates into the configured deployment sector (configurable via `.env`).
   - **Pulsing Ground Reticle:** Locks onto **Target Coordinates (Configurable via `.env`)** with expanding radar rings and crosshairs.
   - **Laser Targeting Beam:** Fires a glowing, energy-pulsing coherent red beam (`MapPolyline`) from the satellite directly into the ground target.
   - **Tactical HUD Feed:** Top-left semi-transparent red console typing out live synchronized events:
     * `> INITIALIZING ORBITAL TRACKING...`
     * `> SATELLITE UPLINK ESTABLISHED.`
     * `> SECURING ENCRYPTED CHANNELS...`
     * `> ACQUIRING GPS COORDINATES...`
     * `> TRIANGULATING TRAJECTORY...`
     * `> TARGET LOCKED.`
   - **Live Cursor Telemetry:** Real-time GPS coordinate reader tracking cursor hover across the map.

---

## ⚙️ Environment Configuration (`.env`)

All target coordinates, satellite names, command identifiers, and strike asset parameters are configurable locally via `.env` (ignored by Git):

```bash
cp .env.example .env
# Edit .env with your custom coordinates and tactical identifiers
./apply_env.sh
```

---

## 🚀 Quick Installation

To install and activate the theme on your system:

```bash
cd Military-SDDM-Theme
sudo ./install.sh
```

*(Optional: use `./install.sh --no-cache` to skip tile pre-downloading, or `./install.sh --uninstall` to remove).*

---

## 🧪 Live Preview & Testing

To test the theme in a standalone test window without logging out:

```bash
# Using Plasma 6 / Qt 6 SDDM Greeter:
sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/Military-SDDM-Theme

# Or using qml6 directly:
cd Military-SDDM-Theme
qml6 Main.qml
```

---

## 🔒 Plasma 6 Sleep / Wakeup Lockscreen (`lockscreen/`)

An isolated KDE Plasma 6 `kscreenlocker` adaptation is stored in [`lockscreen/`](lockscreen/) so it never conflicts with the root SDDM login theme:

- **Install per-user (no `sudo` required, preserves system Plasma desktop shell files):**
  ```bash
  ./lockscreen/install_lockscreen.sh --install
  ```
- **Safe test preview (`kscreenlocker_greet --testing`):**
  ```bash
  ./lockscreen/install_lockscreen.sh --test
  ```
- **Revert to default Plasma lockscreen anytime:**
  ```bash
  ./lockscreen/install_lockscreen.sh --uninstall
  ```

---

## 🚪 Plasma 6 Logout Confirmation Screen (`logout/`)

An isolated KDE Plasma 6 `ksmserver-logout-greeter` adaptation is stored in [`logout/`](logout/) so it matches the tactical military HUD and never conflicts with SDDM or the lockscreen:

- **Install per-user (no `sudo` required):**
  ```bash
  ./logout/install_logout.sh --install
  ```
- **Safe windowed test preview (without logging out or shutting down):**
  ```bash
  ./logout/install_logout.sh --test
  # or directly:
  /usr/lib/ksmserver-logout-greeter --windowed
  ```
- **Revert to default Plasma logout screen anytime:**
  ```bash
  ./logout/install_logout.sh --uninstall
  ```
