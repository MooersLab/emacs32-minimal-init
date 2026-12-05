![Version](https://img.shields.io/static/v1?label=e32m-init&message=0.1.1&color=brightgreen)
![License: gpl-3.0](https://img.shields.io/badge/License-GPL%20v3-blue.svg)



# Initialization file for Emacs 32 configured for writing research papers

I share my initialization file from time to time.
It has been several years since I posted the latest version.
My use of Emacs has changed a lot.

I deploy James Cherti's [minimal-emacs](https://github.com/jamescherti/minimal-emacs.d).
This deployment includes my customizations and package configurations.
I no longer use Org for my init file.

I am using this on a 2024 MacBook Pro with an M4 chip and Emacs 32.

# Installing Emacs 32

I installed Emacs as follows with Homebrew:

```bash
brew tap d12frosted/emacs-plus
brew install emacs-plus@32
```

# Installing this configuration

The configuration expects to live in `~/minimal-emacs.d` because `pre-early-init.el` sets that path.
Edit the path in `pre-early-init.el` if you prefer another folder.

```bash
git clone https://github.com/MooersLab/emacs32-minimal-init.git ~/minimal-emacs.d
```

Then start Emacs with the `e32m` alias described below.
The first start takes several minutes because straight.el clones and builds about 270 packages.
Later starts are much faster.

Git must be installed beforehand.
Several packages also call external programs, such as aspell, fswatch, and ltex-ls-plus.
These programs can be installed with Homebrew or MacPorts.
A package whose program is missing reports this in the `*Messages*` or `*Warnings*` buffer.

# Files

| File                           | Source               | Purpose                                                                    |
|--------------------------------|----------------------|----------------------------------------------------------------------------|
| `early-init.el`                | minimal-emacs.d      | Startup settings from the upstream project. Left unchanged.                |
| `init.el`                      | minimal-emacs.d      | Main settings from the upstream project. Left unchanged.                   |
| `pre-early-init.el`            | this repository      | Sets the configuration folder and moves generated files into `var/`.       |
| `post-early-init.el`           | this repository      | Sets the priority of the package archives.                                 |
| `pre-init.el`                  | this repository      | Bootstraps straight.el and silences two harmless warnings.                 |
| `post-init.el`                 | this repository      | My customizations and package configurations.                              |
| `private-post-init.el.example` | this repository      | Template for your own private settings. See the next section.              |

The upstream project loads the four `pre-` and `post-` files at fixed points during startup.
This layout lets me update `early-init.el` and `init.el` from upstream without touching my own settings.

# Keeping personal settings in a private file

Some settings only make sense on one computer.
Examples are packages that I am still developing and load from a local folder, paths to my own notes and data, and my e-mail address.
These settings do not belong in a shared file.
A reader would have to find them and comment them out before Emacs would start.

I keep such settings in a second file, `private-post-init.el`, that is not in this repository.
`post-init.el` loads this file when it is present and skips it when it is absent.
The loader sits after the message `Start loading user-made packages.` in `post-init.el`.

- When the file is absent, Emacs prints `No private-post-init.el found. Skipping private configuration.` and continues.
- When the file is present, Emacs prints `Loaded private-post-init.el.` after loading it.
- When the file contains an error, Emacs shows a warning and continues with the rest of `post-init.el`.

As a result, this configuration starts without any private file, and you do not need to comment out any of my lines.

## Using the example file

To add your own private settings, copy the example and edit the copy.

```bash
cp ~/minimal-emacs.d/private-post-init.el.example ~/minimal-emacs.d/private-post-init.el
```

Every form in the example is commented out, so the copy does nothing until you edit it.
The file has two sections.

| Section | When it runs                                                        | Use it for                                                                 |
|---------|---------------------------------------------------------------------|----------------------------------------------------------------------------|
| EARLY   | At the point where `post-init.el` loads the file.                   | Local packages and settings that do not depend on other packages.          |
| LATE    | From `after-init-hook`, after all of `post-init.el` has loaded.     | Code that needs packages configured later, such as transient or hydra.     |

Place a setting for a package that `post-init.el` configures inside `with-eval-after-load`.
The example shows this for ebib.

## Keeping the private file private

Do not add `private-post-init.el` to a public repository.
If you track your copy of this configuration with Git, add the file name to `.gitignore`.
I keep my own private file in a separate private repository.

# Paths that you will want to change

`post-init.el` still contains paths that point to folders on my computer.
None of them stops Emacs from starting, but the features that use them will not work until you change them.
Search `post-init.el` for these strings.

| Path                          | Used for                                              |
|-------------------------------|-------------------------------------------------------|
| `~/org`                       | Task files, project registry, and project logs.       |
| `~/org-roam`                  | The org-roam zettelkasten.                            |
| `~/globalbibtex/global.bib`   | The main BibTeX library.                              |
| `~/0papersLabeled`            | Article PDFs named by citekey.                        |
| `~/0booksLabeled`             | Book PDFs named by citekey.                           |
| `~/e30fewpackages`            | Snippets, tree-sitter grammars, and a word list from my earlier Emacs 30 setup. |

# Shell aliases

I have been using emacsclient to run Emacs for several days at a time.
I use the following aliases, sourced in a zsh shell on startup:

```bash
# Use of the GUI without the server
alias e32m='"$(brew --prefix emacs-plus@32)/Emacs.app/Contents/MacOS/Emacs" --init-directory ~/minimal-emacs.d --debug-init'

# Use of the terminal version of Emacs
alias e32mnw='"$(brew --prefix emacs-plus@32)/Emacs.app/Contents/MacOS/Emacs" -nw --init-directory ~/minimal-emacs.d --debug-init'

# Invoking emacsclient to run Emacs GUI
alias e32ms='"$(brew --prefix emacs-plus@32)/Emacs.app/Contents/MacOS/Emacs" --init-directory ~/minimal-emacs.d --daemon=e32m'
alias e32mg='"$(brew --prefix emacs-plus@32)/bin/emacsclient" -s e32m -c'
alias e32mk='"$(brew --prefix emacs-plus@32)/bin/emacsclient" -s e32m -e "(kill-emacs)"'

# Invoking emacsclient to run Emacs in the terminal
alias e32mnws='"$(brew --prefix emacs-plus@32)/Emacs.app/Contents/MacOS/Emacs" -nw --init-directory ~/minimal-emacs.d --daemon=e32mnw'
alias e32mnwt='"$(brew --prefix emacs-plus@32)/bin/emacsclient" -s e32mnw -t'
alias e32mnwk='"$(brew --prefix emacs-plus@32)/bin/emacsclient" -s e32mnw  -e "(kill-emacs)"'

# Edit the initialization file
alias e32mi='e32m ~/minimal-emacs.d/post-init.el'

# Useful for running tests with Makefiles in Elisp package repos
alias e32mMake="make EMACS=$(brew --prefix emacs-plus@32)/Emacs.app/Contents/MacOS/Emacs" 
```

The `e32m` alias starts the GUI, and the `e32mnw` alias starts Emacs in the terminal.
On a Mac keyboard, the Option key serves as Meta in the terminal.
The configuration also supports using the Alt (or Command) key as the Meta key, too.

# Notes on saved sessions

The packages easysession and perspective save the window layout when Emacs exits and restore it at the next start.
In this configuration, both do so only in GUI sessions.
A layout saved from a terminal session does not fit a GUI frame, and the reverse is also true.
Terminal sessions therefore start with a plain layout and leave the saved GUI layout untouched.

# Features

My configuration supports the heavy use of these features:

- Speech-to-Text: Use of Whisper for dictation into Emacs and for processing audio files from DVRs.
- org-mode for writing project log files for tracking plans, decisions, correspondence, and progress.
- LaTeX with org-mode-like functions for writing research papers.
- Use of my four-digit folder indexing system for project management. The numbers enable rapid navigation between folders and open log and manuscript files.
- autoslip-roam: my implementation of folgezettels on top of org-roam. It automates backlink creation, thereby saving time.
- citar for bibliographic management.
- org-ref for BibTeX and PDF retrieval, auto-renaming, and auto-filing.

In LaTeX buffers, the `C-c f` prefix folds and unfolds sections with my [latex-fold-subsections](https://github.com/MooersLab/latex-fold-subsection-el) package.

# Update history

| Version | Date       | Changes                                                                                                          |
|---------|------------|------------------------------------------------------------------------------------------------------------------|
| 0.1.0   | 2026-11-28 | First release.                                                                                                   |
| 0.1.1   | 2026-11-29 | Moved the loading of local packages to an optional private file and added an example of that file. Restricted saved sessions to GUI sessions. Switched LaTeX folding to latex-fold-subsections. Removed three startup warnings. |

# Sources of funding

- NIH: R01 CA242845
- NIH: R01 AI088011
- NIH: P30 CA225520 (PI: R. Mannel)
- NIH: P20 GM103640 and P30 GM145423 (PI: A. West)

# Author

Blaine Mooers, Department of Biochemistry and Physiology, University of Oklahoma Health Sciences Center, blaine-mooers@ou.edu.
