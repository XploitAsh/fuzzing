# Fuzzing Tools & Scripts Repository

> **Automated Setup and Advanced Fuzzing Toolchain featuring `uff` (Unleashed ffuf) and `kiterunner` (`kr`)**

[![Maintenance](https://img.shields.io/badge/Maintained%3F-yes-green.svg)](https://github.com/XploitAsh/fuzzing)
[![Tools](https://img.shields.io/badge/Tools-uff%20%7C%20kiterunner-blue.svg)]()
[![Target](https://img.shields.io/badge/Target-APIs%20%7C%20WAF%20Bypass%20%7C%20Raw%20HTTP-orange.svg)]()

This repository contains automated setup scripts, tools, and fuzzing utilities for penetration testers and security researchers.

---

## 🛠️ Integrated Tooling

### 1. `uff` (Unleashed ffuf by sw33tLie)
[`uff`](https://github.com/sw33tLie/uff) is a specialized fork of `ffuf` that relies on custom `net/http` and `net/url` libraries to bypass standard HTTP RFC limitations while remaining a **100% drop-in replacement** for standard `ffuf` commands.

* **Real Raw-Request Fuzzing:** Full Burp/Caido-style raw HTTP request fuzzing via `--method-as-raw-request`.
* **Absolute URI Fuzzing:** Supported via `-opaque` flag (not possible in regular `ffuf`).
* **No Header Canonization:** Headers are not capitalized by default (e.g., `lowercase-header: yes`), enabling WAF evasion.
* **Malformed Headers:** Allows headers starting with a space, headers without a colon, or invalid HTTP delimiters.
* **`-no-content-length`:** Sends request bodies without generating a `Content-Length` header.
* **`-request-keepalive`:** Enforces `Connection: keep-alive` in file-based requests for high fuzzing throughput.
* **Modern Defaults:** Default User-Agent is set to the latest Chrome version (avoiding `ffuf` default UA blocks), and threads are boosted to 200.

---

### 2. `kiterunner` (`kr` by Assetnote)
[`kiterunner`](https://github.com/assetnote/kiterunner) is a high-speed API route discovery and fuzzing tool designed specifically for REST and GraphQL endpoints using `.kite` compressed datasets.

---

## ⚡ Automated Installation

The `install_tools.sh` script automates the complete setup:
1. Verifies base dependencies (`curl`, `wget`, `tar`, `git`).
2. Checks for Go 1.21+; installs or updates Golang automatically if required.
3. Compiles and installs the latest version of `uff` (`github.com/sw33tLie/uff/v2@latest`).
4. Downloads the official `kiterunner` binary (`kr`), installs it into `/usr/local/bin` and `/usr/bin`, and immediately deletes the downloaded `.tar.gz` archive.
5. Automatically applies executable permissions (`chmod +x`) to all binaries and repository shell scripts.

### Quick Start:

```bash
# 1. Clone the repository
git clone https://github.com/XploitAsh/fuzzing.git
cd fuzzing

# 2. Make executable & run the automated installer
chmod +x install_tools.sh
./install_tools.sh
```

Once installed, both `uff` and `kr` are accessible system-wide from any terminal directory.

---

## 📖 `uff` Usage Examples

### Drop-in Replacement for Standard Fuzzing
```bash
uff -u https://target.com/FUZZ -w /path/to/wordlist.txt -mc 200,301,403
```

### 1. Absolute URI Fuzzing
```bash
echo "admin" | uff -c -u http://example.com -w - -opaque "http://127.0.0.1/FUZZ"
```

### 2. Malformed / Invalid Header Fuzzing (WAF Bypass)
```bash
echo "test" | uff -c -u http://example.com/FUZZ -w - -H ' I AM AN INVALID: HEADER'
```

### 3. Case-Sensitive Header Preservation (No Canonization)
```bash
echo "test" | uff -c -u http://example.com/FUZZ -w - -H 'x-custom-lowercase: true'
```

### 4. HTTP Method & Version Tampering
```bash
echo "api" | uff -u "http://target.com/" -w - -X "GET /FUZZ HTTP/1.0 x: x"
```

### 5. True Raw HTTP Request Fuzzing
```bash
echo "admin" | uff -u "http://target.com/" --method-as-raw-request -w - -c -X $'GET /FUZZ HTTP/0.9\r\nHost: {HOST}\r\nCustom-Header: value\r\n\r\n'
```

---

## 📖 `kiterunner` (`kr`) Usage Examples

### Scan Target with Small Kite Dataset
```bash
kr scan https://api.target.com -w /path/to/routes-small.kite -A=apiroute
```

### Brute Force Target Endpoints
```bash
kr brute https://api.target.com -w /path/to/wordlist.txt
```

---

## 🛡️ Repository Safety

* **No Sensitive Data:** Contains no tokens, personal credentials, private keys, or proprietary data.
* **Clean System State:** Automatically removes temporary archives and builds binaries directly into standard system binary paths (`/usr/local/bin` and `/usr/bin`).

---

## ⚖️ Disclaimer

These utilities are strictly intended for **authorized penetration testing, security auditing, and educational research**. Always obtain explicit permission before testing any target.
