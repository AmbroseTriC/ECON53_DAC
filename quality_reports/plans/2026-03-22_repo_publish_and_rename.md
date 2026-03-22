# 2026-03-22 Repo Publish And Rename

## Goal

Commit the current ECON53 work, publish it to the user's GitHub repository, and rename the repository from `claude-code-my-workflow` to `ECON53_DAC`.

## Plan

1. Preserve the dirty worktree and move onto a new `codex/` branch based on `origin/main`.
2. Replay local changes onto the current remote base and resolve any conflicts.
3. Stage the intended repository files while excluding `Quantitative/` and temporary artifacts.
4. Create a descriptive commit for the ECON53 migration and content additions.
5. Rename the GitHub repository to `ECON53_DAC`, update the local `origin`, and push the published refs.
6. Verify the final remote URLs and pushed branches.
