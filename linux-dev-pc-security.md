# Linux dev PC security

Scope: Zorin/generic Linux, single user, developer workload. Checked 2026-12-10. Commands are not tested on your machine.

## 1. Model

**Main risk (inference):** code you run as your own user. It can read what you can read: `~/.ssh`, `~/.aws`, `.env`, tool tokens, browser cookies. No root needed.

**Entry points:** package install hooks, `import`, Rust `build.rs`, editor tasks and extensions, `curl | sh`.

| Layer | Question | Control |
|---|---|---|
| Prevent | Does bad code arrive? | cooldown, no auto-run |
| Contain | What can it read? | container |
| Limit | Is a stolen secret usable? | passphrase, hardware key, narrow tokens |
| Detect | Do I find out? | canary token |
| Recover | Can I rebuild? | backups |

## 2. Setup (once)

### 2.1 Release cooldown
Refuses versions younger than 7 days.

```ini
# ~/.npmrc   (npm >= 11.10)
min-release-age=7
ignore-scripts=true
```
```yaml
# ~/.config/pnpm/config.yaml   (pnpm >= 11)
minimumReleaseAge: 10080
```
```toml
# ~/.config/uv/uv.toml   (uv >= 0.9.17)
exclude-newer = "7 days"
```
```ini
# ~/.config/pip/pip.conf   (pip >= 26.1)
[install]
uploaded-prior-to = P7D
```

- **Cost:** security fixes are delayed too. Override per install when needed.
- **Cost:** `ignore-scripts` breaks packages that build on install. After review: `npm rebuild <pkg> --ignore-scripts=false`. Your own `pre*`/`post*` scripts are skipped too.
- **Fails when:** the malicious version stays undetected for more than 7 days, or the package was malicious from the start and is older than that.
- **Rust/Go:** keep lockfiles committed; `cargo build --locked`. Opening a Rust project with rust-analyzer can execute `build.rs`.

### 2.2 Editor
VS Code `settings.json`:
```json
"task.allowAutomaticTasks": "off"
```
- Open unfamiliar repos in Restricted Mode (answer "No, I don't trust the authors").
- Extensions run with your permissions. Remove unused ones.

### 2.3 Secrets
```sh
ssh-keygen -p -f ~/.ssh/id_ed25519     # add or change passphrase
ssh-keygen -t ed25519-sk               # new key, needs a FIDO2 hardware key
```
- A passphrase protects the file, not an already unlocked agent. A hardware key requires a touch per use.
- GitHub: fine-grained tokens, one repo set each, with expiry.
- Passkeys or 2FA on email, GitHub, registries. Stolen session cookies bypass 2FA, so log out of high-value sites.

### 2.4 Canary token
A fake secret. Using it sends you an alert.

1. Open canarytokens.org, choose **AWS keys**.
2. Enter your email and a memo: `zorin-pc ~/.aws/credentials`.
3. Paste the block into `~/.aws/credentials`. If you use real AWS, give the decoy its own profile name, e.g. `[prod-backup]`.
4. Test: `AWS_PROFILE=<profile> aws sts get-caller-identity` (needs the AWS CLI). An email should arrive, possibly after some minutes.

- **What you see:** an alert with your memo, source IP and user agent.
- **Fails when:** the thief copies the file but never uses the key, or recognizes it as a canary.
- **Meaning of silence:** nothing. It is not proof of a clean machine.

### 2.5 System
```sh
sudo ufw enable                          # blocks unsolicited inbound
sudo apt install unattended-upgrades
sudo dpkg-reconfigure unattended-upgrades
```
- The firewall does not stop malware from sending data out.
- Disk encryption (LUKS) protects against physical theft only. Usually set at install time.

### 2.6 Backups
- One copy off the machine that is not permanently mounted or writable (unplugged drive, or append-only remote).
- Tool example: `restic`. Restore one file to verify.

## 3. Daily use

| Situation | Action |
|---|---|
| Cloned an unknown repo | Run it in a container (below) |
| Adding a dependency | Check exact spelling, repo, download history. AI-suggested names can be fake |
| Site says "paste this in your terminal" | Do not. Read the script first |
| Password prompt you did not trigger | Cancel |
| Weekly | Apply updates, run backup |

```sh
podman run --rm -it -v "$PWD":/w -w /w -e npm_config_min_release_age=7 node:lts bash
```
Swap the image for `python`, `rust`, `golang`.

- **Protects:** your home directory is not mounted.
- **Does not protect:** anything inside the project folder, including `.env`. Network is open.
- **Escape path:** code can edit `.git/hooks` or `.vscode/` in the mounted folder, which later run on the host. Use a throwaway clone.
- **Not sandboxes:** Distrobox and Toolbox share your home by default.

## 4. NGAV
- **Definition:** antivirus that blocks by behavior and ML, not only known file signatures.
- **Form:** an installed agent, mostly sold to organizations. EDR adds recording and response.
- **Options:** ESET (business Linux product); Microsoft Defender for Endpoint (supports Linux desktops; Zorin is not in the listed distros). ClamAV is signature scanning, not NGAV.
- **Recommendation (judgment):** skip for now. Reconsider if you handle client data, a contract requires it, or you run many untrusted binaries.

## 5. If you suspect compromise
1. Disconnect and power off. Some 2026 worms were reported to react destructively to token revocation.
2. From another device: revoke sessions, tokens, SSH keys; rotate passwords.
3. Check your GitHub and registry accounts for unknown keys, repos, workflows, releases.
4. Reinstall the OS. Restore data, not executables or dotfiles you have not read.

## Sources
- https://tuxcare.com/blog/supply-chain-broke-in-2026/
- https://thehackernews.com/2026/08/nearly-800-malicious-npm-packages.html
- https://avantguard.it/hijacked-open-source-packages-are-deploying-a-hidden-infostealer/
- https://github.com/arnica/depsguard/wiki
- https://techcommunity.microsoft.com/blog/MicrosoftDefenderATPBlog/secure-linux-desktops-with-microsoft-defender/4560822
