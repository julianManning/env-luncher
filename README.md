<img src="ico/env_launcher.png" width="140" align="right" alt="Env Launcher icon">

# env-launcher

A small Windows menu that opens a conda environment, in a project folder, in a terminal, JupyterLab or VS Code. It also starts Julia and R.

It is a single batch file with nothing to install.

```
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

## Use

1. Type a number to choose an environment. Add `j` for JupyterLab or `v` for VS Code, for example `2v`.
2. Choose a project folder, or press Enter to open the main projects folder.

At the first menu, press Enter to repeat your last launch.

## Set up

You need Windows and Miniconda, Anaconda or Miniforge.

1. Download the repository with **Code > Download ZIP** and extract it.
2. Double-click `env-launcher.bat`.
3. The first time, it asks for the folder that holds all your projects. Paste the path or drag the folder into the window.

Your projects folder is remembered. To change it, choose `F` in the menu.

### Settings

They are at the top of `env-launcher.bat`.

| Setting | What it does |
|---|---|
| `CLOSE_AFTER_LAUNCH` | `true` closes the menu after a launch, `false` keeps it open |
| `CONDA_DIR` | Conda folder. Leave it empty to find it automatically |

### Add the icon

1. Right-click `env-launcher.bat` and create a shortcut.
2. In the shortcut's **Properties**, choose **Change Icon** and select `ico\env_launcher.ico`.

## Good to know

- Only environments in the conda `envs` folder are listed.
- Project folders that start with `_` or `.` are hidden.
- JupyterLab must be installed in the environment you choose.
- VS Code must be on PATH. It may still ask you to select the Python interpreter the first time you open a project.
- Julia and R appear only if they are found: Julia on PATH, R in `Program Files\R`.
- Your projects folder and last launch are saved in `%LOCALAPPDATA%\env-launcher`. Delete that folder to start fresh.

## License

[MIT](LICENSE)
