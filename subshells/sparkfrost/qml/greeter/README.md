# SparkFrost at sign-in

The screen that asks for your password when the computer starts is not the lock
screen: it is SDDM's, and has a design of its own. This gives it the lock
screen's picture, with the desktop to start, restart and shut down under it.

Nothing here runs by itself. With SparkFrost on, in a terminal:

```sh
git clone https://github.com/BRSDaniel2/ryoku-subshell-sparkfrost
cd ryoku-subshell-sparkfrost
qs -c shell ipc call sparkfrost look | python3 qml/greeter/pack.py --look -
pkexec "$(command -v ryoku-hub)" lock apply-greeter sparkfrost/ryoku true
```

The third line writes both editions to `~/.local/share/qylock/themes/sparkfrost`,
in your colours and language, with the name and picture of your profile. Anyone
at the computer sees these two before signing in; without `--look -` they are
left out. The last line is Ryoku's own command and asks for your password.
Write `sparkfrost/frost` for the ice, and `false` for a 12-hour clock.

After a change of colours, run the last two lines again. To go back, put the
name of another design there, such as `clockwork/orbital`.

Should the picture ever fail to load, a plain field for the password is left.
