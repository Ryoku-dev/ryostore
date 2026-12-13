var entries = [
  {
    "page": "learn",
    "id": "ryoku",
    "title": "What is Ryoku?",
    "body": "Ryoku is the desktop experience: its interfaces, services and applications work with your Linux distribution and window manager. Glasspane is an optional subshell for familiar navigation. It does not replace either of them.",
    "command": "Linux distribution → Window manager → Ryoku → Glasspane"
  },
  {
    "page": "learn",
    "id": "tiling",
    "title": "Understanding tiling",
    "body": "A tiling window manager arranges windows automatically. Opening a second app may resize the first or add a column. This is normal. Floating mode permits free placement where supported. Fullscreen uses the whole display."
  },
  {
    "page": "learn",
    "id": "workspaces",
    "title": "Workspaces and window focus",
    "body": "Workspaces are groups of windows. Use the desktop counter or Task View to switch. Click a running app to focus it. A workspace may be empty; its windows remain open when you switch away."
  },
  {
    "page": "learn",
    "id": "first",
    "title": "Your first few minutes",
    "body": "Open Start, choose an app, then open another. Switch between them using the taskbar. Open the keyboard guide to find your terminal, close-window, move-window, workspace and floating-mode shortcuts. Try these on a disposable window first."
  },
  {
    "page": "learn",
    "id": "keys",
    "title": "Keyboard shortcuts",
    "body": "Super usually means the Windows-logo key on a PC keyboard. The keyboard button shows your actual configured bindings, including limitations. Find a shortcut by its action, not by memorising every chord."
  },
  {
    "page": "terminal",
    "id": "paths",
    "title": "Paths and folders",
    "body": "An absolute path starts at /. A relative path starts in your current folder. ~ means your home directory. A leading dot hides a file in ordinary listings. Linux names are case-sensitive. Tab completes names and Up recalls command history."
  },
  {
    "page": "terminal",
    "id": "practice",
    "title": "Practise safely",
    "body": "Use a folder containing disposable files, not your system configuration. Examples involving notes.txt assume you already have a practice file by that name. Commands here are copied only, never executed."
  },
  {
    "page": "terminal",
    "id": "pwd",
    "title": "pwd",
    "body": "Print the current working directory.",
    "command": "pwd"
  },
  {
    "page": "terminal",
    "id": "ls",
    "title": "ls",
    "body": "List files. -l shows details, -a includes hidden files, and -h makes sizes readable.",
    "command": "ls -lah"
  },
  {
    "page": "terminal",
    "id": "cd",
    "title": "cd",
    "body": "Change your current directory. This example assumes Downloads exists. Use cd .. to go up one level.",
    "command": "cd ~/Downloads"
  },
  {
    "page": "terminal",
    "id": "mkdir",
    "title": "mkdir",
    "body": "Create a new folder in the current directory.",
    "command": "mkdir practice"
  },
  {
    "page": "terminal",
    "id": "cp",
    "title": "cp",
    "body": "Copy a practice file. -i asks before overwriting an existing destination.",
    "command": "cp -i notes.txt notes-copy.txt"
  },
  {
    "page": "terminal",
    "id": "mv",
    "title": "mv",
    "body": "Rename or move a practice file. -i asks before overwriting.",
    "command": "mv -i notes.txt journal.txt"
  },
  {
    "page": "terminal",
    "id": "rm",
    "title": "rm",
    "body": "Remove a practice file. Terminal deletion usually bypasses the trash. -i asks first. Read the path before confirming.",
    "command": "rm -i notes-copy.txt"
  },
  {
    "page": "terminal",
    "id": "grep",
    "title": "grep",
    "body": "Find lines containing text in a file. -n displays their line numbers.",
    "command": "grep -n \"hello\" notes.txt"
  },
  {
    "page": "terminal",
    "id": "find",
    "title": "find",
    "body": "Search a directory tree for filenames. Quote the wildcard so find, not the shell, expands it.",
    "command": "find ~/Documents -name \"*.txt\""
  },
  {
    "page": "terminal",
    "id": "sudo",
    "title": "sudo",
    "body": "Run authorised administrative operations. This example validates or refreshes your authorisation without running an administrative payload. Never paste unknown sudo commands.",
    "command": "sudo -v"
  },
  {
    "page": "terminal",
    "id": "man",
    "title": "man",
    "body": "Open a command's manual if installed. Press q to leave.",
    "command": "man ls"
  },
  {
    "page": "terminal",
    "id": "clear",
    "title": "clear",
    "body": "Clear the visible terminal display, not your files.",
    "command": "clear"
  },
  {
    "page": "terminal",
    "id": "exit",
    "title": "exit",
    "body": "Leave the current shell. This can close the terminal window if it is the only shell.",
    "command": "exit"
  },
  {
    "page": "packages",
    "id": "choose",
    "title": "Choosing an installation method",
    "body": "Use your distribution's supported package manager for system software. Flatpak is useful for desktop apps if configured. RyoStore supplies Ryoku add-ons rather than general operating-system packages."
  },
  {
    "page": "packages",
    "id": "arch",
    "title": "Arch Linux: Pacman",
    "body": "Pacman installs official repository packages. Search without changing the system. Arch does not support partial upgrades. Perform a complete upgrade before installing software, and read Arch news before major updates.",
    "command": "pacman -Ss firefox",
    "ecosystem": "arch"
  },
  {
    "page": "packages",
    "id": "arch-upgrade",
    "title": "Arch: full upgrades",
    "body": "Updates the package database and upgrades installed packages together. This changes your system and requires administrative permission. Read the transaction before accepting.",
    "command": "sudo pacman -Syu",
    "ecosystem": "arch"
  },
  {
    "page": "packages",
    "id": "arch-install",
    "title": "Arch: install an app",
    "body": "On a fully updated Arch system, install Firefox from the repositories. Review the transaction first.",
    "command": "sudo pacman -S firefox",
    "ecosystem": "arch"
  },
  {
    "page": "packages",
    "id": "arch-remove",
    "title": "Arch: remove an app",
    "body": "Removes Firefox from the system. Review the transaction first.",
    "command": "sudo pacman -R firefox",
    "ecosystem": "arch"
  },
  {
    "page": "packages",
    "id": "aur",
    "title": "Arch: the AUR",
    "body": "The AUR contains community-maintained build recipes, not official binary packages. Yay and Paru are optional helpers. Review PKGBUILDs and sources before building anything.",
    "ecosystem": "arch"
  },
  {
    "page": "packages",
    "id": "nixos",
    "title": "NixOS: declarative packages",
    "body": "System software is normally declared in configuration using environment.systemPackages. nixos-rebuild applies your configuration and creates a system generation. Flakes can pin inputs. Your configuration path and host name depend on your installation.",
    "ecosystem": "nixos"
  },
  {
    "page": "packages",
    "id": "nix-shell",
    "title": "NixOS: temporary software",
    "body": "If flakes and nix-command are enabled, this opens a temporary shell with hello available. Exit to return to your normal environment. It does not add a system package.",
    "command": "nix shell nixpkgs#hello",
    "ecosystem": "nixos"
  },
  {
    "page": "packages",
    "id": "nix-profile",
    "title": "NixOS: profiles and generations",
    "body": "User profiles persist packages independently of the system configuration. Prefer declaring long-term system packages in your existing configuration. A previous system generation can help recover a broken configuration, but does not restore personal files.",
    "ecosystem": "nixos"
  },
  {
    "page": "packages",
    "id": "flatpak",
    "title": "Flatpak: sandboxed desktop apps",
    "body": "Flatpak uses application runtimes and sandbox permissions. It must be installed and the Flathub remote configured before installing from Flathub. Review app permissions. Search does not install anything.",
    "command": "flatpak search firefox",
    "ecosystem": "flatpak"
  },
  {
    "page": "packages",
    "id": "flatpak-install",
    "title": "Flatpak: install",
    "body": "Install Firefox from the configured Flathub remote. Review the requested permissions and download.",
    "command": "flatpak install flathub org.mozilla.firefox",
    "ecosystem": "flatpak"
  },
  {
    "page": "packages",
    "id": "flatpak-list",
    "title": "Flatpak: list apps",
    "body": "Show the installed Flatpak applications and runtimes.",
    "command": "flatpak list",
    "ecosystem": "flatpak"
  },
  {
    "page": "packages",
    "id": "flatpak-update",
    "title": "Flatpak: update",
    "body": "Update installed Flatpak apps and runtimes. This changes installed software.",
    "command": "flatpak update",
    "ecosystem": "flatpak"
  },
  {
    "page": "packages",
    "id": "flatpak-remove",
    "title": "Flatpak: uninstall",
    "body": "Remove the Firefox Flatpak. This does not request deletion of its application data.",
    "command": "flatpak uninstall org.mozilla.firefox",
    "ecosystem": "flatpak"
  },
  {
    "page": "faq",
    "id": "resize",
    "title": "Why do windows automatically resize?",
    "body": "Your window manager is tiling them. It arranges the available space as windows open and close."
  },
  {
    "page": "faq",
    "id": "drag",
    "title": "Why can't I drag windows like Windows?",
    "body": "Tiled windows follow the compositor layout. Find the Float or tile action in your actual shortcut guide if supported."
  },
  {
    "page": "faq",
    "id": "desktop",
    "title": "What are workspaces?",
    "body": "Separate groups of open windows. They help organise tasks without closing applications."
  },
  {
    "page": "faq",
    "id": "whykeys",
    "title": "Why learn keyboard shortcuts?",
    "body": "They make focusing, moving and arranging windows quicker. Mouse navigation remains available in Glasspane."
  },
  {
    "page": "faq",
    "id": "layers",
    "title": "What is the difference between Ryoku and Glasspane?",
    "body": "Ryoku supplies desktop interfaces and services. Glasspane is one optional interface built on those services."
  },
  {
    "page": "faq",
    "id": "windows",
    "title": "Is Glasspane Windows?",
    "body": "No. It runs on Linux and uses your existing tiling window manager and Linux applications."
  },
  {
    "page": "faq",
    "id": "install",
    "title": "How do I install applications?",
    "body": "Open Installing applications in Settings. Use the package manager appropriate to your distribution or a configured Flatpak remote."
  },
  {
    "page": "faq",
    "id": "icons",
    "title": "Why do application icons look different?",
    "body": "Linux applications supply their own artwork and icon themes. Missing artwork uses a neutral fallback."
  },
  {
    "page": "faq",
    "id": "mouse",
    "title": "Can I use apps without a terminal?",
    "body": "Yes. Start and Search launch graphical apps. Some administrative or troubleshooting tasks still use terminal commands."
  },
  {
    "page": "faq",
    "id": "admin",
    "title": "What does sudo do?",
    "body": "It runs an authorised command with another user's privileges, normally root. Understand the command before approving it."
  },
  {
    "page": "faq",
    "id": "floating",
    "title": "Why are some windows floating?",
    "body": "Dialogs and application-specific window rules can use floating placement. Your compositor decides how to handle them."
  },
  {
    "page": "faq",
    "id": "switch",
    "title": "What happens if I change subshells?",
    "body": "Your installed apps and operating system remain. The selected Ryoku interface changes. Other optional designs may be selected separately."
  },
  {
    "page": "faq",
    "id": "recover",
    "title": "What if the desktop stops responding?",
    "body": "Try your configured terminal shortcut. If the terminal works, ryoku-shell reload requests a shell reload. Save work before changing the desktop. If the compositor itself is unresponsive, use your distribution's recovery documentation."
  },
  {
    "page": "recovery",
    "id": "diagnostics",
    "title": "Check the shell",
    "body": "Read recent shell logs in a terminal. Logs can contain private information; review before sharing.",
    "command": "qs log -c shell -t 80"
  },
  {
    "page": "recovery",
    "id": "reload",
    "title": "Reload Ryoku",
    "body": "Reloading the shell may briefly remove desktop controls. It does not reset your settings. Use the recovery button only after saving work.",
    "command": "ryoku-shell reload"
  },
  {
    "page": "recovery",
    "id": "change",
    "title": "Switch subshells",
    "body": "Open Ryoku Settings, find the subshell selection and choose another installed bar. Glasspane does not modify the compositor configuration."
  },
  {
    "page": "packages",
    "ecosystem": "fedora",
    "id": "fedora",
    "title": "Fedora: DNF",
    "body": "On conventional Fedora installations, DNF manages RPM packages. Fedora Atomic editions such as Silverblue and Kinoite use a different system update model. Do not use these DNF commands to manage the immutable host."
  },
  {
    "page": "packages",
    "ecosystem": "fedora",
    "id": "fedora-search",
    "title": "Search the repositories",
    "body": "Find available packages without installing them.",
    "command": "dnf search firefox"
  },
  {
    "page": "packages",
    "ecosystem": "fedora",
    "id": "fedora-install",
    "title": "Install Firefox",
    "body": "Install from configured repositories. Review the transaction before confirming.",
    "command": "sudo dnf install firefox"
  },
  {
    "page": "packages",
    "ecosystem": "fedora",
    "id": "fedora-upgrade",
    "title": "Update installed packages",
    "body": "Upgrade the installed packages together. Save your work first.",
    "command": "sudo dnf upgrade"
  },
  {
    "page": "packages",
    "ecosystem": "fedora",
    "id": "fedora-remove",
    "title": "Remove Firefox",
    "body": "Remove the package and review any dependencies proposed for removal.",
    "command": "sudo dnf remove firefox"
  },
  {
    "page": "packages",
    "ecosystem": "void",
    "id": "void",
    "title": "Void Linux: XBPS",
    "body": "Void's native package manager is XBPS. Keep the rolling-release system updated, and use its official repositories first."
  },
  {
    "page": "packages",
    "ecosystem": "void",
    "id": "void-search",
    "title": "Search the repositories",
    "body": "Search available repository packages. -R searches remote repositories rather than only installed packages.",
    "command": "xbps-query -Rs firefox"
  },
  {
    "page": "packages",
    "ecosystem": "void",
    "id": "void-install",
    "title": "Install Firefox",
    "body": "Install from configured repositories. Review the transaction first.",
    "command": "sudo xbps-install firefox"
  },
  {
    "page": "packages",
    "ecosystem": "void",
    "id": "void-upgrade",
    "title": "Update installed packages",
    "body": "Synchronise repositories and upgrade installed software. If XBPS updates itself, repeat the command to finish remaining updates.",
    "command": "sudo xbps-install -Su"
  },
  {
    "page": "packages",
    "ecosystem": "void",
    "id": "void-remove",
    "title": "Remove Firefox",
    "body": "Remove the installed Firefox package. Read the proposed transaction before accepting.",
    "command": "sudo xbps-remove firefox"
  }
]

function search(query, page, distro) {
    const terms=String(query || "").toLowerCase().trim().split(/\s+/).filter(Boolean)
    const result=entries.filter(e=>(!page || e.page===page) && terms.every(t=>(e.title+" "+e.body+" "+(e.command || "")+" "+(e.ecosystem || "")).toLowerCase().includes(t)))
    if(page==="packages" && distro) return result.map((entry,index)=>({entry,index})).sort((a,b)=>Number(b.entry.ecosystem===distro)-Number(a.entry.ecosystem===distro) || a.index-b.index).map(row=>row.entry)
    return result
}
function distroId(text) {
    const match=String(text || "").match(/^ID=["']?([a-z0-9_-]+)/mi)
    return match ? match[1].toLowerCase() : ""
}
function defaultEcosystem(distro) {
    return ["nixos","arch","fedora","void"].includes(distro) ? distro : "flatpak"
}
function packageTopics(ecosystem) {
    return entries.filter(e=>e.page==="packages" && e.ecosystem===ecosystem)
}
if(typeof module !== "undefined") module.exports={entries,search,distroId,defaultEcosystem,packageTopics}
