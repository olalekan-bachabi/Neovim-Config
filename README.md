# Configuration Neovim pour Epitech

Configuration en un seul fichier (`init.lua`) pour Neovim 0.12 ou plus : C, C++, Rust, assembleur, Python et Haskell, avec des aides au coding style Epitech.

## Installation

Prérequis :

| Outil | Utilité |
|---|---|
| `nvim` 0.12+, `git` | éditeur et installation des plugins |
| `ripgrep`, `fd` | recherche de texte et de fichiers |
| `clangd` (`clang-tools-extra` sur Fedora) | LSP C/C++ |
| `rust-analyzer`, `asm-lsp`, `pylsp`, `haskell-language-server` | LSP, selon tes langages |
| `lazygit` | interface git |
| `bear` | génère `compile_commands.json` pour `clangd` |
| `tree-sitter` (CLI), compilateur C | installation de parsers |
| `wl-clipboard` ou `xclip` | presse-papiers système |
| une Nerd Font | icônes |

```bash
cp ~/.config/nvim/init.lua ~/.config/nvim/init.lua.bak  # si un fichier existe
mkdir -p ~/.config/nvim
cp init.lua ~/.config/nvim/
nvim
```

Accepte l'installation des plugins au premier lancement, puis lance `:checkhealth`.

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

Il est ajouté à la création d'un fichier `.c`, `.h`, `.cpp`, `.hpp`, `.hs` ou d'un `Makefile`. Les fichiers `.h` et `.hpp` reçoivent aussi une protection d'inclusion. La commande `:EpiHeader` (ou `Espace h`) l'insère à la main, et ne vérifie pas s'il est déjà là.

Le nom du projet est celui du dossier contenant `.git`, sinon du dossier courant. La ligne de description contient le nom du fichier : complète-la.

### Vérifications de style

- Les espaces en fin de ligne et les caractères au-delà de la colonne 80 sont surlignés (C, C++, Haskell, Makefile).
- Dans les fichiers `.c`, un avertissement signale une fonction de plus de 20 lignes.
- Il en signale aussi plus de 10 par fichier, ou plus de 5 non `static`.

Ces vérifications sont partielles. Utilise le vérificateur officiel avant de rendre et compare les limites avec le coding style de ta promo.

## Réglages principaux

Indentation de 4 espaces (les Makefiles gardent des tabulations), tabulations affichées sur 8 colonnes, numéros de ligne, historique d'annulation conservé, recherche sensible à la casse seulement si tu tapes une majuscule.

## Dépannage

- **`clangd` ne trouve pas un include :** lance `bear -- make re` à la racine, puis redémarre Neovim.
- **Un LSP ne démarre pas :** `:checkhealth vim.lsp`.
- **Mettre à jour les plugins :** `:lua vim.pack.update()`, puis `:write` pour confirmer.
- **Formatage C :** sans `.clang-format` adapté, `Espace fm` applique un style non conforme à Epitech.
