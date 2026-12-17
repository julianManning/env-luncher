# 🧊 env-launcher

<table align="right">
  <tr>
    <td align="center">
      <a href="ico/env_launcher.png" target="_blank">
        <img src="ico/env_launcher.png" width="120" alt="Env Launcher logo">
      </a>
      <br>
      <b>👤 Julian Manning</b>
      <br>
      <sub>♻️ Last updated: <b>December 2026</b></sub>
      <br>
      <sub>📝 <b>Conda, Julia and R Launcher for Windows</b></sub>
      <br>
      <sub>📧 <a href="mailto:julian.manning@outlook.com">julian.manning@outlook.com</a></sub>
      <br>
      <sub>🔗 Connect on <a href="https://www.linkedin.com/in/julian-manning/">LinkedIn</a></sub>
    </td>
  </tr>
</table>

A small **Windows menu** that opens a conda environment, in a project folder, in a **terminal, JupyterLab or VS Code**. It also starts **Julia** and **R**. It is a single batch file with nothing to install.

<br clear="right">

---

## 💡 The Problem: Many Environments, Many Projects

Starting work on a project usually takes the same few steps every time:

1. **Open a conda prompt** and remember what the environment is called.
2. **Activate it**, then `cd` to the project folder.
3. **Start the tool**: JupyterLab, VS Code, Julia or R.

This launcher does all three from one menu.

---

## ⚡ Core Features

* **Environment Menu**: lists every environment in the conda `envs` folder with its Python or R version. It reads the folder directly, so it does not wait for conda to start.
* **Project Folders**: choose a project and everything opens in that folder.
* **Terminal, JupyterLab or VS Code**: `2` opens a terminal, `2j` opens JupyterLab and `2v` opens VS Code.
* **Julia and R**: shown in the menu with their versions when they are found.
* **Last Used**: press Enter to repeat your last launch.
* **Remembers Your Projects Folder**: it asks once, and `F` changes it at any time.
* **Clear Messages**: tells you what to do if JupyterLab or VS Code is missing.

---

## 🖥️ The Menu

```text
======================================================
                Environment Launcher
======================================================
  1. base                             Python 3.13.2
  2. geo                              Python 3.11.9
  3. stats                            R 4.4.1

 P. Python (base)
 J. Julia 1.11.2
 R. R 4.5.3
 F. Change projects folder
 Q. Quit
------------------------------------------------------
 2 = terminal    2j = JupyterLab    2v = VS Code
 Enter = geo + coastal-maps (terminal)
======================================================
Your choice:
```

---

## 📂 Repository Structure

```text
env-launcher/
│
├── env-launcher.bat         # The launcher, with its settings at the top
├── create-shortcut.bat      # Puts a shortcut with the icon on your desktop
├── README.md
├── LICENSE
│
└── ico/
    ├── env_launcher.ico     # Icon for your shortcut
    └── env_launcher.png     # Repository logo
```

---

## 🚀 Getting Started

### Step 1: Download
Choose **Code > Download ZIP** on GitHub and extract it.

### Step 2: First Run
Double-click `env-launcher.bat`. It asks for the folder that holds all your projects: paste the path, or drag the folder into the window.

### Step 3: Launch
* Type a number to choose an environment. Add `j` for JupyterLab or `v` for VS Code.
* Choose a project, or press Enter to open the main projects folder.

### Step 4: Desktop Shortcut (Optional)
Double-click `create-shortcut.bat`. It puts an **Env Launcher** shortcut on your desktop with the icon already set. Run it again if you move the folder.

---

## 🎛️ Settings

These are at the top of `env-launcher.bat`.

| Setting | Default | What it does |
| :--- | :--- | :--- |
| `CLOSE_AFTER_LAUNCH` | `true` | `true` closes the menu after a launch, `false` keeps it open |
| `CONDA_DIR` | empty | Conda folder. Leave it empty to find it automatically |

Your projects folder and last launch are saved in `%LOCALAPPDATA%\env-launcher`. Delete that folder to start fresh.

---

## ⚠️ Known Limits

* Only environments in the conda `envs` folder are listed.
* Project folders that start with `_` or `.` are hidden.
* VS Code may ask you to select the Python interpreter the first time you open a project.
* Julia must be on PATH, and R must be in `Program Files\R`.

---

## 📋 Requirements
* Windows.
* Miniconda, Anaconda or Miniforge.
* Optional: VS Code (on PATH), Julia, R, and JupyterLab in each environment where you want to use it.

## 🛡️ License
This project is open-source and available under the **[MIT License](LICENSE)**. You are free to use, modify, and distribute this software for personal, academic, or commercial projects.
