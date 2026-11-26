# Fuzzing Tools & Execution Playbook

> **Complete Battle-Tested Playbook combining `uff` (Unleashed ffuf) & `kiterunner` with [`wordlists-all`](https://github.com/XploitAsh/wordlists-all)**

[![Maintenance](https://img.shields.io/badge/Maintained%3F-yes-green.svg)](https://github.com/XploitAsh/fuzzing)
[![Tools](https://img.shields.io/badge/Fuzzers-uff%20%7C%20kiterunner-blue.svg)]()
[![Wordlists](https://img.shields.io/badge/Wordlists-wordlists--all-orange.svg)](https://github.com/XploitAsh/wordlists-all)

This repository provides an automated installation setup and a comprehensive execution playbook for web fuzzing, API endpoint enumeration, WAF evasion, and parameter discovery. It leverages **`uff`** alongside the synchronized wordlist structure provided by **`wordlists-all`**.

---

## 🚀 1. Quick Installation

Run the automated installer to set up `uff` and `kr` (kiterunner) in `/usr/local/bin` and `/usr/bin`:

```bash
git clone https://github.com/XploitAsh/fuzzing.git
cd fuzzing
chmod +x install_tools.sh
./install_tools.sh
```

Ensure your wordlist tree from [`wordlists-all`](https://github.com/XploitAsh/wordlists-all) is synchronized at `$HOME/wordlists`:

```bash
git clone https://github.com/XploitAsh/wordlists-all.git ~/wordlists-all
cd ~/wordlists-all
chmod +x download_wordlists.sh
./download_wordlists.sh
```

---

## 📂 2. Assumed Wordlist Hierarchy (`$HOME/wordlists`)

The commands below reference the standard directory layout produced by `download_wordlists.sh`:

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
│   ├── api-seen-in-wild.txt                # Bug bounty wild endpoints
│   ├── directory-list-2.3-medium.txt       # DirBuster 2.3 directory wordlist
│   ├── raft-large-directories.txt          # High-volume directory wordlist
│   └── quickhits.txt                       # High-value configs and secrets
└── general/
    ├── onelistforallshort.txt              # De-duplicated all-purpose wordlist
    └── user-agents-full.txt                # 2,400+ User-Agent collection
```

> **Tip:** Export the wordlist base path to your terminal environment:
> ```bash
> export WL="$HOME/wordlists"
> ```

---

## ⚡ 3. `uff` Fuzzing Commands with User-Agent Rotation

`uff` supports multiple wordlist inputs simultaneously. By pairing your target wordlist (`FUZZ`) with the User-Agent wordlist (`UA`), every single HTTP probe rotates its `User-Agent` header, preventing rate-limiting, WAF fingerprinting, and automated bot blocking.

---

### Category A: REST & GraphQL API Endpoint Discovery

#### 1. Fuzzing Real-World API Routes (Assetnote HTTPArchive)
```bash
uff -u "https://api.target.com/FUZZ" \
    -w "$WL/assetnote/$(ls $WL/assetnote | grep apiroutes | head -n 1)":FUZZ \
    -w "$WL/user-agent.txt":UA \
    -H "User-Agent: UA" \
    -mc 200,201,204,301,302,401,403 \
    -c -t 100
```

#### 2. Fuzzing Standard REST API Endpoints (SecLists)
```bash
uff -u "https://target.com/api/v1/FUZZ" \
    -w "$WL/seclists/api-endpoints.txt":FUZZ \
    -w "$WL/user-agent.txt":UA \
    -H "User-Agent: UA" \
    -H "Accept: application/json" \
    -mc 200,201,301,401,403 \
    -c -t 80
```

#### 3. Real-World Wild API Endpoints Discovery
```bash
uff -u "https://target.com/FUZZ" \
    -w "$WL/seclists/api-seen-in-wild.txt":FUZZ \
    -w "$WL/user-agent.txt":UA \
    -H "User-Agent: UA" \
    -mc 200,301,401,403 -c
```

---

### Category B: Node.js & Express Backend Fuzzing

#### 1. Node.js & Express Specific Routing Discovery
```bash
uff -u "https://target.com/FUZZ" \
    -w "$WL/assetnote/$(ls $WL/assetnote | grep express | head -n 1)":FUZZ \
    -w "$WL/user-agent.txt":UA \
    -H "User-Agent: UA" \
    -mc 200,201,301,302,401,403 \
    -c -t 100
```

#### 2. Node.js Sensitive Files, Environments & Metrics
Fuzzing for exposed configs, package definitions, PM2, and Prometheus metrics:
```bash
uff -u "https://target.com/FUZZ" \
    -w <(cat << 'EOF'
package.json
package-lock.json
npm-debug.log
yarn.lock
.env
.env.production
.env.local
server.js
app.js
ecosystem.config.js
metrics
health
healthz
status
debug
EOF
    ):FUZZ \
    -w "$WL/user-agent.txt":UA \
    -H "User-Agent: UA" \
    -mc 200,403 -c
```

---

### Category C: React.js & Single Page Application (SPA) Fuzzing

#### 1. JavaScript Bundle, Chunk & Route Discovery
```bash
uff -u "https://target.com/FUZZ" \
    -w "$WL/assetnote/$(ls $WL/assetnote | grep _js_ | head -n 1)":FUZZ \
    -w "$WL/user-agent.txt":UA \
    -H "User-Agent: UA" \
    -mc 200 -c
```

#### 2. React Sourcemap (`.map`) Extraction Fuzzing
Looking for uncompiled source maps exposing original React source code:
```bash
uff -u "https://target.com/static/js/FUZZ.map" \
    -w <(cat << 'EOF'
main.js
bundle.js
app.js
vendor.js
0.chunk.js
1.chunk.js
2.chunk.js
main.chunk.js
runtime-main.js
EOF
    ):FUZZ \
    -w "$WL/user-agent.txt":UA \
    -H "User-Agent: UA" \
    -mc 200 -c
```

---

### Category D: General Web Content & Directory Brute-Forcing

#### 1. Standard DirBuster 2.3 Medium Directory Enumeration
```bash
uff -u "https://target.com/FUZZ" \
    -w "$WL/seclists/directory-list-2.3-medium.txt":FUZZ \
    -w "$WL/user-agent.txt":UA \
    -H "User-Agent: UA" \
    -mc 200,301,302,403 \
    -recursion -recursion-depth 2 \
    -c -t 150
```

#### 2. High-Volume Discovery with Raft Large Directories
```bash
uff -u "https://target.com/FUZZ" \
    -w "$WL/seclists/raft-large-directories.txt":FUZZ \
    -w "$WL/user-agent.txt":UA \
    -H "User-Agent: UA" \
    -mc 200,301,403 -c
```

#### 3. Top 1M Live Traffic Web Directories (Assetnote)
```bash
uff -u "https://target.com/FUZZ" \
    -w "$WL/assetnote/$(ls $WL/assetnote | grep directories_1m | head -n 1)":FUZZ \
    -w "$WL/user-agent.txt":UA \
    -H "User-Agent: UA" \
    -mc 200,301,403 -c -t 120
```

---

### Category E: Sensitive Files & Configuration Discovery (QuickHits)

```bash
uff -u "https://target.com/FUZZ" \
    -w "$WL/seclists/quickhits.txt":FUZZ \
    -w "$WL/user-agent.txt":UA \
    -H "User-Agent: UA" \
    -mc 200,301,403 -c
```

---

### Category F: Query Parameter Fuzzing

Fuzzing GET parameters to discover hidden debug flags, administrative parameters, and injection points:

```bash
uff -u "https://target.com/index.html?FUZZ=1" \
    -w "$WL/assetnote/$(ls $WL/assetnote | grep parameters_top_1m | head -n 1)":FUZZ \
    -w "$WL/user-agent.txt":UA \
    -H "User-Agent: UA" \
    -mc 200 \
    -filter-size 1234 \
    -c
```
*(Replace `1234` with the baseline response size obtained from a normal request)*

---

## 🔥 4. `uff` Advanced Features (WAF Bypass & RFC Breaking)

`uff` provides specialized capabilities that standard `ffuf` cannot perform:

### 1. Absolute URI Fuzzing (`-opaque`)
Test backend proxy routing and Server-Side Request Forgery (SSRF) bypasses:
```bash
echo "admin" | uff -c -u "http://target.com" -w - \
    -opaque "http://127.0.0.1/FUZZ" \
    -H "User-Agent: Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36"
```

### 2. Case-Sensitive Header Fuzzing (No Canonization)
`uff` will **not** auto-capitalize HTTP header names, allowing testing against WAFs that improperly parse lowercase headers:
```bash
uff -u "https://target.com/api/FUZZ" \
    -w "$WL/seclists/api-endpoints.txt":FUZZ \
    -w "$WL/user-agent.txt":UA \
    -H "User-Agent: UA" \
    -H "x-custom-bypass: 1" \
    -H "x-forwarded-for: 127.0.0.1" \
    -c
```

### 3. Malformed Headers Fuzzing
Send non-RFC compliant headers (spaces before headers, missing colons) to exploit parser differentials:
```bash
echo "api" | uff -c -u "https://target.com/FUZZ" -w - \
    -H " I AM AN INVALID: HEADER" \
    -H "CustomHeaderWithoutColon"
```

### 4. Raw Request File Fuzzing with Keep-Alive
Replay and fuzz an exact HTTP request exported from Burp Suite / Caido without reordering:
```bash
uff -request /path/to/raw_request.txt \
    -u "https://target.com" \
    -w "$WL/seclists/directory-list-2.3-medium.txt":FUZZ \
    -request-keepalive \
    -c -t 100
```

### 5. Method Tampering via Raw Request Execution
```bash
echo "admin" | uff -u "https://target.com/" \
    --method-as-raw-request -w - -c \
    -X $'GET /FUZZ HTTP/1.0\r\nHost: {HOST}\r\nUser-Agent: Mozilla/5.0\r\n\r\n'
```

---

## 🦅 5. Kiterunner (`kr`) API Scanning Commands

Kiterunner specializes in structured API routing datasets (`.kite`):

### 1. Fast Reconnaissance (routes-small.kite)
```bash
kr scan https://target.com -w "$WL/kiterunner/routes-small.kite" -A=apiroute -x 10 -j 100
```

### 2. Deep & Comprehensive Reconnaissance (routes-large.kite)
```bash
kr scan https://target.com -w "$WL/kiterunner/routes-large.kite" -A=apiroute -x 20 -j 150
```

### 3. Brute-Force Specific API Endpoints using Text Lists
```bash
kr brute https://target.com/api -w "$WL/seclists/api-endpoints.txt" -x 10
```

---

## 🛡️ Security & Privacy Assurance

* **Zero Sensitive Data:** All commands in this guide use RFC standard dummy domains (`target.com`, `api.target.com`).
* **Safe Configuration:** Do not hardcode internal IPs, authorization bearer tokens, or client credentials into public repositories.
* **Controlled Threading:** Fuzzing commands default to balanced thread pools (`-t 80` to `-t 150`) to avoid unintentional target disruption.

---

## ⚖️ Disclaimer

All tools and commands provided in this repository are intended **strictly for authorized penetration testing, security assessments, and research**. Obtain written permission from the asset owner prior to executing active fuzzing.
