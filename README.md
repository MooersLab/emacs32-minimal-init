![Version](https://img.shields.io/static/v1?label=e32m-init&message=0.1.0&color=brightcolor)
![License: gpl-3.0](https://img.shields.io/badge/License-GPL%20v3-blue.svg)



# Initialization file for Emacs 32 configured for writing research papers

I share my initialization file from time to time.
It has been several years since I posted the latest version.
My use of Emacs has changed a lot.

I deploy James Cherti's [minimal-emacs](https://github.com/jamescherti/minimal-emacs.d).
This deployment includes my customizations and package configurations.
I no longer use Org for my init file.

I am using this on a 2024 MacBook Pro with an M4 chip and Emacs 32.

I installed Emacs as follows with Homebrew:

```bash
brew tap d12frosted/emacs-plus
brew install emacs-plus@32
```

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
alias e32mt='"$(brew --prefix emacs-plus@32)/bin/emacsclient" -s e32mnw -t'
alias e32mnwk='"$(brew --prefix emacs-plus@32)/bin/emacsclient" -s e32mnw  -e "(kill-emacs)"'

# Edit the initialization file
alias e32mi='e32m ~/minimal-emacs.d/post-init.el'





# Edit the initialization
alias e32mi='"$(brew --prefix emacs-plus@32)/bin/emacsclient" ~/minimal-emacs.d/post-init.el'

# Useful for running tests with Makefiles in Elisp package repos
alias e32mMake="make EMACS=$(brew --prefix emacs-plus@32)/Emacs.app/Contents/MacOS/Emacs" 
```


My configuration supports the heavy use of these features:

- Speech-to-Text: Use of Whisper for dictation into Emacs and for processing audio files from DVRs.
- org-mode for writing project log files for tracking plans, decisions, correspondence, and progress.
- LaTeX with org-mode-like functions for writing research papers.
- Use of my four-digit folder indexing system for project management. The numbers enable rapid navigation between folders and open log and manuscript files.
- autoslip-roam: my implementation of folgezettels on top of org-roam. It automates backlink creation, thereby saving time.
- citar for bibliographic management.
- org-ref for BibTeX and PDF retrieval, auto-renaming, and auto-filing.

# Update history of expand-contractions.el.
| Version | Date       | Changes                                                                                                          |
|---------|------------|------------------------------------------------------------------------------------------------------------------|
| 0.1.0   | 2026-11-28 | First release.                                                                                                   |

See [[file:CHANGELOG.org][CHANGELOG.org]] for the details of each release.

# Sources of funding

- NIH: R01 CA242845
- NIH: R01 AI088011
- NIH: P30 CA225520 (PI: R. Mannel)
- NIH: P20 GM103640 and P30 GM145423 (PI: A. West)

# Author

Blaine Mooers, Department of Biochemistry and Physiology, University of Oklahoma Health Sciences Center, blaine-mooers@ou.edu.


