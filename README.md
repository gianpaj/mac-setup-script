# Gian's current macOS setup

> as of Apr 2026, Sequoia 15

## Initial setup

Dead simple script to setup my new Mac:

```shell
cd ~/Downloads
curl -sL https://raw.githubusercontent.com/gianpaj/mac-setup-script/master/defaults.sh | bash
curl -O https://raw.githubusercontent.com/gianpaj/mac-setup-script/master/install.sh
chmod +x install.sh
./install.sh
./install.sh >> install_log.txt
```

> Taken from <https://github.com/pathikrit/mac-setup-script>

1. Install [brew](https://brew.sh/)
2. Clone repo

    ```bash
    git clone git@github.com:gianpaj/mac-setup-script.git
    ```

3. Set macOS settings

    ```bash
    cd mac-setup-script
    bash defaults.sh
    ```

4. Exclude generated data from Spotlight

    ```bash
    bash spotlight-exclusions.sh
    ```

5. Install apps

    ```bash
    bash install.sh
    ```

6. Reboot

## Spotlight exclusions

Run `spotlight-exclusions.sh` to stop Spotlight from indexing code,
developer caches, and virtual machine data. The script creates a
`.metadata_never_index` file in each directory that exists. It needs no
administrator privileges and is safe to run more than once.

The script excludes these directories:

- `~/github`
- `~/freelance`
- `~/tmp`
- `~/esp`
- `~/Library/Developer`
- `~/Library/Application Support/Zed`
- `~/Library/Application Support/Claude`
- `~/Library/Containers/com.docker.docker/Data`
- `~/Library/Group Containers/*.orbstack/data`

Spotlight and Finder search omit files under these directories. This does not
delete files, free disk space, or affect search inside development tools.

## Prune merged worktrees

`wt-prune-all.sh` runs `wt step prune` in every repo under `~/github`. It
removes worktrees and branches that are merged into the default branch and are
older than 3 days. Worktrees with uncommitted changes are kept. It runs on
macOS and Linux and needs [Worktrunk](https://worktrunk.dev).

```bash
./wt-prune-all.sh --dry-run          # preview
./wt-prune-all.sh                    # ~/github, older than 3 days
./wt-prune-all.sh ~/code 1w          # another folder and age
```

## Applications

### Hardware

- Karabiner Elements
  - to fix the back tick character \` when pressing §
  - `non_us_backslash` to `grave_accent_and_tilde`

- Alfred workflows
  - SwitchAudioSource (to switch between audio devices)

    ![Alfred Switch AudioSource wo](Alfred-SwitchAudioSource.png)

  - [Switch Appearance](https://alfred.app/workflows/alfredapp/switch-appearance/) – Change between Light and Dark Mode

    ![Alfred-Switch Appearance Workflow](Alfred-SwitchAppearanceWorkflow.png)

### Work desktop apps

- [Linear](https://github.com/mikaa123/linear) - Ruler app with web-development in mind

    My bug fix

    ```bash
    git clone git@github.com:gianpaj/linear.git
    git checkout -b upgrade-electron-package origin/upgrade-electron-package
    npm install
    npm run package
    ```

    Disable Gatekeeper:

    ```bash
    sudo spctl --master-disable
    ```

### Productivity apps

- [Horo](https://matthewpalmer.net/horo-free-timer-mac/) (timer/pomorodo menu app)

### Software development apps

- VSCode
- Android Studio
  - Android SDK path
- Xcode
  - Command-line tools
- asdf (Manage multiple runtime versions - Node.js, Python, etc.)

- iTerm2
  - Zsh ([Guide](https://sourabhbajaj.com/mac-setup/iTerm/zsh.html))
  - oh-my-zsh

    ```bash
    sh -c "$(curl -fsSL https://raw.github.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
    ```

    - [zsh-syntax-highlighting](https://github.com/zsh-users/zsh-syntax-highlighting)

      ```bash
      git clone https://github.com/zsh-users/zsh-syntax-highlighting.git ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting
      ```

    - [zsh-autosuggestions](https://github.com/zsh-users/zsh-autosuggestions)

      ```bash
      git clone https://github.com/zsh-users/zsh-autosuggestions ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-autosuggestions
      ```

    - [zsh-completions](https://github.com/gianpaj/mac-setup-script)

       ```bash
       git clone https://github.com/zsh-users/zsh-completions ${ZSH_CUSTOM:=~/.oh-my-zsh/custom}/plugins/zsh-completions
       ```

    - [pure](https://github.com/sindresorhus/pure) - Pretty, minimal and fast ZSH prompt

      (already installed in `install.sh`)

    - Update `.zshrc`
  - Load `.zshrc` from Dropbox

    ```bash
    cd ~
    ln -s ~/Dropbox/Mac/.zshrc .zshrc

    # results in
    $ l .zshrc
    lrwxr-xr-x - gianpaj 30 Aug  2022 .zshrc -> /Users/gianpaj/Dropbox/Mac/.zshrc
    ```

  - Load `.aliases` from Git repo

    ```bash
    cd ~
    ln -s ~/github/gianpaj/mac-setup-script/bash/.aliases .aliases

    # results in
    $ l .aliases
    lrwxr-xr-x - gianpaj 29 Nov 12:11 -M .aliases -> /Users/gianpaj/github/gianpaj/mac-setup-script/bash/.aliases
    ```

  - Load `~/.config/starship.toml`

    ```bash
    cd ~
    ln -s ~/github/gianpaj/mac-setup-script/bash/starship.toml ~/.config/starship.toml

    # results in
    $ l ~/.config/starship.toml
    lrwxr-xr-x@ - gianpaj 13 Sep 18:49 -N /Users/gianpaj/.config/starship.toml -> /Users/gianpaj/github/gianpaj/mac-setup-script/bash/starship.toml
    ```

- asdf

  ```bash
  asdf plugin-add python
  asdf install python latest
  ln -s ~/github/gianpaj/mac-setup-script/.default-npm-packages ~/.default-npm-packages
  ```

- zed config

  ```bash
  ln -s ~/github/gianpaj/mac-setup-script/apps/zed/settings.json ~/.config/zed/settings.json
  ln -s ~/github/gianpaj/mac-setup-script/apps/zed/keymap.json ~/.config/zed/keymap.json
  ln -s ~/github/gianpaj/mac-setup-script/apps/zed/snippets.json ~/.config/zed/snippets.json
  ```

### Clean merged branches

```bash
git branch --merged | egrep -v "(^\*|master|dev)" | xargs git branch -d
```

## Ubuntu linux useful commands

Upgrade all security packages

```bash
sudo apt-get -s dist-upgrade | grep "^Inst" | grep -i securi | awk -F " " {'print $2'}
sudo apt-get -s dist-upgrade | grep "^Inst" | grep -i securi | awk -F " " {'print $2'} | xargs sudo apt-get install -y
```

<!--### VSCode extensions

- GitLens
- Sublime Text Keymap and Settings
- ESLint
- EditorConfig for VS Code
- [DeepScan](https://marketplace.visualstudio.com/items?itemName=DeepScan.vscode-deepscan) - Detect bugs and quality issues in JavaScript, TypeScript, React and Vue.js more precisely
- [JavaScript (ES6) code snippets](https://marketplace.visualstudio.com/items?itemName=xabikos.JavaScriptSnippets)
- [Prettier - Code formatter](https://marketplace.visualstudio.com/items?itemName=esbenp.prettier-vscode)
- [Markdown All in One](https://marketplace.visualstudio.com/items?itemName=yzhang.markdown-all-in-one) - keyboard shortcuts, table of contents, auto preview and more
- [markdownlint](https://marketplace.visualstudio.com/items?itemName=DavidAnson.vscode-markdownlint) - Markdown linting and style checking
- [npm Intellisense](https://marketplace.visualstudio.com/items?itemName=christian-kohler.npm-intellisense) - autocompletes npm modules in import statements
- [Path Intellisense](https://marketplace.visualstudio.com/items?itemName=christian-kohler.path-intellisense) - autocompletes filenames
- [TODO Highlight](https://marketplace.visualstudio.com/items?itemName=wayou.vscode-todo-highlight) - highlight TODOs, FIXMEs, and any keywords, annotations...
- [Color Highlight](https://marketplace.visualstudio.com/items?itemName=naumovs.color-highlight) - Highlight web colors in your editor-->

### General apps

- Dropbox
- Spotify
- [App Cleaner](https://freemacsoft.net/appcleaner/)
- Window and Keyboard managers (skhd and yabai)
  - <https://blog.dsubachev.com/install-a-tiling-window-manager-on-your-mac/>

### Firefox Settings

[about:config](about:config)

- [Disable zooming with Cmd + Mouse wheel](https://muffinman.io/blog/disable-cmd-mouse-wheel-zoom-in-firefox/)
`mousewheel.with_meta.action` = `0` disabled from `3` zoom

### Firefox Extensions

- [Auto Tab Discard](https://addons.mozilla.org/en-US/firefox/addon/auto-tab-discard/) (similar to The Great/Marvellous Suspender)
- [Grammarly](https://addons.mozilla.org/en-GB/firefox/addon/grammarly-1/)
- [uBlock origin](https://addons.mozilla.org/en-GB/firefox/addon/ublock-origin/)

### Chrome Extensions

- [New Tab Clock](https://chrome.google.com/webstore/detail/new-tab-clock/ljpapphpgkmigobbbakmnfoohclifanm)
- [uBlock origin](https://chrome.google.com/webstore/detail/ublock-origin/cjpalhdlnbpafiamejdnhcphjbkeiagm)
- [Ghostery - Privacy Blocker](https://chrome.google.com/webstore/detail/ghostery-%E2%80%93-privacy-ad-blo/mlomiejdfkolichcflejclcbmpeaniij)
- [The Marvellous Suspender](https://chrome.google.com/webstore/detail/the-marvellous-suspender/noogafoofpebimajpfpamcfhoaifemoa)
- [LastPass](https://chrome.google.com/webstore/detail/lastpass-free-password-ma/hdokiejnpimakedhajhdlcegeplioahd)
- [Grammarly](https://chrome.google.com/webstore/detail/grammarly-for-chrome/kbfnbcaeplbcioakkpcpgfkobkghlhen)
- [Pushbullet](https://chrome.google.com/webstore/detail/pushbullet/chlffgpmiacpedhhbkiomidkjlcfhogd)
- [Wappalyzer](https://chrome.google.com/webstore/detail/wappalyzer/gppongmhjkpfnbhagpmjfkannfbllamg)
- [Time Zone Converter - Savvy Time](https://chrome.google.com/webstore/detail/time-zone-converter-savvy/plhnjpnbkmdmooideifhkonobdkgbbof)
  <!-- - [Motion](https://chrome.google.com/webstore/detail/motion/nidganghegonkcecgjgpppihfknjobec) - Never get distracted on the internet again -->
- [Hide Likes](https://chrome.google.com/webstore/detail/hide-likes/ebamaffgiechnomghfojkmlkaipoadni/related)
- [Hide Feed](https://chrome.google.com/webstore/detail/hide-feed/nfnpeneopnjggmcfdkhpjefammeonpjk)
- [xTab](https://chrome.google.com/webstore/detail/xtab/amddgdnlkmohapieeekfknakgdnpbleb) - Limit the maximum number of tabs that can be open at the same time.
- [Reader View](https://chrome.google.com/webstore/detail/reader-view/ecabifbgmdmgdllomnfinbmaellmclnh)
- [Google Image Search](https://chrome.google.com/webstore/detail/google-image-search/dbebidibfabmempkkbhabeehoncoaphf)

#### Web development

- [webhint](https://chrome.google.com/webstore/detail/webhint/gccemnpihkbgkdmoogenkbkckppadcag)
- [Preact Developer Tools](https://chrome.google.com/webstore/detail/preact-developer-tools/ilcajpmogmhpliinlbcdebhbcanbghmd)
- [React Developer Tools](https://chrome.google.com/webstore/detail/react-developer-tools/fmkadmapgofadopljbjfkapdkoienihi)
- [OctoLinker](https://chrome.google.com/webstore/detail/octolinker/jlmafbaeoofdegohdhinkhilhclaklkp)

#### uBlock filters

[ublock-filters](./ublock-filters.txt)

### Desktop apps

<!-- - [Flow](https://apps.apple.com/ie/app/flow-focus-pomodoro-timer/id1423210932) -->
- Giphy Capture
- or kap

  ```bash
  brew install kap --cask
  ```

## Resources

- [macOS Setup Guide by Sourabh Bajaj](https://sourabhbajaj.com/mac-setup/)
