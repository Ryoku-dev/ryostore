# Put your work in the Store

You made a widget, a bar or a whole desktop for Ryoku and want other people to have it. Good. This page is all you need to read.

## The short version

```sh
ryostore new widget rain-clock        # makes ./ryoku-widget-rain-clock, already working
ryostore test ryoku-widget-rain-clock # checks it and puts it on your machine
# use it, change it, test again, take your pictures
ryostore test ryoku-widget-rain-clock --done
ryostore submit ryoku-widget-rain-clock
```

`ryostore` is already on every Ryoku. `submit` opens the pull request for you, filled in. It uses GitHub's `gh`, which Ryoku also has, and signs you in if you aren't.

Only want to share how your desktop looks? That is a rice, and it is [one button](#send-a-rice).

## The rules

1. **One addition, one repo.** Everything it needs sits in that one repo, at the top level. The Store keeps a reviewed copy.
2. **Name the repo for what it is:**

   | Repo | For |
   |---|---|
   | `ryoku-subshell-<name>` | a whole desktop |
   | `ryoku-widget-<name>` | desktop widgets and nothing else |
   | `ryoku-other-<name>` | anything else, such as a bar, dock, launcher or lock screen |

   The pull request is titled the same way: `[ryoku-widget] Rain Clock 1.0.0`. If it is an *other*, the first sentence of the description says what it is.
3. **At least five preview pictures.** Real, sharp, all different, 1280×720 or larger. Show it in use, not only the wallpaper.
4. **Say what it touches.** Keybinds, network, browser, cache, people's files: one plain sentence for each under `[access]` in `item.toml`. The Store shows it before people install. Nothing hidden.
5. **Use it on your own machine first.** Not in your head, not in a screenshot. `ryostore submit` refuses work that hasn't been through `ryostore test`.
6. **Keep the README short.** What it does, how you use it day to day, why someone should install it. Under 250 words, plus credits.
7. **Fit in with Ryoku.** Follow the four styles and the light and dark colours people picked. See [How it should look](#how-it-should-look).
8. **You maintain it.** When a new Ryoku comes out, test your work on it and send the update. It is yours, not ours.

Also: credit the people whose work you used and keep their licence. Nothing 18+. Nothing that changes someone's settings without them turning it on first.

## An original belongs to its maker

An original subshell belongs to the person who made it. If it is yours, do whatever you want with it, inside Ryoku and outside. The same goes for a widget, a bar or anything else you made for Ryoku. Parts you took from other people stay theirs.

Do not take somebody's original and publish it as your own shell or dotfiles. The Store refuses such copies and takes them out. Building on one is welcome when you:

- say so at the top of your README, with the name and a link: `Based on <subshell> by <maker>, made for Ryoku (<link>)`
- say what you changed
- keep its licence, and its `NOTICE` if it has one

A port that names its original is fine. So are a similar look, a shared idea and starting from our template.

Is there a copy of your work in the Store? [Open an issue](https://github.com/Ryoku-dev/ryostore/issues/new) with a link to your original, a link to the copy, what is the same, and whether you want credit or want it gone. A maintainer looks at both and asks the other person first. A copy without credit comes out of the Store, and can come back once the credit is there.

This rule covers what is in the Store. Outside it, your licence decides. `ryostore new` gives you the GPL and a `NOTICE` that asks for this credit in your name. Both are your choice: with another licence, delete the `NOTICE`. For a port, delete it too and keep the original's. MIT lets others copy your work with little more than your copyright line, so the GPL with the `NOTICE` protects you better.

## Used AI?

That's fine. The result has to be good, and nobody should be able to tell. Generated work is usually easy to spot: uneven spacing, icons from three different sets, buttons that do nothing, text that sounds like an advert, features nobody asked for. Finish it by hand. Go over the small things until it looks like someone cared, because reviewers will.

## Step by step

### 1. Start

```sh
ryostore new subshell <name>
ryostore new widget <name>
ryostore new bar <name>        # also: dock, launcher
```

You get a folder that already runs:

| File | What you do with it |
|---|---|
| `item.toml` | name, version, description, what it touches |
| `qml/` | your work |
| `README.md` | fill in the three headings |
| `preview.webp`, `screenshots/` | your pictures, listed in `item.toml` |
| `LICENSE` | yours to choose; GPL-3.0 to begin with |
| `NOTICE` | asks people who build on your work to credit you; [goes with the GPL](#an-original-belongs-to-its-maker) |

Write the description for someone who has never heard of it: what it is, then what it does. 80 to 600 characters.

Making something else? Start from the closest one. [docs/items.md](docs/items.md) lists every part Ryoku can load.

### 2. Try it

```sh
ryostore test <folder>
```

It checks the files, installs your work on this machine and opens the place where people will pick it: subshells in Ryoku Settings, widgets in the widget list. Run it again after every change.

It also lists what is left before you can submit. `--check` only checks. `--remove` takes it off again.

It runs on any distribution with `python3`, `git` and ImageMagick; some items' own tests also use `node` and `jq`. QML is parsed when Qt 6's `qmlcachegen` is found. On NixOS point `RYOSTORE_QMLCACHEGEN` at it (it is in the `qtdeclarative` package's `libexec`).

### 3. Live with it

Use it for a while. Try light and dark, all four styles, a second screen if you have one, and turn it on and off a few times. Then:

```sh
ryostore test <folder> --done
```

This looks for errors your work left in the shell's log, takes it off your machine and checks that nothing keeps running.

### 4. Send it

Push your repo, then:

```sh
ryostore submit <folder>
```

It goes to the `unstable-dev` branch. For an update, raise `version` and do the same again.

## After you submit

- **Follow the rules or it closes.** A pull request with a wrong title, no repo, too few pictures, or an unfinished form closes by itself within minutes and says what to fix. Fix it, then submit again or press Reopen. Not ready yet? Open it as a draft.
- **Watch the checks.** They run by themselves and say what is wrong. Fixing them is your job.
- **You never measure.** `measurement pending` in a check is the Store's job, not a failure. The Store measures every version in its own lab, so leave `measurements/` out of your pull request.
- **If a check fails later you have one week.** After that the pull request closes. You can always send it again.
- **Reviews can take long.** People do them in their free time. Asking once is fine.

## Who gets it, and when

Accepted work goes to people on Ryoku's unstable channel first, so it is used on real machines before everyone has it. If it holds up, a maintainer promotes that version to stable on its own; your next update starts on unstable again. To try what others sent in, switch your own machine: `ryoku track unstable`.

## After it is in

A new Ryoku version can break your work. Test it, change `ryoku` in `item.toml` to the new version, and submit the update.

Later we plan to count installs. Work that hardly anyone installs for a long time will be archived until its author updates or improves it.

## Send a rice

A rice is your whole look: wallpaper, colours, bar, widgets, window style. No repo needed.

1. Open Ryogami, the wallpaper picker, go to **Rices** and save your desktop, or open a rice you already have and apply it.
2. Press **Submit to the Store**. Ryoku goes to an empty workspace and takes the first picture for you.
3. Add one to three pictures of your own, with windows open. Say what it looks like and who made the wallpaper.
4. GitHub opens with the form filled in. Read it and press **Create pull request**.

From a terminal it is `ryostore submit <name of the rice>`.

Ryoku leaves out what isn't the look: your keys, window rules, startup programs, location, accounts, folders, and a fastfetch that runs commands. The Store checks the same list again. The whole rice stays under 30 MB, so a long live wallpaper may have to be shorter. Only send wallpapers you may share.

Changed it? Apply it, submit it again, and the same pull request updates. Once it is in, that opens a new one.

## How it should look

People choose one of four styles in Ryoku, light or dark, and Ryoku's colours or their wallpaper's. Your work follows all of it, live. Use Ryoku's own parts and it happens by itself. Write a colour or a corner by hand and it breaks.

- [Styles and colours](https://github.com/Ryoku-dev/ryoku/blob/main/docs/lithic/styles.md): the rule, and how to meet it. Read this one.
- [Lithic](https://github.com/Ryoku-dev/ryoku/blob/main/docs/lithic/README.md): cut corners, engraved lines. Ryoku's own.
- [Material](https://github.com/Ryoku-dev/ryoku/blob/main/docs/material/README.md): round, springy, colour instead of lines.
- [Adwaita](https://github.com/Ryoku-dev/ryoku/blob/main/docs/adwaita/README.md): calm, grey, GNOME.
- [Fluent](https://github.com/Ryoku-dev/ryoku/blob/main/docs/fluent/README.md): small corners, thin outlines, Windows 11.

A subshell may also have a look of its own, which people can choose instead. It still keeps their colours.

## More, when you need it

- [Building a subshell](docs/modular-subshells.md), [porting an existing one](docs/porting.md)
- [What Ryoku gives your code](docs/shells.md), [every field in item.toml](docs/items.md)
- [Taking good pictures](docs/showcases.md)
- [How reviews work](docs/submissions.md)
- [Running a store of your own](docs/host-a-store.md)
