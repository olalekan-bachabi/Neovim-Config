# Configuration Neovim pour Epitech

Configuration en un seul fichier (`init.lua`) pour Neovim 0.12 ou plus : C, C++, Rust, assembleur, Python et Haskell, avec des aides au coding style Epitech.

## Installation

Suis l'étape 1 de ton système, puis les étapes communes.

### 1a. macOS

Installe [Homebrew](https://brew.sh), puis :

```bash
xcode-select --install   # compilateur, make, git, clangd
brew install neovim ripgrep fd lazygit bear tree-sitter-cli rustup
brew install --cask font-jetbrains-mono-nerd-font
rustup default stable
echo 'export PATH="$(brew --prefix rustup)/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc
```

Le presse-papiers fonctionne sans outil supplémentaire.

### 1b. Fedora

```bash
sudo dnf install neovim git gcc make ripgrep fd-find clang clang-tools-extra bear tree-sitter-cli wl-clipboard xclip
```

Pour `lazygit`, suis les [instructions officielles](https://github.com/jesseduffield/lazygit#installation). Installe ensuite Rust (voir plus bas).

### 1c. Ubuntu / Debian

```bash
sudo apt update
sudo apt install git curl build-essential ripgrep fd-find clangd bear wl-clipboard xclip
```

Le Neovim des dépôts est souvent trop ancien : utilise l'archive officielle (voir plus bas). Pour `lazygit`, suis les [instructions officielles](https://github.com/jesseduffield/lazygit#installation). Installe ensuite Rust.

### 1d. Arch Linux

```bash
sudo pacman -S --needed neovim git base-devel ripgrep fd clang lazygit bear tree-sitter-cli rustup wl-clipboard xclip
rustup default stable
```

### 1e. Windows

Deux chemins possibles.

**WSL (conseillé pour Epitech).** Le rendu est évalué sous Linux : avec WSL, tu compiles avec le même `gcc` et les mêmes `Makefile` que la moulinette. Dans PowerShell :

```powershell
wsl --install -d Ubuntu
```

Redémarre, ouvre Ubuntu, puis suis l'étape 1c et les étapes communes comme sur une machine Linux.

**Windows natif.** Dans PowerShell :

```powershell
winget install Neovim.Neovim
winget install Git.Git
winget install BurntSushi.ripgrep.MSVC
winget install sharkdp.fd
winget install JesseDuffield.lazygit
winget install LLVM.LLVM
winget install ezwinports.make
winget install tree-sitter.tree-sitter-cli
winget install Rustlang.Rustup
winget install DEVCOM.JetBrainsMonoNerdFont
winget install Microsoft.VisualStudio.2022.BuildTools --override "--passive --wait --add Microsoft.VisualStudio.Workload.VCTools --includeRecommended"
```

`LLVM.LLVM` apporte `clangd`. Les outils de build de Visual Studio servent à Rust (pour compiler `blink.cmp`) et à la compilation des parsers. Ferme puis rouvre PowerShell pour que le `PATH` soit à jour, et choisis la police JetBrainsMono Nerd Font dans Windows Terminal.

Le presse-papiers fonctionne sans outil supplémentaire. `bear` n'existe pas sous Windows : pour guider `clangd`, place un fichier `compile_flags.txt` à la racine du projet, avec une option par ligne (`-Iinclude`, `-Wall`, `-Wextra`).

### Compléments Linux

**Rust (Fedora, Ubuntu, Debian)**, nécessaire pour compiler `blink.cmp` :

```bash
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
source "$HOME/.cargo/env"
```

**Neovim trop ancien** (`nvim --version` inférieur à 0.12), sur une machine x86_64 :

```bash
curl -LO https://github.com/neovim/neovim/releases/latest/download/nvim-linux-x86_64.tar.gz
sudo rm -rf /opt/nvim-linux-x86_64
sudo tar -C /opt -xzf nvim-linux-x86_64.tar.gz
echo 'export PATH="/opt/nvim-linux-x86_64/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
```

Sur ARM, remplace `x86_64` par `arm64`. Avec zsh, utilise `~/.zshrc`.

**Police :** installe une [Nerd Font](https://www.nerdfonts.com) et choisis-la dans ton terminal.

**Presse-papiers :** `wl-clipboard` sert sous Wayland, `xclip` sous X11.

### 2. Serveurs LSP (tous systèmes)

`clangd` est déjà installé à l'étape 1. Ajoute ceux dont tu as besoin :

| Langage | Installation |
|---|---|
| Rust | `rustup component add rust-analyzer` |
| Assembleur | `cargo install asm-lsp` |
| Python | macOS : `brew install python-lsp-server`, Fedora : `python3-lsp-server`, Ubuntu/Debian : `python3-pylsp`, Arch : `python-lsp-server` |
| Haskell | [GHCup](https://www.haskell.org/ghcup/), puis `ghcup install hls` |

Les dossiers `~/.cargo/bin` et `~/.ghcup/bin` doivent être dans ton `PATH`.

### 3. Copier la configuration (tous systèmes)

Depuis le dossier qui contient le nouveau `init.lua` :

```bash
mkdir -p ~/.config/nvim
[ -f ~/.config/nvim/init.lua ] && cp ~/.config/nvim/init.lua ~/.config/nvim/init.lua.bak
cp init.lua ~/.config/nvim/
nvim
```

Sous Windows natif, la configuration va dans `%LOCALAPPDATA%\nvim`. Dans PowerShell :

```powershell
$nvim = "$env:LOCALAPPDATA\nvim"
New-Item -ItemType Directory -Force "$nvim\lua" | Out-Null
if (Test-Path "$nvim\init.lua") { Copy-Item "$nvim\init.lua" "$nvim\init.lua.bak" }
Copy-Item init.lua $nvim
Copy-Item lua\keywords_doc.lua "$nvim\lua"
nvim
```

Accepte l'installation des plugins au premier lancement, puis lance `:checkhealth`.

### Différences avec l'environnement Epitech

Le rendu est évalué sous Linux, avec des versions d'outils qui peuvent différer des tiennes. Sur macOS, `gcc` est en réalité Apple Clang, et un Mac Apple Silicon est en ARM, pas en x86_64. Avant de rendre, compile et teste avec l'image Docker fournie par l'école si tu en as une.

Sous Windows natif, les raccourcis `make` lancent le `make` de Windows : un `Makefile` Epitech, écrit pour `gcc` et `rm`, n'y passe généralement pas. Pour compiler et tester un projet de l'école, utilise WSL.

La configuration charge aussi un module personnel, `keywords_doc`, attendu dans `~/.config/nvim/lua/`. S'il est absent, Neovim affiche une erreur au démarrage.

Pour Rust, installe le parser avec `:TSInstall rust`.

## Plugins

| Plugin | Rôle |
|---|---|
| catppuccin | thème |
| lualine | barre d'état |
| snacks.nvim | recherche, explorateur, lazygit |
| nvim-treesitter | parsers (dépôt archivé, plus maintenu) |
| tiny-inline-diagnostic | erreurs affichées en ligne |
| nvim-lspconfig | configurations des serveurs LSP |
| nvim-autopairs | fermeture des parenthèses et guillemets |
| blink.cmp (et blink.lib) | autocomplétion |
| leap.nvim | déplacements rapides |

## Raccourcis

La touche `<leader>` est **Espace**. Sauf mention contraire, les raccourcis s'utilisent en mode normal.

### Projet Epitech

| Touches | Action |
|---|---|
| `Espace m` | `make` |
| `Espace r` | `make re` |
| `Espace c` | `make fclean` |
| `Espace t` | `make tests_run` |
| `Espace h` | insérer l'en-tête Epitech |

Les commandes `make` enregistrent d'abord tous les fichiers, puis ouvrent la liste des erreurs s'il y en a. Lance Neovim à la racine du projet. Dans la liste : `Entrée` va à l'erreur, `:cnext` et `:cprev` passent d'une erreur à l'autre, `:cclose` ferme la liste.

### Recherche et navigation

| Touches | Action |
|---|---|
| `Espace ff` | chercher un fichier |
| `Espace fg` | chercher du texte dans le projet |
| `Espace fb` | liste des buffers ouverts |
| `Espace fe` | explorateur de fichiers |
| `s` | sauter avec leap (tape ensuite les caractères visés, puis l'étiquette) |
| `S` | sauter vers une autre fenêtre |
| `Espace lg` | ouvrir lazygit |

Dans l'explorateur : `a` crée (un nom finissant par `/` crée un dossier), `d` supprime, `r` renomme, `c` copie, `m` déplace.

`s` et `S` remplacent les commandes Vim d'origine (`cl` et `cc` font la même chose).

### Code (LSP)

| Touches | Action |
|---|---|
| `gd` | aller à la définition |
| `K` | documentation |
| `grn` | renommer |
| `grr` | références |
| `gra` | actions de code |
| `Espace fs` | symboles du fichier |
| `Espace fS` | symboles du projet |
| `Espace fd` | tous les diagnostics |
| `Espace d` | détail du diagnostic sous le curseur |
| `[d` / `]d` | diagnostic précédent / suivant |
| `Espace fm` | formater |

### Autocomplétion (mode insertion)

| Touches | Action |
|---|---|
| `Tab` / `Maj Tab` | suggestion suivante / précédente |
| `Entrée` | accepter |
| `Échap` | fermer le menu |

### Copier, coller, divers

| Touches | Action |
|---|---|
| `yy` / `yw` | copier la ligne / jusqu'au mot suivant |
| `v` puis `y` | copier une sélection |
| `p` / `P` | coller après / avant |
| `Échap` | effacer le surlignage de recherche |

## Fonctions Epitech

### En-tête

Il est ajouté à l'ouverture d'un nouveau fichier `.c`, `.h`, `.cpp`, `.hpp`, `.hs` ou d'un `Makefile`. Les fichiers `.h` et `.hpp` reçoivent aussi une protection d'inclusion. La commande `:EpiHeader` (ou `Espace h`) l'insère à la main, et ne vérifie pas s'il est déjà là.

Le nom du projet est celui du dossier contenant `.git`, sinon du dossier courant. La ligne de description contient le nom du fichier : complète-la.

### Vérifications de style

- Les espaces en fin de ligne et les caractères au-delà de la colonne 80 sont surlignés (C, C++, Haskell, Makefile).
- Dans les fichiers `.c`, un avertissement signale une fonction de plus de 20 lignes.
- Il en signale aussi plus de 10 par fichier, ou plus de 5 non `static`.

Ces vérifications sont partielles. Utilise le vérificateur officiel avant de rendre et compare les limites avec le coding style de ta promo.

## Les fonctionnalités en détail

### Trouver des fichiers et du texte

`Espace ff`, `fg` et `fb` ouvrent une fenêtre de recherche : tape quelques lettres, la liste se filtre et un aperçu s'affiche.

| Touches dans la fenêtre | Action |
|---|---|
| `Ctrl j` / `Ctrl k` | descendre / monter |
| `Entrée` | ouvrir |
| `Ctrl v` / `Ctrl s` | ouvrir à côté / en dessous |
| `Échap` | quitter la saisie, puis fermer |

Exemple : `Espace fg`, puis `my_putstr`, pour voir partout où la fonction apparaît.

### Explorateur de fichiers

| Touche | Action |
|---|---|
| `l` / `h` | ouvrir / refermer un dossier |
| `a`, `d`, `r` | créer, supprimer, renommer |
| `c`, `m` | copier, déplacer |
| `y` puis `p` | copier puis coller un fichier |
| `H` | afficher les fichiers cachés |

Créer `src/parser.c` avec `a` crée aussi le dossier. Un fichier créé ainsi existe déjà sur le disque, donc l'en-tête n'est pas ajouté : ouvre-le puis fais `Espace h`. Avec `:e src/parser.c`, l'en-tête est ajouté automatiquement (le dossier doit exister pour enregistrer).

### Buffers et fenêtres

Un buffer est un fichier ouvert. `:bn` et `:bp` passent au suivant ou au précédent, `:bd` le ferme. `:vsplit` et `:split` coupent l'écran, `Ctrl w` puis `h`, `j`, `k` ou `l` change de fenêtre.

### Leap

Tape `s`, puis les deux premiers caractères de l'endroit visé. S'il y a plusieurs résultats, tape l'étiquette affichée. Cela marche aussi avec un opérateur : `d`, `s`, puis la cible supprime jusqu'à elle.

### Autocomplétion

Les suggestions viennent du LSP, des chemins de fichiers, des snippets et des mots des buffers. En plus des raccourcis ci-dessus, `Ctrl Espace` ouvre le menu et `Ctrl e` le ferme. Accepter une fonction peut ajouter ses parenthèses, et `nvim-autopairs` ferme automatiquement `()`, `[]`, `{}` et les guillemets.

### Comprendre et modifier le code

- `K` affiche la signature et la documentation, et `Ctrl s` (en insertion) rappelle les paramètres.
- `gri` mène à l'implémentation, `grt` au type, `gO` liste les symboles.
- `grn` renomme un symbole dans le projet : enregistre ensuite avec `:wa`.
- `gra` propose les corrections disponibles sur la ligne.
- `gcc` commente une ligne, `gc` commente une sélection.

`clangd` indexe le projet en arrière-plan et ajoute les avertissements de `clang-tidy`. Il n'insère pas d'`#include` à ta place.

### Compiler et corriger

1. `Espace r` recompile tout.
2. En cas d'erreur, la liste s'ouvre : `Entrée` mène à la ligne.
3. Corrige, puis passe à la suivante avec `:cnext`.
4. `Espace t` lance les tests, si ton Makefile a une règle `tests_run`.

### Git avec lazygit

`Espace lg` l'ouvre. Dans lazygit : `Espace` ajoute ou retire un fichier du commit, `c` valide, `p` récupère (pull), `P` envoie (push), `?` affiche l'aide et `q` quitte.

### Affichage

Les erreurs apparaissent au bout de la ligne concernée, avec un point dans la marge. La barre du bas indique le mode, la branche git, le fichier et la position du curseur.

## Réglages principaux

Indentation de 4 espaces (les Makefiles gardent des tabulations), tabulations affichées sur 8 colonnes, numéros de ligne, historique d'annulation conservé, recherche sensible à la casse seulement si tu tapes une majuscule.

## Dépannage

- **`clangd` ne trouve pas un include :** lance `bear -- make re` à la racine, puis redémarre Neovim.
- **Un LSP ne démarre pas :** `:checkhealth vim.lsp`.
- **Mettre à jour les plugins :** `:lua vim.pack.update()`, puis `:write` pour confirmer.
- **Formatage C :** sans `.clang-format` adapté, `Espace fm` applique un style non conforme à Epitech.
