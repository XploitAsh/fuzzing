# Fuzzing Tools & Execution Playbook

> **Complete Battle-Tested One-Liner Playbook combining `uff` (Unleashed ffuf) & `kiterunner` with [`wordlists-all`](https://github.com/XploitAsh/wordlists-all)**

[![Maintenance](https://img.shields.io/badge/Maintained%3F-yes-green.svg)](https://github.com/XploitAsh/fuzzing)
[![Tools](https://img.shields.io/badge/Fuzzers-uff%20%7C%20kiterunner-blue.svg)]()
[![Wordlists](https://img.shields.io/badge/Wordlists-wordlists--all-orange.svg)](https://github.com/XploitAsh/wordlists-all)

This repository provides an automated installation setup and a ready-to-run one-liner execution playbook for web fuzzing, API endpoint enumeration, WAF evasion, and parameter discovery. Every command is self-contained (`export WL="$HOME/wordlists" && ...`) so you can copy and execute any single line directly in your terminal.

---

## 🚀 1. Quick Installation

Run the automated installer to set up `uff` and `kr` (kiterunner) in `/usr/local/bin` and `/usr/bin`:

```bash
git clone https://github.com/XploitAsh/fuzzing.git && cd fuzzing && chmod +x install_tools.sh && ./install_tools.sh
```

Ensure your wordlist tree from [`wordlists-all`](https://github.com/XploitAsh/wordlists-all) is synchronized at `$HOME/wordlists`:

```bash
git clone https://github.com/XploitAsh/wordlists-all.git ~/wordlists-all && cd ~/wordlists-all && chmod +x download_wordlists.sh && ./download_wordlists.sh
```

---

## 📂 2. Wordlist Hierarchy (`$HOME/wordlists`)

All one-liner commands below reference the standard directory layout produced by `download_wordlists.sh`:

```text
$HOME/wordlists/
├── user-agent.txt                          # Curated User-Agents for rotation
├── assetnote/
│   ├── httparchive_apiroutes_*.txt         # Real-world API routes
│   ├── httparchive_express_*.txt           # Node.js & Express specific endpoints
│   ├── httparchive_js_*.txt                # JavaScript bundles & routes
│   ├── httparchive_directories_1m_*.txt    # Top 1M directories
│   └── httparchive_parameters_top_1m_*.txt # Top 1M query/body parameters
├── kiterunner/
│   ├── routes-small.kite                   # Fast API route dataset
│   ├── routes-large.kite                   # Exhaustive API dataset
│   └── swagger-wordlist.txt                # Swagger definitions
├── seclists/
│   ├── api-endpoints.txt                   # Standard REST endpoints
│   ├── api-endpoints-res.txt               # Resource-centric API endpoints
│   ├── api-objects.txt                     # Common REST API objects
│   ├── api-seen-in-wild.txt                # Bug bounty wild endpoints
│   ├── directory-list-2.3-medium.txt       # DirBuster 2.3 directory wordlist
│   ├── raft-large-directories.txt          # High-volume directory wordlist
│   └── quickhits.txt                       # High-value configs and secrets
└── general/
    ├── onelistforallshort.txt              # De-duplicated all-purpose wordlist
    └── user-agents-full.txt                # 2,400+ User-Agent collection
```

---

## ⚡ 3. `uff` One-Liner Fuzzing Commands (with User-Agent Rotation)

`uff` supports multiple wordlist inputs simultaneously. By pairing your target wordlist (`FUZZ`) with the User-Agent wordlist (`UA`), every HTTP probe rotates its `User-Agent` header, helping evade rate-limiting, fingerprinting, and automated bot blocking.

---

### Category A: REST & GraphQL API Endpoint Discovery

1. **Real-World API Routes (Assetnote HTTPArchive):**
```bash
export WL="$HOME/wordlists" && uff -u "https://api.target.com/FUZZ" -w "$WL/assetnote/$(ls $WL/assetnote | grep apiroutes | head -n 1)":FUZZ -w "$WL/user-agent.txt":UA -H "User-Agent: UA" -mc 200,201,204,301,302,401,403 -c -t 100
```

2. **Standard REST API Endpoints (SecLists):**
```bash
export WL="$HOME/wordlists" && uff -u "https://target.com/api/v1/FUZZ" -w "$WL/seclists/api-endpoints.txt":FUZZ -w "$WL/user-agent.txt":UA -H "User-Agent: UA" -H "Accept: application/json" -mc 200,201,301,401,403 -c -t 80
```

3. **Resource-Centric API Endpoints (SecLists):**
```bash
export WL="$HOME/wordlists" && uff -u "https://target.com/api/FUZZ" -w "$WL/seclists/api-endpoints-res.txt":FUZZ -w "$WL/user-agent.txt":UA -H "User-Agent: UA" -mc 200,201,301,401,403 -c -t 80
```

4. **Real-World Wild API Endpoints Discovery:**
```bash
export WL="$HOME/wordlists" && uff -u "https://target.com/FUZZ" -w "$WL/seclists/api-seen-in-wild.txt":FUZZ -w "$WL/user-agent.txt":UA -H "User-Agent: UA" -mc 200,301,401,403 -c
```

5. **Swagger / OpenAPI Specification Discovery:**
```bash
export WL="$HOME/wordlists" && uff -u "https://target.com/FUZZ" -w "$WL/kiterunner/swagger-wordlist.txt":FUZZ -w "$WL/user-agent.txt":UA -H "User-Agent: UA" -mc 200,301,401,403 -c -t 100
```

---

### Category B: Node.js & Express Backend Fuzzing

1. **Node.js & Express Specific Routing Discovery (Assetnote):**
```bash
export WL="$HOME/wordlists" && uff -u "https://target.com/FUZZ" -w "$WL/assetnote/$(ls $WL/assetnote | grep express | head -n 1)":FUZZ -w "$WL/user-agent.txt":UA -H "User-Agent: UA" -mc 200,201,301,302,401,403 -c -t 100
```

2. **Node.js Sensitive Files, Environments & Metrics:**
```bash
export WL="$HOME/wordlists" && uff -u "https://target.com/FUZZ" -w <(printf "package.json\npackage-lock.json\nnpm-debug.log\nyarn.lock\n.env\n.env.production\n.env.local\nserver.js\napp.js\necosystem.config.js\nmetrics\nhealth\nhealthz\nstatus\ndebug\n"):FUZZ -w "$WL/user-agent.txt":UA -H "User-Agent: UA" -mc 200,403 -c
```

---

### Category C: React.js & Single Page Application (SPA) Fuzzing

1. **JavaScript Bundle, Chunk & Route Discovery (Assetnote):**
```bash
export WL="$HOME/wordlists" && uff -u "https://target.com/FUZZ" -w "$WL/assetnote/$(ls $WL/assetnote | grep _js_ | head -n 1)":FUZZ -w "$WL/user-agent.txt":UA -H "User-Agent: UA" -mc 200 -c
```

2. **React Sourcemap (`.map`) Extraction Fuzzing:**
```bash
export WL="$HOME/wordlists" && uff -u "https://target.com/static/js/FUZZ.map" -w <(printf "main.js\nbundle.js\napp.js\nvendor.js\n0.chunk.js\n1.chunk.js\n2.chunk.js\nmain.chunk.js\nruntime-main.js\n"):FUZZ -w "$WL/user-agent.txt":UA -H "User-Agent: UA" -mc 200 -c
```

---

### Category D: General Web Content & Directory Brute-Forcing

1. **Standard DirBuster 2.3 Medium Directory Enumeration (with Recursion):**
```bash
export WL="$HOME/wordlists" && uff -u "https://target.com/FUZZ" -w "$WL/seclists/directory-list-2.3-medium.txt":FUZZ -w "$WL/user-agent.txt":UA -H "User-Agent: UA" -mc 200,301,302,403 -recursion -recursion-depth 2 -c -t 150
```

2. **High-Volume Discovery with Raft Large Directories:**
```bash
export WL="$HOME/wordlists" && uff -u "https://target.com/FUZZ" -w "$WL/seclists/raft-large-directories.txt":FUZZ -w "$WL/user-agent.txt":UA -H "User-Agent: UA" -mc 200,301,403 -c
```

3. **Top 1M Live Traffic Web Directories (Assetnote):**
```bash
export WL="$HOME/wordlists" && uff -u "https://target.com/FUZZ" -w "$WL/assetnote/$(ls $WL/assetnote | grep directories_1m | head -n 1)":FUZZ -w "$WL/user-agent.txt":UA -H "User-Agent: UA" -mc 200,301,403 -c -t 120
```

4. **All-Purpose Discovery (OneListForAll Short):**
```bash
export WL="$HOME/wordlists" && uff -u "https://target.com/FUZZ" -w "$WL/general/onelistforallshort.txt":FUZZ -w "$WL/user-agent.txt":UA -H "User-Agent: UA" -mc 200,301,403 -c -t 120
```

---

### Category E: Sensitive Files & Configuration Discovery (QuickHits)

```bash
export WL="$HOME/wordlists" && uff -u "https://target.com/FUZZ" -w "$WL/seclists/quickhits.txt":FUZZ -w "$WL/user-agent.txt":UA -H "User-Agent: UA" -mc 200,301,403 -c
```

---

### Category F: Query Parameter Fuzzing

Fuzzing GET parameters to discover hidden debug flags, administrative parameters, and injection points (replace `1234` with the baseline response size):

```bash
export WL="$HOME/wordlists" && uff -u "https://target.com/index.html?FUZZ=1" -w "$WL/assetnote/$(ls $WL/assetnote | grep parameters_top_1m | head -n 1)":FUZZ -w "$WL/user-agent.txt":UA -H "User-Agent: UA" -mc 200 -fs 1234 -c
```

---

## 🔥 4. What is a WAF & `uff` Advanced Bypass Techniques

### 🛡️ What is a WAF (Web Application Firewall)?
A **WAF (Web Application Firewall)** sits between the client and the web server to inspect incoming HTTP traffic and block malicious payloads, automated scanners, and anomalous requests (returning `403 Forbidden`, `429 Too Many Requests`, or connection resets).

**Why standard fuzzers get blocked by WAFs:**
* Standard tools like `ffuf` use Go's default `net/http` library, which strictly enforces RFC-compliant HTTP formatting, automatically capitalizes header names (Header Canonization), and blocks malformed requests.
* Many WAFs rely on default `User-Agent` signatures, strict header order, or HTTP parser assumptions.

**How `uff` bypasses WAFs:**
Because `uff` uses modified `net/http` and `net/url` libraries, it lets you break strict HTTP RFC rules, send non-standard or raw requests, preserve lowercase headers, and rotate User-Agents—exploiting **parser differentials** between the WAF and the backend web server.

---

### `uff` Advanced WAF Bypass One-Liners:

1. **Absolute URI Fuzzing (`-opaque`) — Reverse Proxy & SSRF Routing Bypass:**
```bash
export WL="$HOME/wordlists" && uff -c -u "https://target.com" -w "$WL/seclists/api-endpoints.txt":FUZZ -w "$WL/user-agent.txt":UA -opaque "http://127.0.0.1/FUZZ" -H "User-Agent: UA"
```

2. **Case-Sensitive Header Fuzzing (No Canonization):**
`uff` preserves exact lowercase headers instead of auto-capitalizing them:
```bash
export WL="$HOME/wordlists" && uff -u "https://target.com/api/FUZZ" -w "$WL/seclists/api-endpoints.txt":FUZZ -w "$WL/user-agent.txt":UA -H "User-Agent: UA" -H "x-custom-bypass: 1" -H "x-forwarded-for: 127.0.0.1" -c
```

3. **Malformed Headers Fuzzing (Parser Differential Testing):**
Send headers starting with a space or lacking colons to confuse WAF inspection:
```bash
export WL="$HOME/wordlists" && uff -c -u "https://target.com/FUZZ" -w "$WL/seclists/quickhits.txt":FUZZ -w "$WL/user-agent.txt":UA -H "User-Agent: UA" -H " I AM AN INVALID: HEADER" -H "CustomHeaderWithoutColon"
```

4. **Raw Request File Fuzzing with Keep-Alive:**
Replay and fuzz an exact HTTP request from Burp Suite / Caido without header reordering:
```bash
export WL="$HOME/wordlists" && uff -request /path/to/raw_request.txt -u "https://target.com" -w "$WL/seclists/directory-list-2.3-medium.txt":FUZZ -request-keepalive -c -t 100
```

5. **Full Raw HTTP Method & Version Tampering (`--method-as-raw-request`):**
```bash
export WL="$HOME/wordlists" && uff -u "https://target.com/" --method-as-raw-request -w "$WL/seclists/api-endpoints.txt":FUZZ -c -X $'GET /FUZZ HTTP/1.0\r\nHost: {HOST}\r\nUser-Agent: Mozilla/5.0\r\n\r\n'
```

---

## 🦅 5. Kiterunner (`kr`) One-Liner Commands

1. **Fast API Reconnaissance (`routes-small.kite`):**
```bash
export WL="$HOME/wordlists" && kr scan https://target.com -w "$WL/kiterunner/routes-small.kite" -A=apiroute -x 10 -j 100
```

2. **Deep & Comprehensive API Reconnaissance (`routes-large.kite`):**
```bash
export WL="$HOME/wordlists" && kr scan https://target.com -w "$WL/kiterunner/routes-large.kite" -A=apiroute -x 20 -j 150
```

3. **Brute-Force API Endpoints using Text Wordlists:**
```bash
export WL="$HOME/wordlists" && kr brute https://target.com/api -w "$WL/seclists/api-endpoints.txt" -x 10
```

---

## 🛡️ Security & Privacy Assurance

* **Zero Sensitive Data:** All commands in this guide use RFC standard dummy domains (`target.com`, `api.target.com`).
* **Safe Configuration:** Do not hardcode internal IPs, authorization bearer tokens, or client credentials into public repositories.
* **Controlled Threading:** Fuzzing commands default to balanced thread pools (`-t 80` to `-t 150`) to avoid unintentional target disruption.

---

## ⚖️ Disclaimer

All tools and commands provided in this repository are intended **strictly for authorized penetration testing, security assessments, and research**. Obtain written permission from the asset owner prior to executing active fuzzing.
