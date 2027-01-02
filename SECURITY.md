# Security Policy

## Educational & Isolated Lab Disclaimer

This repository contains **intentional security vulnerabilities**, proof-of-concept exploits, and academic lab exercises (based on Syracuse University's SEED Labs) strictly for **authorized educational use** inside isolated local Docker containers or virtual machines.

- **Do not** deploy any lab containers, web applications, or vulnerable binaries on public-facing networks or production systems.
- **Intentional vulnerabilities** inside `lab/` (such as SQL injection, XSS, CSRF, Clickjacking, Shellshock, Buffer Overflow, TOCTOU race conditions, and ARP cache poisoning) are **by design** and should not be reported as security bugs.

## Reporting Real Security Issues

If you discover an **unintended** security vulnerability in the repository tooling, setup scripts, Docker configurations, or CI workflows (for example: exposed credentials/secrets, unsafe host-side script execution, or supply-chain issues), please report it responsibly:

- **GitHub Security Advisories:** Use the **Security → Advisories** tab on `shalin-rahman/cyber_security` (preferred for private disclosure).
- **Email:** `shalin.rahman@gmail.com`

Please include:
1. A clear description of the issue and affected file(s).
2. Steps to reproduce or potential impact.
3. Suggested remediation, if available.

You can expect an acknowledgment within 72 hours.
