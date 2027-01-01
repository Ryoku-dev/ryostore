# SparkFrost link

A small browser extension for the music player of SparkFrost. It is optional:
the player works without it.

## What it does

- Gives the player a *next* and a *previous* on YouTube, Shorts and other music
  pages, with the browser out of sight too.
- Tells the player the address of the page and of its cover, so the picture is
  sharp. A browser on its own hands over one of about 150 pixels.

## Your data

**It collects nothing and sends nothing to anyone.** There is no server of ours,
no account, no statistics, no advertising. We have no use for your data and no
way to see it.

- It asks for **no permissions**: not your history, not your cookies, not your
  passwords, not your tabs.
- It works only on the pages listed in `manifest.json`, and reads there only what
  the page already tells the browser about the song: title, artist, cover.
- What it adds goes through the media controls of your own desktop (MPRIS) to
  the player on your screen. Programs on your computer can see those, as they
  can without it.
- It keeps nothing, and makes no connection of its own. The player then loads
  the cover from the site it belongs to, as the page did.

All of it is one file you can read, [`page.js`](page.js). The browser warns
about extensions put in by hand because nobody has checked them for you, so
look for yourself.

## Putting it in

SparkFrost Settings → On screen → Player → Link with the browser. The browser and
the folder open by themselves; you turn on *Developer mode* and drag the folder
onto the page. No program may do those two for you, and that is a good thing.

To take it out, remove it on `chrome://extensions` and delete the folder
`SparkFrost-browser` in your home.
