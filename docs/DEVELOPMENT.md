# Development Workspace

## Canonical workspace

Use `C:\Projects\cloud7-restaurant` exclusively for source edits, local
servers, tests and Git operations. The older Codex detached worktree is a
recovery source only and must not be used for new implementation.

Before editing, verify:

```powershell
Get-Location
git rev-parse --show-toplevel
git branch --show-current
git status --short
```

## Recovery procedure

When recovering a verified detached commit, inspect both worktrees and remote
history first. Preserve local files in a workspace-local recovery backup,
transfer only the reviewed implementation files, then run the customer/admin
builds, Vitest, Pytest, credential scan and `git diff --check`. Never reset,
force-push or remove the source worktree as part of recovery.

The variant-ordering implementation from `2761f5d` was recovered into this
workspace on 2026-12-31. The pre-recovery canonical files are preserved in
`.codex-recovery-backup-2761/` and the earlier backup remains in
`.codex-recovery-backup-7a0ea35/`.
