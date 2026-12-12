# damonism's dotfiles

Experimental bootstrap script (for Mac)

```
curl -fsSL https://raw.githubusercontent.com/damonism/dotfles/refs/heads/main/bootstrap.sh | bash
```

Install the dotfiles with [chezmoi](https://www.chezmoi.io/).

```
sh -c "$(curl -fsLS get.chezmoi.io/lb)" -- init --apply git@github.com:damonism/dotfles.git
~/.local/bin/chezmoi apply
```
