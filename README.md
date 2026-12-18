# Pars-Loader

![Oracle APEX](https://img.shields.io/badge/Oracle%20APEX-24.2%2B-red?style=flat-square&logo=oracle)
![Plug-in Type](https://img.shields.io/badge/Type-Dynamic%20Action-blue?style=flat-square)
![License](https://img.shields.io/github/license/rezarezaeedev/Pars-Loader?style=flat-square)
![Release](https://img.shields.io/github/v/release/rezarezaeedev/Pars-Loader?style=flat-square)

**Pars-Loader** is a lightweight, customizable **Dynamic Action** loading plug-in for **Oracle APEX**. It displays a clean loading overlay during AJAX requests, page submissions, or long-running processes—built specifically to work reliably in both standard and offline/air-gapped enterprise environments.

---

## Preview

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

- **Zero External Dependencies:** All CSS and JavaScript assets are self-contained inside the plug-in—no external CDNs required. Ideal for secure, offline, and enterprise networks.
- **Native Dynamic Action Integration:** Easily attach to any Oracle APEX event (`Click`, `Before Refresh`, `After Refresh`, `Change`, etc.).
- **RTL & LTR Support:** Renders cleanly in both Right-to-Left (Persian, Arabic) and Left-to-Right applications without layout shifts.
- **Lightweight & Fast:** Minimal footprint with zero impact on initial page load time.

---

## Compatibility

| Oracle APEX Version | Status |
| :--- | :--- |
| **24.2** | Tested & Supported |

---

## Installation

1. Download the latest release (`Pars Loader.sql`) from the [Releases](https://github.com/rezarezaeedev/Pars-Loader/releases) page.
2. Open your Oracle APEX application and navigate to **Shared Components** → **Plug-ins**.
3. Click **Import** and select the downloaded `Pars Loader.sql` file.
4. Follow the import wizard to complete the installation.

---

## Usage

1. Open your page in **Page Designer**.
2. Create a new **Dynamic Action** on your desired trigger event (e.g., Button Click or Region Refresh).
3. Under **True Actions**, create a new action and select **Pars-Loader** from the **Action** list.
4. Configure the plug-in attributes according to your needs and save the page.

---

## Contributing & Feedback

Issues, feature requests, and pull requests are welcome. If you encounter any bugs or have suggestions for improvement, please open an [Issue](https://github.com/rezarezaeedev/Pars-Loader/issues).

---

## Author

**Reza Rezaee**  
GitHub: [@rezarezaeedev](https://github.com/rezarezaeedev)

---

## License

This project is licensed under the [MIT License](LICENSE).
