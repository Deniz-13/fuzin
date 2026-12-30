# fuzin - Package Manager Wrapper

A lightning-fast, cross-platform terminal wrapper that unifies package management under a single, interactive fuzzy-finding interface.


<table width="100%">
  <tr>
  <td width="50%" align="center">
      <b> Linux </b><br><br>
      <img src="img/linux-demo.gif" width="100%" alt="Linux Demo">
    </td>
    <td width="50%" align="center">
      <b> MacOS </b><br><br>
      <img src="img/macos-demo.gif" width="100%" alt="macOS Demo">
    </td>
  </tr>
</table>

## Features

* **Auto-Detection:** Seamlessly adapts to `apt`, `pacman`, `dnf`, `zypper`, or `brew` without any configuration required on your end.
* **Multiple Selection:** Select multiple packages by pressing `TAB`.
* **Live Previews:** Instantly view package details before installing, directly within the terminal split-screen.
* **AUR Support:** Automatically prompts Arch Linux users to search the AUR (via `yay` or `paru`) if a package isn't found in the official repositories.
* **macOS Integration:** Unifies Homebrew `formulae` and `casks` into a single, searchable list.
* **Homebrew Taps:** Add a third-party tap with `--tap user/repo` to browse its packages, or type a full name like `nikitabobko/tap/aerospace` in the search and fuzin offers to install it even if the tap isn't added yet.
* **Single Script:** The only dependency is `fzf`. If it is missing, fuzin offers to install it for you.

## Usage

```bash
# Auto-detect the package manager and install packages
fuzin
fuzin -i
fuzin --install

# Auto-detect the package manager and remove packages
fuzin -r
fuzin --remove

# Use yay
fuzin -y
fuzin --yay
fuzin -r -y

# Use paru
fuzin -p
fuzin --paru
fuzin -r -p

# Homebrew: tap a repository first so its packages appear in the list
fuzin --tap nikitabobko/tap
fuzin -t nikitabobko/tap -t user/another-tap

# Show help
fuzin -h
fuzin --help
```

`--yay` and `--paru` can be combined with `--install` or `--remove`.

With Homebrew you can also type a full `user/repo/package` name in the search box. If nothing in the list matches, press `Enter` and fuzin asks whether to install it, letting `brew` tap the repository for you.

Recent Homebrew versions may skip taps you haven't trusted. If a tap's packages don't show up, check the tap and run `brew trust user/repo`.

## Installation

```bash
git clone --depth 1 https://github.com/Deniz-13/fuzin.git
cd fuzin
chmod +x fuzin
sudo mv fuzin /usr/local/bin/fuzin
```
