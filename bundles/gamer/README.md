# Gamer

Steam ready to play, plus the tools and launchers you pick. [item.toml](item.toml) lists the choices.

mise does the work. `mise.toml` is always read. Each choice is one `mise.<choice>.toml`, and mise reads
only the ones named in `MISE_ENV`. The last name is the computer's package manager, which is how Steam
comes from pacman on Arch and from Flathub on Fedora and Void.

To see what a set of choices would do, without changing anything:

```sh
cd bundles/gamer
mise trust
MISE_ENV=steam,proton-ge,gamemode,pacman mise bootstrap --dry-run
```

Drop `--dry-run` to do it. `mise run undo` takes Proton GE out again. Steam, your games and every
package stay, because other things may need them.

Steam itself, Proton GE and the launchers are downloaded from their own makers. Nothing of theirs is
kept in this folder.
