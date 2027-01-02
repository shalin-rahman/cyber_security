# Contributing to Cyber Security — SEED Labs Learning Environment

Thank you for contributing to this repository! This project maintains Docker-first environments, step-by-step lab guides, and academic exam preparation materials for the SEED Labs cybersecurity curriculum.

## Guidelines

1. **Preserve Intentional Vulnerabilities**
   - Code inside `lab/` intentionally demonstrates security vulnerabilities (e.g., SQLi, XSS, CSRF, Shellshock, Buffer Overflow, TOCTOU race conditions, ARP spoofing).
   - Do **not** patch or sanitize vulnerable lab targets unless explicitly adding a separate countermeasure/fixed variant (e.g., `*_fixed.c` or a defense task section).

2. **Cross-Platform & Docker Compatibility**
   - Keep shell scripts (`.sh`), Python scripts, Dockerfiles, and C sources using **LF** line endings (enforced via `.gitattributes`).
   - Test Docker Compose labs locally before opening a pull request, and clean up containers afterward (`docker compose down`).
   - Never hardcode host-specific absolute paths or personal credentials.

3. **Documentation & Markdown**
   - Keep lab guides clear, reproducible, and aligned with official SEED Labs manuals.
   - Ensure Markdown passes any checks in `.github/workflows/markdown-validation.yml`.

4. **Security & Ethics**
   - All labs and exploit scripts are strictly for authorized educational use in isolated local containers or VMs.
   - Do not commit real API keys, tokens, passwords, or private keys.

## Pull Request Process

1. Fork the repository and create a feature branch from `main`.
2. Make focused, atomic changes.
3. Verify affected Docker builds or scripts run cleanly.
4. Open a Pull Request using the repository PR template and describe what you tested.
