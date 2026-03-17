---
name: WSL Terminal Interaction
description: How to run terminal commands when the workspace is inside WSL but the agent shell runs on Windows.
---

# WSL Terminal Interaction

**When:** Workspace path contains `wsl.localhost` (e.g. `\\wsl.localhost\Ubuntu-22.04\...`).

**Why:** `run_command` executes on the **Windows host**, not inside WSL. Linux commands fail without the `wsl` wrapper.

## Rules

1. **All Linux commands** must use `wsl -d <distro> --`:
   ```bash
   wsl -d Ubuntu-22.04 -- mkdir -p /home/ubuntu/code/project
   wsl -d Ubuntu-22.04 -- docker compose up -d
   ```

2. **Multi-command chains** use `bash -c`:
   ```bash
   wsl -d Ubuntu-22.04 -- bash -c "cd /home/ubuntu/code/project && terraform init"
   ```

3. **`Cwd` parameter** uses UNC path:
   ```
   //wsl.localhost/Ubuntu-22.04/home/ubuntu/code/project
   ```

4. **File tools** (`write_to_file`, `view_file`, `grep_search`, `find_by_name`) use UNC paths directly — no `wsl` prefix.

5. **Paths inside `wsl` commands** use Linux paths (`/home/ubuntu/...`), never UNC paths.

6. **Distro name** is the second segment of the UNC path: `\\wsl.localhost\Ubuntu-22.04\...` → `Ubuntu-22.04`
