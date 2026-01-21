# Roadmap

A wishlist of future features.

## Future Enhancements

Potential improvements for future versions:
- Command filtering (exclude certain commands like `ls`, `cd`)
- Additional project markers (`.npmrc`, `package.json`, etc.)
- Multi-format output (JSON alongside plain text)
- Command deduplication
- Integration with CI/CD workflows

## Environment and Workflow Integrations

### `oh-my-bash`

Easy integration to bash plugin manager(s) like `oh-my-bash`.

### git Workflow

Provide a simple way to summarize `chronicle` commands in relation to `git` commands, providing a more robust overview of bash commands in relation to repository changes.
Possible injection of git commands into `chronicle` history, providing simplified timeline.
Group `git` commands into patterns?
Group commands by commits?

#### Possible git Hook?

Is it possible to define a git hook to automagically include the `.chronicle` history file when making commits?

## Features

### Highlighting and Annotations

Maybe a `.chronicle.lock` file that is read only tracks history in an absolute way, while a `.chronicle` file can allow for annotative descriptions.
Or maybe a different kind of file to provide annotations?
Another file to provide grouped collections of commands with annotations?

### Pattern Analysis, Comparison, Recognition

Possibly anaylyze multiple `chronicled` projects for common patterns.
+ workflow pattern recognition
+ workflow automation

### Summarize Back-To-Back Commands

Use the `<command> (xN)` format a la react/vite.

> Existing:
```txt
# Chronicle - Command History

## 2026-01-20

[2026-01-20T15:41:44-0600] git init
[2026-01-20T15:41:52-0600] git commit -m "Initial commit"
[2026-01-20T15:42:00-0600] cat .chronicle 
[2026-01-20T15:43:18-0600] touch .gitignore
[2026-01-20T15:43:29-0600] git status
[2026-01-20T15:43:45-0600] git status
[2026-01-20T15:47:03-0600] nvim .
[2026-01-20T15:47:04-0600] ls
[2026-01-20T15:47:06-0600] ls -a
[2026-01-20T15:48:13-0600] ls -a
```

> Desired:
```txt
# Chronicle - Command History

## 2026-01-20

[2026-01-20T15:41:44-0600] git init
[2026-01-20T15:41:52-0600] git commit -m "Initial commit"
[2026-01-20T15:42:00-0600] cat .chronicle 
[2026-01-20T15:43:18-0600] touch .gitignore
[2026-01-20T15:43:45-0600] git status (x2)
[2026-01-20T15:47:03-0600] nvim .
[2026-01-20T15:47:04-0600] ls
[2026-01-20T15:48:13-0600] ls -a  (x2)
```

